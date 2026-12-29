vim.pack.add { 'https://github.com/L3MON4D3/LuaSnip' }

local autocmd = require 'util.autocmd'
local keymap = require 'mappet'
local map = keymap.map

local augroup = autocmd.group 'plugins.edit.luasnip'

augroup:on_user('PacksInstalled', function(event)
	local path = event.data.LuaSnip
	if not path or vim.fn.executable 'make' == 0 then
		return
	end

	local result = vim.system({ 'make', 'install_jsregexp' }, { cwd = path }):wait()
	if result.code ~= 0 then
		vim.notify('LuaSnip: ' .. result.stderr, vim.log.levels.ERROR)
		return
	end

	-- make adds a Lua module to an already indexed directory.
	vim.loader.reset(path)
end)

augroup:on('VimEnter', '*', function()
	require('luasnip.loaders.from_snipmate').lazy_load()
end)

local keys = keymap.group 'plugins.edit.luasnip'

keys('Snippet: %s', { 'i', 's' }) {
	map('<C-k>', 'expand or jump') {
		function()
			local luasnip = require 'luasnip'
			if luasnip.expand_or_jumpable() then
				luasnip.expand_or_jump()
			end
		end,
	},

	map('<C-j>', 'jump back') {
		function()
			local luasnip = require 'luasnip'
			if luasnip.jumpable(-1) then
				luasnip.jump(-1)
			end
		end,
	},
}
