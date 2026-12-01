-- [[ Highlight on yank ]]
-- See `:help vim.highlight.on_yank()`
local highlight_group = vim.api.nvim_create_augroup("YankHighlight", { clear = true })

vim.api.nvim_create_autocmd("TextYankPost", {
	callback = function()
		vim.hl.on_yank()
	end,
	group = highlight_group,
	pattern = "*",
})

-- treat .swcrc as json to use json syntax highlighting and jsonls for autocompletion
vim.api.nvim_create_autocmd({ "BufRead", "BufNewFile" }, {
	pattern = ".swcrc",
	command = "set filetype=json",
})

-- treat .swcrc as json to use json syntax highlighting and jsonls for autocompletion
vim.api.nvim_create_autocmd({ "BufRead", "BufNewFile" }, {
	pattern = ".env*",
	command = "set filetype=sh",
})

-- Jump to last edit position on opening file
-- NOTE: should be checked
-- vim.cmd([[
--   au BufReadPost * if expand('%:p') !~# '\m/\.git/' && line("'\"") > 1 && line("'\"") <= line("$") | exe "normal! g'\"" | endif
-- ]])

vim.api.nvim_create_autocmd("BufReadPost", {

	pattern = "*",
	desc = "Open file at the last position it was edited earlier",
	callback = function()
		local mark = vim.api.nvim_buf_get_mark(0, '"')
		if mark[1] > 1 and mark[1] <= vim.api.nvim_buf_line_count(0) then
			vim.api.nvim_win_set_cursor(0, mark)
			vim.schedule(function()
				vim.cmd("normal! zz")
			end)
		end
	end,
})

vim.api.nvim_create_autocmd("BufReadPre", {
	pattern = "*",
	desc = "Disable insert mode for readonly files",
	callback = function()
		local bufnr = vim.api.nvim_get_current_buf()

		local is_readonly = vim.bo[bufnr].readonly

		if is_readonly then
			vim.cmd("setlocal nomodifiable")
		end
	end,
})

vim.api.nvim_create_autocmd("TermOpen", {
	callback = function()
		vim.opt_local.number = false
		vim.opt_local.relativenumber = false
	end,
})

-- TODO: make sure always to write to the same buffer
vim.api.nvim_create_user_command("Redir", function(ctx)
	local lines = vim.split(vim.api.nvim_exec2(ctx.args, true), "\n", { plain = true })
	vim.cmd("new")
	vim.api.nvim_buf_set_lines(0, 0, -1, false, lines)
	vim.opt_local.modified = false
end, { nargs = "+", complete = "command" })

-- close quickfix menu after selecting choice
vim.api.nvim_create_autocmd("FileType", {
	pattern = { "qf" },
	command = [[nnoremap <buffer> <CR> <CR>:cclose<CR>]],
})

-- start treesitter highlighting for every filetype that has a parser installed
vim.api.nvim_create_autocmd("FileType", {
	desc = "Start treesitter highlighting",
	callback = function(ev)
		if vim.treesitter.highlighter.active[ev.buf] then
			return
		end
		pcall(vim.treesitter.start, ev.buf)
	end,
})
