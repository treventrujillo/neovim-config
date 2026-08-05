vim.g.mapleader = "," -- set leader before lazy
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

vim.env.PATH = vim.fn.expand("~/.cargo/bin") .. ":/opt/homebrew/bin:" .. vim.env.PATH

-- init lazy package manager
require "lazy-config"

-- plugin configs
require "config.nvim-tree"
require "config.alpha-dashboard"
require "config.lualine"
require "config.telescope"
require "config.completion"
require "config.lsp"
require "config.treesitter"
require "config.autopairs"
require "config.git"
require "config.dap"
require "config.lackluster"
require "config.options"

-- keymap
require "keymap"

