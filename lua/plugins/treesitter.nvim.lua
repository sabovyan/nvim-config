return {
	{
		"nvim-treesitter/nvim-treesitter",
		lazy = false,
		build = ":TSUpdate",
		config = function()
			require("nvim-treesitter").install({
				"typescript",
				"tsx",
				"javascript",
				"json",
				"css",
				"html",
				"astro",
				"rust",
				"bash",
			})
		end,
	},
	-- {
	-- 	"fladson/vim-kitty",
	-- 	ft = "kitty",
	-- },
	-- {
	-- "MeanderingProgrammer/markdown.nvim",
	-- name = "render-markdown", -- Only needed if you have another plugin named markdown.nvim
	-- dependencies = { "nvim-treesitter/nvim-treesitter" },
	-- config = function()
	-- 	require("render-markdown").setup({
	-- 		latex_enabled = false,
	-- 	})
	-- end,
	--  },
}
