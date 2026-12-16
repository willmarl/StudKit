--!nocheck
-- tools/check.luau  (run as `lune run check` from the StudKit repo root)
--
-- 1. Compiles every .luau file in the repo (syntax).
-- 2. Repo hygiene: no BOM, kit never mentions a specific game.
-- 3. Loads the pure kit modules (Color, Theme, Format, Scale) in a sandbox with Roblox
--    datatypes from @lune/roblox and unit-tests the colour derivation, theme resolution,
--    scale math and formatting.
-- 4. Tests the `add` dependency resolver on synthetic graphs and on the real kit.
-- Exits non-zero on any failure.

local fs = require("@lune/fs")
local luau = require("@lune/luau")
local process = require("@lune/process")
local roblox = require("@lune/roblox")
local Resolve = require("./lib/resolve")
local Snap = require("./lib/themesnap")
local serde = require("@lune/serde")

local failures, passes = 0, 0
local function ok(cond: boolean, name: string, detail: string?)
	if cond then
		passes += 1
	else
		failures += 1
		print("  FAIL " .. name .. (if detail then "  (" .. detail .. ")" else ""))
	end
end

--------------------------------------------------------------------------------
-- 1 + 2. compile + hygiene
--------------------------------------------------------------------------------
local FORBIDDEN = { "DigPower", "digpower", "HarvestHex", "harvesthex" } -- the kit must stay game-agnostic

local allFiles = {}
local function walk(dir: string)
	for _, name in fs.readDir(dir) do
		local path = dir .. "/" .. name
		if fs.isDir(path) then
			if name ~= "Packages" and name ~= "node_modules" and name ~= ".git" and name ~= "build" then
				walk(path)
			end
		elseif string.match(name, "%.luau$") then
			table.insert(allFiles, path)
		end
	end
end
for _, dir in { "src", "gallery", "tools", ".lune" } do
	if fs.isDir(dir) then
		walk(dir)
	end
end
table.sort(allFiles)

print(`compiling {#allFiles} files`)
for _, path in allFiles do
	local src = fs.readFile(path)
	local compiled, err = pcall(luau.compile, src, { debugName = path })
	ok(compiled, "compile " .. path, if compiled then nil else tostring(err))
	ok(string.sub(src, 1, 3) ~= "\239\187\191", "no BOM " .. path)
	if string.match(path, "^src/") then
		for _, word in FORBIDDEN do
			ok(string.find(src, word, 1, true) == nil, "game-agnostic " .. path, "mentions " .. word)
		end
	end
end

--------------------------------------------------------------------------------
-- 3. sandbox loader for kit modules (script.Parent... requires)
--------------------------------------------------------------------------------
local KIT = "src/StudKit"
local cache = {}
local loadModule

local function proxy(parts: { string })
	return setmetatable({ __parts = parts }, {
		__index = function(self, key)
			local p = table.clone(rawget(self, "__parts"))
			if key == "Parent" then
				table.remove(p)
			else
				table.insert(p, key)
			end
			return proxy(p)
		end,
	})
end

local env = {
	Color3 = roblox.Color3,
	ColorSequence = roblox.ColorSequence,
	ColorSequenceKeypoint = roblox.ColorSequenceKeypoint,
	NumberSequence = roblox.NumberSequence,
	NumberSequenceKeypoint = roblox.NumberSequenceKeypoint,
	Vector2 = roblox.Vector2,
	Vector3 = roblox.Vector3,
	UDim = roblox.UDim,
	UDim2 = roblox.UDim2,
	Font = roblox.Font,
	Rect = roblox.Rect,
	Enum = roblox.Enum,
	CFrame = roblox.CFrame,
	Instance = roblox.Instance, -- (the world components build real instances: tools/lib/worldcheck)
}

function loadModule(parts: { string })
	local path = table.concat(parts, "/")
	if cache[path] ~= nil then
		return cache[path]
	end
	local file = path .. ".luau"
	assert(fs.isFile(file), "module not found: " .. file)
	-- luau.load copies the environment's own keys, so put the globals in directly
	local moduleEnv = table.clone(env)
	moduleEnv.script = proxy(parts)
	moduleEnv.require = function(p)
		return loadModule(rawget(p, "__parts"))
	end
	local fn = luau.load(luau.compile(fs.readFile(file)), { debugName = file, environment = moduleEnv })
	local result = fn()
	cache[path] = result
	return result
end

local function kit(name: string)
	local parts = { "src", "StudKit" }
	for p in string.gmatch(name, "[^/]+") do
		table.insert(parts, p)
	end
	return loadModule(parts)
end

local Color = kit("Core/Color")
local Theme = kit("Core/Theme")
local Format = kit("Core/Format")
local Scale = kit("Core/Scale")
local Geometry = kit("Core/Geometry")
local HudLayout = kit("Core/HudLayout")

local C3 = roblox.Color3
local hex = C3.fromHex
local function chan(c)
	return math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5)
end
local function near(a, b, tol)
	local r1, g1, b1 = chan(a)
	local r2, g2, b2 = chan(b)
	return math.abs(r1 - r2) <= tol and math.abs(g1 - g2) <= tol and math.abs(b1 - b2) <= tol
end
local function dist(a, b)
	return math.sqrt((a.R - b.R) ^ 2 + (a.G - b.G) ^ 2 + (a.B - b.B) ^ 2)
end
local function hexOf(c)
	return Color.toHex(c)
end

print("testing Color")
-- Glass lip rule, measured on game 3: #D6050D x 0.565 = #790307
ok(
	near(Color.mul(hex("#D6050D"), 0.565), hex("#790307"), 1),
	"glass lip #D6050D x0.565 = #790307",
	hexOf(Color.mul(hex("#D6050D"), 0.565))
)
ok(Color.K.glassLip == 0.565, "glass lip constant is 0.565")
-- highlight = stop mixed 50% with white (game 3: #2590FF -> #92C6FF measured)
ok(
	near(Color.mix(hex("#2590FF"), C3.new(1, 1, 1), 0.5), hex("#92C6FF"), 2),
	"highlight = 50% white mix",
	hexOf(Color.mix(hex("#2590FF"), C3.new(1, 1, 1), 0.5))
)
ok(near(Color.mix(hex("#FF801C"), C3.new(1, 1, 1), 0.5), hex("#FFBF8D"), 2), "highlight orange")

for _, baseHex in { "#7FFD4A", "#FF2437", "#2BBEFF", "#FDC42F", "#D423FA", "#08F2CF", "#C3FC01" } do
	local base = hex(baseHex)
	local g = Color.deriveGlass(base)
	local r1, g1, b1 = chan(g.bottom)
	local r2, g2, b2 = chan(g.lip)
	ok(
		math.abs(r2 - r1 * 0.565) <= 1 and math.abs(g2 - g1 * 0.565) <= 1 and math.abs(b2 - b1 * 0.565) <= 1,
		"glass lip = bottom x0.565 for " .. baseHex
	)
	ok(near(g.hlTop, Color.mix(g.top, C3.new(1, 1, 1), 0.5), 1), "glass hlTop rule " .. baseHex)
	ok(g.outline == Color.K.glassOutline, "glass neutral outline " .. baseHex)

	local t = Color.deriveToy(base)
	local ho, so, vo = Color.toHSV(t.outline)
	local hb = Color.toHSV(t.bottom)
	ok(
		math.abs(vo - 0.25) < 0.01 and so > 0.99,
		"toy outline = full sat, value 0.25 " .. baseHex,
		string.format("s=%.2f v=%.2f", so, vo)
	)
	ok(math.abs(Color.hueDelta(ho, hb)) < 1, "toy outline hue = bottom hue " .. baseHex)
	local _, sr, vr = Color.toHSV(t.rim)
	ok(sr <= 0.551 and vr > 0.99, "toy rim pale tint " .. baseHex, string.format("s=%.2f v=%.2f", sr, vr))
	ok(t.lip == t.outline, "toy lip is the outline colour " .. baseHex)
	-- top leans toward the nearest secondary hue, bottom leans away
	local h = Color.toHSV(base)
	local _, dSec = Color.nearestSecondary(h)
	local hTop = Color.toHSV(t.top)
	local shiftTop = Color.hueDelta(h, hTop)
	local shiftBottom = Color.hueDelta(h, hb)
	ok(
		shiftTop * dSec >= 0,
		"toy top leans toward secondary " .. baseHex,
		string.format("%.1f vs %.1f", shiftTop, dSec)
	)
	ok(shiftBottom * dSec <= 0, "toy bottom leans away " .. baseHex)
	-- bottom is at least as saturated as the base
	local _, sBase = Color.toHSV(base)
	local _, sBottom = Color.toHSV(t.bottom)
	ok(sBottom >= sBase - 1e-6, "toy bottom more saturated " .. baseHex)
end

-- the derived Toy green lands near the measured game 4 green (top #E6FC47, bottom #18FD4A)
local green = Color.deriveToy(hex("#7FFD4A"))
ok(dist(green.top, hex("#E6FC47")) < 0.25, "toy green top ~ measured", hexOf(green.top))
ok(dist(green.bottom, hex("#18FD4A")) < 0.2, "toy green bottom ~ measured", hexOf(green.bottom))
ok(dist(green.outline, hex("#003E00")) < 0.12, "toy green outline ~ measured", hexOf(green.outline))
ok(dist(green.rim, hex("#BBFF77")) < 0.2, "toy green rim ~ measured", hexOf(green.rim))

-- greys keep zero saturation and get a value spread instead
local grey = Color.deriveToy(hex("#D6D6D6"))
local _, sg, vgTop = Color.toHSV(grey.top)
local _, _, vgBottom = Color.toHSV(grey.bottom)
ok(sg < 0.01, "grey top stays grey")
ok(vgTop > 0.95 and vgBottom < 0.72, "grey value spread", string.format("%.2f / %.2f", vgTop, vgBottom))
ok(near(grey.outline, hex("#262626"), 1), "grey outline #262626", hexOf(grey.outline))

-- disabled
local _, _, vd = Color.toHSV(Color.disabled(hex("#FFFFFF")))
ok(math.abs(vd - 0.58) < 0.01, "disabled value x0.58")
-- stripes
local light, dark = Color.stripes(hex("#00C8FF"))
ok(
	near(light, hex("#99E9FF"), 2) and near(dark, hex("#66DEFF"), 2),
	"rarity stripe pair",
	hexOf(light) .. " " .. hexOf(dark)
)
-- hue helpers
ok(Color.hueDelta(350, 10) == 20 and Color.hueDelta(10, 350) == -20, "hueDelta wraps")
local target = Color.nearestSecondary(100)
ok(target == 60, "nearest secondary of 100 is 60")
ok(#Color.sequence(Color.RAINBOW, true).Keypoints == 13, "rainbow loops with 13 stops")
do
	local cols = Color.hexList(Color.RAINBOW)
	local s0 = Color.cycleSequence(cols, 0)
	local kp = s0.Keypoints
	ok(kp[1].Time == 0 and kp[#kp].Time == 1 and #kp <= 20, "cycle sequence valid at t=0")
	ok(near(kp[1].Value, cols[1], 1), "cycle t=0 starts at the first colour")
	local half = Color.cycleSequence(cols, 0.5)
	local hk = half.Keypoints
	ok(#hk <= 20 and hk[1].Time == 0 and hk[#hk].Time == 1, "cycle sequence valid at t=0.5")
	ok(near(hk[1].Value, hk[#hk].Value, 1), "cycle wraps seamlessly (ends match)")
	ok(near(hk[1].Value, cols[7], 1), "cycle t=0.5 starts half way round", Color.toHex(hk[1].Value))
	for i = 2, #hk do
		ok(hk[i].Time > hk[i - 1].Time, "cycle keypoints ascending " .. i)
	end
end

print("testing Theme")
for _, presetName in { "Toy", "Glass", "Worn" } do
	local theme = Theme.build(presetName)
	ok(theme.name == presetName, "build " .. presetName)
	for role in Theme.baseColors do
		local s = theme:slab(role)
		ok(s ~= nil and typeof(s.fill) == "ColorSequence", presetName .. " slab " .. role)
		ok(theme:slab(role) == s, presetName .. " slab cache " .. role)
	end
	for hue in Theme.hues do
		ok(theme:slab(hue) ~= nil, presetName .. " hue slab " .. hue)
	end
	for _, r in Theme.rarityOrder do
		local info = theme:rarityInfo(r)
		ok(info.slab ~= nil and info.rank == table.find(Theme.rarityOrder, r), presetName .. " rarity " .. r)
	end
	local rb = theme:slab("rainbow")
	ok(rb.rainbow and rb.fillRotation == 0, presetName .. " rainbow slab horizontal")
	local custom = theme:slab(hex("#123456"))
	ok(custom.base == hex("#123456"), presetName .. " custom Color3 slab")
	local dis = theme:slab("success", true)
	ok(dis.disabled and dis ~= theme:slab("success"), presetName .. " disabled slab separate")
	local _, _, vRim = Color.toHSV(dis.rimTop)
	local _, _, vRimOn = Color.toHSV(theme:slab("success").rimTop)
	ok(math.abs(vRim - vRimOn * 0.58) < 0.01, presetName .. " disabled darkens the rim too")
	for _, size in { "xs", "sm", "md", "lg", "xl" } do
		local m = theme:metrics(size)
		ok(m.outline > 0 and m.radius > 0, presetName .. " metrics " .. size)
	end
	ok(theme:font() ~= nil, presetName .. " font")
end
local toy, glass = Theme.build("Toy"), Theme.build("Glass")
-- Toy: 0.08 x TextSize (3 px at 34-40, 5 at 64), never under 2; drop 0.06 x TextSize, never under 2.
-- Glass: ~0.11 x cap, drop ~0.09 x cap. Both floor strokes at minStroke screen px (2) at any scale.
local w1, d1 = toy:textStroke(40)
local w2, d2 = toy:textStroke(21)
local w3 = toy:textStroke(64)
ok(w1 == 3 and d1 == 2 and w2 == 2 and d2 == 2 and w3 == 5, "toy text stroke 0.08 x size (min 2), drop min 2", `{w1} {w2} {w3} {d1}`)
ok(toy.preset.minStroke == 2 and glass.preset.minStroke == 2, "strokes never under 2 screen px")
ok(Scale.crisp(2, 0.62, 2) * 0.62 == 2 and Scale.crisp(3, 0.62, 2) * 0.62 == 2 and Scale.crisp(4, 0.62, 2) * 0.62 == 2, "crisp floors a scaled-down stroke at 2 px")
local gw, gd = glass:textStroke(56)
ok(gw == 4 and gd == 4, "glass text stroke 0.11 cap", `{gw} {gd}`)
-- radii: Toy 14-23, Glass 4-8
ok(toy:metrics("sm").radius == 14 and toy:metrics("xl").radius == 23, "toy radii 14..23")
ok(glass:metrics("sm").radius <= 8 and glass:metrics("xl").radius <= 8, "glass radii <= 8")
-- lip only on pressables: Glass header has the measured 7 px lip, Toy header none
ok(toy.preset.window.header.lip == 0 and glass.preset.window.header.lip == 7, "header lips")
-- Glass body is 44% black
ok(math.abs(glass.preset.window.bodyTransparency - 0.56) < 1e-6, "glass body 44% black")
-- overrides deep-merge
local over = Theme.build("Toy", { baseColors = { success = hex("#00FF00") }, preset = { hoverScale = 1.2 } })
ok(
	over.baseColors.success == hex("#00FF00") and over.baseColors.danger == Theme.baseColors.danger,
	"override baseColors merge"
)
ok(over.preset.hoverScale == 1.2 and over.preset.window.header.height == 93, "override preset merge")
ok(Theme.presets.Toy.hoverScale == 1.06, "override does not mutate the preset")
ok(not pcall(Theme.build, "Nope"), "unknown preset errors")
-- a list (gradient stops) in an override replaces the default list: no stale third stop
local twoStop = Theme.build("Toy", { textStyles = { gold = { stops = { hex("#111111"), hex("#222222") } } } })
ok(#twoStop.textStyles.gold.stops == 2 and twoStop.textStyles.gold.stroke == Theme.textStyles.gold.stroke, "a stops list override replaces, the rest merges")

print("testing Toy and Glass against the snapshot (tools/lib/snapshots/theme.json)")
do
	local snap = serde.decode("json", fs.readFile("tools/lib/snapshots/theme.json"))
	for _, presetName in { "Toy", "Glass" } do
		local want = snap[presetName]
		ok(want ~= nil, `snapshot has {presetName}`)
		if want then
			local got = Snap.dump(Theme, presetName, C3)
			local diffs = {}
			Snap.compare(want, got, presetName, function(path, detail)
				table.insert(diffs, path .. " " .. detail)
			end)
			ok(#diffs == 0, `{presetName} slabs and tokens unchanged`, table.concat(diffs, "; ", 1, math.min(#diffs, 6)))
			local nSlabs = 0
			for key, slab in want.slabs do
				nSlabs += 1
				local g = got.slabs[key]
				ok(g ~= nil and g.fill == slab.fill and g.outline == slab.outline and g.lip == slab.lip and g.rimTop == slab.rimTop, `{presetName} slab {key} unchanged`)
			end
			ok(nSlabs >= 74, `{presetName} snapshot covers every role, hue, rarity (normal + disabled)`, tostring(nSlabs))
		end
	end
	-- the accent tokens keep the literals the components used to hard-code
	local old = {
		{ "chevron.top", "#FFFFFF" }, { "chevron.bottom", "#B9E4FF" }, { "chevron.outline", "#0D1032" },
		{ "price.limeIcon", "#A4FF00" }, { "price.cashIcon", "#7BEA3A" }, { "price.old", "#E8E8E8" },
		{ "price.discount", "#FF3737" }, { "price.discountStroke", "#2B0000" },
		{ "cell.top", "#FFFFFF" }, { "cell.bottom", "#F1F1F1" }, { "cell.outline", "#000000" },
		{ "cell.rimTop", "#E2E2E2" }, { "cell.rimBottom", "#C4C4C4" }, { "cell.textStroke", "#000000" },
		{ "claimed.top", "#18343B" }, { "claimed.bottom", "#032238" }, { "toastSuccessStroke", "#0B5A00" },
		{ "badge.stamp", "#FF2437" }, { "badge.stampFill", "#1A0004" }, { "slash.fill", "#FF2437" },
		{ "slash.outline", "#3E0006" }, { "knob", "#F4F4F4" },
	}
	local function at(t, path)
		for part in string.gmatch(path, "[^%.]+") do
			t = t and t[part]
		end
		return t
	end
	for _, presetName in { "Toy", "Glass" } do
		local acc = Theme.build(presetName).accents
		for _, pair in old do
			local v = at(acc, pair[1])
			ok(typeof(v) == "Color3" and near(v, hex(pair[2]), 0), `{presetName} accent {pair[1]} = {pair[2]}`, if typeof(v) == "Color3" then hexOf(v) else tostring(v))
		end
		local close = acc.closeStroke
		ok(near(close, hex(if presetName == "Glass" then "#0F1133" else "#3A0707"), 0), `{presetName} close stroke unchanged`)
		local cellVariant = acc.cell.variant
		ok(if presetName == "Glass" then (typeof(cellVariant) == "Color3" and near(cellVariant, hex("#3B4150"), 0)) else cellVariant == nil, `{presetName} plain ItemCell unchanged`)
		ok(next(Theme.build(presetName).icons) == nil, `{presetName} has no icon swaps`)
		local pr = Theme.presets[presetName]
		ok(pr.bevel == nil and pr.texture == nil and pr.frame == nil and pr.palette == nil, `{presetName} has no bevel / texture / frame / palette`)
	end
end

print("testing Worn")
do
	local worn = Theme.build("Worn")
	local pr = worn.preset
	ok(pr.recipe == "glass" and pr.bevel == "worn", "Worn = the Glass family + bevel worn")
	ok(pr.sheen == false and pr.shineAll == false and pr.window.header.shine == false, "Worn: no sheen, shine only on the CTA, no header sweep")
	ok(pr.studs.image == "none" and type(pr.texture) == "table" and pr.texture.image == "grain", "Worn: studs off, grain texture in their place")
	ok(pr.font == "rbxasset://fonts/families/Oswald.json" and pr.fontWeight == "Bold", "Worn: Oswald Bold")
	-- every token resolves: each accent leaf of the defaults is a Color3 in Worn too
	local function leaves(t, prefix, out)
		for k, v in t do
			if type(v) == "table" then
				leaves(v, prefix .. k .. ".", out)
			else
				out[prefix .. k] = v
			end
		end
		return out
	end
	local count = 0
	for path in leaves(Theme.accents, "", {}) do
		count += 1
		local v = worn.accents
		for part in string.gmatch(path, "[^%.]+") do
			v = v and v[part]
		end
		ok(typeof(v) == "Color3", "Worn accent " .. path)
	end
	ok(count >= 20 and typeof(worn.accents.cell.variant) == "Color3", "Worn sets the ItemCell cell", tostring(count))
	for _, group in { "baseColors", "hues" } do
		for k in Theme[group] do
			ok(typeof(worn[group][k]) == "Color3" and worn[group][k] ~= Theme[group][k], `Worn has its own muted {group}.{k}`)
		end
	end
	for name in Theme.textStyles do
		ok(worn.textStyles[name] ~= nil and #worn.textStyles[name].stops >= 1, "Worn text style " .. name)
	end
	-- muted: every role colour at most 0.7 saturation (the amber CTA, the one warm note, 0.8)
	for k, c in worn.baseColors do
		local _, sat = Color.toHSV(c)
		ok(sat <= (if k == "cta" then 0.8 else 0.7), "Worn " .. k .. " is muted", string.format("s=%.2f", sat))
	end
	-- the matte recipe
	for _, role in { "success", "danger", "info", "cta", "neutral" } do
		local base = worn.baseColors[role]
		local s = worn:slab(role)
		local h, sat, v = Color.toHSV(base)
		local top = s.fill.Keypoints[1].Value
		local bottom = s.fill.Keypoints[#s.fill.Keypoints].Value
		local ht, _, vt = Color.toHSV(top)
		local _, _, vb = Color.toHSV(bottom)
		local _, _, vl = Color.toHSV(s.lip)
		local _, so, vo = Color.toHSV(s.outline)
		ok(#s.fill.Keypoints == 2 and (sat < 0.15 or math.abs(Color.hueDelta(h, ht)) < 1), `Worn {role}: 2 stops, no hue shift`)
		ok(math.abs(vt - math.min(1, v * 1.14)) < 0.01 and math.abs(vb - v * 0.74) < 0.01, `Worn {role}: top x1.14, bottom x0.74`)
		ok(math.abs(vl - v * 0.42) < 0.01, `Worn {role}: lip = value x0.42`)
		ok(math.abs(vo - 0.1) < 0.01 and so <= 0.301, `Worn {role}: dark low-saturation outline`, string.format("s=%.2f v=%.2f", so, vo))
		ok(s.rimTopOnly == true and math.abs(s.rimTransparency - 0.45) < 1e-6, `Worn {role}: top-edge rim at 55%`)
		local _, _, vr = Color.toHSV(s.rimTop)
		ok(math.abs(vr - math.min(1, v * 1.5)) < 0.01, `Worn {role}: rim value x1.5`)
	end
	-- any preset can take the matte bevel (it is chosen apart from the recipe)
	local toyWorn = Theme.build("Toy", { preset = { bevel = "worn" } })
	ok(toyWorn:slab("success").rimTopOnly == true and toyWorn.preset.recipe == "toy", "bevel = worn on Toy")
	-- the kit's Worn textures have keys; a key or an id resolves, "none" doesn't
	local AssetsMod = kit("Core/Assets")
	ok(type(AssetsMod.grain) == "string" and type(AssetsMod.rivetFrame) == "string", "Assets.grain and Assets.rivetFrame exist")
	ok(AssetsMod.image("none") == nil and AssetsMod.image("rbxassetid://123") == "rbxassetid://123" and AssetsMod.image(nil) == nil, "Assets.image resolves keys and ids only")
	-- the example GameTheme builds over Worn and keeps every token
	local ex = loadModule({ "gallery", "src", "Themes", "WornWasteland" })
	local exTheme = Theme.build(ex.preset, ex.overrides)
	ok(ex.preset == "Worn" and exTheme.preset.bevel == "worn", "example GameTheme is on Worn")
	ok(exTheme.preset.frame.image == "rivetFrame" and #exTheme.preset.frame.slice == 4 and exTheme.preset.texture.image == "grain", "example frame + texture slots")
	ok(near(exTheme.baseColors.cta, hex("#E39A35"), 0) and near(exTheme.textStyles.white.stops[1], hex("#EDE3D1"), 0), "example amber CTA, bone text")
	ok(#exTheme.textStyles.gold.stops == 2, "example 2-stop gold replaces the 3 stops")
	ok(typeof(exTheme.accents.knob) == "Color3" and typeof(exTheme.accents.cell.variant) == "Color3", "example keeps Worn's accents")
end

print("testing Scale")
local V2 = roblox.Vector2
ok(Scale.compute(V2.new(1920, 1080), false) == 1, "1080p = 1")
ok(math.abs(Scale.compute(V2.new(2560, 1440), false) - 4 / 3) < 1e-9, "1440p = 1.333")
ok(Scale.compute(V2.new(3840, 2160), false) == 1.5, "4k clamps to 1.5")
ok(math.abs(Scale.compute(V2.new(844, 390), true) - 52 / 108) < 1e-9, "phone touch floor 52/108")
ok(Scale.compute(V2.new(800, 400), false) == 0.5, "desktop floor 0.5")
local s = Scale.compute(V2.new(844, 390), true)
ok(math.floor(108 * s + 0.5) == 52, "nav button >= 52 pt on phone")
ok(math.abs(Scale.crisp(3, 0.7, 1) * 0.7 - 2) < 1e-9, "crisp 3px @0.7 = 2 screen px")
ok(math.abs(Scale.crisp(3, 1.33, 1) * 1.33 - 4) < 1e-9, "crisp 3px @1.33 = 4 screen px")
ok(Scale.crisp(1, 0.4, 1) * 0.4 == 1, "crisp min 1 screen px")
-- strokeKeep: strokes keep their 1080 width when the UI scales down, and grow above 1080
ok(Scale.strokePx(3, 0.705, 2, 1) == 3 and Scale.strokePx(3, 1.33, 2, 1) == 4, "strokePx keeps 3 px at 0.705, grows at 1.33")
ok(math.abs(Scale.crisp(3, 0.705, 2, 1) * 0.705 - 3) < 1e-9, "crisp with keep: 3 screen px at 0.705")
-- whole(): UDim offsets are integers, so insets must be whole design px
for _, sc in { 0.48, 0.62, 0.705, 1, 1.33 } do
	for _, px in { 1, 2, 3, 4, 5 } do
		local w = Scale.whole(px, sc, 1, 1)
		ok(w == math.floor(w) and w >= 1, `whole({px}, {sc}) is a whole design px`, tostring(w))
	end
end
ok(Scale.device(V2.new(844, 390), true) == "phone", "device phone")
ok(Scale.device(V2.new(1180, 820), true) == "tablet", "device tablet")
ok(Scale.device(V2.new(1920, 1080), false) == "desktop", "device desktop")
local ds = Scale.designSize(V2.new(844, 390), s)
ok(math.abs(ds.Y - 810) < 1, "phone design height 810", tostring(ds.Y))
local safe = Scale.safeRect(V2.new(1920, 1080), 1, 58, { left = 44, top = 0, right = 44, bottom = 20 })
ok(safe.left == 62 and safe.top == 70 and safe.bottom == 38, "safe rect adds insets + edges")
local L = Theme.layout
ok(Scale.hitsTouchZones({ x = 10, y = 700, w = 100, h = 100 }, V2.new(1754, 810), L), "thumb zone hit")
ok(not Scale.hitsTouchZones({ x = 10, y = 200, w = 100, h = 100 }, V2.new(1754, 810), L), "nav grid clear of thumb")
ok(Scale.hitsTouchZones({ x = 1700, y = 700, w = 40, h = 40 }, V2.new(1754, 810), L), "jump zone hit")

print("testing Format")
ok(Format.short(999) == "999", "short 999")
-- the number rule: commas below 10,000, uppercase suffixes from 10,000
ok(Format.short(1500) == "1,500", "short 1,500", Format.short(1500))
ok(Format.short(2110) == "2,110", "short 2,110", Format.short(2110))
ok(Format.short(9999) == "9,999" and Format.short(1000) == "1,000", "short commas up to 9,999", Format.short(9999))
ok(Format.short(9999.6) == "10K" and Format.short(10000) == "10K", "short 10K from 10,000", Format.short(9999.6))
ok(Format.short(12500) == "12.5K", "short 12.5K", Format.short(12500))
ok(Format.short(7420000) == "7.4M", "short 7.4M (one decimal)", Format.short(7420000))
ok(Format.short(1.2e9) == "1.2B" and Format.short(3e12) == "3T" and Format.short(4.5e15) == "4.5Qd", "short B / T / Qd")
ok(Format.short(999999) == "999.9K", "short floors", Format.short(999999))
ok(Format.short(-1500) == "-1,500" and Format.short(-12500) == "-12.5K", "short negative", Format.short(-1500))
-- the one number style (docs/STYLE.md rule 8): money is whole, commas below 10,000, uppercase
-- suffixes from 10,000 with one decimal at most; a fraction only below 1,000 (multipliers)
for _, c in {
	{ 999, "999" }, { 1900, "1,900" }, { 9999, "9,999" }, { 9999.6, "10K" }, { 10000, "10K" },
	{ 12345, "12.3K" }, { 991020, "991K" }, { 999999, "999.9K" }, { 10310000, "10.3M" },
	{ 1e9, "1B" }, { 1.2e9, "1.2B" }, { 2.21, "2" }, { 382.38, "382" }, { 1110.37, "1,110" },
	{ 0.4, "0" }, { -1900, "-1,900" },
} do
	local got = Format.money(c[1])
	ok(got == c[2], `money({c[1]}) = {c[2]}`, got)
end
ok(Format.short(1.25) == "1.25", "short keeps a fraction below 1,000 (multipliers)", Format.short(1.25))
ok(Format.short(12345) == "12.3K", "short 12.3K (one decimal)", Format.short(12345))
for _, n in { 1234.5, 12500, 7.42e6, 3.3e9 } do
	local got = Format.short(n)
	ok(not string.find(got, "%d[kmbt]$"), `short({n}) has no lowercase suffix`, got)
end
ok(Format.commas(1591) == "1,591" and Format.commas(2954496) == "2,954,496" and Format.commas(12) == "12", "commas")
ok(Format.ratio(6, 10) == "6/10", "ratio")
ok(
	Format.clock(150) == "02:30" and Format.clock(62722) == "17:25:22" and Format.clock(172799) == "1d 23:59:59",
	"clock"
)

ok(
	Format.percent(70) == "70%" and Format.percent(5) == "5%" and Format.percent(0.9) == "0.9%",
	"percent",
	Format.percent(0.9)
)
ok(
	Format.percent(0.1) == "0.1%" and Format.percent(0.05) == "0.05%" and Format.percent(0.0001) == "<0.001%",
	"percent small",
	Format.percent(0.05)
)
ok(
	Format.percent(24.4) == "24%" and Format.percent(2.25) == "2.3%" or Format.percent(2.25) == "2.2%",
	"percent rounding",
	Format.percent(2.25)
)
ok(Format.percent(0) == "0%", "percent zero")

print("testing Geometry")
do
	local V3 = roblox.Vector3
	-- hex maths: toPixel / fromPixel round-trip over a big spiral, at several radii
	local roundTrip = true
	for _, h in Geometry.hexSpiral(6) do
		for _, size in { 20, 52, 77.5 } do
			local x, y = Geometry.hexToPixel(h[1], h[2], size)
			local q, r = Geometry.hexFromPixel(x, y, size)
			-- a point a little off centre still lands on the same hex
			local q2, r2 = Geometry.hexFromPixel(x + size * 0.3, y - size * 0.3, size)
			if q ~= h[1] or r ~= h[2] or q2 ~= h[1] or r2 ~= h[2] then
				roundTrip = false
			end
		end
	end
	ok(roundTrip, "hex pixel round trip (and 30% off centre)")
	-- the key never says "-0": math.round(-0.2) is -0, so the upper half of every hex in
	-- column q = 0 / row r = 0 once had no node ("1,-0" ~= "1,0") and taps there missed
	local keysOk = true
	for _, h in Geometry.hexSpiral(4) do
		local x, y = Geometry.hexToPixel(h[1], h[2], 52)
		for _, off in { { 0, -0.6 }, { 0, 0.6 }, { -0.6, 0 }, { 0.6, 0 }, { 0.35, -0.5 }, { -0.35, 0.5 } } do
			local q, r = Geometry.hexFromPixel(x + off[1] * 52 * 0.8, y + off[2] * 52 * 0.8, 52)
			if Geometry.hexKey(q, r) ~= Geometry.hexKey(h[1], h[2]) or string.find(Geometry.hexKey(q, r), "-0", 1, true) == 1 or string.find(Geometry.hexKey(q, r), ",-0", 1, true) then
				keysOk = false
			end
		end
	end
	ok(keysOk, "hex keys: every point inside a hex (60% of its inner radius) keys to it, never as -0")
	ok(Geometry.hexKey(-0, -0) == "0,0" and select(2, Geometry.hexRound(0.8, -0.2)) == 0 and 1 / select(2, Geometry.hexRound(0.8, -0.2)) > 0, "hexRound returns +0, not -0")
	-- screen -> hex through a UI scale, zoom and pan (HexMap's exact hit-test): the centre of
	-- every hex, and points 70% of the way to each of its edges, hit that hex
	local V2 = roblox.Vector2
	local hitOk, worst = true, ""
	for _, view in { { 0.7046, 1.1, V2.new(0, 0) }, { 1, 1, V2.new(37, -55) }, { 0.52, 1.7, V2.new(-120, 64) }, { 1.25, 0.4, V2.new(8, 3) } } do
		local scale, zoom, pan = view[1], view[2], view[3]
		local centre = V2.new(575, 322.5)
		for _, h in Geometry.hexSpiral(5) do
			local c = Geometry.hexScreenCentre(h[1], h[2], centre, pan, zoom, scale, 56)
			local inner = 56 * math.sqrt(3) / 2 * zoom * scale
			for k = 0, 6 do
				local a = math.rad(30 + 60 * k)
				local p = if k == 6 then c else c + V2.new(math.cos(a), math.sin(a)) * inner * 0.7
				local q, r = Geometry.hexAtPoint(p, centre, pan, zoom, scale, 56)
				if Geometry.hexKey(q, r) ~= Geometry.hexKey(h[1], h[2]) then
					hitOk = false
					worst = `{h[1]},{h[2]} at scale {scale} zoom {zoom} -> {q},{r}`
				end
			end
		end
	end
	ok(hitOk, "hexAtPoint: hex centres and points near each edge hit their own hex at any scale / zoom / pan", worst)
	-- a point 58 px (the topbar inset) below a hex's centre must NOT be read as that hex's
	-- point: the inset is never added (it once was, and the hex below got the click)
	do
		local centre = V2.new(575, 322.5)
		local c = Geometry.hexScreenCentre(1, -1, centre, V2.zero, 1.1, 0.7046, 56)
		local q, r = Geometry.hexAtPoint(c, centre, V2.zero, 1.1, 0.7046, 56)
		local q2, r2 = Geometry.hexAtPoint(c + V2.new(0, 58), centre, V2.zero, 1.1, 0.7046, 56)
		ok(Geometry.hexKey(q, r) == "1,-1" and Geometry.hexKey(q2, r2) == "1,0", "an inset-shifted point lands on the hex below (why HexMap never adds it)")
	end
	ok(#Geometry.hexSpiral(2) == 19 and #Geometry.hexSpiral(7) == 169, "hex spiral counts")
	ok(Geometry.hexDistance(0, 0, 2, -1) == 2 and Geometry.hexDistance(1, -1, -1, 1) == 2, "hex distance")
	for i, d in Geometry.hexDirections do
		ok(Geometry.hexDistance(0, 0, d[1], d[2]) == 1, "hex direction " .. i .. " is a neighbour")
	end
	local _, yN = Geometry.hexToPixel(0, -1, 52)
	ok(yN < 0, "direction 1 points up (screen y down)")
	-- zoom about a point keeps that point still
	local pan = roblox.Vector2.new(30, -12)
	local around = roblox.Vector2.new(200, 80)
	local newPan = Geometry.zoomAbout(pan, around, 1, 1.5)
	local before = (around - pan) / 1
	local after = (around - newPan) / 1.5
	ok((before - after).Magnitude < 1e-6, "zoomAbout keeps the point under the cursor")
	-- camera framing: every corner inside the view, and the box fills it
	local function framed(ext, yaw, pitch, fov, fill)
		local look = Geometry.lookDirection(yaw, pitch)
		local dist = Geometry.fitDistance(ext, look, fov, 1, fill)
		local camPos = -look * dist
		local back = -look
		local right = V3.new(0, 1, 0):Cross(back).Unit
		local up = back:Cross(right).Unit
		local t = math.tan(math.rad(fov) / 2)
		local maxShare = 0
		for _, sx in { -1, 1 } do
			for _, sy in { -1, 1 } do
				for _, sz in { -1, 1 } do
					local c = V3.new(sx * ext.X / 2, sy * ext.Y / 2, sz * ext.Z / 2) - camPos
					local depth = c:Dot(look)
					maxShare =
						math.max(maxShare, math.abs(c:Dot(right)) / (depth * t), math.abs(c:Dot(up)) / (depth * t))
				end
			end
		end
		return maxShare
	end
	for _, case in { { V3.new(4, 3, 7), 35, 18 }, { V3.new(1, 1, 1), 0, 0 }, { V3.new(10, 2, 2), 90, 30 } } do
		local share = framed(case[1], case[2], case[3], 30, 0.9)
		ok(math.abs(share - 0.9) < 0.02, "fitDistance fills 90% of the view", string.format("%.3f", share))
	end
	local front = Geometry.lookDirection(0, 0)
	ok(math.abs(front.Z - 1) < 1e-9, "yaw 0 looks at the model's front (camera on -Z)")
end

print("testing HudLayout")
do
	local V2 = roblox.Vector2
	local L = Theme.layout
	local devices = {
		{ "desktop", V2.new(1920, 1080), false },
		{ "laptop", V2.new(1366, 768), false },
		{ "phone", V2.new(844, 390), true },
		{ "tablet", V2.new(1180, 820), true },
	}
	for _, d in devices do
		local name, viewport, touch = d[1], d[2], d[3]
		local s = Scale.compute(viewport, touch)
		local design = Scale.designSize(viewport, s)
		local safe = Scale.safeRect(viewport, s, 58, nil, { left = 18, top = 12, right = 18, bottom = 18 })
		local h = HudLayout.compute(design, safe, L, s, {
			touch = touch,
			navCount = 4,
			counters = if touch then { 54, 44 } else { 66, 52 }, -- (touch: shorter rows, see HudLayout)
			sideCount = 2,
			offerCount = 2,
			rightSquares = 2,
		})
		ok(#h.nav.cells == 4 and #h.counters == 2, name .. " nav 2x2 + 2 counters")
		-- the right column: offers right-aligned, nothing overlapping another zone
		ok(#h.right.offers >= 1, name .. " right column has offers", #h.right.offers)
		local zones = HudLayout.rects(h)
		for i = 1, #zones do
			for j = i + 1, #zones do
				ok(not HudLayout.overlaps(zones[i], zones[j]), name .. ` zones {i} and {j} don't overlap`)
			end
		end
		for _, r in h.right.offers do
			ok(math.abs(r.x + r.w - (design.X - safe.right)) < 0.01, name .. " offer at the right edge")
			ok(r.y >= safe.top + (if touch then L.offers.topClearTouch else L.offers.topClear) - 0.01, name .. " offer under the top-right row")
		end
		if touch then
			ok(#h.right.squares == 0 and h.right.more ~= nil, name .. " touch: squares collapse into More")
			ok(#h.right.offers == 2, name .. " touch: both offers fit", #h.right.offers)
		else
			ok(#h.right.squares == 2 and h.right.more == nil, name .. " desktop: squares under the offers")
			ok(h.right.squares[1].y >= h.right.offers[#h.right.offers].y + L.offers.size.Y, name .. " squares below the offers")
		end
		-- the counters sit above the grid, below the top inset
		ok(h.counters[2].y + h.counters[2].h <= h.nav.rect.y, name .. " counters above the grid")
		ok(h.counters[1].y >= safe.top - 0.01, name .. " counters below the topbar", h.counters[1].y)
		-- nothing touches a screen edge
		for i, r in HudLayout.rects(h) do
			ok(
				r.x >= 8 and r.y >= 8 and r.x + r.w <= design.X - 8 and r.y + r.h <= design.Y - 8,
				name .. " rect " .. i .. " off the edges"
			)
		end
		-- equal widths: bar == row
		ok(h.bottom.bar.w == h.bottom.row.w, name .. " bar width == buy row width")
		if touch then
			for i, r in HudLayout.rects(h) do
				ok(
					not Scale.hitsTouchZones(r, design, L),
					name .. " rect " .. i .. " clear of thumbstick / jump",
					`{r.x},{r.y} {r.w}x{r.h}`
				)
			end
			ok(h.thumb ~= nil and h.jump ~= nil, name .. " reports the touch zones")
		else
			-- desktop: the side squares sit beside the stack, bottoms aligned
			local side = h.side[1]
			ok(
				side.x >= h.bottom.row.x + h.bottom.row.w
					and math.abs((side.y + side.h) - (h.bottom.row.y + h.bottom.row.h)) < 0.01,
				name .. " side squares beside the stack"
			)
		end
		ok(h.window.X <= design.X - 16 and h.window.Y <= design.Y - 16, name .. " window fits", tostring(h.window))
	end
	-- a widget reserved under the top-right row pushes the offers down (phone: fewer fit)
	do
		local vp = V2.new(844, 390)
		local s = Scale.compute(vp, true)
		local design = Scale.designSize(vp, s)
		local safe = Scale.safeRect(vp, s, 58, nil, { left = 18, top = 12, right = 18, bottom = 18 })
		local opts = { touch = true, navCount = 4, counters = { 54, 44 }, sideCount = 2, offerCount = 2, rightSquares = 2 }
		local free = HudLayout.compute(design, safe, L, s, opts)
		opts.rightTopReserve = 84
		local held = HudLayout.compute(design, safe, L, s, opts)
		ok(#held.right.offers == 1 and held.right.offers[1].y >= safe.top + L.offers.topClearTouch + 84 - 0.01, "rightTopReserve pushes the offers down")
		ok(#held.right.offers < #free.right.offers, "phone: fewer offers fit under a reserved widget", #held.right.offers)
		opts.rightTopReserve = 132
		local full = HudLayout.compute(design, safe, L, s, opts)
		ok(#full.right.offers == 0 and full.right.more ~= nil, "phone: no room, no offer (they go under More)", #full.right.offers)
		local zones = HudLayout.rects(held)
		for i = 1, #zones do
			for j = i + 1, #zones do
				ok(not HudLayout.overlaps(zones[i], zones[j]), `reserved phone zones {i} and {j} don't overlap`)
			end
		end
	end
	local a = { x = 0, y = 0, w = 10, h = 10 }
	ok(
		HudLayout.overlaps(a, { x = 5, y = 5, w = 10, h = 10 })
			and not HudLayout.overlaps(a, { x = 10, y = 0, w = 5, h = 5 }),
		"overlaps (edges don't count)"
	)
end

print("testing add resolver")
local fake = {
	["Components/Button"] = "local A = require(script.Parent.Parent.Primitives.Surface)\nlocal B = require(script.Parent.Badge)\nlocal P = require(script.Parent.Parent.Packages)",
	["Components/Badge"] = "local S = require(script.Parent.Parent.Primitives.Surface)",
	["Primitives/Surface"] = "local T = require(script.Parent.Parent.Core.Theme)\nlocal P = require(script.Parent.Parent.Packages)",
	["Core/Theme"] = "local C = require(script.Parent.Color)",
	["Core/Color"] = "return {}",
	["Core/Unused"] = "return {}",
	["Packages"] = "return {}",
	["GameTheme"] = "return {}",
	["Components/Cyc1"] = "require(script.Parent.Cyc2)",
	["Components/Cyc2"] = "require(script.Parent.Cyc1)",
	["Components/Broken"] = "require(script.Parent.Nope)",
}
local g = Resolve.graph(fake)
ok(
	table.concat(g["Components/Button"], ",") == "Components/Badge,Packages,Primitives/Surface",
	"requiresOf parses chains",
	table.concat(g["Components/Button"], ",")
)
ok(table.concat(g["Core/Theme"], ",") == "Core/Color", "requiresOf same folder")
local closure, missing = Resolve.closure(g, { "Components/Button" })
ok(
	table.concat(closure, ",")
		== "Components/Badge,Components/Button,Core/Color,Core/Theme,GameTheme,Packages,Primitives/Surface",
	"closure",
	table.concat(closure, ",")
)
ok(#missing == 0, "closure no missing")
ok(table.find(closure, "Core/Unused") == nil, "closure excludes unused")
local cyc = Resolve.closure(g, { "Components/Cyc1" })
ok(table.find(cyc, "Components/Cyc2") ~= nil, "cycles terminate")
local _, miss = Resolve.closure(g, { "Components/Broken" })
ok(miss[1] == "Components/Nope", "missing deps reported")
ok(
	Resolve.find(g, "Button") == "Components/Button"
		and Resolve.find(g, "theme") == "Core/Theme"
		and Resolve.find(g, "Nope") == nil,
	"find by short name"
)
ok(#Resolve.requiresOf("local x = require(script.Child)", "Components/A") == 0, "ignores script.Child")
-- blocks (docs/BLOCKS.md): found by short name like components, their closure crosses into
-- Components/, listed in their own section
do
	local fb = table.clone(fake)
	fb["Blocks/Shell"] = "local B = require(script.Parent.Parent.Components.Button)\nlocal T = require(script.Parent.Parent.Core.Theme)"
	local gb = Resolve.graph(fb)
	ok(Resolve.find(gb, "Shell") == "Blocks/Shell" and Resolve.find(gb, "shell") == "Blocks/Shell", "find a block by short name")
	ok(Resolve.isBlock("Blocks/Shell") and not Resolve.isBlock("Components/Button"), "isBlock")
	local cb = Resolve.closure(gb, { "Blocks/Shell" })
	ok(
		table.concat(cb, ",") == "Blocks/Shell,Components/Badge,Components/Button,Core/Color,Core/Theme,GameTheme,Packages,Primitives/Surface",
		"block closure pulls its components",
		table.concat(cb, ",")
	)
	ok(table.concat(Resolve.namesIn(gb, "Blocks"), ",") == "Shell", "namesIn Blocks")
	ok(table.find(Resolve.namesIn(gb, "Components"), "Shell") == nil, "a block is not listed as a component")
end

-- the real kit: every module's closure resolves, and components pull what they need
local realSources = {}
local function walkKit(dir, prefix)
	for _, name in fs.readDir(dir) do
		local path = dir .. "/" .. name
		if fs.isDir(path) then
			walkKit(path, prefix .. name .. "/")
		elseif string.match(name, "%.luau$") then
			realSources[prefix .. string.gsub(name, "%.luau$", "")] = fs.readFile(path)
		end
	end
end
walkKit(KIT, "")
local real = Resolve.graph(realSources)
for key in real do
	local _, m = Resolve.closure(real, { key })
	ok(#m == 0, "real closure " .. key, table.concat(m, ","))
end
local btn = Resolve.closure(real, { "Components/Button" })
for _, need in
	{
		"Primitives/Surface",
		"Primitives/Pressable",
		"Core/Provider",
		"Core/Theme",
		"Core/Color",
		"Packages",
		"GameTheme",
		"Components/PriceChip",
		"Components/Badge",
	}
do
	ok(table.find(btn, need) ~= nil, "Button pulls " .. need)
end
ok(table.find(btn, "Components/Window") == nil, "Button does not pull Window")
local hexmap = Resolve.closure(real, { "Components/HexMap" })
ok(
	table.find(hexmap, "Core/Geometry") ~= nil and table.find(hexmap, "Primitives/StrokedText") ~= nil,
	"HexMap pulls Geometry + StrokedText"
)
local odds = Resolve.closure(real, { "Components/OddsRow" })
ok(
	table.find(odds, "Components/ItemCard") ~= nil and table.find(odds, "Components/PriceChip") ~= nil,
	"OddsRow pulls ItemCard (+ PriceChip)"
)
-- the blocks (docs/BLOCKS.md): addable by name, each pulls the components it draws
ok(#Resolve.namesIn(real, "Blocks") >= 1, "the kit has blocks", table.concat(Resolve.namesIn(real, "Blocks"), ","))
for block, needs in {
	SettingsMenu = { "Components/Window", "Components/Toggle", "Components/Button", "Components/ScrollGrid", "Core/MenuLayout", "Core/Provider", "Packages", "GameTheme" },
	HudShell = { "Components/HudButton", "Components/IconButton", "Components/CurrencyCounter", "Components/Badge", "Components/Tooltip", "Core/HudLayout", "Core/MenuLayout", "Core/Provider", "Packages", "GameTheme" },
} do
	local key = Resolve.find(real, block)
	ok(key == "Blocks/" .. block, "lune run add knows block " .. block, tostring(key))
	if key then
		local closure = Resolve.closure(real, { key })
		for _, need in needs do
			ok(table.find(closure, need) ~= nil, block .. " pulls " .. need)
		end
	end
end
-- the menu components (docs/MENUS.md 4) are all addable by name, and pull what they draw with
for _, name in {
	"StatChip", "HeaderChip", "ActionBar", "SectionLabel", "EmptyState", "ComparePills", "Pill", "Chevron",
	"ItemCell", "MasterDetail", "DetailPanel", "FeaturedCard", "KeyTile", "ClaimPopup", "DayCard",
	"RewardCalendar", "SpinWheel", "BuyLadder", "ListRow", "PlayerRow", "Countdown", "TextField", "Confirm",
} do
	ok(Resolve.find(real, name) ~= nil, "lune run add knows " .. name)
end
for comp, needs in {
	["Components/Window"] = { "Components/StatChip", "Components/EmptyState", "Core/MenuLayout" },
	["Components/ComparePills"] = { "Components/Pill", "Primitives/Chevron", "Core/MenuLayout" },
	["Components/DetailPanel"] = { "Components/Confirm", "Components/Window", "Components/ActionBar", "Primitives/Inset" },
	["Components/ClaimPopup"] = { "Components/Window", "Components/ActionBar", "Components/ProgressBar" },
	["Components/RewardCalendar"] = { "Components/DayCard", "Components/Countdown" },
	["Components/FeaturedCard"] = { "Components/IconButton", "Components/Countdown", "Components/Pill" },
	["Components/SpinWheel"] = { "Core/MenuLayout", "Core/Format" },
	["Components/ScrollGrid"] = { "Components/SectionLabel", "Components/EmptyState" },
	["Components/ItemCard"] = { "Components/IconButton" },
} do
	local closure = Resolve.closure(real, { comp })
	for _, need in needs do
		ok(table.find(closure, need) ~= nil, comp .. " pulls " .. need)
	end
end
ok(table.find(Resolve.closure(real, { "Components/Countdown" }), "Components/Window") == nil, "Countdown stays small (no Window)")

local mv = Resolve.closure(real, { "Primitives/ModelView" })
ok(
	table.find(mv, "Core/Geometry") ~= nil and table.find(mv, "Components/Window") == nil,
	"ModelView pulls Geometry only"
)

print("testing MenuLayout")
do
	local ML = kit("Core/MenuLayout")
	local V2 = roblox.Vector2
	local lw = Theme.layout.window
	-- size classes (MENUS 1.14) and phones (90% x 84%)
	for name, v in { S = V2.new(720, 620), M = V2.new(850, 630), L = V2.new(1015, 770), Wide = V2.new(920, 510), Dialog = V2.new(620, 420) } do
		ok(ML.windowSize(lw, name, "desktop", V2.new(1920, 1080)) == v, "window class " .. name)
	end
	local phone = V2.new(1754, 810)
	ok(ML.windowSize(lw, "M", "phone", phone) == V2.new(1578, 680), "phone window 90% x 84%", tostring(ML.windowSize(lw, "M", "phone", phone)))
	ok(ML.windowSize(lw, "Dialog", "phone", phone) == V2.new(620, 420), "phone dialog keeps its size")
	ok(ML.windowSize(lw, V2.new(3000, 2000), "desktop", V2.new(1920, 1080)) == V2.new(1888, 1048), "window clamps to the canvas")
	ok(ML.windowSize(lw, nil) == V2.new(760, 600), "window default size")
	-- regions: line on top, footer pinned at the bottom, main between, all inside the content
	for _, presetName in { "Toy", "Glass" } do
		local win = Theme.build(presetName).preset.window
		for _, frame in { "window", "panel" } do
			local r = ML.windowRegions(V2.new(850, 630), win, { line = true, footerHeight = ML.actionBarHeight({ premium = {} }), frame = frame })
			local c = r.content
			ok(r.line.y == c.y and r.main.y > r.line.y + r.line.h - 1 and r.footer.y + r.footer.h == c.y + c.h, `{presetName} {frame} regions stack`)
			ok(r.main.y + r.main.h <= r.footer.y and r.main.h > 200, `{presetName} {frame} main above the footer`, tostring(r.main.h))
			ok(c.x >= 0 and c.x + c.w <= 850 and c.y > 0, `{presetName} {frame} content inside the window`)
		end
	end
	-- the action bar: lg 91 + caption room; + the requirement bar
	ok(ML.actionBarHeight({ actions = { {} } }) == 97 and ML.actionBarHeight({ premium = {} }) == 107, "action bar heights", tostring(ML.actionBarHeight({ premium = {} })))
	ok(ML.actionBarHeight({ premium = {}, requirement = {} }) == 107 + 74, "action bar with a requirement bar")
	local cols = ML.equalColumns(700, 2, 24)
	ok(cols[1].x == 0 and cols[2].x + cols[2].w == 700 and cols[1].w == cols[2].w, "equal columns fill the width", `{cols[1].w}`)
	-- compare: two pill columns + a gutter, symmetric, the action row lines up with them
	local cmp = ML.compare(660, 2)
	ok(cmp.left.x == 0 and cmp.right.x + cmp.right.w == 660 and cmp.left.w == cmp.right.w, "compare columns symmetric")
	ok(cmp.gutter.x == cmp.left.w and cmp.gutter.w == 660 - 2 * cmp.left.w and cmp.gutter.w >= 120, "compare gutter for the chevron", tostring(cmp.gutter.w))
	ok(math.abs(cmp.left.w / 850 - 0.31) < 0.02, "pill ~31% of an M window", tostring(cmp.left.w))
	ok(cmp.height == 52 + 2 * 76 + 18 and cmp.rowY(2) == 52 + 76 + 18, "compare height and rows")
	local span = ML.span(cmp.columns)
	ok(span.x == 0 and span.w == 660, "action row spans exactly the pill columns + gutter")
	-- grid columns: centred, cells never past the scrollbar
	local gc = ML.gridColumns(540, 120, 12, 12, 8)
	ok(#gc == 3 and gc[1].x >= 12 and gc[#gc].x + gc[#gc].w <= 540 - 12 - 8, "grid columns fit", `{#gc} {gc[1].x}`)
	ok(math.abs((gc[1].x - 12) - (540 - 12 - 8 - (gc[3].x + gc[3].w))) <= 1, "grid columns centred")
	local fit = ML.fitCell(540, 4, 12, 12, 8)
	ok(#ML.gridColumns(540, fit, 12, 12, 8) == 4, "fitCell makes exactly n columns", tostring(fit))
	-- calendar: 3 + 1 columns, the grand day spans both rows, nothing overlaps, all inside
	local days = ML.calendar(860, 360, 7, 7, 20)
	ok(days[7].h == 360 and days[7].x + days[7].w == 860 and days[7].w > days[1].w * 1.2, "grand day spans both rows", `{days[7].w} vs {days[1].w}`)
	local overlap = false
	for i = 1, 7 do
		for j = i + 1, 7 do
			local a, b = days[i], days[j]
			if a.x < b.x + b.w and b.x < a.x + a.w and a.y < b.y + b.h and b.y < a.y + a.h then
				overlap = true
			end
		end
		ok(days[i].x >= 0 and days[i].y >= 0 and days[i].x + days[i].w <= 860 and days[i].y + days[i].h <= 360, "day " .. i .. " inside")
	end
	ok(not overlap, "calendar cards never overlap")
	ok(days[1].y == days[3].y and days[4].y > days[1].y and days[4].x == days[1].x, "days fill two rows left to right")
	-- ladder: the middle rows bow out furthest, the ends sit at 0
	local lad = ML.ladderOffsets(4, 110, 360)
	ok(lad[1] == 0 and lad[4] == 0 and lad[2] > 0 and lad[2] == lad[3], "ladder bows around the wheel", table.concat(lad, ","))
	ok(ML.ladderOffsets(3, 100, 0)[2] == 0, "no radius, no bow")
	-- wheel: the painter shows every angle's own slice, at any rotation, for 2..12 slices
	local paintOk, worst = true, ""
	for n = 2, 12 do
		for _, offset in { 0, 13, 45, 90.5, 179, 181, 222.2, 359, -37, 725 } do
			local p = ML.paint(n, offset)
			for a = 0.5, 359.5, 2 do
				-- the slice that owns screen angle a: wheel angle a - offset
				local own = math.floor(((a - offset) % 360) / ML.sliceAngle(n)) + 1
				local seen = ML.paintedAt(p, a)
				if seen ~= own then
					paintOk = false
					worst = `n={n} offset={offset} angle={a}: painted {seen}, owner {own}`
				end
			end
		end
	end
	ok(paintOk, "wheel painter: every angle shows its own slice", worst)
	-- wheel labels read upright: a label at any angle, plus its upright turn, never leans past
	-- the side (|net| <= 90); the top half is untouched, the bottom half turns 180
	local uprightOk, leaning = true, ""
	for n = 2, 12 do
		for _, offset in { 0, 7, 22.5, 90, 133.3, 180, 271, 359.9, -45, 725 } do
			for i = 1, n do
				local angle = (i - 1) * ML.sliceAngle(n) + ML.sliceAngle(n) / 2 + offset
				local net = (angle + ML.uprightTurn(angle) + 180) % 360 - 180
				if math.abs(net) > 90 + 1e-3 then
					uprightOk = false
					leaning = `n={n} offset={offset} slice={i}: {net}`
				end
			end
		end
	end
	ok(uprightOk, "wheel labels read upright on every slice, at any rotation", leaning)
	ok(ML.uprightTurn(0) == 0 and ML.uprightTurn(45) == 0 and ML.uprightTurn(90) == 0 and ML.uprightTurn(180) == 180 and ML.uprightTurn(225) == 180 and ML.uprightTurn(270) == 0 and ML.uprightTurn(-170) == 180 and ML.uprightTurn(-30) == 0, "upright turn: 180 on the lower half only")
	local wheelSrc = fs.readFile("src/StudKit/Components/SpinWheel.luau")
	local _, turned = string.gsub(wheelSrc, "Rotation = upright,", "")
	ok(string.find(wheelSrc, "MenuLayout.uprightTurn(startAngle + len / 2 + off)", 1, true) ~= nil and turned == 3, "SpinWheel turns its name, picture and chance upright", turned)
	local segs = { { percent = 35 }, { percent = 1 }, { percent = 15 }, { percent = 49 } }
	ok(ML.segmentAt(4, ML.restOffset(segs)) == 2, "the rarest slice rests under the pointer")
	local landOk = true
	for target = 1, 6 do
		for _, j in { -1, -0.5, 0, 0.7, 1 } do
			local final = ML.spinTarget(6, target, 123.4, 5, j)
			if ML.segmentAt(6, final) ~= target or final < 123.4 + 5 * 360 or final > 123.4 + 6 * 360 then
				landOk = false
			end
		end
	end
	ok(landOk, "a spin lands on the server's slice after 5-6 turns, jitter inside the slice")
end

print("testing icons (no flat images: an Assets key that Core/Icons also has draws the same detailed icon)")
do
	local AssetsMod = kit("Core/Assets")
	local IconsMod = kit("Core/Icons")
	local shared = 0
	for key, id in AssetsMod do
		if type(id) == "string" and type(IconsMod[key]) == "string" then
			shared += 1
			ok(id == IconsMod[key], `Assets.{key} is the detailed Icons.{key} image`, `{id} vs {IconsMod[key]}`)
		end
	end
	ok(shared >= 7, "the seven shared keys (coin, check, lock, gift, star, trophy, plus) are checked", tostring(shared))
end

print("testing touch layout (windows, action rows, pills clear of the controls)")
require("./lib/touchcheck")(ok, kit, fs)

print("testing world components (WorldText, WorldSign, WorldPad, WorldBoard)")
require("./lib/worldcheck")(ok, kit)

print("testing components (sandboxed render)")
require("./lib/componentcheck").run(ok)

print(string.format("\n%d passed, %d failed", passes, failures))
if failures > 0 then
	process.exit(1)
end
return nil
