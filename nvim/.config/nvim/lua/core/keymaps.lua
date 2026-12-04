vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

vim.keymap.set("t", [[<C-/>]], [[<C-\><C-n>]], { desc = "Escape terminal mode" })

vim.keymap.set("n", "<leader>tn", "<cmd>tabnew<CR>", { desc = "Open new tab" }) -- open new tab
vim.keymap.set("n", "<leader>tc", "<cmd>tabclose<CR>", { desc = "Close current tab" }) -- close current tab
vim.keymap.set("n", "<leader>tf", "<cmd>tabnew %<CR>", { desc = "Open current buffer in new tab" }) --  move current buffer to new tab

vim.keymap.set("n", "<C-w><S-Left>", "<C-w><S-h>", { desc = "Rotate current window left" })
vim.keymap.set("n", "<C-w><S-Down>", "<C-w><S-j>", { desc = "Rotate current window down" })
vim.keymap.set("n", "<C-w><S-Up>", "<C-w><S-k>", { desc = "Rotate current window up" })
vim.keymap.set("n", "<C-w><S-Right>", "<C-w><S-l>", { desc = "Rotate current window right" })

-- Window navigation (replaces smart-splits.nvim)
-- Kitty handles ctrl+shift+arrows at the OS level (neighboring_window)
-- These keymaps handle navigation within nvim splits
vim.keymap.set("n", "<C-S-Left>", "<C-w>h", { desc = "Move to left window" })
vim.keymap.set("n", "<C-S-Down>", "<C-w>j", { desc = "Move to window below" })
vim.keymap.set("n", "<C-S-Up>", "<C-w>k", { desc = "Move to window above" })
vim.keymap.set("n", "<C-S-Right>", "<C-w>l", { desc = "Move to right window" })

-- Window resizing (replaces smart-splits.nvim)
-- <C-w>< and <C-w>> are relative to the current window, so we need
-- to pick the right command based on which side the current window is on.
-- "Resize left" = move the vertical boundary left, etc.
vim.keymap.set("n", "<M-C-Left>", function()
	local at_left = vim.fn.winnr("1h") == vim.fn.winnr()
	vim.cmd("wincmd " .. (at_left and "<" or ">"))
end, { desc = "Resize left" })
vim.keymap.set("n", "<M-C-Right>", function()
	local at_left = vim.fn.winnr("1h") == vim.fn.winnr()
	vim.cmd("wincmd " .. (at_left and ">" or "<"))
end, { desc = "Resize right" })
vim.keymap.set("n", "<M-C-Up>", function()
	local at_top = vim.fn.winnr("1k") == vim.fn.winnr()
	vim.cmd("wincmd " .. (at_top and "-" or "+"))
end, { desc = "Resize up" })
vim.keymap.set("n", "<M-C-Down>", function()
	local at_top = vim.fn.winnr("1k") == vim.fn.winnr()
	vim.cmd("wincmd " .. (at_top and "+" or "-"))
end, { desc = "Resize down" })

vim.keymap.set("n", "<leader>o", "<C-w>o", { desc = "Close other windows" })

-- Close other windows in the same vertical column (same screen position)
vim.keymap.set("n", "<BS>v", function()
	local cur_win = vim.api.nvim_get_current_win()
	local cur_left = vim.api.nvim_win_get_position(cur_win)[2]
	local cur_right = cur_left + vim.api.nvim_win_get_width(cur_win)

	-- Collect first: closing a window shifts the positions of the others
	local to_close = {}
	for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
		if win ~= cur_win and vim.api.nvim_win_is_valid(win) then
			local left = vim.api.nvim_win_get_position(win)[2]
			local right = left + vim.api.nvim_win_get_width(win)
			-- Compare column spans, not just left edges: a window can start
			-- further left while still covering the current column (e.g. the
			-- full-width quickfix window opened below two vertical splits).
			if left < cur_right and cur_left < right then
				table.insert(to_close, win)
			end
		end
	end

	for _, win in ipairs(to_close) do
		vim.api.nvim_win_close(win, false)
	end
end, { desc = "Close other vertical windows" })

vim.keymap.set("n", "<M-s>", "<cmd>w<CR>", { desc = "Save current buffer" })
vim.keymap.set("n", "<M-C-s>", "<cmd>wa<CR>", { desc = "Save all buffers" })
vim.keymap.set("n", "<M-e>", "<cmd>q<CR>", { desc = "Exit current buffer" })
vim.keymap.set("n", "<M-C-e>", "<cmd>qa<CR>", { desc = "Exit all buffers" })

vim.keymap.set("n", "<M-q>", "q:", { desc = "Open cmdline window" })

vim.keymap.set("n", "[q", vim.cmd.cprev, { desc = "Previous Quickfix" })
vim.keymap.set("n", "]q", vim.cmd.cnext, { desc = "Next Quickfix" })

local hydra_utils = require("../utils/hydra_utils")

hydra_utils.setup_bidirectional_hydra("n", "quickfix", "[q", "]q", vim.cmd.cprev, vim.cmd.cnext)

vim.api.nvim_del_keymap("n", "grn")
vim.api.nvim_del_keymap("n", "gra")
vim.api.nvim_del_keymap("x", "gra")
vim.api.nvim_del_keymap("n", "grr")
vim.api.nvim_del_keymap("n", "gri")
vim.api.nvim_del_keymap("n", "grt")

vim.keymap.set("x", "z/", "<C-\\><C-n>`</\\%V", { desc = "Search forward within visual selection" })
vim.keymap.set("x", "z?", "<C-\\><C-n>`>?\\%V", { desc = "Search backward within visual selection" })

local function put_linewise_with_filter(regname, pastecmd)
	local reg_type = vim.fn.getregtype(regname)
	local reg_content = vim.fn.getreg(regname)
	reg_content = reg_content:gsub("\n+$", "")
	-- reg_content = reg_content:gsub("%s*$", " ")
	-- reg_content = reg_content:gsub("^%s*", " ")
	vim.fn.setreg(regname, reg_content, "l") -- NOTE: "l" for linewise
	vim.cmd('normal "' .. regname .. pastecmd)
	vim.cmd("silent '[,']normal! ==") -- NOTE: filtering
	vim.fn.setreg(regname, reg_content, reg_type)
end

vim.api.nvim_set_keymap("n", "<leader>P", "Put linewise before the cursor", {
	noremap = true,
	silent = true,
	callback = function()
		put_linewise_with_filter(vim.v.register, "P")
	end,
})

vim.api.nvim_set_keymap("n", "<leader>p", "Put linewise after the cursor", {
	noremap = true,
	silent = true,
	callback = function()
		put_linewise_with_filter(vim.v.register, "p")
	end,
})

vim.keymap.set("n", "<leader>qn",
  "<cmd>mksession! /tmp/nvim-session.vim | restart source /tmp/nvim-session.vim<cr>",
  { desc = "Restart neovim"}
)

vim.keymap.set("n", "<leader>e", "<cmd>e<CR>", { desc = "Reload buffer" })
vim.keymap.set("n", "<leader>E", "<cmd>e!<CR>", { desc = "Force reload buffer"})

-- Go back to the start of a search for the current word

-- All the ways to start a search, with a description
local mark_search_keys = {
	["/"] = "Search forward",
	["?"] = "Search backward",
	["*"] = "Search current word (forward)",
	["#"] = "Search current word (backward)",
	["£"] = "Search current word (backward)",
	["g*"] = "Search current word (forward, not whole word)",
	["g#"] = "Search current word (backward, not whole word)",
	["g£"] = "Search current word (backward, not whole word)",
}

-- Before starting the search, set a mark `s`
for key, desc in pairs(mark_search_keys) do
	vim.keymap.set("n", key, "ms" .. key, { desc = desc })
end

    -- Clear search highlight when jumping back to beginning
vim.keymap.set("n", "`s", function()
	vim.cmd("normal! `s")
	vim.cmd.nohlsearch()
end)
