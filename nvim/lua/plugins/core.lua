local autocmd = require 'util.autocmd'

local augroup = autocmd.group 'plugins.core'

vim.g.loaded_gzip = 1
vim.g.loaded_tarPlugin = 1
vim.g.loaded_tutor_mode_plugin = 1
vim.g.loaded_nvim_zip_plugin = 1

vim.pack.add {
	'https://github.com/neovim/nvim-lspconfig',

	{ src = 'https://github.com/nvim-treesitter/nvim-treesitter', version = 'main' },
	{ src = 'https://github.com/nvim-treesitter/nvim-treesitter-textobjects', version = 'main' },

	'https://github.com/Picalines/mappet.nvim',
}

augroup:on('PackChanged', 'nvim-treesitter', function(event)
	if event.data.kind == 'update' then
		vim.cmd.TSUpdate()
	end
end)
