return {
	dir = "~/tools/yap",
	lazy = false,
	cond = function()
		return vim.fn.isdirectory(vim.fn.expand("~/tools/yap")) == 1
	end,
	config = function()
		local ok, model_groups = pcall(require, "local.yap_model_groups")
		require("harness").setup({
			model_groups = ok and model_groups or nil,
		})
		vim.keymap.set("n", "<leader>y", "<cmd>Yap<cr>", { desc = "Open Yap" })
	end,
}
