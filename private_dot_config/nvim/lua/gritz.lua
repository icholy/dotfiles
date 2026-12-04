local M = {}

-- opts.agent: ID of the agent the task belongs to (required)
-- opts.org:   org entry name from .gritz.yml (optional)
function M.setup(opts)
	vim.api.nvim_create_user_command("Gritz", function(cmd)
		local instruction = cmd.args
		if cmd.range > 0 then
			local lines = vim.api.nvim_buf_get_lines(0, cmd.line1 - 1, cmd.line2, false)
			instruction = string.format(
				"%s\n\n%s:%d-%d\n```%s\n%s\n```",
				cmd.args,
				vim.fn.expand("%:."),
				cmd.line1,
				cmd.line2,
				vim.bo.filetype,
				table.concat(lines, "\n")
			)
		end
		local argv = { "gritz", "task", "create", "--agent", tostring(opts.agent), "--instruction", instruction }
		if opts.org then
			vim.list_extend(argv, { "--org", opts.org })
		end
		vim.system(argv, { text = true }, vim.schedule_wrap(function(res)
			if res.code ~= 0 then
				vim.notify("gritz: " .. vim.trim(res.stderr), vim.log.levels.ERROR)
				return
			end
			vim.notify("gritz: created task " .. vim.json.decode(res.stdout).id)
		end))
	end, { nargs = "+", range = true })
end

return M
