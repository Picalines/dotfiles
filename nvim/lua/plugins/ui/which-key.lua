vim.pack.add { 'https://github.com/folke/which-key.nvim' }

local keymap = require 'mappet'
local map = keymap.map

local keys = keymap.group 'plugins.ui.which-key'

keys { 'n' } {
	map('<Leader>?', 'keymap help') '<Cmd>WhichKey<CR>',
}

require('which-key').setup {
	preset = 'helix',
	delay = 500,
}
