_G.NVIM_START = vim.uv.hrtime() -- read by the dashboard's startup-time line

require("config.keymaps") -- sets mapleader, so it goes first
require("config.options")
require("config.autocmds")
require("config.plugins")
require("config.statusline").setup()

-- dev mode: load 734 from the local repo and hot-reload on any file change.
-- NVIM_734_DEV=0 nvim falls back to the vim.pack copy.
local theme_dev = vim.fn.expand("~/Projects/734")
if vim.env.NVIM_734_DEV ~= "0" and vim.uv.fs_stat(theme_dev) then
	vim.opt.rtp:prepend(theme_dev)

	local function reload()
		local name = vim.g.colors_name
		if not name or not name:match("^734") then
			return
		end
		for mod in pairs(package.loaded) do
			if mod == "theme734" or mod:match("^theme734%.") then
				package.loaded[mod] = nil
			end
		end
		pcall(vim.cmd.colorscheme, name)
		vim.cmd("redrawstatus!")
		vim.cmd("redraw!")
	end

	-- Keep watcher handles referenced for the lifetime of the session, and watch
	-- lua/theme734 directly (fs_event without recursive misses nested edits).
	local pending = assert(vim.uv.new_timer())
	_G._theme734_dev = { timer = pending, watchers = {} }
	for _, sub in ipairs({ "colors", "lua", "lua/theme734" }) do
		local dir = theme_dev .. "/" .. sub
		if vim.uv.fs_stat(dir) then
			local watcher = assert(vim.uv.new_fs_event())
			watcher:start(dir, { recursive = true }, function()
				-- debounce: one save can fire several events
				pending:stop()
				pending:start(50, 0, vim.schedule_wrap(reload))
			end)
			table.insert(_G._theme734_dev.watchers, watcher)
		end
	end

	vim.api.nvim_create_user_command("Theme734Reload", reload, { desc = "Reload local 734 colorscheme" })
end

vim.cmd.colorscheme("734-light")
