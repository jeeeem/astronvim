-- overseer.nvim v2. User templates in lua/overseer/template/** are found automatically.
vim.api.nvim_create_user_command("OverseerRestartLast", function()
  local overseer = require "overseer"
  local tasks = overseer.list_tasks {
    status = { overseer.STATUS.SUCCESS, overseer.STATUS.FAILURE, overseer.STATUS.CANCELED },
    sort = require("overseer.task_list").sort_finished_recently,
  }
  if vim.tbl_isempty(tasks) then
    vim.notify("No tasks found", vim.log.levels.WARN)
  else
    overseer.run_action(tasks[1], "restart")
  end
end, {})

return {
  "stevearc/overseer.nvim",
  cmd = { "OverseerOpen", "OverseerClose", "OverseerToggle", "OverseerShell", "OverseerRun", "OverseerTaskAction" },
  opts = {
    task_list = {
      keymaps = {
        -- keep Ctrl+h/j/k/l for pane navigation; scroll output with Ctrl+p/n instead
        ["<C-k>"] = false,
        ["<C-j>"] = false,
        ["<C-p>"] = "keymap.scroll_output_up",
        ["<C-n>"] = "keymap.scroll_output_down",
      },
    },
  },
  dependencies = {
    { "AstroNvim/astroui", opts = { icons = { Overseer = "" } } },
    {
      "AstroNvim/astrocore",
      opts = function(_, opts)
        local maps = opts.mappings
        local prefix = "<leader>T"
        maps.n[prefix] = { desc = require("astroui").get_icon("Overseer", 1, true) .. "Overseer" }
        maps.n[prefix .. "o"] = { "<Cmd>OverseerToggle<CR>", desc = "Toggle Overseer" }
        maps.n[prefix .. "c"] = { "<Cmd>OverseerShell<CR>", desc = "Run Command" }
        maps.n[prefix .. "r"] = { "<Cmd>OverseerRun<CR>", desc = "Run Task" }
        maps.n[prefix .. "R"] = { "<Cmd>OverseerRestartLast<CR>", desc = "Restart Last Task" }
        maps.n[prefix .. "a"] = { "<Cmd>OverseerTaskAction<CR>", desc = "Task Action" }
        maps.n[prefix .. "i"] = { "<Cmd>checkhealth overseer<CR>", desc = "Overseer Info" }
      end,
    },
  },
}
