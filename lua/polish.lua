-- Ctrl+h/j/k/l across nvim splits, zellij and Rex panes (replaces smart-splits' move maps; resize stays)
local nav = vim.env.HOME .. "/.config/rex/nvim_nav.lua"
if vim.uv.fs_stat(nav) then dofile(nav) end

if true then return end -- WARN: REMOVE THIS LINE TO ACTIVATE THIS FILE

-- This will run last in the setup process and is a good place to configure
-- things like custom filetypes. This is just pure lua so anything that doesn't
-- fit in the normal config locations above can go here

-- Set up custom filetypes
vim.filetype.add {
  extension = {
    foo = "fooscript",
  },
  filename = {
    ["Foofile"] = "fooscript",
  },
  pattern = {
    ["~/%.config/foo/.*"] = "fooscript",
  },
}
