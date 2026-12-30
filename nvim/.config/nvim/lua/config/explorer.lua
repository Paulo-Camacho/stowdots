-- file tree sorting: snacks only sorts by name, this adds newest first
local Tree = require("snacks.explorer.tree")
local Picker = require("snacks.picker.core.picker")

local M = {}
local newest = false

local function modified(node)
	local stat = vim.uv.fs_stat(node.path) or vim.uv.fs_lstat(node.path)
	return stat and stat.mtime.sec + stat.mtime.nsec / 1e9 or 0
end

-- the snacks version with a different sort
local walk_by_name = Tree.walk
function Tree:walk(node, fn, opts)
	if not newest then
		return walk_by_name(self, node, fn, opts)
	end

	local abort = fn(node)
	if abort ~= nil then
		return abort
	end

	local children, time = vim.tbl_values(node.children), {}
	for _, child in ipairs(children) do
		time[child] = modified(child)
	end
	table.sort(children, function(a, b)
		if time[a] ~= time[b] then
			return time[a] > time[b]
		end
		return a.name < b.name
	end)

	for i, child in ipairs(children) do
		child.last = i == #children
		if child.dir and (child.open or (opts and opts.all)) then
			abort = self:walk(child, fn, opts)
		else
			abort = fn(child)
		end
		if abort then
			return true
		end
	end
	return false
end

-- saving a file moves it to the top, so keep the cursor on its file, not its row
local find = Picker.find
local keep = setmetatable({}, { __mode = "k" })
function Picker:find(opts)
	opts = opts or {}
	local is_tree = self.opts.source == "explorer" and self.input.filter:is_empty()
	if not newest or not is_tree or opts.refresh == false then
		return find(self, opts)
	end

	local item = self:current()
	keep[self] = keep[self] or (item and item.file)
	local on_done = opts.on_done
	return find(self, {
		refresh = opts.refresh,
		on_done = function()
			if keep[self] then
				require("snacks.explorer.actions").reveal(self, keep[self])
				keep[self] = nil
			end
			if on_done then
				on_done()
			end
		end,
	})
end

function M.toggle_sort(picker)
	newest = not newest
	local item = picker:current()
	picker:find({
		on_done = function()
			if picker.closed then
				return
			end
			if newest then
				picker.list:view(1, 1) -- show the newest files
			elseif item then
				require("snacks.explorer.actions").reveal(picker, item.file)
			end
		end,
	})
	vim.notify("tree sort: " .. (newest and "newest first" or "name"))
end

return M
