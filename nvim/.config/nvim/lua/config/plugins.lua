-- stylua: ignore
local ts_langs = {
	"c", "cpp", "python", "html", "css", "javascript", "typescript", "tsx",
	"json", "jsonc", "jsdoc", "lua", "luadoc", "vim", "vimdoc", "markdown",
	"markdown_inline", "bash", "diff", "git_config", "gitcommit", "gitignore",
	"make", "cmake", "query", "regex", "toml", "yaml", "xml", "java",
}

-- must be registered before vim.pack.add()
vim.api.nvim_create_autocmd("PackChanged", {
	desc = "plugin build steps",
	callback = function(ev)
		local name, kind = ev.data.spec.name, ev.data.kind
		if kind == "delete" then
			return
		end
		if name == "nvim-treesitter" then
			-- not on the runtimepath yet
			vim.schedule(function() require("nvim-treesitter").install(ts_langs) end)
		elseif name == "telescope-fzf-native.nvim" then
			vim.system({ "make" }, { cwd = ev.data.path }):wait()
		end
	end,
})

vim.pack.add({
	"https://github.com/nvim-lua/plenary.nvim",
	"https://github.com/nvim-telescope/telescope.nvim",
	"https://github.com/nvim-telescope/telescope-fzf-native.nvim",
	{ src = "https://github.com/nvim-treesitter/nvim-treesitter", version = "main" },
	{ src = "https://github.com/nvim-treesitter/nvim-treesitter-textobjects", version = "main" },

	"https://github.com/neovim/nvim-lspconfig",
	"https://github.com/mason-org/mason.nvim",
	"https://github.com/mason-org/mason-lspconfig.nvim",
	"https://github.com/WhoIsSethDaniel/mason-tool-installer.nvim",

	-- v1 tags ship a prebuilt binary
	{ src = "https://github.com/Saghen/blink.cmp", version = vim.version.range("1") },
	"https://github.com/rafamadriz/friendly-snippets",

	"https://github.com/stevearc/conform.nvim",

	"https://github.com/folke/snacks.nvim",
	"https://github.com/folke/which-key.nvim",
	"https://github.com/folke/flash.nvim",
	"https://github.com/folke/trouble.nvim",
	"https://github.com/folke/todo-comments.nvim",
	"https://github.com/folke/ts-comments.nvim",
	"https://github.com/lewis6991/gitsigns.nvim",
	"https://github.com/nvim-mini/mini.ai",
	"https://github.com/nvim-mini/mini.surround",
	"https://github.com/nvim-mini/mini.pairs",

	-- 734 and 734light
	"https://github.com/734theme/734neovim",
})

vim.api.nvim_create_autocmd("FileType", {
	desc = "start treesitter highlighting when a parser exists",
	callback = function(ev)
		local lang = vim.treesitter.language.get_lang(vim.bo[ev.buf].filetype)
		if lang and pcall(vim.treesitter.start, ev.buf, lang) then
			vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
		end
	end,
})

require("config.editor")

-- draw the first screen, then load the rest
vim.api.nvim_create_autocmd("VimEnter", {
	desc = "load heavier plugins after startup",
	once = true,
	callback = function()
		vim.defer_fn(function()
			require("config.telescope")
			require("config.lsp")
			require("config.completion")
			require("config.format")
			require("config.pairs") -- wraps blink, so it goes last
		end, 10)
	end,
})
