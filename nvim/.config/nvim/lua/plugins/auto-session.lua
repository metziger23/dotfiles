local bypass_list = { "just-runner", "kitty-scrollback" }
return {
	"rmagatti/auto-session",
	cond = vim.env.KITTY_SCROLLBACK_NVIM ~= "true",
	lazy = false,

	---enables autocomplete for opts
	---@module "auto-session"
	---@type AutoSession.Config
	opts = {
		bypass_save_filetypes = bypass_list,
		close_filetypes_on_save = bypass_list,
		auto_restore = false,
		single_session_mode = true, -- Enable single session mode to keep all work in one session regardless of cwd changes. When enabled, prevents creation of separate sessions for different directories and maintains one unified session. Does not work with cwd_change_handling

		-- suppressed_dirs = { "~/", "~/Projects", "~/Downloads", "/" },
		-- log_level = 'debug',
	},
	keys = {
		{
			"<leader>ql",
			"<cmd>AutoSession restore<CR>",
			desc = "Load session",
		},
		{
			"<leader>qn",
			function()
				require("auto-session").save_session()
				vim.cmd("restart! AutoSession restore")
			end,
			desc = "Restart neovim",
		},
	},
}
