local config = require("jj-bond.config")

local M = {}

local state = {
	buf = nil,
	win = nil,
	job_id = nil,
}

---@return string|nil
local function find_jj_root()
	local bufname = vim.api.nvim_buf_get_name(0)
	local start_dir = (bufname ~= "" and vim.fs.dirname(bufname)) or vim.uv.cwd()
	local found = vim.fs.find(".jj", { upward = true, path = start_dir })
	if found and #found > 0 then
		return vim.fs.dirname(found[1])
	end
	return nil
end

---@return table
local function float_win_opts()
	local opts = config.options
	local columns = vim.o.columns
	local lines = vim.o.lines - vim.o.cmdheight

	local width = opts.width <= 1 and math.floor(columns * opts.width) or math.min(opts.width, columns)
	local height = opts.height <= 1 and math.floor(lines * opts.height) or math.min(opts.height, lines)

	return {
		relative = "editor",
		width = math.max(10, width),
		height = math.max(5, height),
		col = math.floor((columns - width) / 2),
		row = math.floor((lines - height) / 2),
		style = "minimal",
		border = opts.border,
		title = opts.title,
		title_pos = "center",
		zindex = opts.zindex,
	}
end

local function close_window()
	if state.win and vim.api.nvim_win_is_valid(state.win) then
		vim.api.nvim_win_close(state.win, true)
	end
	state.win = nil
end

local function cleanup()
	close_window()
	if state.buf and vim.api.nvim_buf_is_valid(state.buf) then
		vim.api.nvim_buf_delete(state.buf, { force = true })
	end
	state.buf = nil
	state.job_id = nil
end

---@param opts? table
function M.setup(opts)
	config.setup(opts)
end

---@return string|string[]|nil
local function resolve_cmd()
	local cmd = config.options.cmd
	local exe = type(cmd) == "table" and cmd[1] or cmd
	if vim.fn.executable(exe) == 1 then
		return cmd
	end
	return nil
end

function M.open()
	if state.win and vim.api.nvim_win_is_valid(state.win) then
		vim.api.nvim_set_current_win(state.win)
		vim.cmd.startinsert()
		return
	end

	local cmd = resolve_cmd()
	if not cmd then
		local exe = type(config.options.cmd) == "table" and config.options.cmd[1] or config.options.cmd
		vim.notify(("jj-bond: executable `%s` not found in PATH"):format(exe), vim.log.levels.ERROR)
		return
	end

	local root = find_jj_root()
	if not root then
		vim.notify("jj-bond: current directory is not a .jj repository", vim.log.levels.WARN)
		return
	end
	local buf = vim.api.nvim_create_buf(false, true)
	vim.bo[buf].bufhidden = "wipe"
	vim.bo[buf].filetype = "jj-bond"

	local win = vim.api.nvim_open_win(buf, true, float_win_opts())
	state.buf = buf
	state.win = win

	local augroup = vim.api.nvim_create_augroup("JJBondFloat", { clear = true })
	vim.api.nvim_create_autocmd("VimResized", {
		group = augroup,
		buffer = buf,
		callback = function()
			if state.win and vim.api.nvim_win_is_valid(state.win) then
				vim.api.nvim_win_set_config(state.win, float_win_opts())
			end
		end,
	})

	state.job_id = vim.fn.jobstart(cmd, {
		term = true,
		cwd = root,
		on_exit = function(_, exit_code)
			vim.schedule(function()
				if exit_code == 0 then
					cleanup()
				else
					vim.notify(("jj-bond exited with code %d"):format(exit_code), vim.log.levels.WARN)
				end
				vim.cmd.checktime()
			end)
		end,
	})

	vim.cmd.startinsert()
end

function M.toggle()
	if state.win and vim.api.nvim_win_is_valid(state.win) then
		close_window()
	else
		M.open()
	end
end

return M
