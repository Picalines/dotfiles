local autocmd = require 'util.autocmd'
local keymap = require 'mappet'
local window = require 'util.window'
local map = keymap.map

local augroup = autocmd.group 'settings.lsp'
local keys = keymap.group 'settings.lsp'

keys 'LSP: %s' {
	map('<LocalLeader>r', 'rename') { vim.lsp.buf.rename },
	map('<LocalLeader>a', 'action') { vim.lsp.buf.code_action },

	map('<LocalLeader>lR', 'restart') '<Cmd>lsp restart<CR>',

	map('<LocalLeader>lf', 'format') { vim.lsp.buf.format },
	map('<LocalLeader>lc', 'convert color') { vim.lsp.document_color.color_presentation },
	map('<LocalLeader>li', 'inlay hints') {
		function()
			local filter = { bufnr = 0 }
			vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled(filter), filter)
		end,
	},
}

vim.api.nvim_create_user_command('LspLog', function()
	vim.cmd(string.format('e! %s', vim.lsp.log.get_filename()))
end, {})

vim.diagnostic.config {
	update_in_insert = true,
	severity_sort = true,

	virtual_text = {
		current_line = true,
	},

	signs = {
		text = {
			[vim.diagnostic.severity.ERROR] = '󰅝',
			[vim.diagnostic.severity.WARN] = '',
			[vim.diagnostic.severity.INFO] = '',
			[vim.diagnostic.severity.HINT] = '',
		},
	},

	float = {
		source = 'if_many',
		border = 'rounded',
	},
}

if G_MIN_UI then
	augroup:on('FileType', 'markdown', function(event)
		for _, win in ipairs(vim.fn.win_findbuf(event.buf)) do
			if window.is_lsp_hover_window(win) then
				-- configure hover window
				vim.api.nvim_win_set_config(win, { border = 'rounded' })
				vim.wo[win].concealcursor = 'n'
			end
		end
	end)
end

if G_UI2 then
	augroup:on('LspProgress', '*', function(event)
		local value = event.data.params.value

		local client_id = event.data.client_id
		local client = vim.lsp.get_client_by_id(client_id)
		if not client then
			return
		end

		vim.api.nvim_echo({ { value.message or 'done' } }, false, {
			id = 'lsp.' .. event.data.params.token,
			kind = 'progress',
			source = 'vim.lsp',
			title = string.format('[%s] %s', client.name, value.title),
			status = value.kind ~= 'end' and 'running' or 'success',
			percent = value.percentage,
		})
	end)
elseif G_MIN_UI then
	augroup:on('LspProgress', '*', function(event)
		local value = event.data.params.value

		if not (value.kind == 'begin' or value.kind == 'end') then
			return
		end

		local client_id = event.data.client_id
		local client = vim.lsp.get_client_by_id(client_id)
		if not client then
			return
		end

		local done = value.kind == 'end'

		vim.api.nvim_echo({ { done and 'done' or 'in progress' } }, false, {
			id = 'lsp.' .. event.data.params.token,
			kind = 'progress',
			source = 'vim.lsp',
			title = string.format('[%s] %s', client.name, value.title),
			status = done and 'success' or 'running',
		})
	end)
end

vim.lsp.enable {
	'basedpyright',
	'bashls',
	'biome',
	'cssls',
	'docker_compose_language_service',
	'dockerls',
	'eslint',
	'graphql',
	'html',
	'jsonls',
	'lua_ls',
	'mise',
	'oxlint',
	'roslyn_ls',
	'ruff',
	'rust_analyzer',
	'stylelint_lsp',
	'tailwindcss',
	'tombi',
	'ts_query_ls',
	'tsc',
	'vimls',
	'yamlls',
}

vim.lsp.config('basedpyright', {
	settings = {
		basedpyright = {
			disableTaggedHints = true,
			analysis = {
				ignore = { '/**' },
			},
		},
	},
})

vim.lsp.config('jsonls', {
	settings = {
		json = {
			validate = { enable = true },
			keepLines = { enable = true },
		},
	},
})

vim.lsp.config('tombi', {
	settings = {
		tombi = {
			['toml-version'] = 'v1.1.0',
		},
	},
})

vim.lsp.config('vtsls', {
	settings = {
		vtsls = {
			autoUseWorkspaceTsdk = true,
		},
		typescript = {
			preferences = {
				preferTypeOnlyAutoImports = true,
			},
		},
	},
})

vim.lsp.config('tailwindcss', {
	settings = {
		tailwindCSS = {
			classFunctions = { 'tw', 'clsx', 'cva', 'cn' },
			classAttributes = { 'class', 'className', 'ngClass', 'class:list' },
		},
	},
})

vim.lsp.config('stylelint_lsp', {
	settings = {
		stylelint = {
			validate = { 'css', 'postcss', 'scss', 'less' },
			snippet = { 'css', 'postcss', 'scss', 'less' },
		},
	},
})

vim.lsp.config('rust_analyzer', {
	settings = {
		['rust-analyzer'] = {
			cargo = { features = 'all' },
		},
	},
})

for _, workspace_only_server in ipairs {
	'biome',
	'eslint',
	'graphql',
	'oxlint',
	'stylelint_lsp',
	'tailwindcss',
} do
	vim.lsp.config(workspace_only_server, { workspace_required = true })
end

for _, server_with_progress_muted in ipairs { 'basedpyright', 'pyright' } do
	vim.lsp.config(server_with_progress_muted, {
		handlers = {
			['$/progress'] = function() end,
		},
	})
end

vim.lsp.config('lua_ls', {
	settings = {
		Lua = {
			telemetry = { enable = false },
		},
	},
	on_init = function(client)
		if client.workspace_folders then
			local path = client.workspace_folders[1].name
			if path ~= vim.fn.stdpath 'config' and (vim.uv.fs_stat(path .. '/.luarc.json') or vim.uv.fs_stat(path .. '/.luarc.jsonc')) then
				return
			end
		end

		---@diagnostic disable-next-line: param-type-mismatch
		client.config.settings.Lua = vim.tbl_deep_extend('force', client.config.settings.Lua, {
			runtime = {
				version = 'LuaJIT',
				path = { 'lua/?.lua', 'lua/?/init.lua' },
			},
			workspace = {
				checkThirdParty = false,
				library = {
					vim.env.VIMRUNTIME,
					vim.fn.stdpath 'data' .. '/site/pack/core/opt',
				},
			},
		})
	end,
})
