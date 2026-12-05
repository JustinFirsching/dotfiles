local layout_utils = require("justinfirsching.pane_layout_utils")

local function edge_node(layout, direction, side)
  if not layout or not layout.split or layout.split.direction ~= direction then
    return layout
  end
  local child = side == "before" and layout.split.before or layout.split.after
  return edge_node(child, direction, side)
end

rex.action {
  name = "move_pane_to_edge",
  title = "Move Pane to Window Edge",
  description = "Move the focused tiled pane to an outer edge of the window.",
  args = { direction = "string" },
  run = function(ctx, args)
    local directions = {
      left = { axis = "horizontal", side = "before" },
      right = { axis = "horizontal", side = "after" },
      up = { axis = "vertical", side = "before" },
      down = { axis = "vertical", side = "after" },
    }
    local move = directions[args.direction]
    if not move then
      error("direction must be left, right, up, or down", 0)
    end

    local view, view_err = rex.session.view {}
    if not view then
      error(view_err, 0)
    end

    local layer = layout_utils.find_layer_for_block(view, ctx.block_id)
    if not layer then
      error("Could not find the focused pane in the session", 0)
    end
    if layer.kind ~= "tiled" then
      error("Move-to-edge is only supported for tiled panes", 0)
    end
    local node = layout_utils.find_layout_block(layer.layout, ctx.block_id)
    if not node then
      error("Could not find the focused pane in the tiled layout", 0)
    end

    local rect = node.rect
    local x, y, width, height = rect[1], rect[2], rect[3], rect[4]
    local epsilon = 0.0001
    local at_edge, spans_window
    if args.direction == "left" then
      at_edge = x <= epsilon
      spans_window = y <= epsilon and y + height >= 1 - epsilon
    elseif args.direction == "right" then
      at_edge = x + width >= 1 - epsilon
      spans_window = y <= epsilon and y + height >= 1 - epsilon
    elseif args.direction == "up" then
      at_edge = y <= epsilon
      spans_window = x <= epsilon and x + width >= 1 - epsilon
    else
      at_edge = y + height >= 1 - epsilon
      spans_window = x <= epsilon and x + width >= 1 - epsilon
    end
    if at_edge and spans_window then
      return
    end

    local root = layer.layout
    -- Keep the first move as an even group split. Later moves join that edge group.
    local has_edge_group = root.split and root.split.direction == move.axis
    local anchor_node = has_edge_group and edge_node(root, move.axis, move.side) or root
    local anchor_id = anchor_node.split and anchor_node.split.split_id or anchor_node.block_id
    if not anchor_id then
      error("Could not find the tiled layout's edge anchor", 0)
    end

    -- Rex can split beside a block or split, but cannot move an existing block
    -- beside it. Use a short-lived shell block as a swap placeholder.
    local created, create_err = rex.session.new_split {
      anchor_id = anchor_id,
      direction = move.axis,
      side = move.side,
      ratio = 0.5,
      layout = rex.layout.block {
        flavor = "com.superlogical.terminal.shell",
        options = {
          command = { "/usr/bin/true" },
          shell = "none",
          exit = { on_completion = false },
        },
      },
      focus = false,
    }
    if not created then
      error(create_err, 0)
    end
    local temporary_block_id = created.block_ids and created.block_ids[1]
    if not temporary_block_id then
      error("Rex did not return the temporary pane's ID", 0)
    end

    local swapped, swap_err = rex.session.swap_blocks {
      block_id = ctx.block_id,
      other_block_id = temporary_block_id,
    }
    if not swapped then
      local closed, close_err = rex.call("block.close", {
        session_id = ctx.session_id,
        block_id = temporary_block_id,
      })
      if not closed then
        error(tostring(swap_err) .. "; temporary-pane cleanup failed: " .. tostring(close_err), 0)
      end
      error(swap_err, 0)
    end

    local closed, close_err = rex.call("block.close", {
      session_id = ctx.session_id,
      block_id = temporary_block_id,
    })
    if not closed then
      local rolled_back, rollback_err = rex.session.swap_blocks {
        block_id = ctx.block_id,
        other_block_id = temporary_block_id,
      }
      if rolled_back then
        local cleaned, cleanup_err = rex.call("block.close", {
          session_id = ctx.session_id,
          block_id = temporary_block_id,
        })
        if cleaned then
          error("Could not close the temporary pane; the move was rolled back: " .. tostring(close_err), 0)
        end
        error("The move was rolled back, but the temporary pane remains: " .. tostring(cleanup_err), 0)
      end
      error("Could not close the temporary pane, and rollback failed: " .. tostring(close_err) .. "; " .. tostring(rollback_err), 0)
    end

    local updated_view, updated_view_err = rex.session.view {}
    if not updated_view then
      error(updated_view_err, 0)
    end
    local updated_layer = layout_utils.find_layer_for_block(updated_view, ctx.block_id)
    if not updated_layer or updated_layer.kind ~= "tiled" then
      error("Could not find the moved pane's tiled layout to balance", 0)
    end

    if has_edge_group then
      layout_utils.balance_layout(updated_layer.layout)
    else
      layout_utils.balance_uniform(updated_layer.layout)
    end
  end,
}

rex.bind("ctrl+b>shift+h", "move_pane_to_edge", { direction = "left" })
rex.bind("ctrl+b>shift+j", "move_pane_to_edge", { direction = "down" })
rex.bind("ctrl+b>shift+k", "move_pane_to_edge", { direction = "up" })
rex.bind("ctrl+b>shift+l", "move_pane_to_edge", { direction = "right" })
