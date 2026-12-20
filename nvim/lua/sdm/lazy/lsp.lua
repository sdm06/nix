return {
	"neovim/nvim-lspconfig",
	dependencies = {
		"stevearc/conform.nvim",
		"williamboman/mason.nvim",
		"williamboman/mason-lspconfig.nvim",
		"hrsh7th/cmp-nvim-lsp",
		"hrsh7th/cmp-buffer",
		"hrsh7th/cmp-path",
		"hrsh7th/cmp-cmdline",
		"hrsh7th/nvim-cmp",
		"L3MON4D3/LuaSnip",
		"saadparwaiz1/cmp_luasnip",
		"j-hui/fidget.nvim",
	},

	config = function()
		local cmp = require("cmp")
		local capabilities = require("cmp_nvim_lsp").default_capabilities()

		require("fidget").setup({})
		require("mason").setup()

		local servers = {
			"clangd",
			"lua_ls",
			"rust_analyzer",
			"gopls",
			"vtsls",
			"html",
			"cssls",
			"tailwindcss",
			"zls",
			-- "pyright", -- uncomment when you start using Python
		}

		require("mason-lspconfig").setup({
			ensure_installed = servers,
			-- Only auto-enable the servers we actually want.
			automatic_enable = servers,
		})

		-- Shared LSP settings.
		vim.lsp.config("*", {
			capabilities = capabilities,
		})

		vim.lsp.config("lua_ls", {
			settings = {
				Lua = {
					runtime = { version = "LuaJIT" },
					diagnostics = { globals = { "vim" } },
					workspace = {
						library = vim.api.nvim_get_runtime_file("", true),
						checkThirdParty = false,
					},
					format = {
						enable = true,
						defaultConfig = {
							indent_style = "space",
							indent_size = "4",
						},
					},
				},
			},
		})

		vim.lsp.config("zls", {
			settings = {
				zls = {
					enable_inlay_hints = true,
					enable_snippets = true,
					warn_style = true,
				},
			},
		})

		vim.lsp.config("tailwindcss", {
			filetypes = {
				"html",
				"css",
				"scss",
				"javascript",
				"javascriptreact",
				"typescript",
				"typescriptreact",
				"vue",
				"svelte",
				"heex",
			},
		})

		-- Let Zig's built-in formatter handle formatting through conform.nvim.
		vim.g.zig_fmt_parse_errors = 0
		vim.g.zig_fmt_autosave = 0

		-- Enable the servers now if the executables already exist. Mason will
		-- re-enable them after installing any missing ones.
		vim.lsp.enable(servers)

		-- Nix LSP is provided by the Nix-managed setups (Home Manager on
		-- NixOS/macOS installs `nil`). It stays disabled elsewhere.
		if vim.fn.executable("nil") == 1 then
			vim.lsp.config("nil_ls", {
				cmd = { "nil" },
				filetypes = { "nix" },
				root_markers = { "flake.nix", "default.nix", ".git" },
			})
			vim.lsp.enable("nil_ls")
		end

		local cmp_select = { behavior = cmp.SelectBehavior.Select }

		cmp.setup({
			snippet = {
				expand = function(args)
					require("luasnip").lsp_expand(args.body)
				end,
			},
			mapping = cmp.mapping.preset.insert({
				["<C-p>"] = cmp.mapping.select_prev_item(cmp_select),
				["<C-n>"] = cmp.mapping.select_next_item(cmp_select),
				["<C-y>"] = cmp.mapping.confirm({ select = true }),
				["<C-Space>"] = cmp.mapping.complete(),
			}),
			sources = cmp.config.sources({
				{ name = "nvim_lsp" },
				{ name = "luasnip" },
			}, {
				{ name = "buffer" },
				{ name = "path" },
			}),
		})

		-- Command-line and search completion.
		cmp.setup.cmdline("/", {
			mapping = cmp.mapping.preset.cmdline(),
			sources = { { name = "buffer" } },
		})

		cmp.setup.cmdline(":", {
			mapping = cmp.mapping.preset.cmdline(),
			sources = cmp.config.sources({ { name = "path" } }, { { name = "cmdline" } }),
		})

		vim.diagnostic.config({
			virtual_text = { spacing = 2, source = "if_many" },
			severity_sort = true,
			update_in_insert = false,
			float = {
				focusable = false,
				style = "minimal",
				border = "rounded",
				source = "always",
				header = "",
				prefix = "",
			},
		})
	end,
}
