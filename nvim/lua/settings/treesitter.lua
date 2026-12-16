local autocmd = require 'util.autocmd'
local nvim_treesitter = require 'nvim-treesitter'

---@param buf integer
---@param language string
local function try_start_treesitter(buf, language)
	if not vim.treesitter.language.add(language) then
		return
	end

	vim.treesitter.start(buf, language)

	vim.api.nvim_exec_autocmds('User', {
		pattern = 'TreeSitterStart',
		data = { buf = buf, language = language },
	})
end

local augroup = autocmd.group 'settings.treesitter'

local available_parsers = nvim_treesitter.get_available()

augroup:on('FileType', '*', function(event)
	local buf, filetype = event.buf, event.match

	local language = vim.treesitter.language.get_lang(filetype)
	if not language then
		return
	end

	local installed_parsers = nvim_treesitter.get_installed 'parsers'

	local parser_is_available = vim.tbl_contains(available_parsers, language)
	local parser_is_installed = vim.tbl_contains(installed_parsers, language)

	if not parser_is_installed and parser_is_available then
		nvim_treesitter.install(language):await(function()
			try_start_treesitter(buf, language)
		end)
	else
		try_start_treesitter(buf, language)
	end
end)

augroup:on('UIEnter', '*', function()
	nvim_treesitter.install {
		'bash',
		'diff',
		'editorconfig',
		'git_config',
		'git_rebase',
		'gitattributes',
		'gitcommit',
		'gitignore',
		'json',
		'json5',
		'kdl',
		'lua',
		'luadoc',
		'markdown',
		'markdown_inline',
		'toml',
		'vim',
		'vimdoc',
		'xml',
		'yaml',
		'zsh',
	}
end)

augroup:on_user('TreeSitterStart', function(event)
	if vim.treesitter.query.get(event.data.language, 'indents') ~= nil then
		-- TODO: wait until https://github.com/neovim/neovim/issues/38818
		vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
	end
end)

---@param buf integer
---@param parser vim.treesitter.LanguageTree
---@param autofolds_query vim.treesitter.Query
local function apply_autofolds(buf, parser, autofolds_query)
	local lines_to_fold = {}
	for _, tree in ipairs(parser:parse() or {}) do
		for _, match in autofolds_query:iter_matches(tree:root(), buf) do
			for id, nodes in ipairs(match) do
				if autofolds_query.captures[id] == 'autofold' then
					local start_line = nodes[1]:range()
					local _, _, end_line = nodes[#nodes]:range()
					if start_line ~= end_line then
						table.insert(lines_to_fold, start_line)
					end
				end
			end
		end
	end

	local had_autofolds = vim.b[buf].has_autofolds
	vim.b[buf].has_autofolds = #lines_to_fold > 0
	if #lines_to_fold == 0 and not had_autofolds then
		return
	end

	for _, win in ipairs(vim.fn.win_findbuf(buf)) do
		vim.api.nvim_win_call(win, function()
			if vim.wo.foldmethod ~= 'expr' then
				return
			end

			local view = vim.fn.winsaveview()
			vim.cmd 'normal! zx'
			for _, line in ipairs(lines_to_fold) do
				-- TODO: use lua api for folds
				-- https://github.com/neovim/neovim/issues/19226
				vim.cmd(string.format('silent! %dnormal! zc', line + 1))
			end
			vim.fn.winrestview(view)
		end)
	end
end

augroup:on_user('TreeSitterStart', function(event)
	local buf, language = event.data.buf, event.data.language
	if vim.b[buf].has_autofolds ~= nil then
		return
	end

	local query = vim.treesitter.query.get(language, 'autofolds')
	if not query or not vim.treesitter.query.get(language, 'folds') then
		return
	end

	local parser = vim.treesitter.get_parser(buf, language)
	if not parser then
		return
	end

	apply_autofolds(buf, parser, query)

	vim.api.nvim_buf_attach(buf, false, {
		on_reload = function()
			apply_autofolds(buf, parser, query)
		end,
		on_detach = function()
			vim.b[buf].has_autofolds = nil
		end,
	})
end)
