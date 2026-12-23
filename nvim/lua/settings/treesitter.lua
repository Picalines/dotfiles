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
---@param query vim.treesitter.Query
---@param capture string
local function fold_captures(buf, parser, query, capture)
	local lines = {}
	for _, tree in ipairs(parser:trees()) do
		for _, match in query:iter_matches(tree:root(), buf) do
			for id, nodes in pairs(match) do
				local first = nodes[1]:start()
				local last = nodes[#nodes]:end_()
				if query.captures[id] == capture and first < last then
					table.insert(lines, first + 1)
				end
			end
		end
	end

	-- Removing the last import block still requires clearing its old fold.
	local had_autofolds = vim.b[buf].has_autofolds
	vim.b[buf].has_autofolds = #lines > 0
	if #lines == 0 and not had_autofolds then
		return
	end

	local function fold_window()
		vim.cmd 'normal! zX'
		for _, line in ipairs(lines) do
			if vim.startswith(vim.treesitter.foldexpr(line), '>') then
				vim.cmd.foldclose { range = { line } }
			end
		end
	end

	for _, win in ipairs(vim.fn.win_findbuf(buf)) do
		if vim.wo[win].foldmethod == 'expr' and vim.wo[win].foldexpr == vim.go.foldexpr then
			vim.api.nvim_win_call(win, fold_window)
		end
	end
end

augroup:on_user('TreeSitterStart', function(event)
	vim.b[event.data.buf].pending_autofold = event.data.language
end)

augroup:on({ 'BufWinEnter', 'FileChangedShellPost' }, '*', function(event)
	local buf = event.buf
	local language = vim.b[buf].pending_autofold
	if not language or #vim.fn.win_findbuf(buf) == 0 then
		return
	end
	vim.b[buf].pending_autofold = nil

	local query = vim.treesitter.query.get(language, 'autofolds')
	local parser = vim.treesitter.get_parser(buf, language)
	if not query or not parser then
		return
	end

	local function apply(err)
		if not err and parser:is_valid(true) then
			fold_captures(buf, parser, query, 'autofold')
		end
	end

	if event.event == 'BufWinEnter' then
		parser:parse()
		apply()
	else
		-- Tree-sitter queues foldexpr updates while parsing the reloaded buffer.
		parser:parse(nil, vim.schedule_wrap(apply))
	end
end)
