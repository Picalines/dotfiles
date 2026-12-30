-- Welcome to my
--
--                                                  
--    ██ █        ██       ██       █         █       ██ █
--   ███ █       ██     ██     █           █     ██ █
--  ███ █      ██ █   █  █   █            ██   ██ █
-- ███ █ ██ █ █    █ █      ██ █████
-- ██ ██ █ █  █    █ ██ █   █ ██      █
--     ███   █ █      █  █  ██ █  █   ██            █
--     ███     █      ██   █  █     █           █
--     ██       █          ██     ████       █         █
--                                                      
--
-- configuration

vim.loader.enable()

vim.g.mapleader = ' '
vim.g.maplocalleader = ';'

---@type 'terminal' | 'neovide' | 'vscode'
G_CLIENT = vim.g.neovide and 'neovide' or vim.g.vscode and 'vscode' or 'terminal'
---@type 'windows' | 'macos' | 'linux'
G_OS = vim.fn.has 'win32' == 1 and 'windows' or vim.fn.has 'macunix' == 1 and 'macos' or 'linux'

G_UI2 = true
G_MIN_UI = true

if G_UI2 then
	require('vim._core.ui2').enable { msg = { targets = 'msg' } }
end

math.randomseed(os.time())

local autocmd = require 'util.autocmd'
local persist = require 'util.persist'

pcall(persist.load)

local augroup = autocmd.group 'init'
augroup:on('ColorScheme', '*', 'doautocmd User ColorSchemeInit')
augroup:on('ColorScheme', '*', 'doautocmd User ColorSchemePatch')

local newly_installed = {}
local unsub_pack_installed = augroup:on('PackChanged', '*', function(event)
	if event.data.kind == 'install' then
		newly_installed[event.data.spec.name] = event.data.path
	end
end)

vim.opt.rtp:append(vim.fn.expand '~/.config.work/nvim')
vim.opt.rtp:append(vim.fn.expand '~/.config.local/nvim')

local with_ui = G_CLIENT ~= 'vscode'

require 'plugins.core'
if with_ui then
	require 'plugins.colorschemes'
end

require 'settings'

require 'plugins.edit'
if with_ui then
	require 'plugins.ui'
end

unsub_pack_installed()
if next(newly_installed) then
	vim.api.nvim_exec_autocmds('User', { pattern = 'PacksInstalled', data = newly_installed })
end
