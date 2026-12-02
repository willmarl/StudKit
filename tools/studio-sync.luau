--!nocheck
-- tools/studio-sync.luau
-- Paste into the Roblox Studio MCP `execute_luau` tool (Edit datamodel) of the GALLERY place.
-- Pulls build/manifest.json + every module from a local HTTP server and writes their Source,
-- creating Folders/ModuleScripts as needed. Then start Play mode to see the changes.
-- Prereqs: `lune run tools/manifest` and `python -m http.server 8765 --bind 127.0.0.1`.

local BASE = "http://127.0.0.1:8765/"
local HttpService = game:GetService("HttpService")

local manifest = HttpService:JSONDecode(HttpService:GetAsync(BASE .. "build/manifest.json"))
local changed = 0
for _, entry in manifest.files do
	local parent: Instance = game:GetService(entry.path[1])
	for i = 2, #entry.path - 1 do
		local name = entry.path[i]
		local nextInst = parent:FindFirstChild(name)
		if not nextInst then
			nextInst = Instance.new("Folder")
			nextInst.Name = name
			nextInst.Parent = parent
		end
		parent = nextInst
	end
	local leaf = entry.path[#entry.path]
	local script = parent:FindFirstChild(leaf)
	if not script then
		script = Instance.new(entry.class)
		script.Name = leaf
		script.Parent = parent
	end
	local source = HttpService:GetAsync(BASE .. entry.file .. "?t=" .. os.clock(), true)
	if script.Source ~= source then
		script.Source = source
		changed += 1
	end
end
return `synced {#manifest.files} modules, {changed} changed`
