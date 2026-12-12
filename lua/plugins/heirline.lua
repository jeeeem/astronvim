-- Statusline indicator for Neovim 0.13's built-in multicursor: "󰇀 3 cursors", plus
-- "follow" when 'follow' mode (q=) is on. Cursors are extmarks in the
-- "nvim.multicursor" namespace; the primary cursor counts too unless it sits on one.
local ns = vim.api.nvim_create_namespace "nvim.multicursor"

local function cursor_count()
  local marks = vim.api.nvim_buf_get_extmarks(0, ns, 0, -1, {})
  if #marks == 0 then return 0 end
  local row, col = unpack(vim.api.nvim_win_get_cursor(0))
  for _, m in ipairs(marks) do
    if m[2] == row - 1 and m[3] == col then return #marks end
  end
  return #marks + 1
end

-- statusline isn't redrawn on every edit; CmdAtom fires after each action, so
-- placing/clearing cursors updates the indicator straight away
vim.api.nvim_create_autocmd("CmdAtom", {
  group = vim.api.nvim_create_augroup("multicursor_statusline", { clear = true }),
  callback = function() vim.cmd.redrawstatus() end,
})

---@type LazySpec
return {
  "rebelot/heirline.nvim",
  opts = function(_, opts)
    table.insert(opts.statusline, 3, { -- right after the mode block
      condition = function() return cursor_count() > 0 end,
      provider = function()
        local n = cursor_count()
        return (" 󰇀 %d cursors%s "):format(n, vim.bo.follow and " · follow" or "")
      end,
      hl = function()
        local mc = vim.api.nvim_get_hl(0, { name = "MCursor", link = false })
        return { fg = mc.bg or mc.fg, bold = true }
      end,
    })
  end,
}
