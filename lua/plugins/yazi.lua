-- yazi.nvim: only the options that differ from the defaults (the README example's empty
-- hook functions replaced yazi's file opening, multi-file opening and grep, so they're gone)
return {
  "mikavilpas/yazi.nvim",
  dependencies = { "nvim-lua/plenary.nvim" },
  event = "VeryLazy",
  keys = {
    { "<leader>-", function() require("yazi").yazi() end, desc = "Open the file manager" },
  },
  opts = {
    open_for_directories = false,
    floating_window_scaling_factor = 0.9,
    yazi_floating_window_winblend = 0,
    yazi_floating_window_border = "rounded",
  },
}
