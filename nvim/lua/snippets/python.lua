-- Python snippets
-- Create more by copying these patterns

local ls = require("luasnip")
local s = ls.snippet
local t = ls.text_node
local i = ls.insert_node

return {
  -- Function definition
  s("def", {
    t("def "),
    i(1, "name"),
    t("("),
    i(2),
    t({ "):", "    " }),
    i(0, "pass"),
  }),

  -- Class definition
  s("class", {
    t("class "),
    i(1, "Name"),
    t({ ":", "    def __init__(self" }),
    i(2),
    t({ "):", "        " }),
    i(0, "pass"),
  }),

  -- if __name__ == "__main__"
  s("ifmain", {
    t({ 'if __name__ == "__main__":', "    " }),
    i(0, "main()"),
  }),

  -- Django: model field
  s("charfield", {
    i(1, "name"),
    t(" = models.CharField(max_length="),
    i(2, "255"),
    t(")"),
  }),

  s("fk", {
    i(1, "name"),
    t(" = models.ForeignKey("),
    i(2, "Model"),
    t(", on_delete=models."),
    i(3, "CASCADE"),
    t(")"),
  }),
}
