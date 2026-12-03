return {
	"smart-splits-nvim/smart-splits.nvim",
	enabled = false,
	version = "^3.0.0",
	lazy = false,
	opts = {
		mux = {
			backend = "smart-splits-backend-kitty",
		},
	},
	dependencies = {
		{
			"smart-splits-nvim/backend-kitty",
			module = "smart-splits-backend-kitty",
			opts = {
				enable = true,
				password = nil,
				split = {
					left = true,
					right = true,
					up = true,
					down = true,
				},
				zoom = {
					block_nav = false,
				},
			},
		},
	},
}