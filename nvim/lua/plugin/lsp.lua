-- ============================================================================
-- LSP (Language Server Protocol) Configuration
-- ============================================================================

-- Completion capabilities from nvim-cmp, applied to every server
vim.lsp.config("*", {
	capabilities = require("cmp_nvim_lsp").default_capabilities(),
})

-- Mason
require("mason").setup()

-- mason-lspconfig enables installed servers automatically (automatic_enable)
local servers = {
	"ts_ls",
	"jsonls",
	"kotlin_language_server",
	"yamlls",
	"marksman",
	"html",
	"cssls",
	"ruby_lsp",
	"pyright",
	"lua_ls",
	"rust_analyzer",
	"sqlls",
}

require("mason-lspconfig").setup({
	ensure_installed = servers,
	-- stylua and ruff also ship LSP modes; conform and nvim-lint already run them
	automatic_enable = { exclude = { "stylua", "ruff" } },
})

-- Formatters and linters used by conform.nvim and nvim-lint
local tools = { "prettier", "stylua", "eslint_d", "ruff" }
local registry = require("mason-registry")

registry.refresh(function()
	for _, name in ipairs(tools) do
		local ok, pkg = pcall(registry.get_package, name)
		if ok and not pkg:is_installed() and not pkg:is_installing() then
			pkg:install()
		end
	end
end)

-- Dart LSP (manual config)
vim.lsp.config.dartls = {
	cmd = { "dart", "language-server", "--protocol=lsp" },
	filetypes = { "dart" },
	root_markers = { "pubspec.yaml" },
}
vim.lsp.enable("dartls")

-- Diagnostics
vim.diagnostic.config({
	virtual_text = {
		prefix = "●",
		spacing = 4,
	},
	signs = true,
	underline = true,
	update_in_insert = false,
	severity_sort = true,
	float = {
		focusable = false,
		style = "minimal",
		border = "rounded",
		source = true,
		header = "",
		prefix = "",
	},
})

-- Show diagnostics on hover (with delay)
vim.api.nvim_create_autocmd("CursorHold", {
	callback = function()
		local opts = {
			focusable = false,
			close_events = { "BufLeave", "CursorMoved", "InsertEnter", "FocusLost" },
			scope = "cursor",
			border = "rounded",
			source = true,
			prefix = " ",
		}
		vim.diagnostic.open_float(nil, opts)
	end,
})

-- ============================================================================
-- LSP Keybindings
-- ============================================================================

local map = vim.keymap.set

-- Navigation (references, implementation and type definition use the
-- Neovim defaults: grr, gri, grt)
map("n", "gd", vim.lsp.buf.definition, { desc = "Go to Definition" })
map("n", "gD", vim.lsp.buf.declaration, { desc = "Go to Declaration" })

-- Documentation
map("n", "K", vim.lsp.buf.hover, { desc = "Hover Documentation" })
map("n", "<leader>k", vim.lsp.buf.signature_help, { desc = "Signature Help" })

-- Code Actions & Refactoring
map("n", "<leader>ca", vim.lsp.buf.code_action, { desc = "Code Action" })
map("n", "<leader>rn", vim.lsp.buf.rename, { desc = "Rename Symbol" })
