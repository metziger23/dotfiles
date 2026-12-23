local M = {}

local state = require("selfmade.just-runner.state")

local function task_runner_win_ids()
	local result = {}

	for _, win in ipairs(vim.api.nvim_list_wins()) do
		local buf = vim.api.nvim_win_get_buf(win)
		local ft = vim.bo[buf].filetype

		if ft == "just-runner" then
			table.insert(result, win)
		end
	end

	return result
end

local function win_ids_for_buf_id(bufnr)
	if not vim.api.nvim_buf_is_valid(bufnr) then
		return {}
	end

	local res = {}
	for _, win in ipairs(vim.api.nvim_list_wins()) do
		if vim.api.nvim_win_get_buf(win) == bufnr then
			res[#res + 1] = win
		end
	end
	return res
end

local function find_existing_task_idx(cmd, working_dir)
	for i, existing_task in ipairs(state.existing_tasks) do
		if cmd == existing_task.cmd and working_dir == existing_task.working_dir then
			return i
		end
	end
	return nil
end

local function push_current_task_to_db(cmd, working_dir)
	require("selfmade.just-runner.sqlite-task-store").push({
		name = cmd,
		working_dir = working_dir,
	})
end

local function set_buffer_options(buf_id)
	vim.api.nvim_set_option_value("filetype", "just-runner", { buf = buf_id })
	vim.api.nvim_set_option_value("buflisted", false, { buf = buf_id })
	local win_ids = win_ids_for_buf_id(buf_id)
	for _, win_id in ipairs(win_ids) do
		vim.api.nvim_set_option_value("number", true, { scope = "local", win = win_id })
	end

	local opts = { buffer = buf_id, silent = true, noremap = true }
	vim.keymap.set("n", "<CR>", require("selfmade.just-runner.file-navigator").go_to_file, opts)
	vim.keymap.set("n", "<C-c>", function()
		M.stop_current()
	end, { buffer = buf_id, silent = true })
	vim.cmd("ColorizerAttachToBuffer")
end

local function execute_task(cmd, working_dir)
	local bufnr = vim.api.nvim_create_buf(true, false)
	vim.bo[bufnr].bufhidden = "hide"

	local full_cmd = { "just", cmd }
	local term_id, job_id

	job_id = vim.fn.jobstart(full_cmd, {
		cwd = working_dir,
		pty = true,
		width = vim.o.columns - 4,
		height = vim.o.lines - 4,
		on_stdout = function(_, data)
			if term_id then
				pcall(vim.api.nvim_chan_send, term_id, table.concat(data, "\r\n"))
			end
		end,
		on_stderr = function(_, data)
			if term_id then
				pcall(vim.api.nvim_chan_send, term_id, table.concat(data, "\r\n"))
			end
		end,
		on_exit = function(_, code)
			if term_id then
				pcall(vim.api.nvim_chan_send, term_id, string.format("\r\n[exit %d]\r\n", code))
			end
		end,
	})

	if job_id == 0 then
		vim.notify("Invalid arguments for task '" .. cmd .. "'", vim.log.levels.ERROR)
	elseif job_id == -1 then
		vim.notify("Command 'just" .. "' not executable", vim.log.levels.ERROR)
	end

	local function attach()
		if vim.api.nvim_get_mode().mode ~= "n" then
			return false
		end
		term_id = vim.api.nvim_open_term(bufnr, {
			on_input = function(_, _, _, data)
				pcall(vim.api.nvim_chan_send, job_id, data)
			end,
		})
		return true
	end

	local win_ids = task_runner_win_ids()
	if #win_ids == 0 then
		vim.cmd("botright split")
		vim.api.nvim_win_set_buf(vim.api.nvim_get_current_win(), bufnr)
	else
		for _, win_id in ipairs(win_ids) do
			vim.api.nvim_win_set_buf(win_id, bufnr)
		end
	end

	if not attach() then
		vim.api.nvim_create_autocmd("ModeChanged", {
			pattern = "*:n",
			once = true,
			callback = attach,
		})
	end

	return bufnr, job_id
end

function M.run_task(cmd, working_dir)
	-- Stop and clean up any existing task with the same cmd + working_dir
	-- before starting the new one, so we never have two copies running at once.
	local existing_idx = find_existing_task_idx(cmd, working_dir)
	if existing_idx then
		local existing = state.existing_tasks[existing_idx]
		if existing.job_id then
			pcall(vim.fn.jobstop, existing.job_id)
			existing.job_id = nil
		end
		if existing.buf_id then
			require("snacks").bufdelete.delete({ buf = existing.buf_id, force = true, wipe = true })
			existing.buf_id = nil
		end
	end

	local task_buf_id, job_id = execute_task(cmd, working_dir)

	set_buffer_options(task_buf_id)

	push_current_task_to_db(cmd, working_dir)

	state.cur_task_idx = existing_idx

	if state.cur_task_idx then
		local existing = state.existing_tasks[state.cur_task_idx]
		existing.buf_id = task_buf_id
		existing.job_id = job_id
	else
		table.insert(state.existing_tasks, {
			cmd = cmd,
			working_dir = working_dir,
			buf_id = task_buf_id,
			job_id = job_id,
		})
		state.cur_task_idx = #state.existing_tasks
	end
end

function M.stop_current()
	if state.cur_task_idx == nil then
		return
	end
	local t = state.existing_tasks[state.cur_task_idx]
	if t and t.job_id then
		pcall(vim.fn.jobstop, t.job_id)
		t.job_id = nil
	end
end

local function open_current_task_window()
	vim.cmd("botright split")
	local buf_id = state.existing_tasks[state.cur_task_idx].buf_id
	vim.api.nvim_win_set_buf(vim.api.nvim_get_current_win(), buf_id)
	set_buffer_options(buf_id)
end

local function close_current_task_window(win_ids)
	for _, win_id in ipairs(win_ids) do
		vim.api.nvim_win_close(win_id, false)
	end
end

function M.toggle_current_task_window()
	local win_ids = task_runner_win_ids()
	if #win_ids > 0 then
		close_current_task_window(win_ids)
	else
		open_current_task_window()
	end
end

function M.select_task(idx)
	state.cur_task_idx = idx

	local win_ids = task_runner_win_ids()
	local buf_id = state.existing_tasks[state.cur_task_idx].buf_id

	for _, win_id in ipairs(win_ids) do
		vim.api.nvim_win_set_buf(win_id, buf_id)
	end

	vim.notify("task " .. state.cur_task_idx .. " of " .. #state.existing_tasks)
end

vim.api.nvim_create_autocmd("VimLeavePre", {
	desc = "Clean up running just-runner tasks on exit",
	callback = function()
		for _, t in ipairs(state.existing_tasks) do
			if t.job_id then
				pcall(vim.fn.jobstop, t.job_id)
			end
		end
	end,
})

return M

