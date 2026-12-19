-- Minimal native tabline: default neovim tabs + file icons + cwd on the right.

local M = {}

local function tab_icon(bufnr, sel)
	local ok, devicons = pcall(require, "nvim-web-devicons")
	if not ok then
		return ""
	end

	local name = vim.api.nvim_buf_get_name(bufnr)
	if name == "" then
		return ""
	end

	local filename = vim.fn.fnamemodify(name, ":t")
	local ext = vim.fn.fnamemodify(name, ":e")
	local icon, hl = devicons.get_icon(filename, ext, { default = true })
	if not icon then
		return ""
	end

	-- Combine the icon's fg color with the tab's bg color
	-- so the colored icon blends into the tab background.
	local tab_hl = sel and "TabLineSel" or "TabLine"
	local combined = "Selfmade_" .. hl .. "_" .. tab_hl
	if vim.fn.hlexists(combined) == 0 then
		local icon_colors = vim.api.nvim_get_hl(0, { name = hl })
		local tab_colors = vim.api.nvim_get_hl(0, { name = tab_hl })
		vim.api.nvim_set_hl(0, combined, {
			fg = icon_colors.fg,
			bg = tab_colors.bg,
		})
	end

	return "%#" .. combined .. "#" .. icon .. " " .. "%#" .. tab_hl .. "#"
end

function M.render()
	local parts = {}
	local current = vim.api.nvim_get_current_tabpage()

	for i, tab in ipairs(vim.api.nvim_list_tabpages()) do
		local sel = tab == current
		local hl = sel and "%#TabLineSel#" or "%#TabLine#"
		local tab_hl = sel and "TabLineSel" or "TabLine"
		local win = vim.api.nvim_tabpage_get_win(tab)
		local bufnr = vim.api.nvim_win_get_buf(win)

		local name = vim.api.nvim_buf_get_name(bufnr)
		local label = name ~= "" and vim.fn.fnamemodify(name, ":t") or ""
		if label == "" then
			local ft = vim.bo[bufnr].filetype
			label = ft ~= "" and ft or "[No Name]"
		end

		-- modified indicator: DiffAdded fg on the tab's bg
		local modified = ""
		if vim.bo[bufnr].modified then
			local mod_hl = "Selfmade_DiffAdded_" .. tab_hl
			if vim.fn.hlexists(mod_hl) == 0 then
				local diff_colors = vim.api.nvim_get_hl(0, { name = "DiffAdded" })
				local tab_colors = vim.api.nvim_get_hl(0, { name = tab_hl })
				vim.api.nvim_set_hl(0, mod_hl, {
					fg = diff_colors.fg,
					bg = tab_colors.bg,
				})
			end
			modified = "%#" .. mod_hl .. "# "
		end

		parts[#parts + 1] = string.format(
			"%%%dT%s %d %s%s%s ",
			i,
			hl,
			i,
			tab_icon(bufnr, sel),
			label,
			modified
		)
	end

	-- right-aligned cwd
	local cwd = vim.fn.fnamemodify(vim.fn.getcwd(), ":~")
	parts[#parts + 1] = "%#TabLine#%T%=%#BufferLineInfoSelected# " .. cwd .. " "

	return table.concat(parts)
end

vim.o.tabline = "%!v:lua.require('selfmade.tabline').render()"
-- NOTE: always show the tabline in Neovim—even when only one tab is open
vim.o.showtabline = 2

return M
