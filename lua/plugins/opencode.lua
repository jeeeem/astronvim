-- -- Listen for opencode events
-- vim.api.nvim_create_autocmd("User", {
--   pattern = "OpencodeEvent",
--   callback = function(args)
--     -- See the available event types and their properties
--     -- vim.notify(vim.inspect(args.data), vim.log.levels.DEBUG)
--     -- Do something interesting, like show a notification when opencode finishes responding
--     if args.data.type == "session.idle" then
--       vim.notify("opencode finished responding", vim.log.levels.INFO)
--     end
--   end,
-- })

return {
  "NickvanDyke/opencode.nvim",
  enabled = true,
  specs = {
    {
      "AstroNvim/astrocore",
      ---@param opts AstroCoreOpts
      opts = function(_, opts)
        local maps = assert(opts.mappings)
        local prefix = "<Leader>O"
        maps.n[prefix] = { desc = require("astroui").get_icon("OpenCode", 1, true) .. "OpenCode" }
        maps.n[prefix .. "a"] = {
          function() require("opencode").ask "@this: " end,
          desc = "Ask about this",
        }
        maps.n[prefix .. "+"] = {
          function() require("opencode").ask "@buffer " end,
          desc = "Ask with buffer as context",
        }
        maps.n[prefix .. "e"] = {
          function() require("opencode").prompt "Explain @this and its context" end,
          desc = "Explain this code",
        }
        maps.n[prefix .. "s"] = {
          function() require("opencode").select() end,
          desc = "Select prompt",
        }

        maps.v[prefix] = { desc = require("astroui").get_icon("OpenCode", 1, true) .. "OpenCode" }
        maps.v[prefix .. "a"] = {
          function() require("opencode").ask "@this: " end,
          desc = "Ask about selection",
        }
        maps.v[prefix .. "+"] = {
          function() require("opencode").ask "@this " end,
          desc = "Ask with selection as context",
        }
        maps.v[prefix .. "s"] = {
          function() require("opencode").select() end,
          desc = "Select prompt",
        }
      end,
    },
    { "AstroNvim/astroui", opts = { icons = { OpenCode = "" } } },
  },
}
