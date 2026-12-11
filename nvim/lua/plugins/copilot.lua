return {
  -- GitHub Copilot — OFF by default. Check your employer's AI-tool policy first;
  -- to turn it on, flip `enabled` and run :Copilot auth.
  {
    "zbirenbaum/copilot.lua",
    enabled = false,
    cmd = "Copilot",
    event = "InsertEnter",
    config = function()
      require("copilot").setup({
        suggestion = {
          enabled = true,
          auto_trigger = true,
          debounce = 75,
          keymap = {
            accept = "<C-b>",
            accept_word = "<M-w>",
            accept_line = "<M-l>",
            next = "<M-]>",
            prev = "<M-[>",
            dismiss = "<C-]>",
          },
        },
        panel = { enabled = false }, -- We don't need the panel
        filetypes = {
          yaml = true,
          markdown = true,
          help = false,
          gitcommit = true,
          ["."] = false, -- Disable for files without extension
        },
      })

      -- Toggle Copilot
      vim.keymap.set("n", "<leader>tc", function()
        local copilot = require("copilot.suggestion")
        if copilot.is_visible() then
          copilot.dismiss()
        end

        -- Toggle the auto_trigger setting
        local client = require("copilot.client")
        if client.is_disabled() then
          require("copilot.command").enable()
          vim.notify("Copilot: enabled", vim.log.levels.INFO)
        else
          require("copilot.command").disable()
          vim.notify("Copilot: disabled", vim.log.levels.INFO)
        end
      end, { desc = "Toggle Copilot" })
    end,
  },
}
