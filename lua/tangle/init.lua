local M = {}

local function open_floating_window(lines)
	local buf = vim.api.nvim_create_buf(false, true)
	vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)

	local width = math.floor(vim.o.columns * 0.7)
	local height = math.floor(vim.o.lines * 0.7)
	local row = math.floor((vim.o.lines - height) / 2)
	local col = math.floor((vim.o.columns - width) / 2)

	local opts = {
		style = "minimal",
		relative = "editor",
		width = width,
		height = height,
		row = row,
		col = col,
		border = "rounded",
	}

	vim.api.nvim_open_win(buf, true, opts)
end

function M.tangle_and_run_visual()
	local filename = vim.fn.input("Tangle into filename: ")
	if filename == "" then
		print("Cancelled.")
		return
	end

	local start_pos = vim.fn.getpos("'<")
	local end_pos = vim.fn.getpos("'>")
	local bufnr = 0

	local start_line = start_pos[2] - 1
	local end_line = end_pos[2]

	local lines = vim.api.nvim_buf_get_lines(bufnr, start_line, end_line, false)

	local in_block = false
	local code_lines = {}

	for _, line in ipairs(lines) do
		if line:match("^```") then
			in_block = not in_block
		elseif in_block then
			table.insert(code_lines, line)
		end
	end

	if #code_lines == 0 then
		print("No code blocks found in selection!")
		return
	end

	local buf_path = vim.api.nvim_buf_get_name(0)
	local dir = vim.fn.fnamemodify(buf_path, ":h")
	local outpath = dir .. "/" .. filename

	local f = io.open(outpath, "w")
	for _, line in ipairs(code_lines) do
		f:write(line .. "\n")
	end
	f:close()

	local cmd
	if filename:match("%.lua$") then
		cmd = "lua " .. outpath
	elseif filename:match("%.py$") then
		cmd = "python " .. outpath
	elseif filename:match("%.sh$") then
		cmd = "bash " .. outpath
	else
		print("Unknown file type for: " .. filename)
		return
	end

	local output = vim.fn.systemlist(cmd)
	open_floating_window(output)
end

function M.tangle_and_run()
	local filename = vim.fn.input("Tangle into filename: ")
	if filename == "" then
		print("Cancelled.")
		return
	end

	local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
	local in_block = false
	local code_lines = {}

	for _, line in ipairs(lines) do
		if line:match("^```") then
			in_block = not in_block
		elseif in_block then
			table.insert(code_lines, line)
		end
	end

	if #code_lines == 0 then
		print("No code blocks found!")
		return
	end

	local buf_path = vim.api.nvim_buf_get_name(0)
	local dir = vim.fn.fnamemodify(buf_path, ":h")
	local outpath = dir .. "/" .. filename

	local f = io.open(outpath, "w")
	for _, line in ipairs(code_lines) do
		f:write(line .. "\n")
	end
	f:close()

	local cmd
	if filename:match("%.lua$") then
		cmd = "lua " .. outpath
	elseif filename:match("%.py$") then
		cmd = "python " .. outpath
	elseif filename:match("%.sh$") then
		cmd = "bash " .. outpath
	else
		print("Unknown file type for: " .. filename)
		return
	end

	local output = vim.fn.systemlist(cmd)
	open_floating_window(output)
end

function M.setup()
	-- vim.api.nvim_create_user_command("TangleRun", M.tangle_and_run, {})
	vim.api.nvim_create_user_command("TangleRunVisual", M.tangle_and_run_visual, { range = true })
end

return M
