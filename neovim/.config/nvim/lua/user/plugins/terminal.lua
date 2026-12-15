local navigation = require("user.utils.navigation")

-- Rex Navigator supplies its own normal-mode mappings when loaded.
local modes = navigation.rex_dir and "t" or { "n", "t" }
for key, direction in pairs(navigation.directions) do
  vim.keymap.set(modes, "<C-" .. key .. ">", function()
    navigation.move(key)
  end, { desc = "Go to window or pane " .. direction })
end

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
    cond = navigation.tmux,
    cmd = vim.tbl_values(navigation.tmux_commands),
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

if navigation.rex_dir then
  table.insert(plugins, {
    dir = navigation.rex_dir,
    lazy = false,
    init = function()
      if navigation.rex_trial_socket and (vim.env.REX_SERVER or "") == "" then
        vim.env.REX_SERVER = navigation.rex_trial_socket
      end
    end,
  })
end

return plugins
