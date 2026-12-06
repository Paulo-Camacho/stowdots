-- blink.cmp: completion, snippets (friendly-snippets, picked up from the
-- runtimepath) and signature help. the bracket-on-accept rule is in
-- config.pairs.

-- obsidian-style: <Tab>/<S-Tab> on a markdown list item shifts the whole line
-- (<C-t>/<C-d>) wherever the cursor is. lives here because blink owns <Tab>.
-- every markdown tab starts its own undo step (<C-g>u), so `u` after a stray
-- tab (e.g. leaked from alt-tab) removes only the indent, not the sentence.
local function md_list_shift(keys)
	return function()
		if vim.bo.filetype ~= "markdown" then return end
		local line = vim.api.nvim_get_current_line()
		local is_list = line:match("^%s*[-*+]%s") or line:match("^%s*%d+[.)]%s")
		if not is_list and keys == "<C-d>" then return end -- <S-Tab> off a list does what it always did
		vim.api.nvim_feedkeys(vim.keycode("<C-g>u" .. (is_list and keys or "<Tab>")), "ni", false)
		return true
	end
end

require("blink.cmp").setup({
	-- <CR> accepts, <C-j>/<C-k> walk the menu to match the telescope bindings.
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
		-- documentation window opens on its own after a short pause
		documentation = {
			auto_show = true,
			auto_show_delay_ms = 200,
			window = { border = "rounded" },
		},
		menu = {
			border = "rounded",
			draw = {
				treesitter = { "lsp" }, -- highlight the labels like real code
				-- kind as text instead of a nerd-font kind icon
				columns = { { "label", "label_description", gap = 1 }, { "kind" } },
			},
		},
		ghost_text = { enabled = true }, -- inline preview of the selected item
		-- first item is preselected, but nothing is inserted until <CR>
		list = { selection = { preselect = true, auto_insert = false } },
	},

	signature = {
		enabled = true,
		window = { border = "rounded" },
	},
})
