return {
	'folke/noice.nvim',

	enabled = not G_MIN_UI,

	lazy = false,

	dependencies = {
		'MunifTanjim/nui.nvim',
	},

	init = function()
		local autocmd = require 'util.autocmd'
		local keymap = require 'mappet'
		local map = keymap.map

		local keys = keymap.group 'plugins.ui.noice'

		keys('UI: %s', { 'n' }) {
			map('<Leader>m', 'messages') '<Cmd>Noice all<CR>',
		}

		local augroup = autocmd.group 'noice'

		augroup:on_user('Dismiss', 'NoiceDismiss')
	end,

	---@module 'noice'
	---@type NoiceConfig
	opts = {
		presets = {
			long_message_to_split = false,
			bottom_search = false,
			command_palette = true,
			inc_rename = false,
		},

		lsp = {
			override = {
				['vim.lsp.util.stylize_markdown'] = true,
				['cmp.entry.get_documentation'] = true,
			},

			hover = {
				silent = true,
			},

			progress = { enabled = false }, -- fidget.nvim
			signature = { enabled = false }, -- blink.nvim
		},

		notify = {
			enabled = true,
			view = 'notifications',
		},

		popupmenu = {
			enabled = false,
		},

		messages = {
			enabled = true,
			view = 'notifications',
			view_error = 'notifications',
			view_warn = 'notifications',
			view_search = false,
			view_history = 'messages',
		},

		commands = {
			all = {
				view = 'messages',
				opts = {
					enter = true,
					format = { '{date} ', '{kind} ', '{message}' },
				},
				filter = {
					event = 'msg_show',
				},
			},
		},

		views = {
			hover = {
				relative = 'cursor',
				position = { row = 2 },
				border = {
					style = 'rounded',
					padding = { 0, 1 },
				},
			},

			notifications = {
				backend = 'mini',
				relative = 'editor',
				align = 'right',
				zindex = 50,

				position = { row = -2, col = -1 },
				border = {
					style = 'rounded',
					padding = { 0, 0 },
				},
				focusable = false,
				enter = false,

				size = {
					width = 'auto',
					height = 'auto',
				},

				timeout = 5000,

				format = { '{message}' },
			},

			messages = {
				backend = 'split',
				relative = 'editor',
				position = 'right',
				size = '33%',

				enter = true,
				win_options = {
					winhighlight = { Normal = 'NoiceSplit' },
					wrap = true,
					signcolumn = 'no',
					number = false,
					relativenumber = false,
				},

				buf_options = {
					filetype = 'messages',
				},

				close = {
					keys = { 'q' },
				},
			},
		},
	},
}
