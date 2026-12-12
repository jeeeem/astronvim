-- smart-splits v3 (AstroNvim v7). Mappings come from AstroNvim core; the
-- zellij backend is imported in community.lua.
---@type LazySpec
return {
  "smart-splits-nvim/smart-splits.nvim",
  opts = {
    ignored_filetypes = { "nofile", "quickfix", "qf", "prompt" },
    ignored_buftypes = { "nofile" },
  },
  specs = {
    -- v2's disable_multiplexer_nav_when_zoomed = true
    { "smart-splits-nvim/backend-zellij-lua", opts = { fullscreen = { block_nav = true } } },
  },
}
