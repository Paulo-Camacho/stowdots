local ensure_servers = {
	"lua_ls",
	"pyright",
	"ts_ls",
	"html",
	"cssls",
	"jsonls",
	"bashls",
	"marksman",
}

local ensure_tools = {
	"stylua",
	"clang-format",
	"prettier",
	"ruff",
	"shfmt",
}

require("mason").setup()

require("mason-tool-installer").setup({
	ensure_installed = ensure_tools,
})
require("mason-tool-installer").check_install(false) -- its own startup check runs before this loads

vim.lsp.config("lua_ls", {
	settings = {
		Lua = {
			runtime = { version = "LuaJIT" },
			workspace = { checkThirdParty = false },
			-- stop it asking about the vim global
			diagnostics = { globals = { "vim" } },
			completion = { callSnippet = "Replace" },
			telemetry = { enable = false },
		},
	},
})

vim.lsp.config("clangd", {
	cmd = {
		"clangd",
		"--background-index",
		"--clang-tidy",
		"--header-insertion=iwyu",
		"--completion-style=detailed",
		"--function-arg-placeholders",
		"--fallback-style=llvm",
	},
	init_options = { clangdFileStatus = true },
})

require("mason-lspconfig").setup({
	ensure_installed = ensure_servers,
})

-- system copy, not mason's
vim.lsp.enable("clangd")

vim.diagnostic.config({
	severity_sort = true,
	underline = { severity = vim.diagnostic.severity.ERROR },
	update_in_insert = false,
	virtual_text = {
		spacing = 4,
		source = "if_many",
		prefix = "●",
	},
	float = {
		source = "if_many",
	},
	signs = {
		text = {
			[vim.diagnostic.severity.ERROR] = "✘ ",
			[vim.diagnostic.severity.WARN] = "▲ ",
			[vim.diagnostic.severity.INFO] = "» ",
			[vim.diagnostic.severity.HINT] = "⚑ ",
		},
	},
})

vim.o.winborder = "rounded"

vim.api.nvim_create_autocmd("LspAttach", {
	desc = "lsp buffer-local keymaps",
	callback = function(ev)
		local buf = ev.buf
		local function map(mode, lhs, rhs, desc)
			vim.keymap.set(mode, lhs, rhs, { buffer = buf, silent = true, desc = desc })
		end

		local function pick(name, opts)
			return function() require("telescope.builtin")[name](opts or {}) end
		end

		map("n", "gd", pick("lsp_definitions"), "goto definition")
		map("n", "gr", pick("lsp_references"), "goto references")
		map("n", "gI", pick("lsp_implementations"), "goto implementation")
		map("n", "gy", pick("lsp_type_definitions"), "goto type definition")
		map("n", "gD", vim.lsp.buf.declaration, "goto declaration")
		map("n", "<leader>ss", pick("lsp_document_symbols"), "document symbols")
		map("n", "<leader>sS", pick("lsp_dynamic_workspace_symbols"), "workspace symbols")

		map("n", "K", vim.lsp.buf.hover, "hover docs")
		map({ "i", "n" }, "<C-s>", vim.lsp.buf.signature_help, "signature help")
		map("n", "<leader>cr", vim.lsp.buf.rename, "rename symbol")
		map({ "n", "x" }, "<leader>ca", vim.lsp.buf.code_action, "code action")
		map("n", "<leader>xd", vim.diagnostic.open_float, "line diagnostics")

		local client = vim.lsp.get_client_by_id(ev.data.client_id)

		if client and client.name == "clangd" then
			map("n", "<leader>ch", "<cmd>ClangdSwitchSourceHeader<cr>", "switch source/header")
		end
	end,
})
