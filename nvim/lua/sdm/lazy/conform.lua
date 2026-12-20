return {
	"stevearc/conform.nvim",
	opts = {},
	config = function()
		-- Use Prettier when it is installed, otherwise fall back to LSP formatting.
		local prettier = function()
			if vim.fn.executable("prettier") == 1 then
				return { "prettier" }
			end
			return {}
		end

		local formatters_by_ft = {
			lua = { "stylua" },
			go = { "gofmt" },
			rust = { "rustfmt" },
			zig = { "zigfmt" },
			c = { "clang-format" },
			cpp = { "clang-format" },
			javascript = prettier,
			javascriptreact = prettier,
			typescript = prettier,
			typescriptreact = prettier,
			html = prettier,
			css = prettier,
			scss = prettier,
			json = prettier,
			jsonc = prettier,
			yaml = prettier,
			markdown = prettier,
			-- python = { "ruff_format" }, -- uncomment when you start using Python
		}

		-- Nix formatting is only configured on Nix-managed systems.
		if vim.fn.executable("nixfmt") == 1 then
			formatters_by_ft.nix = { "nixfmt" }
		end

		require("conform").setup({
			format_on_save = {
				timeout_ms = 5000,
				lsp_format = "fallback",
			},
			formatters_by_ft = formatters_by_ft,
			formatters = {
				["clang-format"] = {
					prepend_args = { "-style=file", "-fallback-style=LLVM" },
				},
			},
		})

		vim.keymap.set("n", "<leader>f", function()
			require("conform").format({ bufnr = 0 })
		end, { desc = "Format buffer" })
	end,
}
