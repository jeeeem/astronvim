-- colorful-winsep (current option names). Colour follows the theme's FloatBorder.
return {
  "nvim-zh/colorful-winsep.nvim",
  event = "WinNew", -- only needed once there is a split
  opts = {
    border = "bold", -- ━ ┃ ┏ ┓ ┗ ┛
    excluded_ft = { "packer", "TelescopePrompt", "mason", "CompetiTest", "NvimTree", "neo-tree" },
    animate = { enabled = false },
    highlight = function()
      local border = vim.api.nvim_get_hl(0, { name = "FloatBorder", link = false })
      local normal = vim.api.nvim_get_hl(0, { name = "Normal", link = false })
      vim.api.nvim_set_hl(0, "ColorfulWinSep", { fg = border.fg, bg = normal.bg })
    end,
  },
}
