rex.action {
  name = "next_tab_in_session",
  title = "Next Tab in Session",
  run = function(ctx)
    assert(rex.call("session.focus_next_window", {
      session_id = ctx.session_id,
      wrap = true,
    }))
  end,
}

rex.action {
  name = "previous_tab_in_session",
  title = "Previous Tab in Session",
  run = function(ctx)
    assert(rex.call("session.focus_previous_window", {
      session_id = ctx.session_id,
      wrap = true,
    }))
  end,
}

rex.action {
  name = "go_to_tab_in_session",
  title = "Go to Tab in Session",
  args = { index = "integer" },
  run = function(ctx, args)
    local view = assert(rex.session.view {})
    local tab = view.windows and view.windows[args.index]
    if tab then
      rex.client.queue("session.select", {
        session_id = ctx.session_id,
        window_id = tab.window_id,
      })
    end
  end,
}

rex.bind("ctrl+b>c", "client.tab.new")
rex.bind("ctrl+b>n", "next_tab_in_session")
rex.bind("ctrl+b>p", "previous_tab_in_session")
for index = 1, 9 do
  rex.bind("ctrl+b>[Digit" .. index .. "]", "go_to_tab_in_session", { index = index })
end

rex.bind("ctrl+b>shift+5", "pane.split.right")
rex.bind("ctrl+b>shift+'", "pane.split.down")
rex.bind("ctrl+b>x", "pane.close")
rex.bind("ctrl+b>h", "pane.focus.left")
rex.bind("ctrl+b>j", "pane.focus.down")
rex.bind("ctrl+b>k", "pane.focus.up")
rex.bind("ctrl+b>l", "pane.focus.right")

rex.bind("ctrl+b>ctrl+p", "session.switch")
rex.bind("ctrl+b>s", "session.switch")
rex.bind("ctrl+b>ctrl+b", "pane.send_key", { key = "ctrl+b" })
rex.bind("ctrl+b>[", "pane.copy_mode.enter")
rex.bind("ctrl+b>]", "pane.paste")

rex.bind("ctrl+=", "client.font.increase")
rex.bind("ctrl+shift+=", "client.font.increase")
rex.bind("ctrl+-", "client.font.decrease")
rex.bind("ctrl+0", "client.font.reset")
