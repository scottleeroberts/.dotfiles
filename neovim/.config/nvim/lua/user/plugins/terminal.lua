local rex_navigator_dir
local rex_trial_socket
if (vim.env.REX_BLOCK or "") ~= "" then
  local data_home = vim.env.XDG_DATA_HOME
  if not data_home or data_home == "" then
    data_home = vim.fn.expand("~/.local/share")
  end
  rex_navigator_dir = data_home .. "/rex-navigator.nvim"

  -- The old trial server uses its own socket and an isolated ZDOTDIR.
  local trial_dir = vim.env.ZDOTDIR and vim.fs.dirname(vim.env.ZDOTDIR)
  if trial_dir and vim.fs.basename(trial_dir) == "rex-trial" then
    rex_trial_socket = "unix://" .. trial_dir .. "/.local/server.sock"
    if vim.uv.fs_stat(trial_dir .. "/bin/rex-navigator.nvim/plugin/rex-navigator.lua") then
      rex_navigator_dir = trial_dir .. "/bin/rex-navigator.nvim"
    end
  end
end

local use_rex_navigator = rex_navigator_dir ~= nil
  and vim.uv.fs_stat(rex_navigator_dir .. "/plugin/rex-navigator.lua") ~= nil

local plugins = {
  {
    "benmills/vimux",
    lazy = false,
    keys = {
      { "<leader>vp", "<cmd>VimuxPromptCommand<cr>", desc = "Vimux Prompt" },
      { "<leader>vl", "<cmd>VimuxRunLastCommand<cr>", desc = "Vimux Run Last" },
      { "<leader>vi", "<cmd>VimuxInspectRunner<cr>", desc = "Vimux Inspect" },
      { "<leader>vz", "<cmd>VimuxZoomRunner<cr>", desc = "Vimux Zoom" },
      -- Test runner keys (loads Vimux for test execution)
      { "<leader>rr", desc = "Run nearest test" },
      { "<leader>rf", desc = "Run test file" },
      { "<leader>ra", desc = "Run all tests" },
    },
  },
  {
    "christoomey/vim-tmux-navigator",
    keys = not use_rex_navigator and {
      { "<c-h>", "<cmd>TmuxNavigateLeft<cr>", mode = { "n", "t" }, desc = "Tmux Navigate Left" },
      { "<c-j>", "<cmd>TmuxNavigateDown<cr>", mode = { "n", "t" }, desc = "Tmux Navigate Down" },
      { "<c-k>", "<cmd>TmuxNavigateUp<cr>", mode = { "n", "t" }, desc = "Tmux Navigate Up" },
      { "<c-l>", "<cmd>TmuxNavigateRight<cr>", mode = { "n", "t" }, desc = "Tmux Navigate Right" },
    } or nil,
    init = function()
      -- Disable default keymaps so we define our own
      vim.g.tmux_navigator_no_mappings = 1
    end,
  },
  {
    "voldikss/vim-floaterm",
    cmd = { "FloatermNew", "FloatermToggle", "FloatermPrev", "FloatermNext" },
    keys = {
      { "<leader>tt", "<cmd>FloatermToggle<cr>", mode = { "n", "t" }, desc = "Toggle Floaterm" },
    },
  },
  {
    "chrisbra/Recover.vim",
    event = "BufReadPost",
  },
}

if use_rex_navigator then
  table.insert(plugins, {
    dir = rex_navigator_dir,
    lazy = false,
    init = function()
      if rex_trial_socket and (vim.env.REX_SERVER or "") == "" then
        vim.env.REX_SERVER = rex_trial_socket
      end
    end,
  })
end

return plugins
