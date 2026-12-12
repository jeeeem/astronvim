-- if true then return {} end -- WARN: REMOVE THIS LINE TO ACTIVATE THIS FILE
-- Customize Treesitter
-- <BS>/<CR> grow/shrink the selection by syntax node: Neovim's built-in `an`/`in`
-- (treesitter, falling back to LSP selectionRange when there is no parser)
vim.keymap.set("x", "<BS>", "an", { remap = true, desc = "Select parent (outer) node" })
vim.keymap.set("x", "<CR>", "in", { remap = true, desc = "Select child (inner) node" })

---@type LazySpec
return {
  "AstroNvim/astrocore",
  ---@type AstroCoreOpts
  opts = {
    treesitter = {
      ensure_installed = { "vim", "lua" },
      highlight = true,
      textobjects = {
        select = {
          select_textobject = {
            ["ak"] = { query = "@block.outer", desc = "around block" },
          },
        },
      },
    },
  },
}
