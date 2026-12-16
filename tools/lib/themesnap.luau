--!nocheck
-- tools/lib/themesnap.luau
-- A plain-data dump of a resolved theme: every token of the preset and the shared tables, and
-- the slab of every role, hue, rarity, the rainbow and a few literal Color3s (normal and
-- disabled), as hex strings and numbers. tools/snapshot-theme.luau writes the Toy and Glass dumps
-- to tools/lib/snapshots/theme.json; tools/check.luau compares a fresh dump against it, so a new
-- preset or a new field can never shift a Toy or Glass colour by accident.

local Snap = {}

local function c3(c)
	return string.format("#%02X%02X%02X", math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5))
end

local function plain(v)
	local t = typeof(v)
	if t == "Color3" then
		return "C3:" .. c3(v)
	elseif t == "Vector2" then
		return string.format("V2:%g,%g", v.X, v.Y)
	elseif t == "ColorSequence" then
		local out = {}
		for i, kp in v.Keypoints do
			out[i] = string.format("%.4f:%s", kp.Time, c3(kp.Value))
		end
		return "CS:" .. table.concat(out, " ")
	elseif t == "NumberSequence" then
		local out = {}
		for i, kp in v.Keypoints do
			out[i] = string.format("%.4f:%.4f", kp.Time, kp.Value)
		end
		return "NS:" .. table.concat(out, " ")
	elseif t == "Rect" then
		return string.format("R:%g,%g,%g,%g", v.Min.X, v.Min.Y, v.Max.X, v.Max.Y)
	elseif t == "number" then
		-- (6 significant digits: JSON round trips stay equal)
		return tonumber(string.format("%.6g", v))
	elseif t == "table" then
		local out = {}
		for k, x in v do
			if type(k) == "string" and string.sub(k, 1, 1) == "_" then
				continue
			end
			if type(x) == "function" then
				continue
			end
			out[tostring(k)] = plain(x)
		end
		return out
	elseif t == "string" or t == "boolean" then
		return v
	end
	return nil
end
Snap.plain = plain

-- literal colours some components pass as slab variants (the Toggle knob, the Glass ItemCell, a test colour)
Snap.LITERALS = { "#123456", "#F4F4F4", "#3B4150", "#FFFFFF", "#000000", "#777777" }

function Snap.dump(Theme, presetName, Color3)
	local theme = Theme.build(presetName)
	local slabs = {}
	local variants = { "rainbow" }
	for k in theme.baseColors do
		table.insert(variants, k)
	end
	for k in theme.hues do
		table.insert(variants, k)
	end
	for k in theme.rarity do
		table.insert(variants, k)
	end
	for _, h in Snap.LITERALS do
		table.insert(variants, Color3.fromHex(h))
	end
	for _, v in variants do
		for _, disabled in { false, true } do
			local s = theme:slab(v, disabled)
			local key = (if typeof(v) == "Color3" then "#" .. string.upper(v:ToHex()) else v) .. (if disabled then ":disabled" else "")
			slabs[key] = plain({
				base = s.base,
				outline = s.outline,
				lip = s.lip,
				rimTop = s.rimTop,
				rimBottom = s.rimBottom,
				rimTransparency = s.rimTransparency,
				fill = s.fill,
				fillRotation = s.fillRotation,
				textStroke = s.textStroke,
				rainbow = s.rainbow,
				disabled = s.disabled,
				tint = s.tint,
			})
		end
	end
	local strokes = {}
	for _, size in { 14, 21, 22, 28, 34, 38, 45, 51, 64, 75 } do
		local w, d = theme:textStroke(size)
		strokes[tostring(size)] = { w, d }
	end
	return {
		preset = plain(theme.preset),
		baseColors = plain(theme.baseColors),
		hues = plain(theme.hues),
		rarity = plain(theme.rarity),
		textStyles = plain(theme.textStyles),
		space = plain(theme.space),
		textSize = plain(theme.textSize),
		z = plain(theme.z),
		layout = plain(theme.layout),
		motion = plain(theme.motion),
		slabs = slabs,
		strokes = strokes,
	}
end

-- every value in `want` must equal the one at the same path in `got` (new keys in `got` are fine)
function Snap.compare(want, got, path, report)
	if type(want) == "table" then
		if type(got) ~= "table" then
			report(path, "missing table")
			return
		end
		for k, v in want do
			Snap.compare(v, got[k], path .. "." .. tostring(k), report)
		end
	elseif type(want) == "number" and type(got) == "number" then
		if math.abs(want - got) > 1e-4 then
			report(path, `{want} -> {got}`)
		end
	elseif want ~= got then
		report(path, `{tostring(want)} -> {tostring(got)}`)
	end
end

return Snap
