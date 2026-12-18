return {
	'folke/snacks.nvim',

	priority = 1500,

	config = function(_, opts)
		local snacks = require 'snacks'
		snacks.setup(opts)

		local keymap = require 'mappet'
		local map = keymap.map

		local keys = keymap.group 'plugins.ui.snacks'

		keys 'LSP: %s' {
			map('gD', 'definitions') { snacks.picker.lsp_definitions },
			map('gR', 'references') { snacks.picker.lsp_references },
			map('gI', 'implementations') { snacks.picker.lsp_implementations },
			map('gT', 'type definitions') { snacks.picker.lsp_type_definitions },

			map('<Leader>d', 'diagnostics') { snacks.picker.diagnostics },

			map('<Leader>l', 'attached servers') {
				function()
					snacks.picker.lsp_config { attached = 0 }
				end,
			},
		}

		keys 'Find: %s' {
			map('<Leader>b', 'buffer') { snacks.picker.buffers },
			map('<Leader>f', 'files') { snacks.picker.files },
			map('<Leader>F', 'recent') { snacks.picker.recent },
			map('<Leader>g', 'grep') { snacks.picker.grep },
			map('<Leader>h', 'help') { snacks.picker.help },
			map('<Leader>s', 'symbols') { snacks.picker.lsp_workspace_symbols },
			map('<LocalLeader>ot', 'filetype') ':set filetype=',
		}

		keys 'UI: %s' {
			map('<Leader>oC', 'colorscheme') { snacks.picker.colorschemes },
		}

		local bufdelete_actions = {
			this = snacks.bufdelete.delete,
			other = snacks.bufdelete.other,
			all = snacks.bufdelete.all,
		}

		vim.api.nvim_create_user_command('BufDelete', function(args)
			local action = bufdelete_actions[args.fargs[1] or 'this']
			if action then
				action()
			end
		end, {
			nargs = '?',
			complete = function()
				return vim.tbl_keys(bufdelete_actions)
			end,
		})
	end,

	---@module 'snacks'
	---@return snacks.Config
	opts = function()
		local ts_workspace_symbol_kinds = {
			'Class',
			'Variable', -- exported constants are also variables :/
			'Constant',
			'Enum',
			'Function',
			'Interface',
			'Module',
			'Namespace',
		}

		return {
			picker = {
				ui_select = true,
				main = { file = false },
				layout = {
					preset = 'select',
					layout = { row = 2 },
				},
				win = {
					input = {
						keys = {
							['<Esc>'] = { 'close', mode = { 'n', 'i' } },
							['<c-b>'] = false,
							['<c-p>'] = false,
							['<C-n>'] = { 'list_down', mode = { 'n', 'i' } },
							['<C-S-n>'] = { 'list_up', mode = { 'n', 'i' } },
							['<C-f>'] = { 'fullscreen', mode = { 'i' } },
							['<C-d>'] = { 'preview_scroll_down', mode = { 'n', 'i' } },
							['<C-u>'] = { 'preview_scroll_up', mode = { 'n', 'i' } },
						},
					},
				},
				actions = {
					fullscreen = function(picker)
						picker:set_layout 'fullscreen'
					end,
				},
				layouts = {
					fullscreen = {
						layout = {
							box = 'vertical',
							backdrop = false,
							width = 0.9,
							height = 0.9,
							border = true,
							title = '{title}',
							title_pos = 'center',
							{ win = 'preview', height = 2 / 3 },
							{ win = 'input', height = 1, border = 'top' },
							{ win = 'list', border = 'top' },
						},
					},
				},
				sources = {
					files = { hidden = true },
					grep = {
						hidden = true,
						layout = { preset = 'fullscreen' },
					},
					lsp_workspace_symbols = {
						filter = {
							typescript = ts_workspace_symbol_kinds,
							typescriptreact = ts_workspace_symbol_kinds,
							javascript = ts_workspace_symbol_kinds,
							javascriptreact = ts_workspace_symbol_kinds,
						},
					},
				},
				preview = function(ctx)
					require('snacks.picker.preview').file(ctx)
					if vim.bo[ctx.buf].filetype == 'snacks_picker_preview' then
						vim.api.nvim_exec_autocmds('User', {
							pattern = 'SnacksPickerPreview',
							data = { buf = ctx.buf },
							modeline = false,
						})
					end
				end,
			},

			input = {
				enabled = true,
				icon_pos = 'title',
				icon = '󰙏',
				win = {
					relative = 'cursor',
					title_pos = 'left',
					row = 1,
				},
			},

			image = {
				enabled = true,
				formats = { 'png' },
				-- TODO: https://github.com/folke/snacks.nvim/issues/2937
				force = vim.env.ZELLIJ ~= nil and vim.env.TERM_PROGRAM == 'ghostty',
			},
		}
	end,
}
