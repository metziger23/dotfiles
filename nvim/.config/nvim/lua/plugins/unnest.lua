return {
	enabled = false,
	"https://github.com/brianhuster/unnest.nvim",
	lazy = false,
	-- Skip unnest for headless servers spawned by servery.nvim.
	-- servery spawns with `--headless --listen`, and unnest would
	-- otherwise see the inherited NVIM env var and intercept the child
	-- as a nested instance, creating unwanted tabpages in the parent.
	init = function()
		if vim.tbl_contains(vim.v.argv, "--headless") then
			vim.g.loaded_unnest = true
		end
	end,
}
