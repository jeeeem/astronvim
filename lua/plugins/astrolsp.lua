---@type LazySpec
return {
  "AstroNvim/astrolsp",
  ---@type AstroLSPOpts
  opts = {
    features = {
      codelens = true,
      inlay_hints = false,
      semantic_tokens = true,
    },
    defaults = {
      hover = { border = "rounded", silent = true },
      signature_help = { border = "rounded", silent = true, focusable = true },
    },
    formatting = {
      format_on_save = { enabled = false },
      timeout_ms = 1000,
    },
  },
}
