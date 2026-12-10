return {
  -- Treesitter (new API for Neovim 0.11+)
  {
    "nvim-treesitter/nvim-treesitter",
    build = ":TSUpdate",
    lazy = false,
    config = function()
      -- Install parsers
      -- Parsers are compiled locally: needs the `tree-sitter` CLI + a C compiler
      -- (brew tree-sitter-cli, apt build-essential — SETUP.md steps 1 and 5).
      require("nvim-treesitter").install({
        "bash",
        "css",
        "diff",
        "dockerfile",
        "git_rebase",
        "gitcommit",
        "html",
        "htmldjango", -- Django templates (see config/autocmds.lua detection)
        "javascript",
        "jsdoc",
        "json",
        "lua",
        "markdown",
        "markdown_inline",
        "python",
        "regex",
        "scss",
        "sql",
        "toml",
        "tsx",
        "typescript",
        "vim",
        "vimdoc",
        "vue",
        "yaml",
      })

      -- Enable treesitter highlighting for all supported filetypes
      vim.api.nvim_create_autocmd({ "BufReadPost", "BufNewFile" }, {
        callback = function(args)
          -- Wait for filetype detection, then start treesitter
          vim.schedule(function()
            local ft = vim.bo[args.buf].filetype
            if ft and ft ~= "" then
              pcall(vim.treesitter.start, args.buf)
            end
          end)
        end,
      })
    end,
  },

  -- mini.ai for textobjects (replaces nvim-treesitter-textobjects)
  -- Provides: af/if (function), ac/ic (class), aa/ia (argument), etc.
  {
    "echasnovski/mini.ai",
    event = "VeryLazy",
    dependencies = {
      "nvim-treesitter/nvim-treesitter",
    },
    config = function()
      local ai = require("mini.ai")
      ai.setup({
        n_lines = 500,
        custom_textobjects = {
          -- Function textobject
          f = ai.gen_spec.treesitter({ a = "@function.outer", i = "@function.inner" }),
          -- Class textobject
          c = ai.gen_spec.treesitter({ a = "@class.outer", i = "@class.inner" }),
          -- Use default for arguments (a), blocks (b), etc.
        },
        mappings = {
          around = "a",
          inside = "i",
          around_next = "an",
          inside_next = "in",
          around_last = "al",
          inside_last = "il",
          goto_left = "g[",
          goto_right = "g]",
        },
      })

      -- Add ]m [m style navigation for functions
      local ts_repeat_move = nil
      pcall(function()
        -- This works if treesitter queries are available
        vim.keymap.set({ "n", "x", "o" }, "]m", function()
          ai.move_cursor("left", "a", "f", { search_method = "next" })
        end, { desc = "Next function" })
        vim.keymap.set({ "n", "x", "o" }, "[m", function()
          ai.move_cursor("left", "a", "f", { search_method = "prev" })
        end, { desc = "Previous function" })
        vim.keymap.set({ "n", "x", "o" }, "]c", function()
          ai.move_cursor("left", "a", "c", { search_method = "next" })
        end, { desc = "Next class" })
        vim.keymap.set({ "n", "x", "o" }, "[c", function()
          ai.move_cursor("left", "a", "c", { search_method = "prev" })
        end, { desc = "Previous class" })
      end)
    end,
  },
}
