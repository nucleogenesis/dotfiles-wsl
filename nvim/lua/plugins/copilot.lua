return {
  -- GitHub Copilot
  {
    "zbirenbaum/copilot.lua",
    cmd = "Copilot",
    event = "InsertEnter",
    config = function()
      require("copilot").setup({
        -- Use Node 22 for Copilot (project may use different version)
        -- Removed 2026-05-07: hardcoded volta path didn't exist; default uses `node` from PATH
        -- (system node at /usr/bin/node is currently v22.22.0, which satisfies Copilot's >=18 requirement)
        -- copilot_node_command = vim.fn.expand("~/.volta/tools/image/node/22.22.0/bin/node"),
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
