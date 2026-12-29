vim.pack.add { 'https://github.com/nvim-mini/mini.diff' }

local MiniDiff = require 'mini.diff'
local keymap = require 'mappet'
local map, sub = keymap.map, keymap.sub

MiniDiff.setup {
	source = {
		MiniDiff.gen_source.git(),
		MiniDiff.gen_source.save(),
	},

	view = {
		style = 'sign',
		-- different widths are intentional
		signs = { delete = '▍', add = '▍', change = '▌' },
	},

	mappings = {
		textobject = 'ih',
		goto_prev = '[h',
		goto_next = ']h',
		apply = '',
		reset = '',
		goto_first = '',
		goto_last = '',
	},

	options = {
		wrap_goto = true,
	},
}

local keys = keymap.group 'plugins.ui.mini-diff'

local function operator_expr(mode, textobject)
	return function()
		return MiniDiff.operator(mode) .. (textobject or '')
	end
end

keys 'Hunk: %s' {
	map('<LocalLeader>d', 'diff') { MiniDiff.toggle_overlay },

	sub { expr = true, remap = true } {
		map('<LocalLeader>ha', 'apply') { operator_expr('apply', 'ih') },
		map('<LocalLeader>hr', 'reset') { operator_expr('reset', 'ih') },

		sub { 'x' } {
			map('<LocalLeader>ha', 'apply') { operator_expr 'apply' },
			map('<LocalLeader>hr', 'reset') { operator_expr 'reset' },
		},
	},
}
