vim.pack.add { 'https://github.com/MeanderingProgrammer/render-markdown.nvim' }

local window = require 'util.window'

require('render-markdown').setup {
	file_types = { 'markdown' },

	render_modes = true,

	heading = {
		position = 'inline',
		signs = {},
		icons = {},
		width = { 'full', 'block' },
		left_pad = 1,
		right_pad = 1,
	},

	code = {
		sign = false,
		style = 'normal',
		border = 'thin',
		left_pad = 1,
	},

	checkbox = {
		bullet = true,
		right_pad = 0,
	},

	bullet = {
		icons = { '', '', '󰨐', '󰜌' },
		left_pad = 1,
	},

	ignore = function(buf)
		return G_MIN_UI and window.is_lsp_hover_buffer(buf)
	end,

	patterns = {
		markdown = { disable = not G_MIN_UI },
	},
}
