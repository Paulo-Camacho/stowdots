local M = {}

local modes = {
	n = { "normal", "MiniStatuslineModeNormal" },
	nt = { "normal", "MiniStatuslineModeOther" },
	i = { "insert", "MiniStatuslineModeInsert" },
	ic = { "insert", "MiniStatuslineModeInsert" },
	v = { "visual", "MiniStatuslineModeVisual" },
	V = { "v-line", "MiniStatuslineModeVisual" },
	["\22"] = { "v-block", "MiniStatuslineModeVisual" },
	c = { "command", "MiniStatuslineModeCommand" },
	R = { "replace", "MiniStatuslineModeReplace" },
	t = { "terminal", "MiniStatuslineModeOther" },
}

function M.mode()
	local mode = vim.api.nvim_get_mode().mode
	local m = modes[mode] or { mode, "StatusLine" }
	return ("%%#%s# %s %%*"):format(m[2], m[1])
end

function M.diagnostics()
	local n = vim.diagnostic.count(0)
	local errors, warnings = n[vim.diagnostic.severity.ERROR], n[vim.diagnostic.severity.WARN]
	if not errors and not warnings then
		return " no errors "
	end
	return (errors and "%#DiagnosticError# errors:" .. errors .. "%*" or "")
		.. (warnings and "%#DiagnosticWarn# warnings:" .. warnings .. "%*" or "")
end

function M.filepath()
	local name = vim.api.nvim_buf_get_name(0)
	if name == "" then
		return "[No Name]"
	end
	local cwd = vim.fn.getcwd()
	local rel = vim.fs.relpath(cwd, name)
	return rel and vim.fn.fnamemodify(cwd, ":t") .. "/" .. rel or vim.fn.fnamemodify(name, ":~")
end

function M.render()
	if vim.bo.filetype == "snacks_layout_box" then
		return "%#NormalFloat#%=" -- blank under the file tree
	end
	return M.mode()
		.. " "
		.. M.diagnostics()
		-- %{} keeps a literal % in filenames safe, %< truncates the path from the left
		.. " %<%{v:lua.require'config.statusline'.filepath()} %r%m"
		-- shiftwidth() falls back to tabstop
		.. "%=%{&expandtab ? 'spaces' : 'tabs'}:%{shiftwidth()}  %{&filetype}  %3l:%-2c "
end

function M.setup() vim.o.statusline = "%{%v:lua.require'config.statusline'.render()%}" end

return M
