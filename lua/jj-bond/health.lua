local M = {}

function M.check()
	vim.health.start("jj-bond.nvim")

	if vim.fn.has("nvim-0.10") == 1 then
		vim.health.ok("Neovim >= 0.10")
	else
		vim.health.error("Neovim >= 0.10 is required")
	end

	if vim.fn.executable("jj") == 1 then
		vim.health.ok("`jj` executable found in PATH")
	else
		vim.health.warn("`jj` executable not found in PATH")
	end

	if vim.fn.executable("jb") == 1 then
		vim.health.ok("`jb` executable found in PATH")
	else
		vim.health.error("`jb` executable not found in PATH")
	end
end

return M
