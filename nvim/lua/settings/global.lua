local autocmd = require 'util.autocmd'
local keymap = require 'mappet'

local map, sub = keymap.map, keymap.sub

local augroup = autocmd.group 'global'
local keys = keymap.group 'settings.global'

vim.go.autoindent = true
vim.go.smartindent = true

-- time before the swap file is written
vim.go.updatetime = 250

-- persist undo history
vim.go.undofile = true

-- disable editorconfig support
vim.g.editorconfig = false

-- unix line endings
vim.opt_global.fileformats = { 'unix' }
vim.go.fileformat = 'unix'

-- auto refresh files
vim.go.autoread = true
augroup:on({ 'FocusGained', 'TermLeave' }, '*', 'checktime')

-- GUI
vim.o.guifont = 'Iosevka Nerd Font Mono'
vim.opt_global.guicursor = { 'n-v-c:block', 'i-ci-ve:ver25', 'r-cr:hor20', 'o:hor25', 'a:blinkwait500-blinkoff500-blinkon500-Cursor/lCursor' }

-- search settings
vim.go.hlsearch = true
vim.go.incsearch = true
vim.go.ignorecase = true
vim.go.smartcase = true
vim.go.inccommand = 'split'

-- stop highlighting search on escape
augroup:on_user(
	'Dismiss',
	vim.schedule_wrap(function()
		vim.cmd 'nohlsearch'
	end)
)

-- clear multi cursors on escape
augroup:on_user('Dismiss', function()
	local mc_ns = vim.api.nvim_create_namespace 'nvim.multicursor'
	vim.api.nvim_buf_clear_namespace(0, mc_ns, 0, -1)
end)

-- terminal title
vim.go.title = true
vim.go.titlestring = 'nvim | %{v:lua._custom_titlestring()}'

function _G._custom_titlestring()
	if vim.bo.buftype == '' then
		return string.format('%s > %s', vim.fn.fnamemodify(vim.fn.getcwd(), ':t'), vim.fn.expand '%:.:t')
	else
		return string.format('%s : %s', vim.bo.buftype, vim.bo.filetype)
	end
end

-- prefer powershell on windows
if vim.fn.executable 'powershell' == 1 then
	vim.cmd [[
		let &shell = executable('pwsh') ? 'pwsh' : 'powershell'
		let &shellcmdflag = '-NoLogo -NonInteractive -ExecutionPolicy RemoteSigned -Command [Console]::InputEncoding=[Console]::OutputEncoding=[System.Text.UTF8Encoding]::new();$PSDefaultParameterValues[''Out-File:Encoding'']=''utf8'';$PSStyle.OutputRendering=''plaintext'';Remove-Alias -Force -ErrorAction SilentlyContinue tee;'
		let &shellredir = '2>&1 | %%{ "$_" } | Out-File %s; exit $LastExitCode'
		let &shellpipe  = '2>&1 | %%{ "$_" } | tee %s; exit $LastExitCode'
		set shellquote= shellxquote=
	]]
end

-- MAPPINGS
keys { 'n' } {
	map('<Esc>', 'dismiss') '<Cmd>doautocmd User Dismiss<CR>',

	map('u', 'undo') '<Cmd>undo<CR>',
	map('U', 'redo') '<Cmd>redo<CR>',

	map('y<C-g>', 'yank buffer path') {
		'<Cmd>eval setreg(v:register, @%) | echo @% . " -> " . v:register<CR>',
	},

	sub { 'x' } {
		map '<C-u>' '<C-u>zz',
		map '<C-d>' '<C-d>zz',
		map 'n' 'nzzzv',
		map 'N' 'Nzzzv',

		sub { expr = true } {
			map 'k' "v:count == 0 ? 'gk' : 'k'",
			map 'j' "v:count == 0 ? 'gj' : 'j'",
		},
	},
}

keys {} {
	sub('Register: %s', { 'n', 'x', 'o' }) {
		map('<Leader>c', 'clipboard') '"+',
		map('<Leader>x', 'void') '"_',
	},
	sub { 'x' } {
		map('p', 'pure replace') '"_dP',
	},
}

keys 'Clipboard: %s' {
	sub { 'n' } {
		map '<D-c>' '"*y',
		map('<D-c><D-c>', 'put last yanked') '<Cmd>let @+ = @@ | echo printf("%d chars yanked into \\"+", len(@@))<CR>',
	},
	sub { 'x' } {
		map('<D-c>', 'yank') '"+y',
	},
}

keys { 'i' } {
	map('<C-d>', 'dismiss') '<Cmd>doautocmd User Dismiss<CR>',

	map '<C-b>' '<C-o>b',
	map '<C-e>' '<Esc><Cmd>norm! e<CR>a',
	map '<C-w>' '<C-o>w',

	sub { 'c' } {
		map '<C-l>' '<Right>',
		map '<C-h>' '<Left>',
		map('<C-p>', 'paste') '<C-r><C-o>"',
	},
}

keys { 't' } {
	map('<C-p>', 'paste') '<C-\\><C-n>pi',
	map('<Esc>', 'exit terminal') '<C-\\><C-n>',
	map('<C-v><Esc>', 'send escape') '<Esc>',
}

keys('Quickfix: %s', { silent = true }) {
	map('<Leader>q', 'open') ':botright copen | resize <C-r>=&lines / 3<CR><CR>',
}
