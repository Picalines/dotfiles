vim.pack.add { 'https://github.com/nvim-mini/mini.move' }

require('mini.move').setup {
	mappings = {
		left = 'H',
		right = 'L',
		down = 'J',
		up = 'K',

		line_left = '',
		line_right = '',
		line_down = '',
		line_up = '',
	},

	options = {
		reindent_linewise = true,
	},
}
