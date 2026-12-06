local M = {}

---@class jj_bond.Config
---@field cmd string|string[] Command to launch jj-bond
---@field width number Float window width (0..1 = ratio, >1 = columns)
---@field height number Float window height (0..1 = ratio, >1 = lines)
---@field border string|table Window border style passed to nvim_open_win
---@field title string Window title
---@field zindex integer Floating window zindex
M.defaults = {
	cmd = "jb",
	width = 0.9,
	height = 0.9,
	border = "rounded",
	title = " jj-bond ",
	zindex = 100,
}

---@type jj_bond.Config
M.options = vim.deepcopy(M.defaults)

---@param opts? table
function M.setup(opts)
	M.options = vim.tbl_deep_extend("force", vim.deepcopy(M.defaults), opts or {})
end

return M
