if vim.g.loaded_jj_bond then
	return
end
vim.g.loaded_jj_bond = true

vim.api.nvim_create_user_command("JJBond", function()
	require("jj-bond").toggle()
end, { desc = "Toggle jj-bond floating terminal" })
