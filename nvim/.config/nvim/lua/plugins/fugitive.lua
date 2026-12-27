local function stash_keep(staged)
	return function(opts)
		local args = { "stash", "push" }

		if staged then
			table.insert(args, "--staged")
		end

		if opts.args ~= "" then
			table.insert(args, "-m")
			table.insert(args, vim.fn.shellescape(opts.args))
		end

		vim.cmd("Git " .. table.concat(args, " "))
		vim.cmd("Git stash apply --index")
	end
end

return {

	"tpope/vim-fugitive",
	-- enabled = false,
	config = function()
		vim.api.nvim_create_user_command("GStashKeepAll", stash_keep(false), {
			nargs = "*",
			desc = "Stash all tracked changes, retain the stash, and restore changes",
		})

		vim.api.nvim_create_user_command("GStashKeepStaged", stash_keep(true), {
			nargs = "*",
			desc = "Stash staged changes, retain the stash, and restore changes",
		})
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

		-- Filetype icons in the fugitive status buffer.
		--
		-- Inline |extmarks| (virt_text) are placed on file lines so an icon
		-- appears between the status letter and the path:
		--
		--   M  lua/foo.lua
		--   ?  init.vim
		--
		-- Nothing happens unless nvim-web-devicons is installed.
		local has_devicons, devicons = pcall(require, "nvim-web-devicons")
		if has_devicons then
			local ns = vim.api.nvim_create_namespace("fugitive_devicons")

			-- Status lines in the fugitive status buffer start with an
			-- uppercase letter or "?" followed by a path.  This avoids
			-- commit-log lines (lowercase hex) and section headings.
			local status_pat = "^([%u?])%s+(%S.*)$"

			-- Set inline extmarks on all file lines in the buffer.
			local function apply_devicons(buf)
				vim.api.nvim_buf_clear_namespace(buf, ns, 0, -1)
				local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
				for i, line in ipairs(lines) do
					-- Skip section headings ("Foo (N)" / "Foo (N+)").
					if line:match(" %(%d+%+?%)$") then
						goto continue
					end

					local _, path = line:match(status_pat)
					if not path then
						goto continue
					end

					-- For renames/copies ("R old -> new") use the destination.
					path = path:match(" -> (.+)$") or path
					local base = vim.fn.fnamemodify(path, ":t")
					local icon, hl = devicons.get_icon(base, nil, { default = true })
					if icon then
						vim.api.nvim_buf_set_extmark(buf, ns, i - 1, 2, {
							virt_text = { { icon, hl }, { " ", nil } },
							virt_text_pos = "inline",
						})
					end

					::continue::
				end
			end

			-- Re-apply icons whenever the status buffer is (re)loaded.
			-- fugitive fires User FugitiveIndex after populating the buffer.
			vim.api.nvim_create_autocmd("User", {
				pattern = "FugitiveIndex",
				callback = function()
					local buf = vim.api.nvim_get_current_buf()
					if vim.b[buf].fugitive_type == "index" then
						apply_devicons(buf)
					end
				end,
			})

			-- Also re-apply on text changes (toggling inline diffs, etc.).
			vim.api.nvim_create_autocmd("FileType", {
				pattern = "fugitive",
				callback = function()
					local buf = vim.api.nvim_get_current_buf()
					if vim.b[buf].fugitive_type == "index" then
						apply_devicons(buf)
					end
					vim.api.nvim_create_autocmd({ "TextChanged", "TextChangedI" }, {
						buffer = buf,
						callback = function()
							apply_devicons(buf)
						end,
					})
				end,
			})
		end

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
