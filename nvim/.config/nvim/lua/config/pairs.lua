-- only add a closer before whitespace, punctuation or end of line
local close_before = "[%s;:.,=%)%]%}>]"

local function pair_spec(pair, before)
	local is_quote = pair:sub(1, 1) == pair:sub(2, 2)
	return {
		action = is_quote and "closeopen" or "open",
		pair = pair,
		neigh_pattern = (before or "[^\\]") .. close_before,
		register = { cr = not is_quote },
	}
end

require("mini.pairs").setup({
	mappings = {
		["("] = pair_spec("()"),
		["["] = pair_spec("[]"),
		["{"] = pair_spec("{}"),
		['"'] = pair_spec('""'),
		["'"] = pair_spec("''", "[^%a\\]"), -- not after a letter: don't, it's
		["`"] = pair_spec("``"),
	},
})

vim.api.nvim_create_autocmd("FileType", {
	pattern = "markdown",
	desc = "no auto-paired quotes in prose",
	callback = function(args)
		for _, quote in ipairs({ '"', "'" }) do
			vim.keymap.set("i", quote, quote, { buffer = args.buf })
		end
	end,
})

-- same rule for blink's completions: no () in front of a word
-- wraps a blink internal, so fail loudly if it moves
local brackets = require("blink.cmp.completion.brackets")
local kinds = require("blink.cmp.types").CompletionItemKind
local add_brackets = assert(brackets.add_brackets, "blink.cmp: brackets.add_brackets moved")

---@diagnostic disable-next-line: duplicate-set-field
brackets.add_brackets = function(ctx, filetype, item)
	local text_edit = item.textEdit
	local col = text_edit.range["end"].character + 1
	local next_char = vim.api.nvim_get_current_line():sub(col, col)
	-- blink skips past an existing opener itself
	if next_char == "" or next_char == "(" or next_char:match(close_before) then
		return add_brackets(ctx, filetype, item)
	end

	-- call snippet from the server: keep just the name
	local is_callable = item.kind == kinds.Function or item.kind == kinds.Method
	local name = is_callable and text_edit.newText:match("^([^%(%s]+)%(")
	if name then
		text_edit.newText = name
		item.insertTextFormat = vim.lsp.protocol.InsertTextFormat.PlainText
	end
	return "skipped", text_edit, 0
end
