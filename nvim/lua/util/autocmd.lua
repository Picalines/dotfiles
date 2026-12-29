local M = {}

local SAFE_GROUP_FORMAT = 'config(%s)'

M.UNSUB = {} -- return this in a callback to delete autocmd

---@alias autocmd_event vim.api.keyset.create_autocmd.callback_args

---@class autocmd_opts
---@field once boolean?

---@alias autocmd_callback fun(event: autocmd_event): any

---@param event string | string[]
---@param callback_or_cmd autocmd_callback | string
---@param opts vim.api.keyset.create_autocmd
---@return fun() unsubscribe
local function subscribe(event, callback_or_cmd, opts)
	if type(callback_or_cmd) == 'function' then
		opts.callback = function(args)
			return callback_or_cmd(args) == M.UNSUB
		end
	else
		opts.command = callback_or_cmd
	end

	local id = vim.api.nvim_create_autocmd(event, opts)
	return function()
		-- A one-shot handler or M.UNSUB may have already removed it.
		if #vim.api.nvim_get_autocmds { id = id } > 0 then
			vim.api.nvim_del_autocmd(id)
		end
	end
end

---@class AutocmdGroup
---@field private _group_id number
local Group = {}

---@param event string | string[]
---@param pattern string | string[]
---@param callback_or_cmd autocmd_callback | string
---@param opts autocmd_opts?
---@return fun() unsubscribe
function Group:on(event, pattern, callback_or_cmd, opts)
	return subscribe(event, callback_or_cmd, {
		group = self._group_id,
		pattern = pattern,
		once = opts and opts.once,
	})
end

---@param event string | string[]
---@param callback_or_cmd autocmd_callback | string
---@param opts autocmd_opts?
---@return fun() unsubscribe
function Group:on_user(event, callback_or_cmd, opts)
	return self:on('User', event, callback_or_cmd, opts)
end

---@param name string
---@param opts? vim.api.keyset.create_augroup
---@return AutocmdGroup
function M.group(name, opts)
	name = string.format(SAFE_GROUP_FORMAT, name)

	return setmetatable({
		_group_id = vim.api.nvim_create_augroup(name, opts or {}),
	}, {
		__index = Group,
	})
end

---@class Buffer
---@field private _buf_id? number
local Buffer = {}

---@param event string | string[]
---@param callback_or_cmd autocmd_callback | string
---@param opts autocmd_opts?
---@return fun() unsubscribe
function Buffer:on(event, callback_or_cmd, opts)
	return subscribe(event, callback_or_cmd, {
		buf = self._buf_id,
		once = opts and opts.once,
	})
end

---@param id number
function M.buffer(id)
	return setmetatable({ _buf_id = id }, { __index = Buffer })
end

return M
