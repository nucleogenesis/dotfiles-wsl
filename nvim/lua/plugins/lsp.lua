-- Diagnostic display state
vim.g.diagnostics_mode = "errors" -- "errors" or "all"
vim.g.format_on_save = true

-- Configure diagnostics appearance
local function set_diagnostics_mode(mode)
  vim.g.diagnostics_mode = mode
  local config = {
    underline = true,
    update_in_insert = false,
    signs = true,
    float = { border = "rounded" },
  }

  if mode == "errors" then
    config.severity_sort = true
    config.virtual_text = { severity = vim.diagnostic.severity.ERROR }
    vim.notify("Diagnostics: errors only", vim.log.levels.INFO)
  else
    config.virtual_text = true
    vim.notify("Diagnostics: all warnings", vim.log.levels.INFO)
  end

  vim.diagnostic.config(config)
end

-- Set initial diagnostic mode
set_diagnostics_mode("errors")

-- Toggle diagnostics mode keybind
vim.keymap.set("n", "<leader>td", function()
  if vim.g.diagnostics_mode == "errors" then
    set_diagnostics_mode("all")
  else
    set_diagnostics_mode("errors")
  end
end, { desc = "Toggle diagnostics mode" })

-- LSP keybindings (set up when any LSP attaches)
vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(event)
    local map = function(keys, func, desc)
      vim.keymap.set("n", keys, func, { buffer = event.buf, desc = "LSP: " .. desc })
    end

    map("gd", vim.lsp.buf.definition, "Go to definition")
    map("gD", vim.lsp.buf.declaration, "Go to declaration")
    map("gr", vim.lsp.buf.references, "Go to references")
    map("gi", vim.lsp.buf.implementation, "Go to implementation")
    map("K", vim.lsp.buf.hover, "Hover documentation")
    map("<leader>la", vim.lsp.buf.code_action, "Code action")
    map("<leader>lr", vim.lsp.buf.rename, "Rename symbol")
    map("<leader>ls", vim.lsp.buf.signature_help, "Signature help")
    map("<leader>lf", function() vim.lsp.buf.format({ async = true }) end, "Format buffer")
  end,
})

return {
  -- Mason for installing LSP servers
  {
    "mason-org/mason.nvim",
    cmd = "Mason",
    opts = {},
  },

  -- Mason-lspconfig bridges mason and lspconfig
  {
    "mason-org/mason-lspconfig.nvim",
    event = "VeryLazy", -- Load after startup to avoid filetype detection race
    dependencies = {
      "mason-org/mason.nvim",
      "neovim/nvim-lspconfig",
      "saghen/blink.cmp",
    },
    opts = {
      ensure_installed = {
        "pyright",      -- Python
        "vue_ls",       -- Vue
        "ts_ls",        -- TypeScript/JavaScript
        "ruff",         -- Python linting
      },
      automatic_enable = true, -- Auto-enable installed servers
    },
    config = function(_, opts)
      require("mason-lspconfig").setup(opts)

      -- Get capabilities from blink.cmp
      local capabilities = require("blink.cmp").get_lsp_capabilities()

      -- Configure individual servers using vim.lsp.config (Neovim 0.11+)
      vim.lsp.config("pyright", {
        capabilities = capabilities,
        on_init = function(client)
          -- Auto-detect venv in project root
          local root = client.config.root_dir
          if root then
            for _, venv_name in ipairs({ ".venv", "venv", ".env" }) do
              local venv = root .. "/" .. venv_name
              if vim.uv.fs_stat(venv .. "/bin/python") then
                client.config.settings.python = client.config.settings.python or {}
                client.config.settings.python.pythonPath = venv .. "/bin/python"
                client:notify("workspace/didChangeConfiguration", { settings = client.config.settings })
                break
              end
            end
          end
        end,
        settings = {
          pyright = {
            disableOrganizeImports = true, -- Use ruff for this
          },
          python = {
            analysis = {
              typeCheckingMode = "basic",
              diagnosticSeverityOverrides = {
                reportUnusedImport = "warning",
                reportUnusedVariable = "warning",
              },
            },
          },
        },
      })

      vim.lsp.config("ruff", {
        capabilities = capabilities,
      })

      vim.lsp.config("vue_ls", {
        capabilities = capabilities,
        filetypes = { "vue" },
        init_options = {
          vue = {
            hybridMode = true, -- Let ts_ls handle TS/JS inside Vue
          },
        },
      })

      vim.lsp.config("ts_ls", {
        capabilities = capabilities,
        init_options = {
          plugins = {
            {
              name = "@vue/typescript-plugin",
              location = vim.fn.stdpath("data") .. "/mason/packages/vue-language-server/node_modules/@vue/language-server",
              languages = { "vue" },
            },
          },
          preferences = {
            -- Suppress "Could not find declaration file" noise (error 7016)
            disableSuggestions = false,
          },
        },
        settings = {
          typescript = {
            -- Ignore missing type declarations for JS packages
            diagnostics = {
              ignoredCodes = { 7016 }, -- "Could not find a declaration file for module"
            },
          },
          javascript = {
            diagnostics = {
              ignoredCodes = { 7016 },
            },
          },
        },
        filetypes = { "typescript", "javascript", "typescriptreact", "javascriptreact", "vue" },
      })

    end,
  },

  -- nvim-lspconfig (required by mason-lspconfig)
  {
    "neovim/nvim-lspconfig",
    lazy = true,
  },

  -- Completion
  {
    "saghen/blink.cmp",
    version = "*",
    event = "InsertEnter",
    dependencies = {
      "L3MON4D3/LuaSnip",
    },
    opts = {
      keymap = {
        preset = "default",
        ["<Tab>"] = { "select_and_accept", "fallback" },
        ["<C-space>"] = { "show", "show_documentation", "hide_documentation" },
        ["<C-e>"] = { "hide", "fallback" },
        ["<C-p>"] = { "select_prev", "fallback" },
        ["<C-n>"] = { "select_next", "fallback" },
        ["<C-b>"] = { "scroll_documentation_up", "fallback" },
        ["<C-f>"] = { "scroll_documentation_down", "fallback" },
      },
      appearance = {
        use_nvim_cmp_as_default = true,
        nerd_font_variant = "mono",
      },
      sources = {
        default = { "lsp", "path", "snippets", "buffer" },
      },
      snippets = { preset = "luasnip" },
      completion = {
        documentation = { auto_show = true },
        ghost_text = { enabled = false }, -- Copilot handles ghost text
      },
    },
  },

  -- Snippets engine
  {
    "L3MON4D3/LuaSnip",
    version = "v2.*",
    build = "make install_jsregexp",
    config = function()
      local ls = require("luasnip")

      -- Load custom snippets from ~/.config/nvim/lua/snippets/
      require("luasnip.loaders.from_lua").lazy_load({
        paths = { vim.fn.stdpath("config") .. "/lua/snippets" },
      })

      -- Snippet navigation
      vim.keymap.set({ "i", "s" }, "<C-l>", function()
        if ls.expand_or_jumpable() then
          ls.expand_or_jump()
        end
      end, { silent = true, desc = "Snippet: expand or jump" })

      vim.keymap.set({ "i", "s" }, "<C-h>", function()
        if ls.jumpable(-1) then
          ls.jump(-1)
        end
      end, { silent = true, desc = "Snippet: jump back" })
    end,
  },

  -- Formatting
  {
    "stevearc/conform.nvim",
    event = { "BufWritePre" },
    cmd = { "ConformInfo" },
    keys = {
      {
        "<leader>tf",
        function()
          vim.g.format_on_save = not vim.g.format_on_save
          if vim.g.format_on_save then
            vim.notify("Format on save: enabled", vim.log.levels.INFO)
          else
            vim.notify("Format on save: disabled", vim.log.levels.INFO)
          end
        end,
        desc = "Toggle format on save",
      },
    },
    config = function()
      -- Find project-local eslint
      local function find_eslint()
        -- local root = vim.fs.root(0, { "pnpm-workspace.yaml" }) or vim.fn.getcwd()
        -- Markers are tried in order: a pnpm monorepo root first, else the nearest package.json.
        local root = vim.fs.root(0, { "pnpm-workspace.yaml", "package.json" }) or vim.fn.getcwd()
        local paths = {
          -- root .. "/packages/kolibri-format/node_modules/.bin/eslint",
          root .. "/node_modules/.bin/eslint",
        }
        for _, path in ipairs(paths) do
          if vim.uv.fs_stat(path) then
            return path
          end
        end
        return "eslint"
      end

      require("conform").setup({
        formatters_by_ft = {
          python = { "ruff_format" },
          javascript = { "eslint_fix" },
          typescript = { "eslint_fix" },
          vue = { "eslint_fix" },
          json = { "prettier" },
          html = { "prettier" },
          htmldjango = { "djlint" }, -- `uv tool install djlint` (bootstrap.sh)
          css = { "prettier" },
          markdown = { "prettier" },
          lua = { "stylua" },
        },
        formatters = {
          eslint_fix = {
            command = "sh",
            args = function(self, ctx)
              local eslint = find_eslint()
              return { "-c", eslint .. " --no-ignore --fix '" .. ctx.filename .. "' >/dev/null 2>&1; cat '" .. ctx.filename .. "'" }
            end,
            stdin = false,
          },
        },
        format_on_save = function()
          if not vim.g.format_on_save then
            return nil
          end
          return { timeout_ms = 3000, lsp_fallback = true }
        end,
      })
    end,
  },

  -- Linting
  {
    "mfussenegger/nvim-lint",
    event = { "BufReadPost", "BufWritePost" },
    config = function()
      local lint = require("lint")

      lint.linters_by_ft = {
        javascript = { "eslint" },
        typescript = { "eslint" },
        vue = { "eslint" },
      }

      -- Find project-local eslint (handles monorepos, worktrees, and nested frontends)
      local function find_eslint()
        -- local root = vim.fs.root(0, { "pnpm-workspace.yaml" }) or vim.fn.getcwd()
        -- Markers are tried in order: a pnpm monorepo root first, else the nearest package.json.
        local root = vim.fs.root(0, { "pnpm-workspace.yaml", "package.json" }) or vim.fn.getcwd()
        local paths = {
          -- root .. "/packages/kolibri-format/node_modules/.bin/eslint",
          root .. "/node_modules/.bin/eslint",
        }
        for _, path in ipairs(paths) do
          if vim.uv.fs_stat(path) then
            return path
          end
        end
        return "eslint"
      end

      lint.linters.eslint.cmd = find_eslint

      vim.api.nvim_create_autocmd({ "BufWritePost", "BufReadPost" }, {
        callback = function()
          lint.try_lint()
        end,
      })
    end,
  },
}
