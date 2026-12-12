return {
  "3rd/diagram.nvim",
  ft = "markdown", -- only needed for mermaid/plantuml blocks in markdown

  dependencies = {
    {
      "3rd/image.nvim",
      lazy = true, -- load with diagram.nvim, not at startup
      opts = {},
    },
  },

  config = function()
    require("diagram").setup({
      integrations = {
        require("diagram.integrations.markdown"),
      },

      events = {
        render_buffer = {
          "InsertLeave",
          "BufWinEnter",
          "TextChanged",
        },
        clear_buffer = {
          "BufLeave",
        },
      },

      renderer_options = {
        mermaid = {
          background = "transparent",
          theme = "dark",
          scale = 1.75,
        },

        plantuml = {
          charset = "utf-8",
        },
      },
    })
  end,
}
