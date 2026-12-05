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
rex.bind("ctrl+b>n", "client.tab.next")
rex.bind("ctrl+b>p", "client.tab.previous")
for index = 1, 9 do
  rex.bind("ctrl+b>[Digit" .. index .. "]", "go_to_tab_in_session", { index = index })
end
