-- ============================================================================
-- Conform.nvim Formatting Configuration
-- ============================================================================

local conform = require("conform")

conform.setup({
	formatters_by_ft = {
		javascript = { "prettier" },
		typescript = { "prettier" },
		javascriptreact = { "prettier" },
		typescriptreact = { "prettier" },
		svelte = { "prettier" },
		css = { "prettier" },
		html = { "prettier" },
		json = { "prettier" },
		yaml = { "prettier" },
		markdown = { "prettier" },
		graphql = { "prettier" },
		lua = { "stylua" },
		astro = { "prettier" },
	},
	format_on_save = {
		lsp_format = "never",
		async = false,
		timeout_ms = 1000,
	},
})

vim.keymap.set({ "n", "v" }, "<leader>cf", function()
	conform.format({ timeout_ms = 1000 })
end, { desc = "Format file or selection" })
