vim.pack.add { 'https://github.com/nvim-mini/mini.operators' }

require('mini.operators').setup {
	evaluate = {
		prefix = 'g=',
	},

	multiply = {
		prefix = 'gm',
	},

	replace = {
		prefix = 'gr',
		reindent_linewise = true,
	},

	sort = {
		prefix = 'go',
	},

	exchange = {
		prefix = 'gs',
	},
}
