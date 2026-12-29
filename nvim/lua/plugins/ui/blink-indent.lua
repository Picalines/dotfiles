vim.pack.add { 'https://github.com/saghen/blink.indent' }

require('blink.indent').setup {
	blocked = {
		filetypes = { include_defaults = true, 'markdown' },
	},

	mappings = {
		border = 'both',
		object_scope = 'ii',
		object_scope_with_border = 'ai',
		goto_top = '[i',
		goto_bottom = ']i',
	},
}
