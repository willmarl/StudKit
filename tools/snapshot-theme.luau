--!nocheck
-- tools/snapshot-theme.luau  (`lune run tools/snapshot-theme`)
-- Writes the Toy and Glass theme dumps (tools/lib/themesnap.luau) to tools/lib/snapshots/theme.json.
-- `lune run check` compares the live presets against this file. Re-run it ONLY when a Toy or
-- Glass colour or token is meant to change (and say so in the commit).
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local roblox = require("@lune/roblox")
local serde = require("@lune/serde")
local Snap = require("./lib/themesnap")

local function load(name, modules)
	local env = {
		Color3 = roblox.Color3,
		ColorSequence = roblox.ColorSequence,
		ColorSequenceKeypoint = roblox.ColorSequenceKeypoint,
		NumberSequence = roblox.NumberSequence,
		NumberSequenceKeypoint = roblox.NumberSequenceKeypoint,
		Vector2 = roblox.Vector2,
		UDim = roblox.UDim,
		UDim2 = roblox.UDim2,
		Rect = roblox.Rect,
		Font = roblox.Font,
		Enum = roblox.Enum,
		script = { Parent = modules },
		require = function(m)
			return m
		end,
	}
	local file = "src/StudKit/Core/" .. name .. ".luau"
	return luau.load(luau.compile(fs.readFile(file)), { debugName = file, environment = env })()
end

local modules = {}
modules.Color = load("Color", modules)
local Theme = load("Theme", modules)

local out = {}
for _, name in { "Toy", "Glass" } do
	out[name] = Snap.dump(Theme, name, roblox.Color3)
end
fs.writeFile("tools/lib/snapshots/theme.json", serde.encode("json", out, true) .. "\n")
print("wrote tools/lib/snapshots/theme.json")
