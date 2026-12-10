-- Rex on macOS. Keys follow .wezterm.lua, with Ctrl+A as the leader.
-- `rex config check` validates this file and `rex keymap` lists what is bound.
-- Shell, theme, font and the Option key are set in the app's Settings.

rex.bind("ctrl+a>ctrl+a", "pane.send_key", { key = "ctrl+a" })
rex.bind("ctrl+a>c", "pane.copy_mode.enter")
rex.bind("ctrl+shift+a", "client.palette.toggle")
rex.bind("ctrl+a>w", "client.palette.toggle")
rex.bind("ctrl+a>shift+w", "session.switch")

-- Panes
rex.bind("ctrl+a>s", "pane.split.down")
rex.bind("ctrl+a>v", "pane.split.right")
rex.bind("ctrl+a>h", "pane.focus.left")
rex.bind("ctrl+a>j", "pane.focus.down")
rex.bind("ctrl+a>k", "pane.focus.up")
rex.bind("ctrl+a>l", "pane.focus.right")
rex.bind("ctrl+a>x", "pane.close")
rex.bind("ctrl+a>z", "pane.zoom")

rex.mode("resize", { exclusive = true })
rex.bind("ctrl+a>shift+r", "client.mode.enter", { name = "resize" })
for key, direction in pairs({ h = "left", j = "down", k = "up", l = "right" }) do
    rex.bind("resize/" .. key, "pane.resize", { direction = direction })
end
rex.bind("resize/enter", "client.mode.exit")
rex.bind("resize/escape", "client.mode.exit")

-- Tabs
rex.bind("ctrl+a>t", "client.tab.new")
rex.bind("ctrl+a>q", "client.tab.close")
rex.bind("ctrl+a>n", "client.tab.rename")
rex.bind("ctrl+a>shift+t", "pane.go_to")
rex.bind("ctrl+a>[BracketLeft]", "client.tab.previous")
rex.bind("ctrl+a>[BracketRight]", "client.tab.next")
rex.bind("ctrl+a>shift+[BracketLeft]", "client.tab.move.backward")
rex.bind("ctrl+a>shift+[BracketRight]", "client.tab.move.forward")
for index = 1, 9 do
    rex.bind("ctrl+a>[Digit" .. index .. "]", "client.tab.goto", { index = index })
end

rex.mode("move_tab", { exclusive = true })
rex.bind("ctrl+a>m", "client.mode.enter", { name = "move_tab" })
rex.bind("move_tab/h", "client.tab.move.backward")
rex.bind("move_tab/j", "client.tab.move.backward")
rex.bind("move_tab/k", "client.tab.move.forward")
rex.bind("move_tab/l", "client.tab.move.forward")
rex.bind("move_tab/enter", "client.mode.exit")
rex.bind("move_tab/escape", "client.mode.exit")
