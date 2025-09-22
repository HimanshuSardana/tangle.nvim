local M = {}

function M.say_hello()
	vim.api.nvim_out_write("Hello from myplugin!\n")
end

function M.setup()
	vim.api.nvim_create_user_command("Hello", M.say_hello, {})
end

return M
