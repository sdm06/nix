return {
	{
		"nvim-treesitter/nvim-treesitter",
		build = ":TSUpdate",
		lazy = false,
		init = function()
			-- JSONC files use the JSON parser.
			vim.treesitter.language.register("json", "jsonc")

			local parsers = {
				"c",
				"lua",
				"vim",
				"vimdoc",
				"query",
				"javascript",
				"typescript",
				"tsx",
				"html",
				"css",
				"scss",
				"json",
				"yaml",
				"toml",
				"markdown",
				"markdown_inline",
				"gitignore",
				"dockerfile",
				"bash",
				"go",
				"rust",
				"zig",
				-- "python", -- uncomment when you start using Python
			}

			-- Nix grammar only on Nix-managed systems (where the Nix LSP is installed).
			if vim.fn.executable("nil") == 1 then
				table.insert(parsers, "nix")
			end

			local group = vim.api.nvim_create_augroup("sdm_treesitter", { clear = true })
			vim.api.nvim_create_autocmd({ "BufEnter", "FileType" }, {
				group = group,
				callback = function()
					if vim.bo.buftype ~= "" then
						return
					end

					pcall(vim.treesitter.start, 0)
				end,
			})

			vim.api.nvim_create_autocmd("User", {
				group = group,
				pattern = "VeryLazy",
				once = true,
				callback = function()
					require("nvim-treesitter").install(parsers)
				end,
			})
		end,
	},
	{
		"nvim-treesitter/nvim-treesitter-textobjects",
		lazy = false,
		dependencies = { "nvim-treesitter/nvim-treesitter" },
		config = function()
			require("nvim-treesitter-textobjects").setup({
				select = {
					lookahead = true,
				},
			})

			local select = require("nvim-treesitter-textobjects.select")
			local function select_textobject(query)
				return function()
					select.select_textobject(query, "textobjects")
				end
			end

			vim.keymap.set({ "x", "o" }, "af", select_textobject("@function.outer"))
			vim.keymap.set({ "x", "o" }, "if", select_textobject("@function.inner"))
		end,
	},
}
