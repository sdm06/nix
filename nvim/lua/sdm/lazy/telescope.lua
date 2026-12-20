return {
	"nvim-telescope/telescope.nvim",

	version = "*",

	dependencies = {
		"nvim-lua/plenary.nvim",
	},

	config = function()
		require("telescope").setup({})

		local builtin = require("telescope.builtin")
		vim.keymap.set("n", "<leader>pf", builtin.find_files, { desc = "Find files" })
		vim.keymap.set("n", "<C-p>", builtin.git_files, { desc = "Git files" })
		vim.keymap.set("n", "<leader>pws", function()
			local word = vim.fn.expand("<cword>")
			builtin.grep_string({ search = word })
		end, { desc = "Grep word under cursor" })
		vim.keymap.set("n", "<leader>pWs", function()
			local word = vim.fn.expand("<cWORD>")
			builtin.grep_string({ search = word })
		end, { desc = "Grep WORD under cursor" })
		vim.keymap.set("n", "<leader>ps", builtin.live_grep, { desc = "Live grep" })
		vim.keymap.set("n", "<leader>vh", builtin.help_tags, { desc = "Help tags" })
	end,
}
