return {
	"folke/which-key.nvim",
	event = "VeryLazy",
	opts = {
		preset = "classic",
		-- Only trigger in normal mode. The default ("nxso") also pops up in
		-- visual/select/operator-pending modes, which fights with visual mappings.
		triggers = {
			{ "<auto>", mode = "n" },
		},
		spec = {
			{ "<leader>a", group = "harpoon" },
			{ "<leader>c", group = "code" },
			{ "<leader>e", group = "go / errors" },
			{ "<leader>g", group = "git / hunks" },
			{ "<leader>o", group = "opencode" },
			{ "<leader>p", group = "project / search" },
			{ "<leader>t", group = "trouble" },
			{ "<leader>v", group = "lsp" },
		},
	},
}
