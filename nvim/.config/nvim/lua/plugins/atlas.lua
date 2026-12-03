return {
	"emrearmagan/atlas.nvim",
	dependencies = {
		"nvim-tree/nvim-web-devicons", -- optional but recommended
		"esmuellert/codediff.nvim", -- optional (PullRequest diff)
	},
	config = function()
		local ok, gitlab = pcall(require, "local.atlas_gitlab")
		local providers = {}
		if ok then
			providers.gitlab = {
				base_url = gitlab.base_url,
				token = gitlab.token,
			}
		end
		require("atlas").setup({ providers = providers })
	end,
}
