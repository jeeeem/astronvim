# AGENTS.md

AstroNvim user config. Read this before changing anything; run the check before committing.

## Baseline (2026-12)

| | |
|---|---|
| Neovim | 0.13.0 (Homebrew). Minimum is 0.12 (AstroNvim v7 dropped 0.11). |
| AstroNvim | `^7` (`lua/lazy_setup.lua`): astrocore v4, astrolsp v5, astroui v5 |
| Plugin manager | lazy.nvim, versions locked in `lazy-lock.json` |
| Launch | `NVIM_APPNAME=astronvim nvim` (shell alias `av`); data in `~/.local/share/astronvim/lazy` |
| Theme | `rose-pine-moon` (`lua/plugins/astroui.lua`); only rose-pine is imported |
| Completion | blink.cmp + `astrocommunity.completion.blink-copilot` (copilot ghost text stays on) |
| Messages/cmdline | noice.nvim. Do **not** enable the experimental `vim._core.ui2` alongside it. |
| Terminal | **Rex** (Zellij also supported). `Ctrl+h/j/k/l` moves across nvim splits, Rex and Zellij panes (`~/.config/rex/nvim_nav.lua`, loaded by `polish.lua`; smart-splits v3 + zellij backend keeps resize), so built-in Ctrl keys like CTRL-L are taken |

## Layout

- `lua/lazy_setup.lua` - AstroNvim version and the `community` / `plugins` imports.
- `lua/community.lua` - AstroCommunity packs and recipes (language support comes from here).
- `lua/plugins/*.lua` - one file per plugin, **overrides only**: don't restate defaults or copy README examples.
- `lua/polish.lua` - runs last; loads the Rex/Zellij pane navigation script if it exists.
- `lua/milli/splashes/nvim_fire.lua` - dashboard splash (milli.nvim), colors follow the theme.
- `lua/overseer/template/user/` - overseer v2 task templates (auto-discovered, no list file).
- `scripts/check.lua` - headless regression check (below).
- `scripts/check-ui.sh` - live UI check in a Rex pane (below).

## Conventions

- **Lazy-load.** New plugins get `cmd`, `keys`, `ft` or `event`; nothing new at startup unless it draws the first screen. Dependencies with their own `opts` need `lazy = true` or they load at startup. Startup baseline: ~20/96 plugins, ~80ms (shown on the dashboard).
- **Use Neovim 0.12+ built-ins before plugins:** `vim.lsp.config` (AstroLSP is built on it), built-in multicursor (`Q`, `zq`, `gQ`), `:Undotree`, `an`/`in` treesitter selection, `vim.pos`.
- **No deprecated APIs:** `client:supports_method()` (colon), no `vim.lsp.codelens.refresh`, no `require('lspconfig')` setup calls, `vim.validate(name, value, type)` not the table form.
- Mappings go in `astrocore` `opts.mappings`. `<Leader>n` is disabled on purpose; the dashboard `n` override in `snacks.lua` must stay (otherwise `n` loops forever).
- Highlights link to theme groups (`DiagnosticError`, `FloatBorder`, `MCursor`, ...) rather than hard-coded hex.

## Custom behavior worth keeping

| Key / feature | Where | What |
|---|---|---|
| `<Esc>` (normal) | `astrocore.lua` | Clears multicursors, else a normal `<Esc>` |
| `*` / `#` | `astrocore.lua` | Search the word, landing on the same column inside it (`/pat/s+N`) |
| Multicursor count | `heirline.lua` | `󰇀 N cursors · follow` in the statusline |
| `v<BS>` / `v<CR>` | `treesitter.lua` | Grow / shrink selection by syntax node |
| Dashboard | `snacks.lua` | Animated `nvim_fire` splash, `n` = new buffer |

## Verify before committing

1. **Lint** the Lua you touched with the Mason tools (`~/.local/share/astronvim/mason/bin/`): `stylua <files>` then `selene <files>` (uses `selene.toml` + `neovim.yml`). Some older files aren't stylua-formatted yet; don't reformat files you aren't changing.
2. **Headless check** (~1 min, exits 1 on failure):
   ```sh
   NVIM_APPNAME=astronvim nvim --headless -c 'luafile scripts/check.lua'
   ```
   It checks: lazy-loaded plugins stay off at startup; treesitter + LSP attach for Lua, TS, PHP, Python, Markdown, JSON, YAML, Dockerfile; selection, multicursor, `<Esc>`, `*` offset and statusline indicator; winsep, yazi, opencode, overseer, checkmate, diagram; kulala license token and kulala-core installed; no new warnings and empty `:messages`. Add a check when you add behavior.
3. **Health** (run inside a real UI, not headless):
   - `:checkhealth vim.deprecated` lists only third-party plugins (none-ls, lazydev, mason-null-ls, nvim-lsp-file-operations, deno-nvim), never files in this repo. `:Lazy` shows no errors.
   - `:checkhealth snacks` errors that are expected here: `Snacks.image` (no kitty/wezterm/ghostty, no `magick`, `gs`, `pdflatex`, "terminal does not support the kitty graphics protocol"). Anything else is new.
   - Headless runs also report `vim.ui.input`/`vim.ui.select` not set to Snacks and "dashboard setup did not run": snacks hooks those on UIEnter, so ignore them headless.
4. **Live UI check in Rex** (any UI, keymap or statusline change; a headless pass doesn't prove the screen looks right):
   ```sh
   sh scripts/check-ui.sh
   ```
   From a Rex terminal it opens `NVIM_APPNAME=astronvim nvim` in a pane to the right, types keys into it and reads the screen back: dashboard renders with no error, `n` opens a buffer (no hang), `*` keeps the column, the statusline shows `2 cursors` and `<Esc>` clears it, `:vsplit` shows the separator. Then it quits nvim, closes the pane, exits 1 on failure and prints a PNG of the dashboard. **Open the PNG** to check colors and the splash.
5. **Updating plugins:** `:Lazy update`, rerun steps 2-4, commit `lazy-lock.json` with the change.

### Driving a test session in Rex by hand

For anything the script doesn't cover, use the same building blocks (`REX_BLOCK` is your own pane):

```sh
B=$(rex split -b "$REX_BLOCK" --split=right --ratio 50 --json -- env NVIM_APPNAME=astronvim nvim |
  python3 -c 'import json,sys; print(json.load(sys.stdin)["block_ids"][0])')
rex send -b "$B" ':e lua/plugins/snacks.lua'   # type text (no Enter)
rex send-key -b "$B" Enter                    # named keys: Enter, Escape, Tab, Up...
rex capture -b "$B" --trim                    # screen as text; last non-empty line = statusline
rex capture -b "$B" --format=html > s.html    # with colors; render: qlmanage -t -s 1400 s.html
rex send -b "$B" ':qa!'; rex send-key -b "$B" Enter; rex block close "$B"
```

- Wait (`sleep 1`) after keys before capturing; nvim needs a moment to redraw.
- A hang shows as a capture that never changes; find its PID with `ps -ax -o pid,etime,%cpu,command | grep '[n]vim --embed'` (young `etime`, high CPU) and kill **only that PID**, never every nvim.
- Never type into, rename or close a Rex session you didn't create (e.g. "Onboarding").

## Known issues

- **kulala needs a license token** (since v6.32; kulala-core went closed-source). It lives in `~/Library/Application Support/kulala-core/license-token` (chmod 600), shared by every nvim config on the machine, backed up in the owner's password manager. **Never put it in this repo (public on GitHub).** New machine: restore that file, or open a `.http` file and paste the token at kulala's prompt once; kulala then downloads kulala-core (~50 MB). `scripts/check.lua` fails until both the token and kulala-core are there.
- **jdtls** doesn't attach: no JDK installed on this Mac.
- **Inline images don't show in Rex** (diagram.nvim, image.nvim, snacks.image): Rex's kitty graphics support is incomplete (open Rex bug "image.nvim renders nothing in Rex 1.0.1, works in Ghostty"; Unicode placeholders deferred). Config is fine; they work in Ghostty/kitty/WezTerm. `mmdc` (mermaid) is installed.

## Git

- Commit messages are short and lowercase (`update`, `migrate to v7 and clean up config`); no AI co-author trailer.
- Push only when asked or when a piece of work is finished.
