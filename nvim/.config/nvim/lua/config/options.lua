local opt = vim.opt

opt.number = true
opt.cursorline = true
opt.signcolumn = "yes"
opt.termguicolors = true

-- let the theme color the cursor, not the terminal
local blink = "-Cursor-blinkwait700-blinkon600-blinkoff600"
opt.guicursor = {
	"n-v-c-sm:block" .. blink,
	"i-ci-ve:ver25" .. blink,
	"r-cr-o:hor20" .. blink,
}

opt.tabstop = 2
opt.shiftwidth = 2
opt.expandtab = true
vim.g.markdown_recommended_style = 0 -- no forced 4-space tabs

opt.linebreak = true
opt.virtualedit = "all" -- cursor can go past the end of a line

opt.ignorecase = true
opt.smartcase = true

opt.splitright = true
opt.splitbelow = true
opt.splitkeep = "screen"

opt.clipboard = "unnamedplus"
opt.undofile = true
opt.undolevels = 10000
opt.confirm = true
opt.autowriteall = true
opt.swapfile = false -- autosave covers it

opt.updatetime = 200 -- cursorhold delay
opt.timeoutlen = 400

opt.scrolloff = 4
opt.sidescrolloff = 8
opt.pumheight = 12
opt.list = true
opt.listchars = { tab = "  ", trail = "·", nbsp = "␣" }
opt.fillchars:append({ eob = " " })
