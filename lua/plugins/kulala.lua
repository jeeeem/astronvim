-- Base spec (lazy-loading on .http files and the key prefix, which-key group) comes from
-- astrocommunity.programming-language-support.kulala-nvim; only overrides here.
return {
  "mistweaverco/kulala.nvim",
  opts = {
    global_keymaps_prefix = "<leader>R",
    ui = {
      display_mode = "split",
      split_direction = "horizontal",
      default_view = "headers_body", ---@type "body"|"headers"|"headers_body"|"verbose"|fun(response: Response)
      show_request_summary = true,
      report = {
        show_script_output = "on_error",
        show_asserts_output = "on_error",
        show_summary = true,
        headersHighlight = "Special",
        successHighlight = "String",
        errorHighlight = "Error",
      },
    },
  },
}
