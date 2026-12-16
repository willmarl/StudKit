--!nocheck
-- tools/lib/blockcases/hudshell.luau
-- The HudShell block (docs/BLOCKS.md): it draws on dummy data, keeps live-ops out of the nav and
-- in the top-right row (live-ops, toggles, gear), passes no hotkeys, and its layout fits every
-- device (nothing overlaps, on screen, off Roblox's top-left buttons and the touch zones, tap
-- floor on touch).

local roblox = require("@lune/roblox")
local V2 = roblox.Vector2

return function(C, ok)
	local e, kit, Stub, case = C.e, C.kit, C.Stub, C.case
	local HudShell = kit("Blocks/HudShell")
	local HudButton = kit("Components/HudButton")
	local IconButton = kit("Components/IconButton")
	local CurrencyCounter = kit("Components/CurrencyCounter")
	local Provider = kit("Core/Provider")
	local Theme = kit("Core/Theme")
	local Scale = kit("Core/Scale")
	local HudLayout = kit("Core/HudLayout")
	local MenuLayout = kit("Core/MenuLayout")
	local noop = function() end

	local REAL = {
		counters = { { id = "grain", icon = "coin", value = 3380, onPlus = noop } },
		nav = {
			{ id = "barn", label = "Barn", icon = "shop", variant = "red", badge = "!", onActivated = noop },
			{ id = "hats", label = "Hats", icon = "star", variant = "purple", onActivated = noop },
			{ id = "pets", label = "Pets", icon = "pets", variant = "cyan", onActivated = noop },
			{ id = "shop", label = "Shop", icon = "gem", variant = "gold", onActivated = noop },
		},
		liveOps = {
			{ id = "daily", label = "Daily", icon = "daily", badge = true, onActivated = noop },
			{ id = "spin", label = "Spin!", icon = "spin", badge = "!", onActivated = noop },
		},
		toggles = { { id = "music", icon = "music", on = false, tooltip = "Music", onActivated = noop } },
		gear = { onActivated = noop },
	}
	local HEAVY = {
		counters = { { id = "a", icon = "coin", value = 1 }, { id = "b", icon = "gem", value = 2 } },
		nav = {},
		liveOps = {
			{ id = "daily", label = "Daily", icon = "daily", badge = true },
			{ id = "spin", label = "Spin!", icon = "spin", badge = true },
			{ id = "event", label = "Event", icon = "star", badge = true },
			{ id = "free", label = "Free", icon = "gift" },
		},
		toggles = { { id = "fwd", icon = "compass", on = true, label = "FORWARD" }, { id = "music", icon = "music", on = true } },
		gear = {},
	}
	for i = 1, 7 do
		table.insert(HEAVY.nav, { id = "n" .. i, label = "N" .. i, icon = "shop", variant = "gold" })
	end

	------------------------------------------------------------------------------
	-- renders (both presets x desktop / phone)
	------------------------------------------------------------------------------
	case("HudShell dummy (no data)", function()
		return e(HudShell.Block, {})
	end, function(t)
		for _, want in { "Foo", "Bar", "Baz", "Bar!" } do
			if not Stub.hasText(t, want) then
				return false, "missing " .. want .. " (have: " .. table.concat(Stub.texts(t), " | ") .. ")"
			end
		end
		return true
	end)
	case("HudShell real data", function()
		return e(HudShell.Block, REAL)
	end, function(t)
		for _, want in { "Barn", "Hats", "Pets", "Shop", "Daily", "Spin!" } do
			if not Stub.hasText(t, want) then
				return false, "missing " .. want
			end
		end
		if Stub.hasText(t, "Foo") then
			return false, "dummy text with real data"
		end
		return true
	end)
	case("HudShell many nav items page behind More", function()
		return e(HudShell.Block, HEAVY)
	end, function(t, _, device)
		if not Stub.hasText(t, "More") then
			return false, "no More"
		end
		local last = if device == "phone" then "N4" else "N6"
		if Stub.hasText(t, last) then
			return false, last .. " shown on page 1"
		end
		return true
	end)
	case("HudShell slots hidden", function()
		return e(HudShell.Block, { nav = REAL.nav, liveOps = REAL.liveOps, hidden = { liveOps = true, counters = true } })
	end, function(t)
		if Stub.hasText(t, "Daily") or Stub.hasText(t, "Spin!") then
			return false, "hidden live-ops drawn"
		end
		return Stub.hasText(t, "Barn") or false, "nav missing"
	end)
	case("HudShell false slots are empty", function()
		return e(HudShell.Block, { counters = false, nav = false, liveOps = false, toggles = false, gear = false })
	end, function(t)
		return #Stub.texts(t) == 0, table.concat(Stub.texts(t), " | ")
	end)

	------------------------------------------------------------------------------
	-- the element tree: live-ops in the top-right row, never the nav; the row order; no hotkeys
	------------------------------------------------------------------------------
	for _, preset in { "Toy", "Glass", "Worn" } do
		for _, device in { "desktop", "phone" } do
			Provider.ThemeContext.current = Theme.build(preset)
			Provider.ScaleContext.current = C.scaleValue(device)
			local good, tree = pcall(HudShell.Block, REAL)
			Provider.ThemeContext.current = nil
			Provider.ScaleContext.current = nil
			local tag = `HudShell ({preset}, {device})`
			ok(good, tag .. " builds", if good then nil else tostring(tree))
			if good then
				local kids = tree.props.children
				local navLabels, liveLabels, hotkeys = {}, {}, {}
				for key, el in kids do
					if el.type == HudButton then
						navLabels[el.props.label] = true
					elseif el.type == IconButton and el.props.bare then
						liveLabels[el.props.label] = el
					end
					if el.props.keyCode ~= nil or el.props.keybind ~= nil then
						table.insert(hotkeys, key)
					end
				end
				ok(not navLabels.Daily and not navLabels["Spin!"], tag .. ": Daily / Spin! not in the nav")
				ok(liveLabels.Daily ~= nil and liveLabels["Spin!"] ~= nil, tag .. ": Daily / Spin! in the top-right row")
				ok(#hotkeys == 0, tag .. ": no hotkeys on the HUD", table.concat(hotkeys, ","))
				local daily, spin = kids.Livedaily, kids.Livespin
				local music, gear = kids.Togglemusic, kids.Gear
				ok(daily and spin and music and gear, tag .. ": the row's four buttons")
				if daily and spin and music and gear then
					local x = function(el)
						return el.props.Position.X.Offset
					end
					ok(x(daily) < x(spin) and x(spin) < x(music) and x(music) < x(gear), tag .. ": order Daily, Spin!, music, gear")
					ok(daily.props.badge and daily.props.badge.kind == "dot" and daily.props.badge.text == "!", tag .. ": Daily has the red !")
					ok(spin.props.badge and spin.props.badge.text == "!", tag .. ": Spin! has the red !")
					ok(music.props.on == false and music.props.bare ~= true, tag .. ": music is a square toggle (off)")
				end
				local counter = kids.Countergrain
				ok(counter and counter.type == CurrencyCounter, tag .. ": the counter")
				if counter then
					ok((counter.props.wholeTap == true) == (device == "phone"), tag .. ": the counter is one tap target on touch")
				end
			end
		end
	end

	------------------------------------------------------------------------------
	-- layout: every device, three data sets
	------------------------------------------------------------------------------
	local L = Theme.layout
	local theme = Theme.build("Toy")
	local DEVICES = {
		{ "desktop 1920", V2.new(1920, 1080), false },
		{ "laptop 1366", V2.new(1366, 768), false },
		{ "Galaxy A06", V2.new(706, 339), true },
		{ "iPhone 7", V2.new(667, 375), true },
		{ "iPhone 14", V2.new(844, 390), true },
		{ "iPad 10th", V2.new(1180, 820), true },
	}
	local function scOf(vp, touch, topbarLeft)
		local s = Scale.compute(vp, touch)
		return {
			scale = s,
			touch = touch,
			design = Scale.designSize(vp, s),
			safe = Scale.safeRect(vp, s, 58, nil, { left = L.edge.side, top = L.edge.top, right = L.edge.side, bottom = L.edge.bottom }),
			topbarLeft = topbarLeft,
			zones = if touch then Scale.touchZones(vp, s, L) else nil,
		}
	end
	for _, d in DEVICES do
		local name, vp, touch = d[1], d[2], d[3]
		local sc = scOf(vp, touch, nil)
		for setName, props in { dummy = {}, real = REAL, heavy = HEAVY } do
			local data = HudShell.resolve(props)
			local l = HudShell.layout(sc, theme, data)
			local tag = `HudShell layout {name} {setName}`
			ok(l.fits, tag .. " fits (nothing overlaps, on screen, off the thumb zone)")
			local rects = HudShell.rects(l)
			for i = 1, #rects do
				local a = rects[i]
				ok(a.x >= 8 and a.y >= 8 and a.x + a.w <= sc.design.X - 8 and a.y + a.h <= sc.design.Y - 8, tag .. ` rect {i} off the edges`, `{a.x},{a.y} {a.w}x{a.h}`)
				for j = i + 1, #rects do
					ok(not HudLayout.overlaps(a, rects[j]), tag .. ` rects {i} and {j} don't overlap`)
				end
			end
			-- the row: right-aligned, live-ops then toggles then the gear, one line
			local row = {}
			for _, r in l.liveOps do
				table.insert(row, r)
			end
			for _, r in l.toggles do
				table.insert(row, r)
			end
			if l.gear then
				table.insert(row, l.gear)
			end
			ok(#row == #data.liveOps + #data.toggles + (if data.gear then 1 else 0), tag .. " row has every button")
			for i = 2, #row do
				ok(row[i].x >= row[i - 1].x + row[i - 1].w, tag .. ` row order {i}`)
				ok(row[i].y == row[1].y, tag .. " row on one line")
			end
			if l.gear then
				ok(math.abs(l.gear.x + l.gear.w - (sc.design.X - sc.safe.right)) < 0.01, tag .. " gear at the right edge")
			end
			-- Roblox's top bar: the row sits in the band only right of Roblox's buttons
			if l.rowInBar then
				ok((l.row.y == L.edge.top or l.row.y == L.edge.top + HudShell.BADGE_ROOM) and l.row.x >= HudShell.topbarLeft(sc) + HudShell.TOPBAR_GAP, tag .. " row in the band, right of Roblox's buttons")
			else
				ok(l.row.y >= sc.safe.top - 0.01, tag .. " row under the band")
			end
			if not l.countersInBar then
				for _, r in l.counters do
					ok(r.y >= sc.safe.top - 0.01, tag .. " counters under the band")
				end
			end
			-- live-ops are bigger than the toggles (the reference corner), the tested sizes on desktop
			if not touch then
				for _, r in l.liveOps do
					ok(r.w == HudShell.LIVE, tag .. " live-ops 84")
				end
				for _, r in l.toggles do
					ok(r.w == HudShell.TOGGLE, tag .. " toggles 66")
				end
			end
			if touch then
				local tap = MenuLayout.minTap(sc.scale)
				for i, r in row do
					ok(r.w >= tap and r.h >= tap, tag .. ` corner button {i} >= the tap floor ({tap})`, tostring(r.w))
					ok(r.w * sc.scale >= 36 - 1e-6, tag .. ` corner button {i} >= 36 screen px`)
				end
				for i, r in rects do
					ok(not Scale.hitsTouchZones(r, sc.design, L, sc.scale), tag .. ` rect {i} clear of thumbstick / jump`, `{r.x},{r.y} {r.w}x{r.h}`)
					for zname, z in sc.zones do
						ok(not HudLayout.overlaps(r, z), tag .. ` rect {i} clear of the resting {zname}`)
					end
				end
				ok(#l.nav.cells <= HudShell.NAV_MAX_TOUCH, tag .. " touch: 2 x 2 at most")
			else
				ok(#l.nav.cells <= HudShell.NAV_MAX, tag .. " desktop: 2 x 3 at most")
			end
			if #data.nav > (if touch then HudShell.NAV_MAX_TOUCH else HudShell.NAV_MAX) then
				ok(l.nav.slots[#l.nav.slots] == "more" and l.nav.pages >= 2, tag .. " the last cell is More")
			end
		end
		-- Roblox's buttons reach the row (a wide top-left bar): the row drops under the band
		local wide = scOf(vp, touch, sc.design.X - 200)
		local l = HudShell.layout(wide, theme, HudShell.resolve(REAL))
		ok(not l.rowInBar and l.row.y >= wide.safe.top - 0.01, `HudShell {name}: a wide Roblox top bar pushes the row under it`)
	end
	-- the A06 numbers (a small Android phone): the row's buttons are 75 design px
	do
		local sc = scOf(V2.new(706, 339), true, nil)
		local l = HudShell.layout(sc, theme, HudShell.resolve(REAL))
		ok(MenuLayout.minTap(sc.scale) == 75 and l.gear.w == 75 and l.toggles[1].w == 75 and l.liveOps[1].w == 84, "HudShell A06: gear / toggle 75, live-ops 84", `{l.gear.w} {l.toggles[1].w} {l.liveOps[1].w}`)
	end
	-- the pure helpers
	ok(HudShell.badgeOf(true).kind == "dot" and HudShell.badgeOf("!").text == "!" and HudShell.badgeOf(3).text == "3" and HudShell.badgeOf(nil) == nil, "HudShell.badgeOf")
	local r = HudShell.resolve({ liveOps = { { id = "a", hidden = true }, { id = "b" } }, gear = false })
	ok(#r.liveOps == 1 and r.gear == nil and #r.nav == #HudShell.DUMMY.nav and r.dummy.nav and not r.dummy.liveOps, "HudShell.resolve: hidden entries, false slots, dummies")
	-- review fixes: gear = true is a default gear, gear.hidden leaves it out, the "!" badge clears the top edge
	ok(type(HudShell.resolve({ gear = true }).gear) == "table", "HudShell.resolve: gear = true -> a gear")
	ok(HudShell.resolve({ gear = { hidden = true, onActivated = function() end } }).gear == nil, "HudShell.resolve: gear.hidden leaves it out")
	for _, d in { { "A06", V2.new(706, 339), true }, { "iPhone 14", V2.new(844, 390), true }, { "desktop", V2.new(1920, 1080), false } } do
		local sc = scOf(d[2], d[3], nil)
		local l = HudShell.layout(sc, theme, HudShell.resolve({}))
		local live = l.liveOps[1]
		local badgeTop = live.y + 2 - math.floor(live.w * 0.32) / 2
		ok(badgeTop >= 8, `HudShell {d[1]}: the live-ops "!" badge keeps off the top edge`, tostring(badgeTop))
	end

	------------------------------------------------------------------------------
	-- nav labels never touch (STYLE 5): each label's width leaves room for its drawn outline,
	-- LABEL_SPACE and a hovered neighbour (the button a window was opened from stays hovered); a
	-- label shrinks to fit, never under the 11 px screen floor or half its size
	------------------------------------------------------------------------------
	local World = kit("Core/World")
	local H = HudShell
	local A, B = { x = 0, y = 0, w = 108, h = 108 }, { x = 122, y = 0, w = 108, h = 108 }
	ok(H.labelOverhang({ A }, 1) == H.LABEL_OVERHANG and H.LABEL_OVERHANG == 0.36, "HudShell.labelOverhang: no neighbour = HudButton's default 0.36")
	ok(math.abs(H.labelOverhang({ A, B }, 1) - 14 / 108) < 1e-6, "HudShell.labelOverhang: boxes only, a 14 px gap on a 108 cell = 14/108")
	ok(H.labelOverhang({ A, { x = 0, y = 122, w = 108, h = 108 } }, 1) == H.LABEL_OVERHANG, "HudShell.labelOverhang: a cell in another row is no neighbour")
	ok(
		math.abs(H.labelOverhang({ A, B }, 1, { hover = 1.06, stroke = 3 }) - (14 - 6 - H.LABEL_SPACE - 0.03 * 108) / (108 * 1.03)) < 1e-6,
		"HudShell.labelOverhang with room: both strokes, LABEL_SPACE and a 6% hover fit in the gap"
	)
	ok(H.labelOverhang({ A, { x = 108, y = 0, w = 108, h = 108 } }, 1, { hover = 1.1, stroke = 20 }) == H.LABEL_MIN, "HudShell.labelOverhang: no gap left, never under LABEL_MIN")
	ok(H.labelOverhang({ B, A }, 1, { hover = 1.06, stroke = 3 }) == H.labelOverhang({ A, B }, 1, { hover = 1.06, stroke = 3 }), "HudShell.labelOverhang: the same room from either side")
	ok(H.labelSize(108) == 31 and H.labelSize(52) == 20, "HudShell.labelSize = HudButton's label (0.29 x w, >= 20)", `{H.labelSize(108)} {H.labelSize(52)}`)
	do
		local good, why = true, ""
		for _, size in { 20, 24, 31, 40 } do
			for _, s in { 0.3, 0.42, 0.5, 0.75, 1, 1.4 } do
				local m = H.labelFitMin(size, s)
				-- (down to the 11 px floor and never under half; never shrinking at all when even the
				-- full size is at the floor; the fitted floor never rounds under 11 px)
				local inRange = m >= 0.5 - 1e-9 and m <= 1 + 1e-9
				local atFloor = m >= 1 - 1e-9 or m <= 0.5 + 1e-9 or math.abs(size * m * s - MenuLayout.MIN_TEXT_PX) < 1e-3
				local holds = m >= 1 - 1e-9 or math.floor(size * m * s) >= MenuLayout.MIN_TEXT_PX
				if not (inRange and atFloor and holds) then
					good, why = false, `size {size} scale {s}: {m}`
				end
			end
		end
		ok(good, "HudShell.labelFitMin: 0.5..1, at the 11 px screen floor (never rounding under it) or half", why)
	end
	for _, preset in { "Toy", "Glass", "Worn" } do
		local th = Theme.build(preset)
		local plain = H.labelRoom(th, 108)
		ok(plain.hover == th.preset.hoverScale and plain.stroke == th:textStroke(31), `HudShell.labelRoom ({preset}): the preset's hover, the label's stroke`)
		-- a phone: strokes keep their screen px, so the drawn stroke is wider in design px
		local phone = scOf(V2.new(844, 390), true, nil)
		local keep = th.preset.strokeKeepTouch or th.preset.strokeKeep
		local drawn = Scale.crisp(th:textStroke(31), phone.scale, th.preset.minStroke or 1, keep)
		local r = H.labelRoom(th, 108, phone)
		ok(math.abs(r.stroke - math.max(th:textStroke(31), drawn)) < 1e-9 and r.stroke >= plain.stroke, `HudShell.labelRoom ({preset}, phone): the drawn stroke`, `{r.stroke} vs {drawn}`)
	end
	ok(theme.preset.hoverScale == 1.06, "Toy hovers 6% (the room labelRoom leaves)")

	-- every device x data set x preset: no two labels touch, strokes and a hovered neighbour
	-- included, and every label fits above its floor. World.textWidth runs ~5% short of Studio's
	-- TextBounds on the heavy font: FONT_MARGIN.
	local FONT_MARGIN = 1.08
	local LONG = { counters = REAL.counters, nav = {}, liveOps = REAL.liveOps, toggles = REAL.toggles, gear = REAL.gear }
	for i, label in { "Build-Off", "Wardrobe", "Upgrades", "Rebirths", "Workshop", "Inventory", "Trophies", "Missions" } do
		table.insert(LONG.nav, { id = "l" .. i, label = label, icon = "shop", variant = "gold" })
	end
	local function extent(a, s)
		local half = a.half * s + a.stroke
		return { x = a.cx - half, y = a.y, w = 2 * half, h = a.h }
	end
	for _, preset in { "Toy", "Glass", "Worn" } do
		local th = Theme.build(preset)
		local hover = th.preset.hoverScale or 1
		for _, d in DEVICES do
			local name, vp, touch = d[1], d[2], d[3]
			local sc = scOf(vp, touch, nil)
			for setName, props in { dummy = {}, real = REAL, heavy = HEAVY, long = LONG } do
				local data = H.resolve(props)
				local l = H.layout(sc, th, data)
				local labels, low, clash, clashHover = {}, {}, {}, {}
				for i, r in l.nav.cells do
					local slot = l.nav.slots[i]
					local label = if slot == "more" then "More" else (data.nav[slot] and data.nav[slot].label)
					if label then
						local room = H.labelRoom(th, r.w, sc)
						local w = r.w * (1 + H.labelOverhang(l.nav.cells, i, room))
						local size = H.labelSize(r.w)
						local need = World.textWidth(label, size) * FONT_MARGIN
						local fit = math.min(1, w / need)
						table.insert(labels, { cx = r.x + r.w / 2, y = r.y, h = r.h, half = math.min(w, need * fit) / 2, stroke = room.stroke, label = label })
						local floor = H.labelFitMin(size, sc.scale)
						if fit < floor then
							table.insert(low, `{label} {string.format("%.2f < %.2f", fit, floor)}`)
						end
					end
				end
				for a = 1, #labels do
					for b = a + 1, #labels do
						local P, Q = labels[a], labels[b]
						if HudLayout.overlaps(extent(P, 1), extent(Q, 1)) then
							table.insert(clash, `{P.label} / {Q.label}`)
						end
						-- (touch has no hover: Pressable skips the hover scale for touch input)
						local hv = if touch then 1 else hover
						if HudLayout.overlaps(extent(P, hv), extent(Q, 1)) or HudLayout.overlaps(extent(P, 1), extent(Q, hv)) then
							table.insert(clashHover, `{P.label} / {Q.label}`)
						end
					end
				end
				local tag = `HudShell nav labels {preset} {name} {setName}`
				ok(#clash == 0, tag .. ": no label runs into a neighbour's, strokes included", table.concat(clash, ", "))
				ok(#clashHover == 0, tag .. ": nor with a neighbour hovered", table.concat(clashHover, ", "))
				ok(#low == 0, tag .. ": every label fits above its floor", table.concat(low, ", "))
			end
		end
	end

	-- the element tree: every nav button (items and More) gets the room and the floor
	for _, preset in { "Toy", "Glass", "Worn" } do
		for _, device in { "desktop", "phone" } do
			local th = Theme.build(preset)
			local sc = C.scaleValue(device)
			Provider.ThemeContext.current = th
			Provider.ScaleContext.current = sc
			local good, tree = pcall(HudShell.Block, LONG)
			Provider.ThemeContext.current = nil
			Provider.ScaleContext.current = nil
			local tag = `HudShell nav label props ({preset}, {device})`
			ok(good, tag .. " builds", if good then nil else tostring(tree))
			if good then
				local l = H.layout(sc, th, H.resolve(LONG))
				local n, bad = 0, {}
				for key, el in tree.props.children do
					if el.type == HudButton then
						n += 1
						local pos = el.props.Position
						for i, r in l.nav.cells do
							if r.x == pos.X.Offset and r.y == pos.Y.Offset then
								local ov = H.labelOverhang(l.nav.cells, i, H.labelRoom(th, r.w, sc))
								local fm = H.labelFitMin(H.labelSize(r.w), sc.scale)
								if el.props.labelOverhang ~= ov or el.props.labelFitMin ~= fm then
									table.insert(bad, `{key} {el.props.labelOverhang}/{ov} {el.props.labelFitMin}/{fm}`)
								end
							end
						end
					end
				end
				ok(n == #l.nav.cells and #bad == 0, tag .. ": labelOverhang + labelFitMin on every nav button (More too)", `{n} buttons; ` .. table.concat(bad, ", "))
				ok(l.nav.slots[#l.nav.slots] == "more", tag .. ": the long set pages behind More")
			end
		end
	end
end
