return {
	"https://github.com/barrettruth/canola.nvim.git",
	branch = "canola",
	-- version = "*",
	-- Optional dependencies
	dependencies = { "nvim-tree/nvim-web-devicons" },
	-- canola reads vim.g.canola during plugin/canola.lua sourcing
	-- (lazy's packadd step), which runs BEFORE the config function.
	-- So we must set it here in init, which runs first.
	init = function()
		vim.g.canola = {
			watch = true,
			hidden = {
				enabled = false,
				patterns = { "^%." },
				always = { "^%.%.$" },
			},
			columns = {
				"icon",
				"permissions",
				"size",
				"mtime",
			},
			win = {
				winbar = "%!v:lua.get_canola_winbar()",
			},
			keymaps = {
				["g?"] = "actions.show_help",
				["<CR>"] = "actions.select",
				["<M-w>v"] = {
					callback = "actions.select",
					opts = { vertical = true },
					desc = "Open the entry in a vertical split",
				},
				["<M-w>s"] = {
					callback = "actions.select",
					opts = { horizontal = true },
					desc = "Open the entry in a horizontal split",
				},
				["<M-t>"] = { callback = "actions.select", opts = { tab = true }, desc = "Open the entry in new tab" },
				["<M-p>"] = "actions.preview",
				["<C-c>"] = "actions.close",
				-- ["+"] = "actions.refresh",
				["-"] = "actions.parent",
				["_"] = "actions.open_cwd",
				["`"] = "actions.cd",
				["~"] = {
					callback = "actions.cd",
					opts = { scope = "tab" },
					desc = ":tcd to the current canola directory",
					mode = "n",
				},
				["|"] = {
					callback = "actions.cd",
					opts = { scope = "win" },
					desc = ":lcd to the current canola directory",
					mode = "n",
				},
				["gs"] = "actions.change_sort",
				["gx"] = "actions.open_external",
				["g."] = "actions.toggle_hidden",
				-- ["g\\"] = "actions.toggle_trash",
			},
			-- Allow recursive deletion of non-empty directories
			delete = { recursive = true },
			-- Set to false to disable all of the above keymaps
			use_default_keymaps = false,
		}

		-- winbar helper: canola.get_current_dir() needs the bufnr from statusline_winid
		function _G.get_canola_winbar()
			local bufnr = vim.api.nvim_win_get_buf(vim.g.statusline_winid)
			local dir = vim.fn.fnamemodify(require("canola").get_current_dir(bufnr), ":~")
			if dir then
				return dir
			else
				return vim.api.nvim_buf_get_name(0)
			end
		end
	end,
	config = function()
		-- Mirror oil.nvim's default highlight links so dirs/files/links are
		-- visually distinct. Canola's defaults rely on terminal_color_N which
		-- only works when g:terminal_color_N is set; without it dirs render the
		-- same as plain files.
		local links = {
			CanolaEmpty = "Comment",
			CanolaHidden = "Comment",
			CanolaDir = "Directory",
			CanolaDirHidden = "CanolaHidden",
			CanolaDirIcon = "CanolaDir",
			CanolaSocket = "Keyword",
			CanolaSocketHidden = "CanolaHidden",
			CanolaLinkTarget = "Comment",
			CanolaOrphanLinkTarget = "DiagnosticError",
			CanolaLinkTargetHidden = "CanolaHidden",
			CanolaOrphanLinkTargetHidden = "CanolaOrphanLinkTarget",
			CanolaFileHidden = "CanolaHidden",
			CanolaExecutable = "Special",
			CanolaExecutableHidden = "CanolaHidden",
		}
		for group, link in pairs(links) do
			vim.api.nvim_set_hl(0, group, { link = link })
		end

		vim.keymap.set("n", "-", "<CMD>Canola<CR>", { desc = "Open parent directory" })
		vim.keymap.set("n", "_", function()
			require("canola").open(vim.fn.getcwd())
		end, { desc = "Open cwd" })
	end,
}
