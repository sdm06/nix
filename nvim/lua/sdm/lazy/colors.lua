-- Rose Pine (Moon variant) with a pure black background.
return {
	{
		"rose-pine/neovim",
		name = "rose-pine",
		lazy = false,
		priority = 1000,
		config = function()
			require("rose-pine").setup({
				variant = "moon",
				dark_variant = "moon",
				styles = {
					italic = false,
					transparency = false,
				},
				groups = {
					base = "#000000",
				},
			})

			vim.cmd.colorscheme("rose-pine")

			-- Keep every window background pure black, preserving each group's colors.
			for _, group in ipairs({
				"Normal",
				"NormalFloat",
				"NormalNC",
				"SignColumn",
				"EndOfBuffer",
				"LineNr",
				"CursorLineNr",
				"StatusLine",
				"StatusLineNC",
				"StatusLineTerm",
				"StatusLineTermNC",
				"WinBar",
				"WinBarNC",
				"TabLine",
				"TabLineFill",
				"Folded",
			}) do
				local hl = vim.api.nvim_get_hl(0, { name = group, link = false })
				hl.bg = "#000000"
				vim.api.nvim_set_hl(0, group, hl)
			end
		end,
	},
}
