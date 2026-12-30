require("snacks").setup({
	bigfile = { enabled = true },
	quickfile = { enabled = true },
	indent = { enabled = true, scope = { enabled = false } },
	input = { enabled = true, icon = "" },
	notifier = {
		enabled = true,
		timeout = 3000,
		icons = { error = "", warn = "", info = "", debug = "", trace = "" },
	},
	scope = { enabled = true },
	statuscolumn = { enabled = true },
	words = { enabled = true },
	lazygit = {
		theme = {
			cherryPickedCommitFgColor = { fg = "MiniStatuslineModeNormal" },
		},
	},

	scroll = { enabled = true },
	picker = {
		enabled = false, -- telescope does the picking
		sources = {
			explorer = {
				hidden = true,
				actions = {
					toggle_sort = function(picker) require("config.explorer").toggle_sort(picker) end,
				},
				win = {
					-- keyd sends esc for j+k, so esc must not close the tree (q does)
					input = { keys = { ["<Esc>"] = "focus_list" } },
					list = {
						keys = {
							["<Esc>"] = false,
							-- space acts at once here, so leader keys don't work in the tree
							["<Space>"] = "toggle_sort",
							["<leader>/"] = false,
							-- collapse the current folder
							["-"] = "explorer_close",
							-- the root is fixed, so moving it is off
							["."] = false,
							["<BS>"] = false,
						},
					},
				},
			},
		},
	},
	explorer = { enabled = true },
	dashboard = {
		enabled = true,
		preset = {
			keys = {
				{ key = "f", desc = "Find file", action = ":lua require('telescope.builtin').find_files()" },
				{ key = "n", desc = "New file", action = ":ene | startinsert" },
				{ key = "g", desc = "Grep", action = ":lua require('telescope.builtin').live_grep()" },
				{ key = "r", desc = "Recent files", action = ":lua require('telescope.builtin').oldfiles()" },
				{ key = "e", desc = "File explorer", action = ":lua Snacks.explorer()" },
				{ key = "q", desc = "Quit", action = ":qa" },
			},
		},
		sections = {
			{ section = "header" },
			{ section = "keys", gap = 1, padding = 1 },
			-- the built-in startup section needs lazy.nvim
			function()
				local ms = (vim.uv.hrtime() - _G.NVIM_START) / 1e6
				local loaded = #vim.tbl_filter(function(plugin) return plugin.active end, vim.pack.get())
				return {
					align = "center",
					padding = 1,
					text = {
						{ ("%d plugins"):format(loaded), hl = "footer" },
						{ (" in %.0fms"):format(ms), hl = "footer" },
					},
				}
			end,
		},
	},
})

local wk = require("which-key")
wk.setup({
	preset = "helix",
	delay = 400,
	icons = { mappings = false },
})
wk.add({
	{ "<leader>b", group = "buffer" },
	{ "<leader>c", group = "code/checkmarks" },
	{ "<leader>g", group = "git" },
	{ "<leader>s", group = "search" },
	{ "<leader>u", group = "toggle ui" },
	{ "<leader>x", group = "diagnostics/quickfix" },
	{ "g", group = "goto" },
	{ "]", group = "next" },
	{ "[", group = "prev" },
})

require("gitsigns").setup({
	signs = {
		add = { text = "▎" },
		change = { text = "▎" },
		delete = { text = "▁" },
		topdelete = { text = "▔" },
		changedelete = { text = "▎" },
		untracked = { text = "▎" },
	},
	on_attach = function(buf)
		local gs = require("gitsigns")
		local function map(mode, lhs, rhs, desc) vim.keymap.set(mode, lhs, rhs, { buffer = buf, desc = desc }) end

		-- keep vim's own ]c/[c in diffs
		local function nav_hunk(direction, diff_key)
			return function()
				if vim.wo.diff then
					vim.cmd.normal({ diff_key, bang = true })
				else
					gs.nav_hunk(direction)
				end
			end
		end
		map("n", "]h", nav_hunk("next", "]c"), "next hunk")
		map("n", "[h", nav_hunk("prev", "[c"), "prev hunk")

		map({ "n", "x" }, "<leader>gs", gs.stage_hunk, "stage hunk")
		map({ "n", "x" }, "<leader>gr", gs.reset_hunk, "reset hunk")
		map("n", "<leader>gS", gs.stage_buffer, "stage buffer")
		map("n", "<leader>gR", gs.reset_buffer, "reset buffer")
		map("n", "<leader>gp", gs.preview_hunk_inline, "preview hunk")
		map("n", "<leader>gb", function() gs.blame_line({ full = true }) end, "blame line")
		map("n", "<leader>gd", gs.diffthis, "diff this")
	end,
})

require("flash").setup()

require("trouble").setup({ focus = true })

require("todo-comments").setup()

require("ts-comments").setup()

-- al/il are loops, set below
require("mini.ai").setup({
	n_lines = 500,
	mappings = { around_last = "", inside_last = "" },
})

-- gs prefix, since flash uses s
require("mini.surround").setup({
	mappings = {
		add = "gsa",
		delete = "gsd",
		find = "gsf",
		find_left = "gsF",
		highlight = "gsh",
		replace = "gsr",
		update_n_lines = "gsn",
	},
})

require("nvim-treesitter-textobjects").setup({
	select = { lookahead = true },
	move = { set_jumps = true },
})

local select = require("nvim-treesitter-textobjects.select")
local move = require("nvim-treesitter-textobjects.move")

local function sel(lhs, obj, desc)
	vim.keymap.set(
		{ "x", "o" },
		lhs,
		function() select.select_textobject(obj, "textobjects") end,
		{ desc = desc, silent = true }
	)
end

sel("af", "@function.outer", "a function")
sel("if", "@function.inner", "inner function")
sel("ac", "@class.outer", "a class")
sel("ic", "@class.inner", "inner class")
sel("al", "@loop.outer", "a loop")
sel("il", "@loop.inner", "inner loop")
sel("a/", "@comment.outer", "a comment")

-- keep vim's own ]c/[c in diffs
local function goto_map(lhs, fn, obj, desc)
	vim.keymap.set({ "n", "x", "o" }, lhs, function()
		if lhs:sub(2) == "c" and vim.wo.diff then
			vim.cmd.normal({ lhs, bang = true })
		else
			move[fn](obj, "textobjects")
		end
	end, { desc = desc, silent = true })
end

goto_map("]f", "goto_next_start", "@function.outer", "next function")
goto_map("[f", "goto_previous_start", "@function.outer", "prev function")
goto_map("]c", "goto_next_start", "@class.outer", "next class")
goto_map("[c", "goto_previous_start", "@class.outer", "prev class")
