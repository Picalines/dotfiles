vim.pack.add { 'https://github.com/nvim-mini/mini.cursorword' }

local autocmd = require 'util.autocmd'

require('mini.cursorword').setup {
	delay = 250,
}

local augroup = autocmd.group 'mini-cursorword'

augroup:on({ 'BufEnter', 'TermOpen' }, '*', function(event)
	vim.b[event.buf].minicursorword_disable = vim.bo[event.buf].buftype ~= ''
end)
