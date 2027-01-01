return {
	"noisesfromspace/yap",
	lazy = false,
	dependencies = {
		"noisesfromspace/touchup.nvim",
		{
			"MeanderingProgrammer/render-markdown.nvim",
			opts = {
				anti_conceal = { enabled = false },
				file_types = { "markdown" },
				html = {
					comment = { conceal = false },
				},
			},
			ft = { "markdown" },
		},
	},
	config = function()
		require("touchup").setup({})

		local ok, model_groups = pcall(require, "local.yap_model_groups")
		local harness = require("harness")
		harness.setup({
			model_groups = ok and model_groups or nil,
			line_numbers = true,
			keymaps = {
				sessions = "+",
				sessions_all = "g+",
			},
		})
		-- <leader>y creates a new yap session; + and g+ pick saved sessions.
		vim.keymap.set("n", "<leader>y", "<cmd>Yap<cr>", { desc = "New Yap session" })

		-- Wrap yap session buffers only (markdown filetype default is nowrap).
		vim.api.nvim_create_autocmd("BufWinEnter", {
			group = vim.api.nvim_create_augroup("YapWrap", { clear = true }),
			callback = function(ev)
				if not vim.b[ev.buf].yap then
					return
				end
				for _, win in ipairs(vim.fn.win_findbuf(ev.buf)) do
					vim.api.nvim_set_option_value("wrap", true, { win = win, scope = "local" })
					vim.api.nvim_set_option_value("cursorline", true, { win = win, scope = "local" })
				end
			end,
		})
	end,
}
