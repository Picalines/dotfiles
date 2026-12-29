vim.pack.add {
	{ src = 'https://github.com/nvim-treesitter/nvim-treesitter', version = 'main' },
	{ src = 'https://github.com/nvim-treesitter/nvim-treesitter-textobjects', version = 'main' },
}

local autocmd = require 'util.autocmd'
local augroup = autocmd.group 'plugins.core.treesitter'

augroup:on('PackChanged', 'nvim-treesitter', function(event)
	if event.data.kind == 'update' then
		vim.cmd.TSUpdate()
	end
end)
