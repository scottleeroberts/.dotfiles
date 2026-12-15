local in_rex = (vim.env.REX_BLOCK or "") ~= ""
local M = {
  tmux = not in_rex and (vim.env.TMUX or "") ~= "",
  directions = { h = "left", j = "down", k = "up", l = "right" },
  tmux_commands = {
    h = "TmuxNavigateLeft",
    j = "TmuxNavigateDown",
    k = "TmuxNavigateUp",
    l = "TmuxNavigateRight",
  },
}

if in_rex then
  local data_home = vim.env.XDG_DATA_HOME
  if not data_home or data_home == "" then
    data_home = vim.fn.expand("~/.local/share")
  end
  local dir = data_home .. "/rex-navigator.nvim"

  -- The old trial server uses its own socket and an isolated ZDOTDIR.
  local trial_dir = vim.env.ZDOTDIR and vim.fs.dirname(vim.env.ZDOTDIR)
  if trial_dir and vim.fs.basename(trial_dir) == "rex-trial" then
    M.rex_trial_socket = "unix://" .. trial_dir .. "/.local/server.sock"
    if vim.uv.fs_stat(trial_dir .. "/bin/rex-navigator.nvim/plugin/rex-navigator.lua") then
      dir = trial_dir .. "/bin/rex-navigator.nvim"
    end
  end
  if vim.uv.fs_stat(dir .. "/plugin/rex-navigator.lua") then
    M.rex_dir = dir
  end
end

function M.move(key)
  if M.rex_dir then
    require("rex-navigator").navigate(M.directions[key])
  elseif M.tmux then
    vim.cmd[M.tmux_commands[key]]()
  else
    vim.cmd.wincmd(key)
  end
end

return M
