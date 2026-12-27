return {

	"tpope/vim-fugitive",
	-- enabled = false,
	config = function()
		vim.api.nvim_create_user_command("Gstashes", "Gclog -g stash", { desc = "Git show stashes in quickfix" })
		vim.api.nvim_create_user_command(
			"GsubmodulesUpdate",
			"Git submodule update --init --recursive --checkout --progress",
			{ desc = "Git update submodules recursively" }
		)
		-- Optional: Add your keymaps here
		-- vim.keymap.set("n", "<M-g>", "<cmd>Git<CR>", { desc = "Git status" })
		vim.keymap.set("n", "g<CR>", "<cmd>tab Git<CR>", { desc = "Git" })
		vim.keymap.set("n", "g<BS>z", "<cmd>Gstashes<CR>", { desc = "Git show stashes in quickfix" })
		-- ... other keymaps

		vim.api.nvim_create_autocmd("FileType", {
			pattern = "fugitive",
			callback = function()
				vim.opt_local.bufhidden = ""

				-- <leader>P behaves like fugitive's |fugitive_P|, but the push
				-- command it pre-fills in the status buffer's "Unpushed"
				-- section gets a --force-with-lease flag.
				vim.keymap.set("n", "<leader>P", function()
					-- Outside the status buffer, P opens the current file in
					-- the [count]th parent; just defer to the real mapping.
					if vim.b.fugitive_type ~= "index" then
						vim.fn.feedkeys(vim.v.count > 0 and (vim.v.count .. "P") or "P")
						return
					end

					local stat = vim.b.fugitive_status or {}
					local remote = stat.push_remote
					local push = stat.push
					-- No push target configured: fall back to the plain P.
					if not remote or remote == "" or not push or push == "" then
						vim.fn.feedkeys(vim.v.count > 0 and (vim.v.count .. "P") or "P")
						return
					end

					local row = vim.api.nvim_win_get_cursor(0)[1]
					local lines = vim.api.nvim_buf_get_lines(0, 0, row, false)
					local cur = lines[row] or ""

					-- Find the nearest section heading at or above the cursor.
					-- Section headings look like "Unpushed to origin (5+)".
					local section
					for i = #lines, 1, -1 do
						if lines[i]:match("^%u%l+.* %(%d+%+?%)$") then
							section = lines[i]:match("^%u%l+")
							break
						end
					end

					-- Not in the "Unpushed" section: behave exactly like P.
					if section ~= "Unpushed" then
						vim.fn.feedkeys(vim.v.count > 0 and (vim.v.count .. "P") or "P")
						return
					end

					-- On the heading line, push HEAD; on a commit line, push
					-- that commit -- mirroring s:DoStageUnpushedHeading /
					-- s:DoStageUnpushed, but with --force-with-lease.
					local ref
					if cur:match("^%u%l+.* %(%d+%+?%)$") then
						ref = "@" .. ":" .. push
					else
						local commit = cur:match("^([0-9a-f]+)%s")
						if not commit then
							vim.fn.feedkeys(vim.v.count > 0 and (vim.v.count .. "P") or "P")
							return
						end
						ref = commit .. ":" .. push
					end

					local cmd = ":<C-u>Git push --force-with-lease " .. remote .. " " .. ref
					vim.fn.feedkeys(vim.api.nvim_replace_termcodes(cmd, true, false, true), "n")
				end, { buffer = true, desc = "Git push --force-with-lease (fugitive)" })
			end,
		})

		vim.cmd([[
      let g:fugitive_focus_gained = v:false
      ]])
	end,
}
