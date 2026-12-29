local window = require 'util.window'

return {
	'HiPhish/rainbow-delimiters.nvim',

	event = 'VeryLazy',

	main = 'rainbow-delimiters.setup',

	init = function()
		-- TODO: https://github.com/HiPhish/rainbow-delimiters.nvim/issues/228
		vim.treesitter.query.set('vim', 'rainbow-delimiters', '')
	end,

	opts = {
		highlight = {
			'RainbowDelimiterYellow',
			'RainbowDelimiterBlue',
			'RainbowDelimiterGreen',
			'RainbowDelimiterViolet',
			'RainbowDelimiterCyan',
		},

		-- Neovim treats a line as concealed if its conceal check adds any extmarks.
		-- Rainbow highlights can therefore make LSP hovers too short.
		condition = function(buf)
			return not G_MIN_UI or not window.is_lsp_hover_buffer(buf)
		end,
	},
}
