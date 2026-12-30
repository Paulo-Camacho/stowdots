vim.g.autoformat = false

local conform = require("conform")

conform.setup({
	formatters_by_ft = {
		c = { "clang_format" },
		cpp = { "clang_format" },
		lua = { "stylua" },
		python = { "ruff_format" },
		sh = { "shfmt" },
		bash = { "shfmt" },
		javascript = { "prettier" },
		typescript = { "prettier" },
		javascriptreact = { "prettier" },
		typescriptreact = { "prettier" },
		json = { "prettier" },
		jsonc = { "prettier" },
		css = { "prettier" },
		html = { "prettier" },
		yaml = { "prettier" },
		markdown = { "prettier" },
	},

	-- nil skips formatting
	format_on_save = function(buf)
		if not vim.g.autoformat or vim.b[buf].autoformat == false then
			return nil
		end
		return { timeout_ms = 1000, lsp_format = "fallback" }
	end,

	formatters = {
		-- 4-space indents for c and shell
		clang_format = {
			prepend_args = { "--style={BasedOnStyle: llvm, IndentWidth: 4}" },
		},
		shfmt = {
			prepend_args = { "-i", "4" },
		},
	},
})

-- works on a range too
vim.api.nvim_create_user_command("Format", function(args)
	local range = nil
	if args.count ~= -1 then
		local end_line = vim.api.nvim_buf_get_lines(0, args.line2 - 1, args.line2, true)[1]
		range = {
			start = { args.line1, 0 },
			["end"] = { args.line2, end_line:len() },
		}
	end
	conform.format({ async = true, lsp_format = "fallback", range = range })
end, { range = true, desc = "format buffer or range" })
