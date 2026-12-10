return {
  -- render-markdown.nvim — in-buffer markdown rendering: styled headings,
  -- checkboxes, tables, link concealment. Reading layer for the vaults.
  -- Full-fidelity preview: <leader>mp pipes the file to glow in a tmux split.
  {
    "MeanderingProgrammer/render-markdown.nvim",
    dependencies = { "nvim-treesitter/nvim-treesitter", "nvim-tree/nvim-web-devicons" },
    ft = { "markdown" },
    opts = {},
  },
}
