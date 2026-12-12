return {
	'j-hui/fidget.nvim',

	lazy = true,
	event = (G_UI2 or G_MIN_UI) and {} or { 'LspAttach' },

	opts = {
		progress = {
			display = {
				done_icon = '',
			},
		},
		notification = {
			window = {
				border = 'rounded',
				winblend = 0,
				x_padding = 0,
				align = 'top',
			},
		},
	},
}
