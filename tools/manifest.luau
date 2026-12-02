--!nocheck
-- tools/manifest.luau
-- Writes build/manifest.json: every Luau module of the gallery place with its target instance
-- path. tools/studio-sync.luau (run inside Studio through the MCP execute_luau tool) reads it
-- over a local HTTP server and hot-swaps the ModuleScripts, so the gallery can be re-screenshotted
-- without rebuilding the .rbxl.
--
--   lune run tools/manifest
--   python -m http.server 8765 --bind 127.0.0.1     (in the repo root)

local fs = require("@lune/fs")
local serde = require("@lune/serde")

local roots = {
	{ dir = "src/StudKit", into = { "ReplicatedStorage", "StudKit" } },
	{ dir = "gallery/src", into = { "ReplicatedStorage", "Gallery" } },
}

local entries = {}

local function walk(dir: string, into: { string })
	for _, name in fs.readDir(dir) do
		local path = dir .. "/" .. name
		if fs.isDir(path) then
			local child = table.clone(into)
			table.insert(child, name)
			walk(path, child)
		elseif string.match(name, "%.luau$") then
			local base = string.gsub(name, "%.luau$", "")
			local class = "ModuleScript"
			if string.match(base, "%.client$") then
				class = "LocalScript"
				base = string.gsub(base, "%.client$", "")
			end
			local inst = table.clone(into)
			table.insert(inst, base)
			table.insert(entries, { file = path, path = inst, class = class })
		end
	end
end

for _, r in roots do
	walk(r.dir, r.into)
end
table.sort(entries, function(a, b)
	return a.file < b.file
end)

if not fs.isDir("build") then
	fs.writeDir("build")
end
fs.writeFile("build/manifest.json", serde.encode("json", { files = entries }, true))
print(`manifest: {#entries} modules -> build/manifest.json`)
