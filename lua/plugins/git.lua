return {
	{
		"lewis6991/gitsigns.nvim",
    event = "VeryLazy",
		config = function()
			local gc = require("gitsigns")

			gc.setup({
				current_line_blame = true,
				on_attach = function(bufnr)
					local gs = package.loaded.gitsigns

					local function map(mode, l, r, opts)
						opts = opts or {}
						opts.buffer = bufnr
						vim.keymap.set(mode, l, r, opts)
					end

					-- Navigation
					map("n", "]c", function()
						if vim.wo.diff then
							return "]c"
						end
						vim.schedule(function()
							gs.nav_hunk("next", nil, function()
								vim.cmd("normal! zz")
							end)
						end)
						return "<Ignore>"
					end, { expr = true })

					map("n", "[c", function()
						if vim.wo.diff then
							return "[c"
						end
						vim.schedule(function()
							gs.nav_hunk("prev", nil, function()
								vim.cmd("normal! zz")
							end)
						end)

						return "<Ignore>"
					end, { expr = true })

					-- Actions
					map("n", "<leader>ghs", gs.stage_hunk, { desc = "[G]itsigns [S]tage hunk" })
					map("n", "<C-y>", gs.stage_hunk, { desc = "[G]itsigns [S]tage hunk" })
					map("n", "<leader>ghr", gs.reset_hunk, { desc = "[G]itsigns [R]eset hunk" })
					map("n", "<leader>ghS", gs.stage_buffer)
					map("n", "<leader>ghu", gs.stage_hunk, { desc = "[G]itsigns [U]nstage hunk" })
					map("n", "do", gs.preview_hunk, { desc = "[G]itsigns [P]review hunk" })
					map("n", "<leader>ghb", function()
						gs.blame_line({ full = true })
					end, { desc = "[G]itsigns [P]review [B]uffer" })
					map(
						"n",
						"<leader>gtd",
						gs.preview_hunk_inline,
						{ desc = "[G]itsigns Preview hunk inline" }
					)
					map({ "o", "x" }, "ih", ":<C-U>Gitsigns select_hunk<CR>")
				end,
			})
		end,
	}
}
