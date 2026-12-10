-- Custom snippets for all filetypes
-- This file is auto-loaded by LuaSnip
--
-- HOW TO CREATE SNIPPETS:
-- ======================
--
-- Create a file named after the filetype: python.lua, javascript.lua, vue.lua, etc.
-- Each file should return a table of snippets.
--
-- Basic structure:
--   s("trigger", { ... nodes ... })
--
-- Nodes:
--   t("text")           - Static text
--   i(n, "default")     - Tab stop n with optional default text (i(0) is final position)
--   f(func, args)       - Function node (dynamic text)
--   c(n, { ... })       - Choice node (cycle through options)
--
-- Example: Type "todo" then expand to get a TODO comment
--
-- For more: https://github.com/L3MON4D3/LuaSnip/blob/master/DOC.md

local ls = require("luasnip")
local s = ls.snippet
local t = ls.text_node
local i = ls.insert_node
local f = ls.function_node

return {
  -- TODO comment (works in any file)
  s("todo", {
    t("TODO: "),
    i(0, "description"),
  }),

  -- Date stamp
  s("date", {
    f(function()
      return os.date("%Y-%m-%d")
    end),
  }),

  -- Datetime stamp
  s("datetime", {
    f(function()
      return os.date("%Y-%m-%d %H:%M")
    end),
  }),
}
