local M = {}
local buffer
local job
local last_command

local function runner_window()
  return buffer and vim.fn.bufwinid(buffer) or -1
end

function M.run(command, cwd)
  if job and vim.fn.jobwait({ job }, 0)[1] == -1 then
    vim.notify("A terminal command is already running", vim.log.levels.WARN)
    return false
  end

  local source = vim.api.nvim_get_current_win()
  local window = runner_window()
  local previous = buffer
  if window == -1 then
    vim.cmd("botright 10new")
  else
    vim.api.nvim_set_current_win(window)
    vim.cmd.enew()
  end
  local next_buffer = vim.api.nvim_get_current_buf()
  vim.bo.bufhidden = "hide"

  local started, next_job = pcall(vim.fn.jobstart, command, { term = true, cwd = cwd })
  if not started or next_job <= 0 then
    if window == -1 then
      vim.cmd.close()
    else
      vim.api.nvim_win_set_buf(window, previous)
    end
    vim.api.nvim_buf_delete(next_buffer, { force = true })
    vim.api.nvim_set_current_win(source)
    vim.notify("Could not start terminal command", vim.log.levels.ERROR)
    return false
  end

  buffer, job = next_buffer, next_job
  if previous and vim.api.nvim_buf_is_valid(previous) then
    for _, view in ipairs(vim.fn.win_findbuf(previous)) do
      vim.api.nvim_win_set_buf(view, buffer)
    end
    vim.api.nvim_buf_delete(previous, { force = true })
  end
  vim.api.nvim_set_current_win(source)
  return true
end

function M.prompt()
  local cwd = vim.fn.getcwd()
  vim.ui.input({ prompt = "Run command: ", completion = "shellcmd" }, function(command)
    if command and vim.trim(command) ~= "" and M.run(command, cwd) then
      last_command = { command = command, cwd = cwd }
    end
  end)
end

function M.run_last()
  if not last_command then
    vim.notify("No previous terminal command", vim.log.levels.INFO)
    return
  end
  M.run(last_command.command, last_command.cwd)
end

function M.inspect()
  if not buffer or not vim.api.nvim_buf_is_valid(buffer) then
    vim.notify("No terminal output", vim.log.levels.INFO)
    return
  end
  local window = runner_window()
  if window == -1 then
    vim.cmd("botright 10split")
    vim.api.nvim_win_set_buf(0, buffer)
  else
    vim.api.nvim_set_current_win(window)
  end
  return true
end

function M.zoom()
  if vim.t.runner_zoom and vim.api.nvim_get_current_buf() == buffer then
    if vim.fn.tabpagenr("$") == 1 then
      vim.t.runner_zoom = nil
      return
    end
    vim.cmd.tabclose()
  elseif M.inspect() then
    vim.cmd("tab split")
    vim.t.runner_zoom = true
  end
end

return M
