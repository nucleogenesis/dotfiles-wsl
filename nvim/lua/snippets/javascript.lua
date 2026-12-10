-- JavaScript/TypeScript snippets
-- Also used for Vue <script> blocks

local ls = require("luasnip")
local s = ls.snippet
local t = ls.text_node
local i = ls.insert_node

return {
  -- Arrow function
  s("af", {
    t("const "),
    i(1, "name"),
    t(" = ("),
    i(2),
    t({ ") => {", "  " }),
    i(0),
    t({ "", "}" }),
  }),

  -- Async arrow function
  s("aaf", {
    t("const "),
    i(1, "name"),
    t(" = async ("),
    i(2),
    t({ ") => {", "  " }),
    i(0),
    t({ "", "}" }),
  }),

  -- Console log
  s("cl", {
    t("console.log("),
    i(0),
    t(")"),
  }),

  -- Import
  s("imp", {
    t("import "),
    i(1, "name"),
    t(" from '"),
    i(0, "module"),
    t("'"),
  }),

  -- Destructuring import
  s("impd", {
    t("import { "),
    i(1),
    t(" } from '"),
    i(0, "module"),
    t("'"),
  }),
}
