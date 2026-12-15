-- Git integration plugins
vim.keymap.set("n", "<leader>gb", function()
  local file = vim.api.nvim_buf_get_name(0)
  if vim.bo.buftype ~= "" or file == "" then
    vim.notify("Open a Git-tracked file to view blame", vim.log.levels.WARN)
    return
  end
  if vim.fn.executable("tig") ~= 1 then
    vim.notify("tig is missing from PATH", vim.log.levels.ERROR)
    return
  end

  local line = vim.api.nvim_win_get_cursor(0)[1]
  vim.cmd("botright vnew")
  local buffer = vim.api.nvim_get_current_buf()
  vim.bo[buffer].bufhidden = "wipe"
  local job = vim.fn.jobstart({ "tig", "blame", "-CCC", "+" .. line, "--", vim.fs.basename(file) }, {
    cwd = vim.fs.dirname(file),
    term = true,
    on_exit = vim.schedule_wrap(function(_, status)
      if status == 0 and vim.api.nvim_buf_is_valid(buffer) then
        vim.api.nvim_buf_delete(buffer, { force = true })
      end
    end),
  })
  if job <= 0 then
    vim.api.nvim_buf_delete(buffer, { force = true })
    vim.notify("Could not start tig", vim.log.levels.ERROR)
    return
  end
  vim.cmd("startinsert")
end, { desc = "Git Blame" })

return {
  {
    "lewis6991/gitsigns.nvim",
    event = { "BufReadPost", "BufNewFile" },
    config = function()
      require("user.config.gitsigns")
    end,
  },
  {
    "rhysd/committia.vim",
    ft = "gitcommit",
  },
  {
    "sindrets/diffview.nvim",
    cmd = { "DiffviewOpen", "DiffviewFileHistory", "DiffviewClose", "DiffviewToggleFiles", "DiffviewFocusFiles", "DiffviewRefresh" },
    keys = {
      { "<leader>gd", ":DiffviewOpen<CR>", desc = "Diff View" },
      {
        "<leader>gp",
        function()
          local base
          for _, b in ipairs({ "main", "master", "develop" }) do
            vim.fn.system("git rev-parse --verify " .. b .. " 2>/dev/null")
            if vim.v.shell_error == 0 then
              base = b
              break
            end
          end
          if not base then
            vim.notify("Could not find base branch (main/master/develop)", vim.log.levels.ERROR)
            return
          end
          local merge_base = vim.fn.systemlist("git merge-base HEAD " .. base)[1]
          if not merge_base or merge_base == "" then
            vim.notify("Could not determine merge base with " .. base, vim.log.levels.ERROR)
            return
          end
          vim.cmd("DiffviewFileHistory --range=" .. merge_base .. "..HEAD")
        end,
        desc = "PR commit history",
      },
    },
  },
}
