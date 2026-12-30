_G.NVIM_START = vim.uv.hrtime() -- read by the dashboard's startup-time line

require("config.keymaps") -- sets mapleader, so it goes first
require("config.options")
require("config.autocmds")
require("config.plugins")
require("config.statusline").setup()

vim.cmd.colorscheme("734-light")
