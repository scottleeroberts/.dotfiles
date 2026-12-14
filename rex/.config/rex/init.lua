local prefix = "ctrl+space>"

rex.bind(prefix .. "shift+'", "pane.split", { direction = "down" })
rex.bind(prefix .. "shift+5", "pane.split", { direction = "right" })
rex.bind(prefix .. "c", "client.tab.new")
rex.bind(prefix .. "n", "client.tab.next")
rex.bind(prefix .. "w", "client.palette.toggle")
rex.bind(prefix .. "l", "client.focus_history.reverse", { scope = "tab" })
rex.bind(prefix .. "ctrl+a", "client.focus_history.reverse", { scope = "tab" })
rex.bind(prefix .. "z", "pane.zoom")
rex.bind(prefix .. "x", "client.close")
rex.bind(prefix .. "[", "pane.copy_mode")
rex.bind(prefix .. "p", "pane.paste")
rex.bind(prefix .. "s", "session.switch")
rex.bind(prefix .. "r", "client.config.reload")
rex.bind(prefix .. "a", "pane.send_key", { key = "ctrl+space" })
rex.bind("ctrl+shift+left", "client.tab.move", { direction = "left" })
rex.bind("ctrl+shift+right", "client.tab.move", { direction = "right" })

rex.bind(prefix .. "left", "pane.focus", { direction = "left" })
rex.bind(prefix .. "down", "pane.focus", { direction = "down" })
rex.bind(prefix .. "up", "pane.focus", { direction = "up" })
rex.bind(prefix .. "right", "pane.focus", { direction = "right" })
rex.bind(prefix .. "o", "pane.focus_next")
rex.bind(prefix .. ";", "client.focus_history.reverse", { scope = "pane" })

local data_home = os.getenv("XDG_DATA_HOME")
if not data_home or data_home == "" then
  data_home = os.getenv("HOME") .. "/.local/share"
end

local navigator_loaded, navigator_error = pcall(function()
  dofile(data_home .. "/rex-navigator.nvim/rex/rex-navigator.lua").setup()
end)
if not navigator_loaded then
  rex.log("warn", "rex-navigator not loaded: " .. tostring(navigator_error))
  rex.bind("ctrl+h", "pane.focus", { direction = "left" })
  rex.bind("ctrl+j", "pane.focus", { direction = "down" })
  rex.bind("ctrl+k", "pane.focus", { direction = "up" })
  rex.bind("ctrl+l", "pane.focus", { direction = "right" })
end

-- Keep the trial's existing directional aliases that do not conflict with tmux.
rex.bind(prefix .. "h", "pane.focus", { direction = "left" })
rex.bind(prefix .. "j", "pane.focus", { direction = "down" })
rex.bind(prefix .. "k", "pane.focus", { direction = "up" })

for index = 1, 9 do
  rex.bind(prefix .. index, "client.tab.goto", { index = index })
end
