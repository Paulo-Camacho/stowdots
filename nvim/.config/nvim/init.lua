vim.loader.enable()
_G.NVIM_START = vim.uv.hrtime() -- for the dashboard

require("config.keymaps") -- sets leader, so it goes first
require("config.options")
require("config.autocmds")
require("config.plugins")
require("config.statusline").setup()

vim.cmd.colorscheme("734")
