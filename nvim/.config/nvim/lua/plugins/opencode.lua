return {
	"sudo-tee/opencode.nvim",
	enabled = false,
	config = function()
		require("opencode").setup({
			keymap_prefix = "<leader>i",
			ui = {
				input = {
					text = { wrap = true },
				},
			},
		})

		-- Toggle Opencode in a dedicated Neovim tab.
		--   - First press opens a new tab with the panel filling it.
		--   - Pressing again from the dedicated tab closes it and returns
		--     to the tab you came from.
		--   - Pressing from any other tab switches to the dedicated tab.
		local dedicated_tab -- tabpage handle of the dedicated opencode tab
		local dedicated_prev_tab -- tabpage to return to when closing it
		local dedicated_prev_pos -- ui.position to restore on close

		vim.keymap.set("n", "<leader><BS>", function()
			local api = require("opencode.api")
			local config = require("opencode.config")

			-- Inside the dedicated opencode tab: tear it down and return.
			if vim.t.opencode_dedicated then
				local prev = dedicated_prev_tab
				if dedicated_prev_pos then
					config.values.ui.position = dedicated_prev_pos
				end
				dedicated_tab = nil
				dedicated_prev_tab = nil
				dedicated_prev_pos = nil
				api.close()
				vim.cmd("tabclose")
				if prev and vim.api.nvim_tabpage_is_valid(prev) then
					vim.api.nvim_set_current_tabpage(prev)
				end
				return
			end

			-- A dedicated tab already exists: switch to it (restore if hidden).
			if dedicated_tab and vim.api.nvim_tabpage_is_valid(dedicated_tab) then
				vim.api.nvim_set_current_tabpage(dedicated_tab)
				if api.get_window_state().status == "hidden" then
					api.toggle(false)
				end
				return
			end

			-- No dedicated tab yet: open one and fill it with the panel.
			dedicated_prev_tab = vim.api.nvim_get_current_tabpage()
			dedicated_prev_pos = config.values.ui.position
			vim.cmd("tabnew")
			dedicated_tab = vim.api.nvim_get_current_tabpage()
			vim.t.opencode_dedicated = true
			config.values.ui.position = "current"
			api.toggle(false)
		end, { desc = "Toggle Opencode in a dedicated tab" })
	end,
	dependencies = {
		{
			"MeanderingProgrammer/render-markdown.nvim",
			opts = {
				anti_conceal = { enabled = false },
				file_types = { "markdown", "opencode_output" },
			},
			ft = { "markdown", "Avante", "copilot-chat", "opencode_output" },
		},
		-- Optional, for file mentions and commands completion, pick only one
		"saghen/blink.cmp",
		-- 'hrsh7th/nvim-cmp',

		-- Optional, for file mentions picker, pick only one
		"folke/snacks.nvim",
		-- 'nvim-telescope/telescope.nvim',
		-- 'ibhagwan/fzf-lua',
		-- 'nvim_mini/mini.nvim',
	},
}
