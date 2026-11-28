-- ============================================================================
-- Treesitter Configuration (nvim-treesitter "main" API)
-- ============================================================================

local parsers = {
	"lua",
	"vim",
	"vimdoc",
	"javascript",
	"typescript",
	"tsx",
	"json",
	"html",
	"css",
	"python",
	"ruby",
	"rust",
	"kotlin",
	"dart",
	"sql",
	"yaml",
	"markdown",
	"markdown_inline",
	"bash",
}

-- Installs only what is missing (needs tree-sitter-cli)
require("nvim-treesitter").install(parsers)

-- Highlighting is provided by Neovim and must be started per buffer
vim.api.nvim_create_autocmd("FileType", {
	group = vim.api.nvim_create_augroup("treesitter_start", { clear = true }),
	callback = function(args)
		local lang = vim.treesitter.language.get_lang(args.match)
		-- pcall: filetypes without an installed parser are simply skipped
		if not lang or not pcall(vim.treesitter.start, args.buf, lang) then
			return
		end

		if vim.treesitter.query.get(lang, "indents") then
			vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
		end

		-- Incremental selection (Neovim built-in an/in). Only in regular file
		-- buffers, so <CR> keeps working in quickfix and the command-line window.
		if vim.bo[args.buf].buftype == "" then
			local function map(mode, lhs, rhs, desc)
				vim.keymap.set(mode, lhs, rhs, { buffer = args.buf, remap = true, desc = desc })
			end
			map("n", "<CR>", "van", "Select syntax node")
			map("x", "<CR>", "an", "Expand selection")
			map("x", "<BS>", "in", "Shrink selection")
		end
	end,
})
