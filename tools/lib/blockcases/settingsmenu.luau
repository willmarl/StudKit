--!nocheck
-- tools/lib/blockcases/settingsmenu.luau
-- The SettingsMenu block (src/StudKit/Blocks/SettingsMenu): it renders with no data (Foo / Bar /
-- Baz) and with a game's rows, in both presets on desktop and phone; its palette cycles; its
-- geometry keeps the phone floors and scrolls instead of squashing rows on the Galaxy A06.

local roblox = require("@lune/roblox")
local V2 = roblox.Vector2

return function(C, ok)
	local e, kit, Stub, case = C.e, C.kit, C.Stub, C.case
	local has = Stub.hasText
	local function all(tree, texts)
		for _, t in texts do
			if not has(tree, t) then
				return false, "missing text " .. t .. " (have: " .. table.concat(Stub.texts(tree), " | ") .. ")"
			end
		end
		return true
	end
	local noop = function() end

	local SettingsMenu = kit("Blocks/SettingsMenu")
	local Theme = kit("Core/Theme")
	local Scale = kit("Core/Scale")
	local MenuLayout = kit("Core/MenuLayout")

	ok(type(SettingsMenu.Block) == "function", "SettingsMenu.Block is a function component")

	case("SettingsMenu dummy (no data)", function()
		return e(SettingsMenu.Block, {})
	end, function(t)
		return all(t, {
			"Settings",
			"Foo",
			"Fizzes the foo",
			"Bar",
			"Bars the bar",
			"Baz",
			"Bazzes the baz",
			"ON",
			"OFF",
			"Low",
			"High",
		})
	end)

	local hub = {
		{ id = "music", icon = "music", title = "Music", sub = "The background tracks", on = true, onChange = noop },
		{
			id = "sfx",
			icon = "sfx",
			title = "Sound effects",
			sub = "Hits, pickups, buttons",
			on = false,
			onChange = noop,
		},
		{
			id = "board",
			icon = "leaderboard",
			title = "Top Spenders board",
			sub = "Show me on it",
			on = true,
			onChange = noop,
		},
	}
	case("SettingsMenu game rows", function()
		return e(SettingsMenu.Block, { rows = hub, onClose = noop })
	end, function(t)
		local good, detail = all(t, {
			"Music",
			"The background tracks",
			"Sound effects",
			"Hits, pickups, buttons",
			"Top Spenders board",
			"Show me on it",
			"ON",
			"OFF",
		})
		if not good then
			return good, detail
		end
		-- (a toggle row draws no other words: no "Low" / "High" from the dummy)
		if has(t, "Foo") or has(t, "Low") then
			return false, "dummy rows leaked into a game's rows"
		end
		return true
	end)

	case("SettingsMenu choice + action kinds", function()
		return e(SettingsMenu.Block, {
			title = "Options",
			rows = {
				{
					id = "q",
					kind = "choice",
					icon = "star",
					title = "Quality",
					sub = "Effects",
					options = {
						{ id = "low", label = "Low" },
						{ id = "mid", label = "Mid" },
						{ id = "high", label = "High" },
					},
					value = "mid",
					onChange = noop,
				},
				{
					id = "c",
					kind = "choice",
					icon = "compass",
					title = "Camera",
					sub = "Follow",
					options = { "Free", "Lock" },
					value = "Free",
					onChange = noop,
				},
				{
					id = "r",
					kind = "action",
					icon = "lock",
					title = "Reset",
					sub = "Start over",
					action = { text = "Reset!", variant = "danger", onActivated = noop },
				},
			},
		})
	end, function(t)
		return all(
			t,
			{ "Options", "Quality", "Low", "Mid", "High", "Camera", "Free", "Lock", "Reset", "Start over", "Reset!" }
		)
	end)

	-- a 5-option choice: renders every label, one label size for every segment (the chosen one too)
	local FIVE = { "Off", "Low", "Medium", "High", "Ultra" }
	local function fiveRow(value)
		return {
			id = "q",
			kind = "choice",
			icon = "star",
			title = "Quality",
			sub = "Effects and shadows",
			options = FIVE,
			value = value or "Medium",
			onChange = noop,
		}
	end
	case("SettingsMenu 5-option choice", function()
		return e(SettingsMenu.Block, { rows = { fiveRow(), hub[1] } })
	end, function(t)
		local good, detail = all(t, FIVE)
		if not good then
			return good, detail
		end
		local sizes = {}
		for _, label in FIVE do
			local n = Stub.find(t, function(node)
				return node.type == "TextLabel" and node.props.Text == label
			end)
			sizes[label] = n and n.props.TextSize
		end
		for _, label in FIVE do
			if sizes[label] ~= sizes.Medium then
				return false, `segment {label} TextSize {sizes[label]} ~= chosen {sizes.Medium}`
			end
		end
		return true
	end)

	-- the dark well: under a control that clashes with its row's hue, nowhere else
	local function wells(t)
		return Stub.count(t, function(n)
			return n.type == "Frame"
				and n.props.BackgroundTransparency == 0.45
				and n.props.BackgroundColor3 == roblox.Color3.new(0, 0, 0)
		end)
	end
	case("SettingsMenu well on a clashing row", function()
		return e(SettingsMenu.Block, {
			rows = {
				{ id = "a", title = "Green", sub = "Toggle", hue = "green", on = true, onChange = noop },
				{
					id = "b",
					title = "Blue",
					sub = "Info",
					hue = "blue",
					kind = "action",
					action = { text = "Go", onActivated = noop },
				},
				{ id = "c", title = "Purple", sub = "Toggle", hue = "purple", on = true, onChange = noop },
			},
		})
	end, function(t)
		local n = wells(t)
		return n == 2, `wells: {n} (want 2: the green toggle and the blue info button)`
	end)

	-- the palette: cycles, neighbours differ, a given hue wins and its neighbours skip it
	local P = SettingsMenu.PALETTE
	ok(#P >= 4, "SettingsMenu palette has 4+ hues", tostring(#P))
	local cycles, neighbours = true, true
	for i = 1, 3 * #P do
		if SettingsMenu.hueFor(i) ~= P[(i - 1) % #P + 1] then
			cycles = false
		end
		if SettingsMenu.hueFor(i) == SettingsMenu.hueFor(i + 1) then
			neighbours = false
		end
	end
	ok(cycles, "SettingsMenu.hueFor cycles the palette")
	ok(neighbours, "SettingsMenu.hueFor: neighbours never share a hue")
	ok(SettingsMenu.hueFor(2, { hue = "red" }) == "red", "SettingsMenu.hueFor: a row's own hue wins")
	local hs = SettingsMenu.hues({ { hue = "blue" }, {}, {}, { hue = "gold" }, {} })
	ok(
		hs[1] == "blue" and hs[2] ~= "blue",
		"SettingsMenu.hues: a palette row skips the explicit hue above",
		tostring(hs[2])
	)
	ok(
		hs[3] ~= "gold" and hs[3] ~= hs[2],
		"SettingsMenu.hues: a palette row skips the explicit hue below",
		tostring(hs[3])
	)
	local allDiffer = true
	for _, list in
		{
			{ { hue = "blue" }, {}, {}, { hue = "gold" }, {} },
			{ {}, { hue = "purple" }, {} },
			{ { hue = "orange" }, { hue = "green" }, {}, {}, {}, {}, {}, {}, {}, {} },
		}
	do
		local h = SettingsMenu.hues(list)
		for i = 2, #h do
			if h[i] == h[i - 1] then
				allDiffer = false
			end
		end
	end
	ok(allDiffer, "SettingsMenu.hues: no two neighbours share a hue with explicit hues mixed in")
	ok(
		P[1] == "purple" and P[2] == "blue" and P[3] == "orange" and P[4] == "gold",
		"SettingsMenu palette starts purple, blue, red-orange, gold"
	)
	ok(#SettingsMenu.DUMMY == 3 and SettingsMenu.DUMMY[1].title == "Foo", "SettingsMenu.DUMMY is Foo / Bar / Baz")
	ok(
		SettingsMenu.keyOf(3, {}) == "#3" and SettingsMenu.keyOf(3, { id = "3" }) == "3",
		"SettingsMenu.keyOf: '#i' never collides with an id"
	)

	-- clashes: the control colours that melt into a row
	do
		local theme = Theme.build("Toy")
		local yes = {
			{ "green", "success" },
			{ "lime", "success" },
			{ "blue", "info" },
			{ "cyan", "info" },
			{ "orange", "danger" },
			{ "red", "danger" },
			{ "pink", "danger" },
			{ "grey", "neutral" },
			{ "magenta", "premium" },
		}
		local no = {
			{ "purple", "success" },
			{ "gold", "success" },
			{ "blue", "success" },
			{ "purple", "neutral" },
			{ "orange", "info" },
			{ "green", "neutral" },
		}
		for _, p in yes do
			ok(SettingsMenu.clashes(theme, p[1], p[2]), `SettingsMenu.clashes {p[1]} / {p[2]}`)
		end
		for _, p in no do
			ok(not SettingsMenu.clashes(theme, p[1], p[2]), `SettingsMenu doesn't clash {p[1]} / {p[2]}`)
		end
	end

	-- geometry on real device sizes
	local function scOf(vp, touch)
		local s = Scale.compute(vp, touch)
		return {
			scale = s,
			touch = touch,
			device = Scale.device(vp, touch),
			viewport = vp,
			design = Scale.designSize(vp, s),
			safe = Scale.safeRect(vp, s, 58, nil, { left = 18, top = 12, right = 18, bottom = 18 }),
			zones = if touch then Scale.touchZones(vp, s, Theme.layout) else nil,
		}
	end
	local devices = {
		{ name = "Galaxy A06", vp = V2.new(706, 339), touch = true },
		{ name = "iPhone 14", vp = V2.new(844, 390), touch = true },
		{ name = "desktop", vp = V2.new(1920, 1080), touch = false },
	}
	local CONTROL_VARIANTS = { "info", "danger", "success", "premium", "currency", "neutral", "dark" }
	local HUES = table.clone(P)
	for _, h in { "red", "lime", "aqua", "grey" } do
		table.insert(HUES, h)
	end
	for _, presetName in { "Toy", "Glass", "Worn" } do
		local theme = Theme.build(presetName)
		for _, d in devices do
			local sc = scOf(d.vp, d.touch)
			local tag = `SettingsMenu {presetName} {d.name}`
			for _, n in { 1, 3, 4, 6, 9 } do
				local lay = SettingsMenu.layout(sc, theme, n)
				local m = lay.metrics
				-- the window sits inside the canvas, under the topbar
				ok(
					lay.size.X <= sc.design.X - 32 and lay.size.Y <= sc.design.Y - sc.safe.top,
					`{tag} {n} rows: window fits the canvas`,
					tostring(lay.size)
				)
				if d.touch then
					local tap = MenuLayout.minTap(sc.scale)
					ok(
						m.tap >= tap and m.toggle.Y >= tap and m.toggle.X >= tap,
						`{tag}: controls >= tap floor`,
						`{m.tap} / {tap}`
					)
					ok(
						m.title * 0.7 >= MenuLayout.minText(sc.scale) and m.sub * 0.7 >= MenuLayout.minText(sc.scale),
						`{tag}: text >= floor even fitted`
					)
				end
				ok(lay.rowH >= m.tap + 2 * SettingsMenu.WELL_PAD + 8, `{tag}: a row holds its control and its well`)
				-- rows never squash: a fixed row height, the list scrolls instead
				ok(lay.rowH == SettingsMenu.metrics(sc).rowH, `{tag} {n} rows: row height fixed`)
				local listH = 2 * lay.pad + n * lay.rowH + (n - 1) * lay.gap
				ok(lay.scroll == (listH > lay.main.h + 0.5), `{tag} {n} rows: scroll iff the list overflows`)
				ok(
					lay.visibleRows >= 1 and lay.visibleRows <= n,
					`{tag} {n} rows: visible rows`,
					tostring(lay.visibleRows)
				)
			end

			-- every control kind on every hue: inside its 55% (or on its own line), the title keeps
			-- TEXT_MIN, the segment labels fit their segments, and a clashing control gets a well
			local m = SettingsMenu.metrics(sc)
			local rowW = SettingsMenu.layout(sc, theme, 3).rowW
			local ctrlMax = SettingsMenu.ctrlMax(rowW, m)
			local textX = SettingsMenu.textX(m.rowH)
			local kinds = {
				{ name = "toggle", row = { on = true } },
				{ name = "2-way", row = { kind = "choice", options = { "Low", "High" }, value = "Low" } },
				{ name = "3-way", row = { kind = "choice", options = { "Low", "Medium", "High" }, value = "Medium" } },
				{ name = "5-way", row = fiveRow() },
				{
					name = "8-way",
					row = {
						kind = "choice",
						options = { "One", "Two", "Three", "Four", "Five", "Six", "Seven", "Eight" },
						value = "Four",
					},
				},
			}
			for _, v in CONTROL_VARIANTS do
				table.insert(
					kinds,
					{ name = "action " .. v, row = { kind = "action", action = { text = "Redeem", variant = v } } }
				)
			end
			table.insert(
				kinds,
				{ name = "long action", row = { kind = "action", action = { text = "Restore every purchase now" } } }
			)
			local geometryOk, wellOk, labelOk, detail = true, true, true, nil
			for _, hue in HUES do
				for _, k in kinds do
					local plan = SettingsMenu.rowPlan(k.row, hue, m, theme, rowW)
					local wellW = if plan.well then 2 * SettingsMenu.WELL_PAD else 0
					local boxW = plan.ctrlW + wellW
					if plan.stacked then
						if boxW > rowW - 2 * SettingsMenu.EDGE or plan.height <= m.rowH then
							geometryOk, detail = false, `{k.name} on {hue}: stacked box {boxW} / row {rowW}`
						end
					else
						local textW = rowW - textX - boxW - 2 * SettingsMenu.EDGE
						if boxW > math.max(ctrlMax, m.toggle.X + wellW) or textW < SettingsMenu.TEXT_MIN then
							geometryOk, detail = false, `{k.name} on {hue}: box {boxW} > {ctrlMax} or text {textW}`
						end
					end
					-- a clashing colour always sits on the well
					local clash = false
					for _, cv in SettingsMenu.variantsOf(k.row) do
						clash = clash or SettingsMenu.clashes(theme, hue, cv)
					end
					if clash ~= plan.well then
						wellOk, detail = false, `{k.name} on {hue}: clash {clash} well {plan.well}`
					end
					if plan.choice then
						local c = plan.choice
						local widest = 0
						for _, o in k.row.options do
							widest = math.max(widest, SettingsMenu.labelW(tostring(o), c.textSize))
						end
						local room = c.segW - (if c.check then 68 else 20)
						if widest > room + 0.5 and k.name ~= "8-way" then
							labelOk, detail = false, `{k.name} on {hue}: label {math.floor(widest)} > room {room}`
						end
						if c.textSize < m.minText or c.segW < m.tap then
							labelOk, detail =
								false, `{k.name} on {hue}: text {c.textSize} / seg {c.segW} under the floors`
						end
					end
				end
			end
			ok(geometryOk, `{tag}: controls stay in their box, the title keeps its width`, detail)
			ok(wellOk, `{tag}: every clashing control sits on a well`, detail)
			ok(labelOk, `{tag}: segment labels fit, at the floors`, detail)
			-- the 5-way choice: never inline over the title
			local five = SettingsMenu.rowPlan(fiveRow(), "purple", m, theme, rowW)
			ok(
				five.choice.textSize >= m.minText,
				`{tag}: 5-way labels at the text floor`,
				tostring(five.choice.textSize)
			)
			ok(
				five.stacked or rowW - textX - five.ctrlW - 2 * SettingsMenu.EDGE >= SettingsMenu.TEXT_MIN,
				`{tag}: 5-way leaves the title its room`
			)
			local two = SettingsMenu.rowPlan(
				{ kind = "choice", options = { "Low", "High" }, value = "Low" },
				"purple",
				m,
				theme,
				rowW
			)
			ok(not two.stacked and two.choice.check, `{tag}: a 2-way choice sits inline with its check`)
			local tog = SettingsMenu.rowPlan({ on = true }, "purple", m, theme, rowW)
			ok(
				not tog.stacked and not tog.well and tog.height == m.rowH,
				`{tag}: a toggle row is one line, no well on purple`
			)
			-- a stacked row makes the list taller (and scrolls sooner), never squashes the others
			local mixed = SettingsMenu.layout(sc, theme, { {}, fiveRow(), {} })
			local plain = SettingsMenu.layout(sc, theme, 3)
			ok(
				mixed.heights[1] == m.rowH and mixed.heights[3] == m.rowH and mixed.heights[2] >= m.rowH,
				`{tag}: only the stacked row grows`
			)
			ok(mixed.size.Y >= plain.size.Y, `{tag}: the window grows with a stacked row`)

			if d.name == "Galaxy A06" then
				ok(SettingsMenu.layout(sc, theme, 6).scroll, `{tag}: 6 rows scroll`)
				ok(SettingsMenu.layout(sc, theme, 9).scroll, `{tag}: 9 rows scroll`)
				ok(not SettingsMenu.layout(sc, theme, 3).scroll, `{tag}: 3 rows fit`)
				-- the window is placed clear of the thumbstick and jump zones
				local r = MenuLayout.windowRect(theme.layout, SettingsMenu.layout(sc, theme, 6).size, sc)
				local rect =
					{ x = r.centre.X - r.size.X / 2, y = r.centre.Y - r.size.Y / 2, w = r.size.X, h = r.size.Y }
				local function hit(a, b)
					return b and a.x < b.x + b.w and b.x < a.x + a.w and a.y < b.y + b.h and b.y < a.y + a.h
				end
				ok(
					not hit(rect, sc.zones.thumb) and not hit(rect, sc.zones.jump),
					`{tag}: window clear of the controls`
				)
				ok(rect.y >= sc.safe.top, `{tag}: window under the topbar`, tostring(rect.y))
			end
			if d.name == "desktop" then
				ok(not SettingsMenu.layout(sc, theme, 3).scroll, `{tag}: 3 rows fit`)
				ok(not SettingsMenu.layout(sc, theme, 5).scroll, `{tag}: 5 rows fit`)
				ok(SettingsMenu.layout(sc, theme, 9).scroll, `{tag}: 9 rows scroll`)
				local three = SettingsMenu.layout(sc, theme, 3)
				ok(three.size.X == MenuLayout.windowSize(theme.layout.window, "M").X, `{tag}: the M class width`)
				ok(three.size.Y < SettingsMenu.layout(sc, theme, 5).size.Y, `{tag}: as tall as the rows need`)
				local given = SettingsMenu.layout(sc, theme, 3, V2.new(700, 500))
				ok(given.size == V2.new(700, 500), `{tag}: a Vector2 size is used as given`, tostring(given.size))
			end
		end
	end
end
