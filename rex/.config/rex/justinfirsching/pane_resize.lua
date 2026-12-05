rex.action {
  name = "enter_resize_mode_if_possible",
  title = "Enter Resize Mode",
  description = "Enter resize mode when the focused window has multiple tiled panes.",
  run = function(ctx)
    local view, view_err = rex.session.view {}
    if not view then
      error(view_err, 0)
    end

    local target_window, focused_is_tiled
    for _, window in ipairs(view.windows or {}) do
      for _, layer in ipairs(window.layers or {}) do
        for _, block in ipairs(layer.blocks or {}) do
          if block.block_id == ctx.block_id then
            target_window = window
            focused_is_tiled = layer.kind == "tiled"
            break
          end
        end
        if target_window then
          break
        end
      end
      if target_window then
        break
      end
    end

    if not target_window or not focused_is_tiled then
      return
    end
    local tiled_block_count = 0
    for _, layer in ipairs(target_window.layers or {}) do
      if layer.kind == "tiled" then
        tiled_block_count = tiled_block_count + #(layer.blocks or {})
      end
    end
    if tiled_block_count < 2 then
      return
    end

    rex.client.queue("client.mode.enter", { name = "resize" })
  end,
}

rex.mode("resize", { exclusive = true })
rex.bind("ctrl+b>shift+r", "enter_resize_mode_if_possible")
rex.bind("resize/h", "pane.resize", { direction = "left", amount = 5 })
rex.bind("resize/j", "pane.resize", { direction = "down", amount = 5 })
rex.bind("resize/k", "pane.resize", { direction = "up", amount = 5 })
rex.bind("resize/l", "pane.resize", { direction = "right", amount = 5 })
rex.bind("resize/=", "pane.balance")
rex.bind("resize/[ArrowLeft]", "pane.resize", { direction = "left", amount = 5 })
rex.bind("resize/[ArrowDown]", "pane.resize", { direction = "down", amount = 5 })
rex.bind("resize/[ArrowUp]", "pane.resize", { direction = "up", amount = 5 })
rex.bind("resize/[ArrowRight]", "pane.resize", { direction = "right", amount = 5 })
rex.bind("resize/enter", "client.mode.exit")
rex.bind("resize/escape", "client.mode.exit")
rex.bind("resize/ctrl+c", "client.mode.exit")
rex.bind("resize/shift+r", "client.mode.exit")
rex.bind("resize/ctrl+b>shift+r", "client.mode.exit")
