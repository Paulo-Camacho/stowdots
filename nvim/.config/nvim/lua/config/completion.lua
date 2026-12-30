-- tab and shift-tab indent the whole markdown list item
-- <C-g>u gives each tab its own undo step
local function md_list_shift(keys)
	return function()
		if vim.bo.filetype ~= "markdown" then
			return
		end
		local line = vim.api.nvim_get_current_line()
		local is_list = line:match("^%s*[-*+]%s") or line:match("^%s*%d+[.)]%s")
		if not is_list and keys == "<C-d>" then
			return
		end
		vim.api.nvim_feedkeys(vim.keycode("<C-g>u" .. (is_list and keys or "<Tab>")), "ni", false)
		return true
	end
end

require("blink.cmp").setup({
	keymap = {
		preset = "enter",
		["<C-j>"] = { "select_next", "fallback" },
		["<C-k>"] = { "select_prev", "fallback" },
		["<C-space>"] = { "show", "show_documentation", "hide_documentation" },
		["<C-e>"] = { "hide", "fallback" },
		["<Tab>"] = { "snippet_forward", md_list_shift("<C-t>"), "fallback" },
		["<S-Tab>"] = { "snippet_backward", md_list_shift("<C-d>"), "fallback" },
	},

	completion = {
		documentation = {
			auto_show = true,
			auto_show_delay_ms = 200,
		},
		menu = {
			draw = {
				treesitter = { "lsp" },
				columns = { { "label", "label_description", gap = 1 }, { "kind" } },
			},
		},
		ghost_text = { enabled = true },
		list = { selection = { auto_insert = false } },
	},

	signature = { enabled = true },
})
