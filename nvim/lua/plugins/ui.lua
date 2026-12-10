return {
  -- Colorscheme (easy to swap - just change this line)
  {
    "folke/tokyonight.nvim",
    lazy = false,
    priority = 1000,
    config = function()
      require("tokyonight").setup({
        style = "night", -- night, storm, day, moon
        on_highlights = function(hl, _)
          -- Disable dimming of "unreachable" code (pyright false positives with Django)
          hl["@lsp.mod.unreachable"] = {}
        end,
      })
      vim.cmd.colorscheme("tokyonight")
    end,
  },

  -- Statusline
  {
    "nvim-lualine/lualine.nvim",
    event = "VeryLazy",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    opts = {
      options = {
        theme = "auto",
        globalstatus = true,
        component_separators = { left = "", right = "" },
        section_separators = { left = "", right = "" },
      },
      sections = {
        lualine_a = { "mode" },
        lualine_b = { "branch" },
        lualine_c = { { "filename", path = 1 } }, -- Relative path
        lualine_x = {
          {
            "diagnostics",
            symbols = { error = "E:", warn = "W:", info = "I:", hint = "H:" },
          },
        },
        lualine_y = { "filetype" },
        lualine_z = { "location" },
      },
    },
  },

  -- Snacks.nvim - picker, lazygit, notifications, and more
  {
    "folke/snacks.nvim",
    priority = 1000,
    lazy = false,
    keys = {
      -- Find
      { "<leader>ff", function() Snacks.picker.files() end, desc = "Find files" },
      { "<leader>fg", function() Snacks.picker.grep() end, desc = "Grep" },
      { "<leader>fb", function() Snacks.picker.buffers() end, desc = "Buffers" },
      { "<leader>fr", function() Snacks.picker.recent() end, desc = "Recent files" },
      { "<leader>fs", function() Snacks.picker.lsp_symbols() end, desc = "Document symbols" },
      { "<leader>f.", function() Snacks.picker.resume() end, desc = "Resume last picker" },
      { "<leader>fh", function() Snacks.picker.help() end, desc = "Help tags" },
      { "<leader>fk", function() Snacks.picker.keymaps() end, desc = "Keymaps" },
      { "<leader>fw", function() Snacks.picker.grep_word() end, desc = "Grep word under cursor" },
      { "<leader>/", function() Snacks.picker.lines() end, desc = "Search in buffer" },
      -- Git (lazygit)
      { "<leader>gg", function() Snacks.lazygit() end, desc = "Lazygit" },
      -- Terminal
      { "<leader>st", function() Snacks.terminal() end, desc = "Toggle terminal" },
    },
    opts = {
      picker = {
        ui_select = true, -- Replace vim.ui.select with Snacks.picker.select
        -- Send to quickfix with <C-q> after selecting with <Tab>
        win = {
          input = {
            keys = {
              ["<C-q>"] = { "qflist", mode = { "n", "i" } },
            },
          },
        },
      },
      lazygit = { enabled = true },
      terminal = { enabled = true },
      notifier = { enabled = true },
      quickfile = { enabled = true }, -- Fast file opener
      statuscolumn = { enabled = false }, -- We use default
      words = { enabled = false },
    },
  },

  -- Icons (required by lualine and others)
  {
    "nvim-tree/nvim-web-devicons",
    lazy = true,
  },
}
