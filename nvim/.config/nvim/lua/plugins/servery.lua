return {
	"https://github.com/wurli/servery.nvim",
	lazy = false,
	cmd = "Sv",
	config = function()
		-- The following are the defaults - you don't need to change them
		-- but you probably should at least set `dirs` and `ui.provider`.
		local servery_utils = require("servery.utils")

		-- Monkey-patch display_name to always show the full cwd path
		-- instead of just the basename for active sessions
		local Session = require("servery.session")
		Session.display_name = function(self)
			return vim.fn.fnamemodify(self.cwd, ":~")
		end

		-- File to track the last session for SvAlt (alternate session toggle)
		local last_session_file = vim.fs.joinpath(vim.fn.stdpath("cache"), "servery_last_session")

		-- Monkey-patch switch_to to save current session before switching.
		-- This makes SvAlt naturally toggle between two sessions.
		local original_switch_to = servery_utils.switch_to
		servery_utils.switch_to = function(server, detach)
			if server ~= vim.v.servername then
				local f = io.open(last_session_file, "w")
				if f then
					f:write(vim.v.servername)
					f:close()
				end
			end
			original_switch_to(server, detach)
		end

		-- Try to load local dirs (gitignored); fall back to default if missing
		local ok, local_dirs = pcall(require, "local.servery_dirs")

		require("servery").setup({
			-- Either supply the directories as an array of strings, or a function
			-- which returns an array. Shorthands like `~` are expanded.
			-- Paths are stored in lua/local/servery_dirs.lua (gitignored)
			dirs = ok and local_dirs or { "~" },
			session_dir = vim.fs.joinpath(vim.fn.stdpath("cache"), "servery.nvim"),
			spawn_cmd = { vim.v.progpath, "-c", "e ." },
			ui = {
				-- Options: "builtin" | "snacks" | "fzf" | "telescope" | "mini_pick"
				provider = "snacks",
			},
		})

		-- SvNewer / SvOlder: cycle through active sessions by uptime.
		-- `server.starttime` is the session's start time (newer = larger).
		local function switch_by_age(toward_newer)
			local servery = require("servery")
			local sessions = servery.list_sessions("active")
			-- Keep only sessions with a known starttime, sorted oldest -> newest
			local active = {}
			for _, s in ipairs(sessions) do
				if s.server and s.server.starttime then
					table.insert(active, s)
				end
			end
			if #active < 2 then
				vim.notify("Not enough active sessions to cycle", vim.log.levels.WARN)
				return
			end
			table.sort(active, function(a, b)
				return a.server.starttime < b.server.starttime
			end)
			local cur_idx
			for i, s in ipairs(active) do
				if vim.fs.normalize(s.server.socket) == vim.fs.normalize(vim.v.servername) then
					cur_idx = i
					break
				end
			end
			if not cur_idx then
				vim.notify("Current session not found among active sessions", vim.log.levels.WARN)
				return
			end
			local next_idx = ((cur_idx - 1 + (toward_newer and 1 or -1)) % #active) + 1
			servery_utils.switch_to(active[next_idx].server.socket)
		end

		vim.api.nvim_create_user_command("SvNewer", function()
			switch_by_age(true)
		end, {})
		vim.api.nvim_create_user_command("SvOlder", function()
			switch_by_age(false)
		end, {})

		-- SvAlt: switch to the last session (toggle, like <C-^> for files)
		vim.api.nvim_create_user_command("SvAlt", function()
			local f = io.open(last_session_file, "r")
			if not f then
				vim.notify("No previous session", vim.log.levels.WARN)
				return
			end
			local last = f:read("*l")
			f:close()
			if not last or last == "" or last == vim.v.servername then
				vim.notify("No previous session to switch to", vim.log.levels.WARN)
				return
			end
			if vim.uv.fs_stat(last) == nil then
				vim.notify("Previous session is no longer running", vim.log.levels.WARN)
				return
			end
			servery_utils.switch_to(last)
		end, {})

		local all_modes = { "n", "i", "v", "x", "s", "o", "c", "t" }
		vim.keymap.set(all_modes, "<C-S-S>", "<cmd>Sv<cr>", { desc = "Switch nvim sessions" })
		vim.keymap.set(all_modes, "<C-S-P>", "<cmd>SvAlt<cr>", { desc = "Go to last session" })
		vim.keymap.set(all_modes, "<C-S-Up>", "<cmd>SvNewer<cr>", { desc = "Switch to newer session" })
		vim.keymap.set(all_modes, "<C-S-Down>", "<cmd>SvOlder<cr>", { desc = "Switch to older session" })
	end,
}
