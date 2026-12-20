return {
	"nickjvandyke/opencode.nvim",
	config = function()
		local opencode = require("opencode")

		-- Prompt with context; @this = selection/range or cursor, @buffer, @diagnostics.
		vim.keymap.set({ "n", "x" }, "<leader>oa", function()
			opencode.ask("@this: ")
		end, { desc = "Ask OpenCode about this" })
		vim.keymap.set({ "n", "x" }, "<leader>os", function()
			opencode.select()
		end, { desc = "Select OpenCode prompt/action" })
		vim.keymap.set({ "n", "x" }, "<leader>ob", function()
			opencode.ask("@buffer: ")
		end, { desc = "Ask OpenCode about buffer" })
		vim.keymap.set({ "n", "x" }, "<leader>od", function()
			opencode.ask("@diagnostics: ")
		end, { desc = "Ask OpenCode about diagnostics" })

		-- Send a motion/range or line to OpenCode (operator, supports dot-repeat).
		vim.keymap.set({ "n", "x" }, "go", function()
			return opencode.operator("@this")
		end, { desc = "Send range to OpenCode", expr = true })
		vim.keymap.set("n", "goo", function()
			return opencode.operator("@this") .. "_"
		end, { desc = "Send line to OpenCode", expr = true })
	end,
}
