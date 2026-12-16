--!nocheck
-- tools/lib/touchcheck.luau
-- The touch layout rule (docs/STYLE.md "Mobile rules", docs/MENUS.md 4.7): on a phone nothing
-- overlaps. Windows and their action rows stay clear of the thumbstick and jump button at rest
-- (Scale.touchZones, MenuLayout.windowRect / clearOfZones), under the topbar and on screen; a
-- detail panel's pills shrink, shorten or drop before they reach its buttons (detailFit,
-- detailStack, pillText); a card row fits between the zones (rowFit); a toast fits its band
-- (ToastStack.fitScale); the phone floors hold: text >= 11 px, taps >= 36 px (readableColumns,
-- headerTabs, wrapText, titleMin). Pure layout math at real device sizes. Called from tools/check.luau
-- with its ok() reporter, its sandboxed `kit` loader and @lune/fs.

local roblox = require("@lune/roblox")
local V2 = roblox.Vector2

return function(ok, kit, fs)
	local Theme = kit("Core/Theme")
	local Scale = kit("Core/Scale")
	local MenuLayout = kit("Core/MenuLayout")
	local HudLayout = kit("Core/HudLayout")
	local World = kit("Core/World")
	local L = Theme.layout
	local overlaps = MenuLayout.overlaps

	-- Camera.ViewportSize in Studio's Device Simulator, landscape (the notch already taken off)
	local DEVICES = {
		{ name = "iPhone 7", vp = V2.new(667, 375), small = true },
		{ name = "Galaxy A06", vp = V2.new(706, 339), small = true },
		{ name = "Galaxy S21 Ultra", vp = V2.new(800, 360), small = true },
		{ name = "iPhone 14", vp = V2.new(844, 390), small = true },
		{ name = "iPhone 16 Pro Max", vp = V2.new(832, 440), small = true },
		{ name = "iPad 10th", vp = V2.new(1180, 820), small = false },
		{ name = "iPad Pro 13", vp = V2.new(1376, 1012), small = false },
	}

	local function scOf(dev, jump)
		local scale = Scale.compute(dev.vp, true)
		return {
			scale = scale,
			touch = true,
			device = Scale.device(dev.vp, true),
			viewport = dev.vp,
			design = Scale.designSize(dev.vp, scale),
			safe = Scale.safeRect(dev.vp, scale, 58, nil, { left = L.edge.side, top = L.edge.top, right = L.edge.side, bottom = L.edge.bottom }),
			zones = Scale.touchZones(dev.vp, scale, L, { jump = jump }),
		}
	end
	local function clearOf(r, zones)
		for _, z in zones do
			if z and overlaps(r, z) then
				return false
			end
		end
		return true
	end

	-- 1. the zones hold the controls as measured in the simulator (raw px from the corners)
	for _, dev in DEVICES do
		local sc = scOf(dev, true)
		local s, d = sc.scale, sc.design
		ok(Scale.smallTouch(dev.vp, L) == dev.small, "touch: small-controls rule " .. dev.name)
		local stick = if dev.small
			then { x = 29 / s, y = d.Y - 93 / s, w = 74 / s, h = 74 / s }
			else { x = 58 / s, y = d.Y - 186 / s, w = 148 / s, h = 148 / s }
		local jumpR = if dev.small
			then { x = d.X - 95 / s, y = d.Y - 90 / s, w = 70 / s, h = 70 / s }
			else { x = d.X - 170 / s, y = d.Y - 210 / s, w = 120 / s, h = 120 / s }
		local t, j = sc.zones.thumb, sc.zones.jump
		local function holds(z, r)
			return z ~= nil and z.x <= r.x and z.y <= r.y and z.x + z.w >= r.x + r.w and z.y + z.h >= r.y + r.h
		end
		ok(holds(t, stick), "touch: thumb zone holds the resting stick " .. dev.name)
		ok(holds(j, jumpR), "touch: jump zone holds the jump button " .. dev.name)
		ok(scOf(dev, false).zones.jump == nil, "touch: no jump zone when the game has no jump " .. dev.name)
	end
	-- hitsTouchZones with a scale converts the raw-px jump zone (a tablet gets the big one)
	do
		local vp = V2.new(1180, 820)
		local s = Scale.compute(vp, true)
		local d = Scale.designSize(vp, s)
		local edge = { x = d.X - (L.jumpZone.X - 5) / s, y = d.Y - 40, w = 2, h = 2 }
		ok(Scale.hitsTouchZones(edge, d, L, s), "touch: tablet jump zone in design px (hitsTouchZones scale)")
		local res = HudLayout.compute(d, { left = 18, top = 88, right = 18, bottom = 18 }, L, s, { touch = true })
		ok(math.abs(res.jump.w - L.jumpZone.X / s) < 0.01, "touch: HudLayout gives a tablet the large jump zone", tostring(res.jump.w))
	end

	-- 2. every window class (with and without a jump button), its action row and a bottom panel
	local win = Theme.presets.Toy.window
	for _, dev in DEVICES do
		for _, jump in { true, false } do
			local sc = scOf(dev, jump)
			local zones = { sc.zones.thumb, sc.zones.jump }
			for _, cls in { "S", "M", "L", "Wide", "Dialog", "Panel" } do
				for _, panel in { false, true } do
					local extentR = if panel then 16 + math.ceil(math.max(64, L.touch.closeMin / sc.scale)) else 0
					local placed = MenuLayout.windowRect(L, cls, sc, { extent = if panel then { right = extentR } else nil })
					local r = { x = placed.centre.X - placed.size.X / 2, y = placed.centre.Y - placed.size.Y / 2, w = placed.size.X, h = placed.size.Y }
					local tag = `{dev.name} {cls}{if panel then " panel" else ""}{if jump then "" else " (no jump)"}`
					ok(clearOf(r, zones), "touch: window clear of the controls " .. tag, `{r.x},{r.y} {r.w}x{r.h}`)
					ok(r.y >= sc.safe.top, "touch: window under the topbar " .. tag, tostring(r.y))
					ok(
						r.x >= sc.safe.left and r.x + r.w + extentR <= sc.design.X - sc.safe.right + 0.5 and r.y + r.h <= sc.design.Y - sc.safe.bottom + 0.5,
						"touch: window on screen " .. tag
					)
					local want = MenuLayout.windowSize(L.window, cls, sc.device, sc.design)
					ok(r.w <= want.X and r.h <= want.Y, "touch: window never grows " .. tag)
					ok(r.w >= math.min(560, want.X) and r.h >= math.min(380, want.Y), "touch: window still big enough " .. tag, `{r.w}x{r.h}`)
					local f = MenuLayout.windowRegions(placed.size, win, { footerHeight = MenuLayout.actionBarHeight({ size = "md" }), frame = if panel then "panel" else nil }).footer
					ok(clearOf({ x = r.x + f.x, y = r.y + f.y, w = f.w, h = f.h }, zones), "touch: action row clear " .. tag)
				end
			end
			-- a panel pinned to the bottom centre (a host / prompt panel) goes through clearOfZones
			for _, ph in { 300, 200 } do
				local want = { x = sc.design.X / 2 - 430, y = sc.design.Y - 30 - ph, w = 860, h = ph }
				local r = MenuLayout.clearOfZones(want, zones, { left = sc.safe.left, top = sc.safe.top, right = sc.design.X - sc.safe.right, bottom = sc.design.Y - sc.safe.bottom }, L.touchGap)
				ok(clearOf(r, zones) and r.w >= 700 and r.h == ph, `touch: bottom panel {ph} clear {dev.name}{if jump then "" else " (no jump)"}`, `{r.w}x{r.h} {r.mode}`)
			end
			-- a card row between the thumb zones keeps its shape
			for _, n in { 3, 4 } do
				local cell = MenuLayout.rowFit(n, V2.new(230, 290), 22, sc.design.X - 2 * (sc.zones.thumb.w + L.touchGap))
				local rowW = n * cell.X + (n - 1) * 22
				local row = { x = sc.design.X / 2 - rowW / 2, y = sc.design.Y - 100 - cell.Y, w = rowW, h = cell.Y }
				ok(not overlaps(row, sc.zones.thumb) and math.abs(cell.Y / cell.X - 290 / 230) < 0.02, `touch: {n} cards fit between the zones {dev.name}`, `{row.x} {cell.X}`)
			end
		end
	end

	-- desktop is untouched: windowRect off touch = windowSize at the old centre
	do
		local sc = { touch = false, device = "desktop", design = V2.new(1920, 1080), safe = { left = 18, top = 70, right = 18, bottom = 18 } }
		for _, cls in { "S", "M", "L", "Wide", "Dialog", "Panel" } do
			local p = MenuLayout.windowRect(L, cls, sc)
			ok(p.mode == "desktop" and p.size == MenuLayout.windowSize(L.window, cls, "desktop", sc.design) and p.centre == V2.new(960, 1080 * L.window.centerY), "touch: desktop window unchanged " .. cls)
		end
	end

	-- clearOfZones: the bigger way out wins, a clear rect stays put
	do
		local zones = { { x = 0, y = 550, w = 250, h = 230 }, { x = 1157, y = 550, w = 228, h = 230 } }
		local b = { left = 18, top = 132, right = 1367, bottom = 761 }
		local r = MenuLayout.clearOfZones({ x = 69, y = 47, w = 1247, h = 654 }, zones, b, 16)
		ok(r.mode == "between" and r.x >= 266 and r.x + r.w <= 1141, "touch: clearOfZones goes between the zones", `{r.mode} {r.x} {r.w}`)
		local fits = MenuLayout.clearOfZones({ x = 400, y = 200, w = 500, h = 300 }, zones, b, 16)
		ok(fits.mode == "fits" and fits.x == 400 and fits.w == 500, "touch: clearOfZones leaves a clear rect alone")
		local wide = MenuLayout.clearOfZones({ x = 18, y = 300, w = 1349, h = 420 }, zones, b, 16)
		ok(wide.mode == "above" and wide.y + wide.h <= 534, "touch: clearOfZones goes above when that is bigger", `{wide.mode} {wide.y + wide.h}`)
	end

	-- 3. pills shrink, shorten or drop before they reach the buttons; the first pill goes last
	local worst = math.huge
	for height = 220, 760, 10 do
		for statN = 0, 3 do
			for _, destructive in { false, true } do
				for _, twoLine in { false, true } do
					local extra = {}
					for i = 1, statN do
						extra[i] = if twoLine and i % 2 == 1 then MenuLayout.STAT_LINE else 0
					end
					local opts = { cardHeight = 196, stats = statN, statExtra = extra, actions = 1, destructive = destructive, buttonHeight = 72, gap = 10 }
					local fit = MenuLayout.detailFit(height, opts)
					local st = MenuLayout.detailStack(height, fit, opts)
					local tag = `h{height} pills{statN}{if destructive then " +delete" else ""}{if twoLine then " two-line" else ""}`
					if fit.statCount > 0 then
						local room = st.actions.y - (st.stats.y + st.stats.h)
						worst = math.min(worst, room)
						ok(room >= 10, "touch: pills end above the buttons " .. tag, tostring(room))
						ok(fit.statHeight >= MenuLayout.STAT_MIN, "touch: pills keep a readable height " .. tag, tostring(fit.statHeight))
					end
					ok(fit.statCount <= statN and fit.stats == (fit.statCount > 0), "touch: pills only drop, never grow " .. tag)
					ok(st.stats.y >= st.card.y + st.card.h and fit.card >= 0, "touch: the card never overlaps the pills " .. tag)
					if height >= 560 and not twoLine then
						ok(fit.statCount == statN and fit.statHeight == MenuLayout.STAT_HEIGHT, "touch: a tall panel keeps every pill " .. tag)
					end
				end
			end
		end
	end
	ok(worst >= 10, "touch: pill rule held at every height", tostring(worst))
	do
		local fit = MenuLayout.detailFit(300, { cardHeight = 190, stats = 2, actions = 1, buttonHeight = 72, gap = 10 })
		ok(fit.statCount >= 1, "touch: a short panel keeps its first pill", tostring(fit.statCount))
	end
	-- pill text: one line at >= 70%, else two lines in a STAT_LINE taller pill
	do
		local texts = { "Get 120K/250K coins", "Survive 10:00 (best 11:40)", "Beat 0/5 bosses", "Win a round (reach 35:00)", "Dog: +10 luck, +20% pickup", "Sword · +15% damage" }
		for _, dev in DEVICES do
			local sc = scOf(dev, true)
			local main = MenuLayout.windowRegions(MenuLayout.windowRect(L, "M", sc).size, win, {}).main
			local labelW = math.floor(main.w * 0.32 - 10) - 2 * MenuLayout.DETAIL_PAD - math.floor(math.floor(MenuLayout.STAT_HEIGHT * 1.05) * 0.75) - 8
			for _, t in texts do
				local f = MenuLayout.pillText(t, labelW)
				local fitsH = f.lines == 1 or (2 * MenuLayout.LINE_HEIGHT * f.size <= MenuLayout.STAT_HEIGHT + f.extra - 6)
				-- (two-line labels on an M window's narrow detail column land at 66-70%; a pill label is a
		-- short line, about 26 characters at most: longer goals belong in the card)
				ok(f.size >= 0.66 * MenuLayout.STAT_TEXT and fitsH and f.extra == (if f.lines == 2 then MenuLayout.STAT_LINE else 0), `touch: pill text fits "{t}" {dev.name}`, `{f.size} {f.lines}`)
			end
		end
	end

	-- 4. (a toast with maxWidth shrinks to its band: tools/lib/componentcases, which loads
	-- components with the React stub)

	-- 6. the phone floors (STYLE.md "Mobile rules"): text draws at least MIN_TEXT_PX screen px and
	-- a tap target is at least MIN_TAP_PX screen px, at every device size
	ok(MenuLayout.MIN_TEXT_PX == 11 and MenuLayout.MIN_TAP_PX == 36, "floors: 11 px text, 36 px taps")
	-- (cell names as a grid shows them: one or two words, up to about 14 characters)
	local NAMES = { "Mole", "Thunder Hammer", "Lucky Clover", "Snow Globe" }
	local LONG = { "Golden Watering Can" } -- (too long for any cell with both corners taken)
	local function readable(w, names, s)
		local size = math.max(16, math.floor(math.floor(w * 1.04) * MenuLayout.CELL_NAME))
		local worst = size
		for _, name in names or {} do
			worst = math.min(worst, MenuLayout.nameFit(name, size, MenuLayout.cellNameRoom(w)).size)
		end
		return worst * s >= MenuLayout.MIN_TEXT_PX, worst
	end
	for _, dev in DEVICES do
		local sc = scOf(dev, true)
		local s = sc.scale
		ok(MenuLayout.minText(s) * s >= MenuLayout.MIN_TEXT_PX and MenuLayout.minTap(s) * s >= MenuLayout.MIN_TAP_PX, "floors: minText / minTap in design px " .. dev.name)
		-- readableColumns: an inventory grid (the master column of an M window, and a whole L body)
		for _, cls in { "M", "L" } do
			local main = MenuLayout.windowRegions(MenuLayout.windowRect(L, cls, sc).size, win, {}).main
			for _, innerW in { math.floor(main.w * 0.68 - 12), main.w } do
				for _, maxCount in { 4, 6 } do
					for _, names in { false, NAMES, LONG } do
						local list = if names then names else nil
						local n, w = MenuLayout.readableColumns(innerW, maxCount, 10, 10, 8, s, list)
						local good, worst = readable(w, list, s)
						local tag = `{dev.name} {cls} {innerW} max {maxCount}{if names == NAMES then " names" elseif names then " long" else ""}`
						ok(n >= 2 and n <= maxCount and w == MenuLayout.fitCell(innerW, n, 10, 10, 8), "floors: readableColumns shape " .. tag, `{n} x {w}`)
						-- the most columns that stay readable: one more would not be
						if n < maxCount then
							ok(not readable(MenuLayout.fitCell(innerW, n + 1, 10, 10, 8), list, s), "floors: readableColumns takes the most readable columns " .. tag, tostring(n))
						end
						if names ~= LONG then
							ok(good, "floors: cell names at the text floor " .. tag, `{worst} x {s}`)
						end
						ok(math.floor(w * 1.04) * s >= MenuLayout.MIN_TAP_PX, "floors: a cell is a tap target " .. tag)
					end
				end
			end
		end
		-- header tabs fit between the title and the close button, at least the tap floor tall
		for _, preset in { "Toy", "Glass", "Worn" } do
			local pw = Theme.presets[preset].window
			local size = MenuLayout.windowRect(L, "M", sc).size
			local closeW = math.max(pw.close.X, L.touch.closeMin / s)
			for count = 2, 3 do
				local tab, room = MenuLayout.headerTabs(size.X, pw, "Mail", closeW, count, 8, MenuLayout.minTap(s))
				local tag = `{dev.name} {preset} x{count}`
				ok(count * tab.X + (count - 1) * 8 <= room and tab.X >= 100, "floors: header tabs fit beside the title " .. tag, `{tab.X} x {count} in {room}`)
				ok(tab.Y * s >= MenuLayout.MIN_TAP_PX and tab.Y <= pw.header.height - 12, "floors: header tabs are tap targets " .. tag, tostring(tab.Y))
			end
		end
	end
	-- desktop keeps its columns: the floor only bites on a small screen
	ok(select(1, MenuLayout.readableColumns(560, 4, 10, 10, 8, 1)) == 4 and select(1, MenuLayout.readableColumns(1000, 6, 10, 10, 8, 1)) == 6, "floors: desktop keeps its column count")
	ok(MenuLayout.minText(1) == 11 and MenuLayout.minTap(1) == 36, "floors: design px = screen px at scale 1")
	-- wrapText: at most maxLines, each line inside maxW, a long word steps the size down
	do
		local World = kit("Core/World")
		for _, case in {
			{ "Grows twice as fast while it rains outside", 24, 170, 3 },
			{ "x2 Coins", 24, 170, 3 },
			{ "Supercalifragilistic", 30, 120, 2 },
		} do
			local f = MenuLayout.wrapText(case[1], case[2], case[3], case[4])
			local inside = true
			for line in string.gmatch(f.text, "[^%c]+") do
				if World.textWidth(line, f.size) > case[3] then
					inside = false
				end
			end
			ok(f.lines <= case[4] and inside and f.size <= case[2], `floors: wrapText "{case[1]}"`, `{f.size} {f.lines}`)
		end
		ok(MenuLayout.wrapText("x2 Coins", 24, 170, 3).size == 24, "floors: a short line keeps its size")
	end
	-- the title beside the header chips keeps a margin over its estimated width (a short title
	-- had wrapped mid-word beside a wide chip): titleMin = 70% x TITLE_MARGIN
	for _, title in { "Bag", "Barn", "Shop", "Inventory" } do
		for _, size in { 43, 56 } do
			local est = World.textWidth(title, size)
			ok(MenuLayout.TITLE_MARGIN >= 1.25 and MenuLayout.titleMin(title, size) >= math.ceil(est * 0.7 * 1.25), `floors: title margin "{title}" {size}`)
		end
	end

	-- 5. wiring (source): the components use the rules
	local window = fs.readFile("src/StudKit/Components/Window.luau")
	ok(string.find(window, "MenuLayout.windowRect(", 1, true) ~= nil, "touch: Window places itself with windowRect")
	local detail = fs.readFile("src/StudKit/Components/DetailPanel.luau")
	ok(string.find(detail, "React.Change.AbsoluteSize", 1, true) ~= nil and string.find(detail, "MenuLayout.pillText(", 1, true) ~= nil, "touch: DetailPanel measures itself and fits its pill text")
	local provider = fs.readFile("src/StudKit/Core/Provider.luau")
	ok(string.find(provider, "Scale.touchZones(", 1, true) ~= nil and string.find(provider, "touchJump", 1, true) ~= nil, "touch: Provider gives the scale context its zones")
	ok(string.find(window, "MenuLayout.titleMin(", 1, true) ~= nil, "floors: Window keeps the title's margin beside its chips (titleMin)")
	local cell = fs.readFile("src/StudKit/Components/ItemCell.luau")
	ok(string.find(cell, "MenuLayout.nameFit(", 1, true) ~= nil, "floors: ItemCell wraps a long name onto two lines (nameFit)")
	local card = fs.readFile("src/StudKit/Components/ItemCard.luau")
	ok(string.find(card, "props.minText", 1, true) ~= nil and string.find(card, "MenuLayout.wrapText(", 1, true) ~= nil, "floors: ItemCard takes a text floor (minText, wrapText)")
	local counter = fs.readFile("src/StudKit/Components/CurrencyCounter.luau")
	ok(string.find(counter, "props.wholeTap", 1, true) ~= nil, "floors: CurrencyCounter can be one tap target (wholeTap)")
end
