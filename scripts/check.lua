-- Headless regression check for this config. Run from the repo root:
--   NVIM_APPNAME=astronvim nvim --headless -c 'luafile scripts/check.lua'
-- Prints PASS/FAIL per check and exits 1 if anything failed. Takes ~1 minute (waits for LSPs).
local dir = vim.fn.tempname()
vim.fn.mkdir(dir, "p")
local fixtures = {
  ["init.lua"] = "local x = 1\nreturn x\n",
  ["app.ts"] = "const a: number = 1;\nexport default a;\n",
  ["index.php"] = "<?php\n$x = 1;\necho $x;\n",
  ["main.py"] = "x: int = 1\n",
  ["README.md"] = "# Hi\n",
  ["data.json"] = '{"a": 1}\n',
  ["conf.yaml"] = "a: 1\n",
  ["Dockerfile"] = "FROM alpine\n",
  ["sel.lua"] = "local x = 1\nlocal y = foo(bar(1, 2))\nreturn y\n",
  ["star.txt"] = "version = 1\n-- remove version here\n",
  ["todo.md"] = "# Todo\n\n- [ ] thing\n",
}
for name, text in pairs(fixtures) do
  vim.fn.writefile(vim.split(text, "\n", { plain = true }), dir .. "/" .. name)
end

local fails, errs = 0, {}
local function check(name, ok, detail)
  if not ok then fails = fails + 1 end
  io.stdout:write(("%s  %s%s\n"):format(ok and "PASS" or "FAIL", name, detail and ("  (" .. detail .. ")") or ""))
end
local notify = vim.notify
vim.notify = function(m, l, o)
  if (l or 0) >= vim.log.levels.WARN then errs[#errs + 1] = tostring(m):match "^[^\n]*" end
  return notify(m, l, o)
end
local function loaded(n)
  local p = require("lazy.core.config").plugins[n]
  return p ~= nil and p._.loaded ~= nil
end
local function feed(keys) vim.api.nvim_feedkeys(vim.keycode(keys), "xt", false) end
local ns = vim.api.nvim_create_namespace "nvim.multicursor"
local function cursors() return #vim.api.nvim_buf_get_extmarks(0, ns, 0, -1, {}) end

local steps = {}
local function step(f) steps[#steps + 1] = f end

step(function()
  for _, n in ipairs {
    "kulala.nvim",
    "diagram.nvim",
    "image.nvim",
    "screenkey.nvim",
    "colorful-winsep.nvim",
    "overseer.nvim",
  } do
    check("lazy at startup: " .. n, not loaded(n))
  end
  local keys = vim.tbl_get(require("snacks").config, "dashboard", "preset", "keys") or {}
  local n = vim.iter(keys):find(function(k) return k.key == "n" end)
  check("dashboard n opens a buffer (no <Leader>n loop)", n and type(n.action) == "function")
  check("nvim_fire splash has 48 frames", #require("milli").load({ splash = "nvim_fire" }).frames == 48)
end)

local langs = {
  { "init.lua", "lua_ls" },
  { "app.ts", "vtsls" },
  { "index.php", "intelephense" },
  { "main.py", "ruff" },
  { "README.md", "marksman" },
  { "data.json", "jsonls" },
  { "conf.yaml", "yamlls" },
  { "Dockerfile", "docker_language_server" },
}
for _, l in ipairs(langs) do
  step(function() vim.cmd.edit(dir .. "/" .. l[1]) end)
  step(function()
    local b = vim.api.nvim_get_current_buf()
    local names = vim.tbl_map(function(c) return c.name end, vim.lsp.get_clients { bufnr = b })
    check("treesitter " .. l[1], vim.treesitter.highlighter.active[b] ~= nil)
    check("lsp " .. l[2] .. " on " .. l[1], vim.tbl_contains(names, l[2]), table.concat(names, ","))
  end)
end

step(function()
  vim.cmd.edit(dir .. "/sel.lua")
  vim.api.nvim_win_set_cursor(0, { 2, 18 })
  feed "v<BS><BS>"
  local sel = table.concat(vim.fn.getregion(vim.fn.getpos "v", vim.fn.getpos "."), "")
  feed "<Esc>"
  check("v<BS><BS> grows selection to parent node", sel == "bar(1, 2)", sel)

  feed "gg1Qj1Q"
  local placed = cursors()
  local status = vim.api.nvim_eval_statusline(vim.o.statusline, {}).str
  feed "<Esc>"
  check("multicursor placed with Q", placed == 2, placed)
  check("statusline shows cursor count", status:find("cursors", 1, true) ~= nil, status)
  check("<Esc> clears multicursors", cursors() == 0)

  vim.cmd.edit(dir .. "/star.txt")
  vim.api.nvim_win_set_cursor(0, { 1, 6 }) -- the "n" of "version"
  feed "*"
  local pos = vim.api.nvim_win_get_cursor(0)
  check("* keeps the column inside the word", pos[1] == 2 and pos[2] == 16, pos[1] .. ":" .. pos[2])
end)

step(function()
  vim.cmd "vsplit"
  local hl = vim.api.nvim_get_hl(0, { name = "ColorfulWinSep" })
  check("colorful-winsep loads on split with theme colors", loaded "colorful-winsep.nvim" and hl.fg ~= nil)
  vim.cmd "only"

  local spec = require("lazy.core.config").spec.plugins["yazi.nvim"]
  local opts = require("lazy.core.plugin").values(spec, "opts", false)
  check("yazi keeps its default open/grep handlers", opts.open_file_function == nil and opts.integrations == nil)

  local ctx = require("opencode.config").opts.contexts
  check("opencode @this is the builtin context", ctx["@this"] == require("opencode.context.builtins").this)

  vim.cmd.edit(dir .. "/index.php")
  require("overseer.template").list({ dir = dir, filetype = "php" }, function(t)
    local names = vim.tbl_map(function(x) return x.name end, t)
    check(
      "overseer user template 'php compile' found",
      vim.tbl_contains(names, "php compile"),
      table.concat(names, ",")
    )
  end)
end)

step(function()
  -- kulala v6.32+ needs a license token to download kulala-core. New machine? Restore it from the
  -- password manager into this file (chmod 600), or paste it at kulala's prompt once. Never in this repo.
  local data = require("kulala.cmd.kulala_core_bridge").effective_data_dir()
  local token = data .. "/license-token"
  local has_token = vim.env.KULALA_CORE_LICENSE_TOKEN ~= nil or vim.fn.filereadable(token) == 1
  check(
    "kulala license token present",
    has_token,
    not has_token and ("missing " .. token .. ": restore it from your password manager") or nil
  )
  local core_ok = require("kulala.backend").is_up_to_date()
  check(
    "kulala-core backend installed and current",
    core_ok,
    not core_ok and "open a .http file and send a request to download it" or nil
  )
  vim.cmd.edit(dir .. "/todo.md")
end)
step(function()
  check("checkmate loads on todo.md", loaded "checkmate.nvim")
  check("diagram.nvim loads on markdown", loaded "diagram.nvim")
  -- third-party warnings this config can't fix; anything else is a regression
  local known = { "require%('lspconfig'%)" }
  local new = vim.tbl_filter(function(e)
    return not vim.iter(known):any(function(k) return e:find(k) ~= nil end)
  end, errs)
  check("no warnings/errors from notify", #new == 0, table.concat(new, " | "))
  local msgs = vim.trim(vim.api.nvim_exec2("messages", { output = true }).output)
  check(":messages is empty", msgs == "", msgs)
end)

local i = 0
local function run()
  i = i + 1
  if i > #steps then
    io.stdout:write(("\n%d failed\n"):format(fails))
    vim.fn.delete(dir, "rf")
    return vim.cmd(fails > 0 and "cquit 1" or "qa!")
  end
  local ok, e = pcall(steps[i])
  if not ok then check("step " .. i .. " ran", false, e) end
  vim.defer_fn(run, 2500)
end
vim.defer_fn(run, 2500)
