local augroup = vim.api.nvim_create_augroup
local autocmd = vim.api.nvim_create_autocmd

-- Highlight on yank
autocmd("TextYankPost", {
  group = augroup("highlight_yank", { clear = true }),
  callback = function()
    vim.highlight.on_yank({ timeout = 200 })
  end,
})

-- Restore cursor position when opening file
autocmd("BufReadPost", {
  group = augroup("restore_cursor", { clear = true }),
  callback = function()
    local mark = vim.api.nvim_buf_get_mark(0, '"')
    local line_count = vim.api.nvim_buf_line_count(0)
    if mark[1] > 0 and mark[1] <= line_count then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

-- Resize splits when window is resized
autocmd("VimResized", {
  group = augroup("resize_splits", { clear = true }),
  callback = function()
    vim.cmd("tabdo wincmd =")
  end,
})

-- Close some filetypes with just <q>
autocmd("FileType", {
  group = augroup("close_with_q", { clear = true }),
  pattern = { "help", "qf", "checkhealth", "notify", "lspinfo" },
  callback = function(event)
    vim.bo[event.buf].buflisted = false
    vim.keymap.set("n", "q", "<cmd>close<CR>", { buffer = event.buf, silent = true })
  end,
})

-- Auto create parent directories when saving
autocmd("BufWritePre", {
  group = augroup("auto_create_dir", { clear = true }),
  callback = function(event)
    if event.match:match("^%w%w+://") then
      return
    end
    local file = vim.uv.fs_realpath(event.match) or event.match
    vim.fn.mkdir(vim.fn.fnamemodify(file, ":p:h"), "p")
  end,
})

-- Set filetype for common config files
autocmd({ "BufRead", "BufNewFile" }, {
  group = augroup("filetype_detect", { clear = true }),
  pattern = { ".envrc", ".env", ".env.*" },
  callback = function()
    vim.bo.filetype = "sh"
  end,
})

-- Soft-wrap prose filetypes (global default is wrap=false, see config/options.lua)
autocmd("FileType", {
  group = augroup("prose_wrap", { clear = true }),
  pattern = { "markdown", "text", "gitcommit", "rst", "asciidoc", "tex", "typst", "org", "norg", "mail" },
  callback = function()
    vim.opt_local.wrap = true
    vim.opt_local.linebreak = true -- break at word boundaries, not mid-word
    vim.opt_local.breakindent = true -- keep wrapped lines aligned under their indent
  end,
})

-- Django templates: .html under a templates/ dir inside a project that has a
-- manage.py gets htmldjango (treesitter + djlint), everything else stays html.
autocmd({ "BufRead", "BufNewFile" }, {
  group = augroup("django_templates", { clear = true }),
  pattern = { "*/templates/*.html", "*/templates/**/*.html" },
  callback = function(event)
    if vim.fs.root(event.buf, { "manage.py" }) then
      vim.bo[event.buf].filetype = "htmldjango"
    end
  end,
})

-- TODO.md: opening an H2 (or deeper) fold opens it recursively, so cracking a
-- subsection reveals all its sub-headings. H1 stays one-level, so opening a
-- top-level section shows you its H2 headings rather than the whole tree.
-- zc/zM still collapse normally.
autocmd({ "BufRead", "BufNewFile" }, {
  group = augroup("todo_recursive_folds", { clear = true }),
  pattern = "TODO.md",
  callback = function(event)
    -- Fold level at the cursor: 1 == H1, 2+ == H2 and deeper.
    local function deep()
      return vim.fn.foldlevel(vim.fn.line(".")) > 1
    end
    vim.keymap.set("n", "zo", function()
      return deep() and "zO" or "zo"
    end, { buffer = event.buf, expr = true, desc = "Open fold (recursive below H1)" })
    vim.keymap.set("n", "za", function()
      return deep() and "zA" or "za"
    end, { buffer = event.buf, expr = true, desc = "Toggle fold (recursive below H1)" })
  end,
})
