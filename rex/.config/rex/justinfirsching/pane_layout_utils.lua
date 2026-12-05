local M = {}

function M.find_layout_block(layout, block_id)
  if not layout then
    return nil
  end
  if layout.block_id == block_id then
    return layout
  end
  if layout.split then
    return M.find_layout_block(layout.split.before, block_id)
      or M.find_layout_block(layout.split.after, block_id)
  end
  return nil
end

function M.find_layer_for_block(view, block_id)
  for _, window in ipairs(view.windows or {}) do
    for _, layer in ipairs(window.layers or {}) do
      for _, block in ipairs(layer.blocks or {}) do
        if block.block_id == block_id then
          return layer
        end
      end
    end
  end
  return nil
end

local function first_layout_block(layout)
  if not layout then
    return nil
  end
  if layout.block_id then
    return layout.block_id
  end
  if layout.split then
    return first_layout_block(layout.split.before)
      or first_layout_block(layout.split.after)
  end
  return nil
end

local function count_layout_blocks(layout)
  if not layout then
    return 0
  end
  if layout.block_id then
    return 1
  end
  if layout.split then
    return count_layout_blocks(layout.split.before)
      + count_layout_blocks(layout.split.after)
  end
  return 0
end

function M.balance_uniform(layout)
  if not layout or not layout.split then
    return
  end

  local split = layout.split
  local before_block_id = first_layout_block(split.before)
  local after_block_id = first_layout_block(split.after)
  if before_block_id and after_block_id then
    local resized, resize_err = rex.session.resize_pane {
      direction = split.direction,
      before_block_id = before_block_id,
      after_block_id = after_block_id,
      ratio = 0.5,
    }
    if not resized then
      error(resize_err, 0)
    end
  end

  M.balance_uniform(split.before)
  M.balance_uniform(split.after)
end

function M.balance_layout(layout)
  if not layout or not layout.split then
    return
  end

  local split = layout.split
  local before_count = count_layout_blocks(split.before)
  local after_count = count_layout_blocks(split.after)
  local before_block_id = first_layout_block(split.before)
  local after_block_id = first_layout_block(split.after)
  if before_count > 0 and after_count > 0 and before_block_id and after_block_id then
    -- Weight each branch by its pane count so every leaf gets equal area.
    local resized, resize_err = rex.session.resize_pane {
      direction = split.direction,
      before_block_id = before_block_id,
      after_block_id = after_block_id,
      ratio = before_count / (before_count + after_count),
    }
    if not resized then
      error(resize_err, 0)
    end
  end

  M.balance_layout(split.before)
  M.balance_layout(split.after)
end

return M
