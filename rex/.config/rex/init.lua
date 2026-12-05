require("justinfirsching.tabs")
require("justinfirsching.pane_navigation")
require("justinfirsching.pane_layout")

rex.bind("ctrl+b>ctrl+p", "session.switch")
rex.bind("ctrl+b>s", "session.switch")
rex.bind("ctrl+b>ctrl+b", "pane.send_key", { key = "ctrl+b" })
rex.bind("ctrl+b>[", "pane.copy_mode.enter")
rex.bind("ctrl+b>]", "pane.paste")

rex.bind("ctrl+=", "client.font.increase")
rex.bind("ctrl+shift+=", "client.font.increase")
rex.bind("ctrl+-", "client.font.decrease")
rex.bind("ctrl+0", "client.font.reset")
