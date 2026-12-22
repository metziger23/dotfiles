local M = {}

local state = require("selfmade.just-runner.state")

-- Servery-style icons for the picker
local icons = {
	current  = "",
	active   = "",
	inactive = "",
}

-- Highlight groups matching servery.nvim
local highlights = {
	JustRunnerIconCurrent  = { link = "CursorLineNr", default = true },
	JustRunnerIconActive   = { link = "@label",       default = true },
	JustRunnerIconInactive = { link = "ComplHint",    default = true },
}
local function set_highlights()
	for group, hl in pairs(highlights) do
		vim.api.nvim_set_hl(0, group, hl)
	end
end
set_highlights()
vim.api.nvim_create_autocmd("ColorScheme", { callback = set_highlights })

---Return the icon and status for a task name, mirroring servery.nvim:
---current  = the task at state.cur_task_idx
---active   = in state.existing_tasks but not current
---inactive = a justfile recipe not yet in state.existing_tasks
---@param task_cmd string
---@return string icon, string status
function M.task_icon(task_cmd)
	for i, existing in ipairs(state.existing_tasks) do
		if existing.cmd == task_cmd then
			if i == state.cur_task_idx then
				return icons.current, "current"
			else
				return icons.active, "active"
			end
		end
	end
	return icons.inactive, "inactive"
end

---Return the highlight group name for a status
---@param status string
---@return string
function M.icon_hl(status)
	return "JustRunnerIcon" .. status:sub(1, 1):upper() .. status:sub(2)
end

return M