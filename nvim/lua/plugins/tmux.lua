-- Seamless navigation between nvim splits and tmux panes with <C-h/j/k/l>.
-- Pairs with the `christoomey/vim-tmux-navigator` plugin on the tmux side
-- (already loaded via tpm in ~/.tmux.conf). When you're at the edge of nvim's
-- splits, <C-h/j/k/l> falls through to switch tmux panes instead.
return {
  {
    "alexghergh/nvim-tmux-navigation",
    event = "VeryLazy",
    config = function()
      local nav = require("nvim-tmux-navigation")
      nav.setup({
        disable_when_zoomed = true, -- don't navigate out of a zoomed tmux pane
      })
      vim.keymap.set("n", "<C-h>", nav.NvimTmuxNavigateLeft, { desc = "Navigate left (nvim/tmux)" })
      vim.keymap.set("n", "<C-j>", nav.NvimTmuxNavigateDown, { desc = "Navigate down (nvim/tmux)" })
      vim.keymap.set("n", "<C-k>", nav.NvimTmuxNavigateUp, { desc = "Navigate up (nvim/tmux)" })
      vim.keymap.set("n", "<C-l>", nav.NvimTmuxNavigateRight, { desc = "Navigate right (nvim/tmux)" })
      vim.keymap.set("n", "<C-\\>", nav.NvimTmuxNavigateLastActive, { desc = "Navigate to last pane (nvim/tmux)" })
    end,
  },
}
