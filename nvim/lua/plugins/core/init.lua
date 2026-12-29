vim.opt.rtp:append(vim.fn.expand '~/.config.work/nvim')
vim.opt.rtp:append(vim.fn.expand '~/.config.local/nvim')

vim.g.loaded_gzip = 1
vim.g.loaded_tarPlugin = 1
vim.g.loaded_tutor_mode_plugin = 1
vim.g.loaded_nvim_zip_plugin = 1

require 'plugins.core.mappet'
require 'plugins.core.lspconfig'
require 'plugins.core.treesitter'
