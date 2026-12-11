vim.g.mapleader = ","

vim.opt.number = true          -- Show line numbers
vim.opt.relativenumber = true  -- Relative line numbers
vim.opt.tabstop = 2            -- Tab width
vim.opt.shiftwidth = 2         -- Indent width
vim.opt.expandtab = true       -- Use spaces instead of tabs
vim.opt.smartindent = true     -- Auto indent
vim.opt.clipboard = "unnamedplus" -- Use system clipboard
vim.opt.termguicolors = true   -- Enable true colors

-- Keep crash recovery and persistent history outside the configuration directory.
vim.opt.swapfile = true
vim.opt.backup = false
local undodir = vim.fn.stdpath("state") .. "/undo"
vim.fn.mkdir(undodir, "p", 448) -- 0700
vim.fn.setfperm(undodir, "rwx------")
vim.opt.undodir = undodir
vim.opt.undofile = true

-- Search
vim.opt.hlsearch = true
vim.opt.incsearch = true
vim.opt.ignorecase = true
vim.opt.smartcase = true
