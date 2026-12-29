if G_UI2 or G_MIN_UI then
	return
end

vim.pack.add { 'https://github.com/j-hui/fidget.nvim' }

require('fidget').setup {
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
}
