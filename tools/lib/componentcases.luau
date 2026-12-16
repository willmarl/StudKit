--!nocheck
-- tools/lib/componentcases.luau
-- What each component must draw, in both presets, on desktop and phone (tools/lib/componentcheck).

local roblox = require("@lune/roblox")
local V2 = roblox.Vector2
local UDim2 = roblox.UDim2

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
	local function none(tree, texts)
		for _, t in texts do
			if has(tree, t) then
				return false, "unexpected text " .. t
			end
		end
		return true
	end
	local function countType(tree, class)
		return Stub.count(tree, function(n)
			return n.type == class
		end)
	end
	local noop = function() end

	------------------------------------------------------------------------------
	-- existing components: they still render everywhere
	------------------------------------------------------------------------------
	local Button = kit("Components/Button")
	local ItemCard = kit("Components/ItemCard")
	local ProgressBar = kit("Components/ProgressBar")
	local Tabs = kit("Components/Tabs")
	local Badge = kit("Components/Badge")
	case("Button", function()
		return e(Button, { text = "Buy", price = { amount = 45 }, tag = { text = "BEST!" }, caption = { text = "KEEP!" } })
	end, function(t)
		return all(t, { "Buy", "45", "BEST!", "KEEP!" })
	end)
	case("ItemCard", function()
		return e(ItemCard, { name = "Mole", rarity = "Epic", sub = "1 in 50", state = "owned", count = 2 })
	end, function(t)
		return all(t, { "Mole", "1 in 50", "x2" })
	end)
	case("ProgressBar current/max", function()
		return e(ProgressBar, { current = 2100, max = 3420 })
	end, function(t)
		return all(t, { "2,100/3,420" })
	end)
	case("ProgressBar icon + unit", function()
		return e(ProgressBar, { current = 2100, max = 3420, icon = "trophy", unit = "Wins", Size = UDim2.new(1, 0, 0, 60) })
	end, function(t)
		return all(t, { "2,100/3,420 Wins" })
	end)
	case("Tabs", function()
		return e(Tabs, { items = { { id = "a", label = "Inbox" }, { id = "b", label = "Sent" } }, selected = "a" })
	end, function(t)
		return all(t, { "Inbox", "Sent" })
	end)

	------------------------------------------------------------------------------
	-- 1. window anatomy
	------------------------------------------------------------------------------
	local StatChip = kit("Components/StatChip")
	local HeaderChip = kit("Components/HeaderChip")
	local SectionLabel = kit("Components/SectionLabel")
	local EmptyState = kit("Components/EmptyState")
	local ActionBar = kit("Components/ActionBar")
	local Window = kit("Components/Window")
	ok(HeaderChip == StatChip, "HeaderChip is StatChip")

	case("StatChip with +", function()
		return e(StatChip, { icon = "paw", text = "3/3", onPlus = noop, warn = true, plusTag = { price = 99 } })
	end, function(t)
		return all(t, { "3/3", "+", "99" })
	end)
	case("StatChip plain", function()
		return e(StatChip, { icon = "bag", text = "4/50" })
	end, function(t)
		local a, b = all(t, { "4/50" })
		if not a then
			return a, b
		end
		return none(t, { "+" })
	end)
	case("SectionLabel", function()
		return e(SectionLabel, { text = "Win Packs" })
	end, function(t)
		return all(t, { "Win Packs" })
	end)
	case("EmptyState", function()
		return e(EmptyState, { icon = "paw", text = "No pets yet", action = { text = "Find crates", onActivated = noop } })
	end, function(t)
		return all(t, { "No pets yet", "Find crates" })
	end)
	case("ActionBar primary + premium + requirement", function()
		return e(ActionBar, {
			actions = { { text = "Rebirth", disabled = true } },
			premium = { text = "Skip Rebirth", price = 45, caption = "KEEP LEVELS!", variant = "rainbow" },
			requirement = { current = 65, max = 100, label = "Level 65/100", icon = "star" },
		})
	end, function(t)
		return all(t, { "Rebirth", "Skip Rebirth", "KEEP LEVELS!", "45", "Level 65/100" })
	end)
	case("ActionBar disabled reason is a caption", function()
		return e(ActionBar, {
			actions = {
				{ text = "Equip Best", disabled = true, reason = "YOUR BEST ARE OUT" },
				{ text = "Unequip All", variant = "danger" },
			},
		})
	end, function(t)
		return all(t, { "Equip Best", "Unequip All", "YOUR BEST ARE OUT" })
	end)

	case("Window chips + line + footer", function()
		return e(Window, {
			title = "Pets",
			icon = "paw",
			size = "M",
			onClose = noop,
			chips = { { icon = "paw", text = "3/3", onPlus = noop }, { icon = "bag", text = "4/50", onPlus = noop } },
			line = "Rebirth resets your level!",
			footer = e(ActionBar, { actions = { { text = "Equip Best" }, { text = "Unequip All", variant = "danger" } } }),
		}, { Body = e(SectionLabel, { text = "Body" }) })
	end, function(t)
		return all(t, { "Pets", "3/3", "4/50", "Rebirth resets your level!", "Equip Best", "Unequip All", "Body", "X" })
	end)
	case("Window empty hides the body and the footer", function()
		return e(Window, {
			title = "Pets",
			size = "M",
			empty = { icon = "paw", text = "No pets yet", action = { text = "Find crates" } },
			footer = e(ActionBar, { actions = { { text = "Equip Best" } } }),
		}, { Body = e(SectionLabel, { text = "Body" }) })
	end, function(t)
		local a, b = all(t, { "No pets yet", "Find crates" })
		if not a then
			return a, b
		end
		return none(t, { "Body", "Equip Best" })
	end)
	case("Window panel frame", function()
		return e(Window, { title = "Dog Egg", frame = "panel", size = "Panel", onClose = noop }, {})
	end, function(t)
		return all(t, { "Dog Egg", "X" })
	end)
	case("Window size class on phone", function()
		return e(Window, { title = "Shop", size = "M" }, {})
	end, function(t, _, device)
		local root = t
		local size = root.props.Size
		if device == "phone" then
			-- on touch the window sits between the resting thumbstick and jump button (windowRect):
			-- at most 90% x 84% of the 1754 x 810 canvas, never over a zone, under the topbar
			local s = 52 / 108
			local pos = root.props.Position
			local sc = C.scaleValue("phone")
			local r = { x = pos.X.Offset - size.X.Offset / 2, y = pos.Y.Offset - size.Y.Offset / 2, w = size.X.Offset, h = size.Y.Offset }
			local ML = kit("Core/MenuLayout")
			local clear = not ML.overlaps(r, sc.zones.thumb) and not ML.overlaps(r, sc.zones.jump)
			return clear
				and r.y >= sc.safe.top
				and size.X.Offset <= math.floor(844 / s * 0.9)
				and size.Y.Offset <= math.floor(390 / s * 0.84)
				and size.X.Offset >= 850,
				`{r.x},{r.y} {size.X.Offset} x {size.Y.Offset}`
		end
		return size.X.Offset == 850 and size.Y.Offset == 630, `{size.X.Offset} x {size.Y.Offset}`
	end)
	------------------------------------------------------------------------------
	-- 2. compare
	------------------------------------------------------------------------------
	local Pill = kit("Components/Pill")
	local Chevron = kit("Primitives/Chevron")
	local ComparePills = kit("Components/ComparePills")
	case("Pill", function()
		return e(Pill, { text = "x3 Speed", icon = "speed", variant = "blue" })
	end, function(t)
		return all(t, { "x3 Speed" })
	end)
	case("Chevron", function()
		return e(Chevron, { size = 60, pulse = true })
	end, function(t)
		-- two uploaded masks (outline under fill), no clips: Roblox turns ClipsDescendants off under
		-- a rotated ancestor, which showed a rotated arrow's head as a whole diamond
		local outline, fill = t.children.Outline, t.children.Fill
		if not (outline and fill and outline.type == "ImageLabel" and fill.type == "ImageLabel") then
			return false, "not drawn from the outline and fill masks"
		end
		local Assets = kit("Core/Assets")
		if outline.props.Image ~= Assets.chevronOutline or fill.props.Image ~= Assets.chevronFill then
			return false, "the masks aren't the Assets chevron ids"
		end
		if (outline.props.ZIndex or 1) >= (fill.props.ZIndex or 1) then
			return false, "the outline isn't under the fill"
		end
		if not fill.children.Gradient then
			return false, "the fill has no gradient"
		end
		-- the masks overhang the arrow by the same pad on every side and keep the arrow's aspect
		local w, h = t.props.Size.X.Offset, t.props.Size.Y.Offset
		local iw, ih = fill.props.Size.X.Offset, fill.props.Size.Y.Offset
		if iw <= w or ih <= h or math.abs((iw - w) - (ih - h)) > 1.5 then
			return false, `mask {iw}x{ih} round an arrow {w}x{h}`
		end
		local clip = Stub.find(t, function(n)
			return n.props.ClipsDescendants == true
		end)
		return clip == nil, if clip then "a clip is back (it breaks under rotation)" else nil
	end)
	case("Chevron rotated and flipped", function()
		return e(Chevron, { size = 60, Rotation = 135, flip = true })
	end, function(t)
		-- flip = a half turn on top of the Rotation, the gradient turned back so light stays on top
		local g = t.children.Fill and t.children.Fill.children.Gradient
		if t.props.Rotation ~= 315 then
			return false, `Rotation {t.props.Rotation}, want 135 + 180`
		end
		return g ~= nil and g.props.Rotation == 270, `gradient Rotation {g and g.props.Rotation}`
	end)
	case("ComparePills", function()
		return e(ComparePills, {
			before = { title = "Rebirth 3" },
			after = { title = "Rebirth 4" },
			rows = {
				{ icon = "speed", before = "x2.5 Speed", after = "x3 Speed", variant = "info" },
				{ icon = "star", before = "Max Lvl. 100", after = "Max Lvl. 125", variant = "orange" },
			},
			ready = true,
		})
	end, function(t)
		local a, b = all(t, { "Rebirth 3", "Rebirth 4", "x2.5 Speed", "x3 Speed", "Max Lvl. 100", "Max Lvl. 125" })
		if not a then
			return a, b
		end
		return t.props.Size.Y.Offset == 52 + 2 * 76 + 18, "height " .. t.props.Size.Y.Offset
	end)
	case("ComparePills wave", function()
		return e(ComparePills, {
			before = { title = "Rebirth 3" },
			after = { title = "Rebirth 4" },
			rows = {
				{ icon = "speed", before = "x2.5 Speed", after = "x3 Speed", variant = "info" },
				{ icon = "star", before = "Max Lvl. 100", after = "Max Lvl. 125", variant = "orange" },
			},
			wave = true,
		})
	end, function(t)
		local a, b = all(t, { "x3 Speed", "Max Lvl. 125" })
		if not a then
			return a, b
		end
		-- the swell is a UIScale per after pill (never a resize), and their fitted labels follow it
		local scales = 0
		local followed = 0
		Stub.walk(t, function(n)
			if n.type == "UIScale" then
				scales += 1
			end
			if n.type == "UITextSizeConstraint" and type(n.props.MaxTextSize) == "table" then
				followed += 1
			end
		end)
		return scales >= 4 and followed >= 2, `{scales} UIScales, {followed} following labels`
	end)
	case("ComparePills maxed", function()
		return e(ComparePills, {
			before = { title = "Rebirth 9" },
			after = { title = "Rebirth 10" },
			rows = { { before = "x9 Speed", after = "x10 Speed" } },
			maxed = true,
		})
	end, function(t)
		local a, b = all(t, { "MAX", "x9 Speed" })
		if not a then
			return a, b
		end
		return none(t, { "x10 Speed", "Rebirth 10" })
	end)
	------------------------------------------------------------------------------
	-- 3. collections
	------------------------------------------------------------------------------
	local ItemCell = kit("Components/ItemCell")
	local MasterDetail = kit("Components/MasterDetail")
	local DetailPanel = kit("Components/DetailPanel")
	local Confirm = kit("Components/Confirm")
	case("ItemCell equipped + selected + count + tag + new", function()
		return e(ItemCell, {
			name = "Chicken",
			image = "egg",
			stat = { icon = "speed", text = "x1.08" },
			checked = true,
			selected = true,
			count = 3,
			tag = "LIMITED",
			new = true,
		})
	end, function(t)
		return all(t, { "Chicken", "x1.08", "x3", "LIMITED", "!" })
	end)
	case("ItemCell locked", function()
		return e(ItemCell, { name = "Mole", image = "egg", state = "locked", stat = { text = "x2" } })
	end, function(t)
		local a, b = all(t, { "Mole", "Locked" })
		if not a then
			return a, b
		end
		return none(t, { "x2" })
	end)
	case("ItemCell undiscovered", function()
		return e(ItemCell, { name = "Secret", image = "egg", state = "undiscovered", stat = { text = "x9" } })
	end, function(t)
		local a, b = all(t, { "???" })
		if not a then
			return a, b
		end
		return none(t, { "Secret", "x9" })
	end)
	case("DetailPanel", function()
		return e(DetailPanel, {
			title = "Chicken",
			card = e(ItemCell, { name = "Chicken", size = V2.new(156, 160) }),
			stats = { { icon = "speed", text = "x1.08 Speed", variant = "blue" } },
			actions = { { text = "Unequip", variant = "danger" } },
			destructive = { text = "Delete", confirm = "Delete Chicken?" },
		})
	end, function(t)
		return all(t, { "Chicken", "x1.08 Speed", "Unequip", "Delete" })
	end)
	case("MasterDetail", function()
		return e(MasterDetail, {
			master = e(SectionLabel, { text = "Grid" }),
			detail = e(DetailPanel, { title = "Detail", actions = { { text = "Equip" } } }),
			footer = e(ActionBar, { actions = { { text = "Equip Best" }, { text = "Unequip All", variant = "danger" } } }),
		})
	end, function(t)
		return all(t, { "Grid", "Detail", "Equip", "Equip Best", "Unequip All" })
	end)
	case("Confirm", function()
		return e(Confirm, { question = "Recycle 2 Moles for 40 Ore?", yes = "Recycle", no = "Keep", yesVariant = "danger" })
	end, function(t)
		return all(t, { "Are you sure?", "Recycle 2 Moles for 40 Ore?", "Recycle", "Keep" })
	end)
	------------------------------------------------------------------------------
	-- 4. shop
	------------------------------------------------------------------------------
	local FeaturedCard = kit("Components/FeaturedCard")
	local ScrollGrid = kit("Components/ScrollGrid")
	local Countdown = kit("Components/Countdown")
	case("Badge source + stamp", function()
		return e("Frame", {}, {
			A = e(Badge, { kind = "source", text = "Daily Reward" }),
			B = e(Badge, { kind = "stamp", text = "SOLD OUT" }),
		})
	end, function(t)
		return all(t, { "Daily Reward", "SOLD OUT" })
	end)
	case("ItemCard shop layout", function()
		return e(ItemCard, { layout = "shop", name = "Lava Bike", variant = "red", price = { amount = 135 }, onGift = noop })
	end, function(t)
		local a, b = all(t, { "Lava Bike", "135" })
		if not a then
			return a, b
		end
		-- the gift button (an icon-only slab) is there
		return Stub.count(t, function(n)
			return n.type == "TextButton"
		end) >= 2, "gift button"
	end)
	for _, st in {
		{ { state = "owned" }, "Owned" },
		{ { soon = true }, "SOON" },
		{ { requires = "Needs x4" }, "Needs x4" },
		{ { source = "Wheel prize" }, "Wheel prize" },
		{ { state = "soldOut" }, "SOLD OUT" },
	} do
		case("ItemCard shop " .. st[2], function()
			local p = { layout = "shop", name = "Bike", price = { amount = 90 } }
			for k, v in st[1] do
				p[k] = v
			end
			return e(ItemCard, p)
		end, function(t)
			local a, b = all(t, { st[2] })
			if not a then
				return a, b
			end
			return none(t, { "90" })
		end)
	end
	case("FeaturedCard", function()
		return e(FeaturedCard, {
			name = "Phoenix Bike",
			image = "rocket",
			stock = { remaining = 1591, max = 2500 },
			price = { amount = 1080 },
			onBuy = noop,
			onGift = noop,
			stats = { { icon = "speed", text = "x24 Speed" } },
			badge = { text = "LIMITED", style = "limited" },
		})
	end, function(t)
		return all(t, { "Phoenix Bike", "1,591/2,500 Remaining", "1,080", "x24 Speed", "LIMITED" })
	end)
	case("FeaturedCard sold out", function()
		return e(FeaturedCard, { name = "Phoenix Bike", stock = { remaining = 0, max = 2500 }, price = { amount = 1080 }, state = "soldOut", Size = UDim2.new(1, 0, 0, 200) })
	end, function(t)
		return all(t, { "SOLD OUT", "0/2,500 Remaining" })
	end)
	case("FeaturedCard owned", function()
		return e(FeaturedCard, { name = "Phoenix Bike", state = "owned", ownedAction = { text = "Ride it", onActivated = noop } })
	end, function(t)
		return all(t, { "Ride it" })
	end)
	case("ScrollGrid sections", function()
		return e(ScrollGrid, {
			cell = V2.new(220, 230),
			sections = {
				{ title = "Exclusive Motorcycles", hero = e(FeaturedCard, { name = "Phoenix Bike", Size = UDim2.new(1, 0, 0, 200) }), items = { e(ItemCard, { layout = "shop", name = "Police Bike" }) } },
				{ title = "Win Packs", items = { e(ItemCard, { layout = "shop", name = "+100 Wins" }) } },
			},
		})
	end, function(t)
		return all(t, { "Exclusive Motorcycles", "Phoenix Bike", "Police Bike", "Win Packs", "+100 Wins" })
	end)
	case("ScrollGrid empty", function()
		return e(ScrollGrid, { items = {}, empty = { icon = "paw", text = "No pets yet" } })
	end, function(t)
		return all(t, { "No pets yet" })
	end)
	case("Countdown", function()
		return e(Countdown, { endsAt = 1700000000 + 62722, prefix = "+1 Free Spin in: ", now = function()
			return 1700000000
		end })
	end, function(t)
		return all(t, { "+1 Free Spin in: 17:25:22" })
	end)
	case("Countdown done", function()
		return e(Countdown, { endsAt = 5, doneText = "Ready!", now = function()
			return 10
		end })
	end, function(t)
		return all(t, { "Ready!" })
	end)
	------------------------------------------------------------------------------
	-- 5. world panels and popups
	------------------------------------------------------------------------------
	local KeyTile = kit("Components/KeyTile")
	local ClaimPopup = kit("Components/ClaimPopup")
	case("KeyTile", function()
		return e(KeyTile, { letter = "E", label = "Open", keyCode = roblox.Enum.KeyCode.E, icon = "egg" })
	end, function(t, _, device)
		if device == "phone" then
			-- touch: no keyboard, the label is the tap target and the letter hides
			local a, b = all(t, { "Open" })
			if not a then
				return a, b
			end
			return none(t, { "E" })
		end
		return all(t, { "E", "Open" })
	end)
	case("ClaimPopup", function()
		return e(ClaimPopup, {
			title = "Welcome back!",
			icon = "gift",
			line = "While you were away you earned:",
			rewards = { { icon = "coin", text = "+51.8K", style = "gold" }, { icon = "gem", text = "+36" } },
			primary = { text = "Collect" },
			premium = { text = "Collect x2", price = 25 },
		})
	end, function(t)
		return all(t, { "Welcome back!", "While you were away you earned:", "+51.8K", "+36", "Collect", "Collect x2", "25" })
	end)
	------------------------------------------------------------------------------
	-- 6. live features
	------------------------------------------------------------------------------
	local DayCard = kit("Components/DayCard")
	local RewardCalendar = kit("Components/RewardCalendar")
	local SpinWheel = kit("Components/SpinWheel")
	local BuyLadder = kit("Components/BuyLadder")
	local ListRow = kit("Components/ListRow")
	local PlayerRow = kit("Components/PlayerRow")
	local TextField = kit("Components/TextField")
	local T0 = 1700000000
	local function now()
		return T0
	end
	for _, st in { "claimable", "claimed", "upcoming", "missed" } do
		case("DayCard " .. st, function()
			return e(DayCard, { label = "Day 2", reward = "+15 Wins", image = "trophy", variant = "orange", state = st, unlocksAt = T0 + 62744, now = now })
		end, function(t)
			local a, b = all(t, { "Day 2", "+15 Wins" })
			if not a then
				return a, b
			end
			if st == "claimable" then
				return all(t, { "Claim!" })
			elseif st == "upcoming" then
				return all(t, { "(17:25:44)" })
			end
			return none(t, { "Claim!", "17:25" })
		end)
	end
	case("RewardCalendar", function()
		local days = {}
		for i = 1, 7 do
			days[i] = { reward = "+" .. i .. "0 Wins", image = "trophy", variant = "orange" }
		end
		return e(RewardCalendar, { days = days, today = 2, claimed = { true }, nextAt = T0 + 62744, now = now, size = V2.new(860, 360) })
	end, function(t)
		-- day 1 claimed, day 2 claimable, day 3 unlocks at nextAt, day 4 a day later
		return all(t, { "Day 1", "Day 7", "Claim!", "(17:25:44)", "(1d 17:25:44)", "(4d 17:25:44)" })
	end)
	case("SpinWheel", function()
		return e(SpinWheel, {
			segments = {
				{ name = "100 Wins", percent = 15, image = "trophy" },
				{ name = "Astral Wing", percent = 1, variant = "rainbow" },
				{ name = "100K Speed", percent = 10 },
				{ name = "10K Speed", percent = 20 },
				{ name = "Orange Trail", percent = 15 },
				{ name = "1,000 Speed", percent = 39 },
			},
			size = 640,
		})
	end, function(t)
		local a, b = all(t, { "ASTRAL WING", "1%", "39%", "100 WINS" })
		if not a then
			return a, b
		end
		-- 6 slices x 2 clipping halves, and both halves clip
		local discs = Stub.count(t, function(n)
			return n.type == "UIGradient" and type(n.props.Transparency) == "userdata"
		end)
		return discs == 12, "half-discs " .. discs
	end)
	case("BuyLadder", function()
		return e(BuyLadder, {
			items = { { price = 27, caption = "Buy 1" }, { price = 45, caption = "Buy 3" }, { price = 72, caption = "Buy 5" }, { price = 180, caption = "Buy 10" } },
			best = 4,
			curveRadius = 380,
		})
	end, function(t)
		return all(t, { "27", "180", "Buy 10", "BEST!" })
	end)
	case("ListRow progress + action", function()
		return e(ListRow, { tone = "red", icon = "trophy", title = "Unlucky", sub = "Die 10 Times", progress = { current = 6, max = 10 }, action = { text = "Locked", variant = "neutral", disabled = true } })
	end, function(t)
		return all(t, { "Unlucky", "Die 10 Times", "6/10", "Locked" })
	end)
	case("ListRow price stack", function()
		return e(ListRow, { tone = "purple", title = "Rainbow Trail", sub = "x5 Speed", price = { { amount = 1500, currency = "trophy" }, { amount = 27 } }, chips = { { icon = "speed", text = "+2 spins", done = true } } })
	end, function(t)
		return all(t, { "Rainbow Trail", "1,500", "27", "+2 spins" })
	end)
	case("ListRow source + status", function()
		return e(ListRow, { tone = "pink", title = "Orange Trail", status = "Owned", source = "Daily Reward" })
	end, function(t)
		return all(t, { "Owned", "Daily Reward" })
	end)
	case("PlayerRow", function()
		return e(PlayerRow, { userId = 1, displayName = "Sam", name = "sam123", rank = 2, value = { icon = "trophy", text = "9.1M" }, action = { text = "GIFT!", disabled = true, reason = "Has it" } })
	end, function(t)
		return all(t, { "Sam", "@sam123", "2", "9.1M", "GIFT!", "Has it" })
	end)
	case("PlayerRow rank 12", function()
		return e(PlayerRow, { userId = 1, displayName = "Lee", rank = 12 })
	end, function(t)
		return all(t, { "#12", "Lee" })
	end)
	case("TextField", function()
		return e(TextField, { value = "", placeholder = "Enter a code", counter = true, maxLength = 20 })
	end, function(t)
		return all(t, { "Enter a code", "0/20" })
	end)
	case("TextField multiline with text", function()
		return e(TextField, { value = "Love the game", multiline = true, counter = true })
	end, function(t)
		local a, b = all(t, { "Love the game", "13/500" })
		if not a then
			return a, b
		end
		return countType(t, "TextBox") == 1, "one TextBox"
	end)
	case("Tabs header + outside", function()
		return e("Frame", {}, {
			H = e(Tabs, { placement = "header", items = { { id = "a", label = "Inbox" } }, selected = "a" }),
			O = e(Tabs, { placement = "outside", items = { { id = "x", label = "Pets" } }, selected = "x" }),
		})
	end, function(t)
		return all(t, { "Inbox", "Pets" })
	end)
	case("Button fitText sizes its label to the button", function()
		return e(Button, { text = "Skip Rebirth", fitText = true, size = "lg", Size = UDim2.fromOffset(264, 91) })
	end, function(t)
		local label = Stub.find(t, function(n)
			return n.type == "TextLabel" and n.props.Text == "Skip Rebirth"
		end)
		return label ~= nil and label.props.TextScaled == true, "label scales to fit"
	end)
	case("DetailPanel shows the name once (the card hides its own)", function()
		return e(DetailPanel, { title = "Chicken", card = e(ItemCell, { name = "Chicken", image = "egg", stat = { text = "x1.08" } }) })
	end, function(t)
		local n = 0
		for _, text in Stub.texts(t) do
			if text == "Chicken" then
				n += 1
			end
		end
		return n == 1, "Chicken shown " .. n .. " times"
	end)
	case("ItemCell name line clears the corner badges", function()
		return e(ItemCell, { name = "Chicken", checked = true, count = 3, new = true })
	end, function(t)
		-- (a StrokedText is a Frame holding a "Face" label)
		local name = Stub.find(t, function(n)
			local face = n.children and n.children.Face
			return n.type == "Frame" and face ~= nil and face.props.Text == "Chicken"
		end)
		-- both top corners are taken: the name drops below them and keeps the full width
		return name ~= nil and name.props.Position.Y.Offset > 3, "name line position"
	end)

	-- the touch toast rule: with maxWidth a toast shrinks (one UIScale) until it fits its band
	-- (tools/lib/touchcheck holds the rest of the touch layout rules)
	local ToastStack = kit("Components/ToastStack")
	local World = kit("Core/World")
	for _, maxW in { 400, 560, 717 } do
		for _, t in {
			{ kind = "levelUp", size = 60, text = "You hatched a Dragon! +20% Coins" },
			{ kind = "error", size = 48, text = "Not enough coins" },
			{ kind = "success", size = 34, text = "Lucky Clover: Lv 5" },
		} do
			local s = ToastStack.fitScale(t.kind, t.text, false, maxW)
			ok((World.textWidth(t.text, t.size) + 40) * s <= maxW + 0.5 and s > 0.4 and s <= 1, `touch: toast fits {t.kind} in {maxW}`, tostring(s))
		end
	end
	ok(ToastStack.fitScale("info", "Saved!", false, 900) == 1, "touch: a short toast keeps its size")
	-- maxHeight: a taller kind shrinks to the band under a corner button (and above a window header)
	for _, maxH in { 60, 90, 140 } do
		for _, kind in { "info", "error", "levelUp" } do
			for _, sub in { false, true } do
				local s = ToastStack.heightScale(kind, sub, maxH)
				ok(ToastStack.height(kind, sub) * s <= maxH + 1e-6 and s <= 1, `touch: toast height fits {kind}{if sub then " +sub" else ""} in {maxH}`, tostring(s))
			end
		end
	end
	ok(ToastStack.heightScale("info", false, 200) == 1, "touch: a toast with room keeps its height")
	case("ToastStack maxHeight renders", function()
		return e(ToastStack.Stack, { toasts = { list = { { id = 1, kind = "levelUp", text = "Level 5!", subtext = "New card" } } }, maxWidth = 560, maxHeight = 90, align = "right" })
	end, nil)

	------------------------------------------------------------------------------
	-- the phone floors (STYLE.md "Mobile rules"): text >= MIN_TEXT_PX, taps >= MIN_TAP_PX screen px
	------------------------------------------------------------------------------
	local ML = kit("Core/MenuLayout")
	local CurrencyCounter = kit("Components/CurrencyCounter")
	local function faceOf(t, text)
		return Stub.find(t, function(n)
			local face = n.children and n.children.Face
			return n.type == "Frame" and face ~= nil and type(face.props.Text) == "string" and string.find(face.props.Text, text, 1, true) == 1
		end)
	end
	case("CurrencyCounter wholeTap is one tap target", function()
		return e(CurrencyCounter, { value = 1350, icon = "coin", onPlus = noop, wholeTap = true, Position = UDim2.fromOffset(20, 20) })
	end, function(t, _, device)
		local hit = t.children and t.children.Hit
		if not hit or hit.type ~= "Frame" or not (hit.children.Button and hit.children.Button.type == "TextButton") then
			return false, "no Hit pressable over the counter"
		end
		local sc = C.scaleValue(device)
		local tapH = (t.props.Size.Y.Offset + hit.props.Size.Y.Offset) * sc.scale
		local covers = hit.props.Size.X.Scale == 1 and hit.props.Size.Y.Scale == 1 and hit.props.Size.X.Offset > 0
		-- (the layout props move to the outer frame; the row inside keeps none)
		local row = t.children.Row
		return covers and tapH >= ML.MIN_TAP_PX and t.props.Position == UDim2.fromOffset(20, 20) and row ~= nil and row.props.Position == nil,
			`tap {tapH} px`
	end)
	case("CurrencyCounter without wholeTap has no hit area", function()
		return e(CurrencyCounter, { value = 10, icon = "coin", onPlus = noop })
	end, function(t)
		return t.children.Hit == nil, "unexpected Hit"
	end)
	-- a header chip's "+" (about 17 px on a phone): on touch the whole chip, padded, is its tap
	local function headerChipSize(preset)
		local hdr = kit("Core/Theme").build(preset).preset.window.header
		return math.floor((hdr.height - hdr.lip - 2 * hdr.outlineWidth) * 0.8) -- (as Window)
	end
	case("StatChip + is the whole chip on touch", function(preset)
		return e(StatChip, { icon = "paw", text = "3/3", onPlus = noop, size = headerChipSize(preset) })
	end, function(t, preset, device)
		local tap = t.children.Tap
		if device ~= "phone" then
			return tap == nil, "a touch tap on desktop"
		end
		if not tap or tap.type ~= "Frame" or not (tap.children.Button and tap.children.Button.type == "TextButton") then
			return false, "no Tap pressable over the chip"
		end
		local h = headerChipSize(preset)
		local sc = C.scaleValue(device)
		-- (Size and Position are bindings on the measured row: the stub holds its first value)
		local size, pos = tap.props.Size:getValue(), tap.props.Position:getValue()
		local tapH = size.Y.Offset * sc.scale
		-- (offset-sized round the measured row, centred on it: it never resizes the chip by scale)
		local around = size.X.Scale == 0
			and size.Y.Scale == 0
			and size.X.Offset > h
			and size.Y.Offset > h
			and tap.props.AnchorPoint == V2.new(0.5, 0.5)
			and math.abs(pos.Y.Offset - h / 2) <= 0.5 -- (offsets are whole px)
		return around and tapH >= ML.MIN_TAP_PX and has(t, "+"), `tap {tapH} px`
	end)
	case("StatChip without + has no touch tap", function()
		return e(StatChip, { icon = "bag", text = "4/50" })
	end, function(t)
		return t.children.Tap == nil, "unexpected Tap"
	end)
	case("ItemCard minText keeps the name and sub line at the floor", function(_, device)
		local sc = C.scaleValue(device)
		return e(ItemCard, { name = "Mole", sub = "Grows twice as fast while it rains", size = V2.new(150, 175), minText = ML.minText(sc.scale) })
	end, function(t, _, device)
		local sc = C.scaleValue(device)
		local name, sub = faceOf(t, "Mole"), faceOf(t, "Grows")
		if not (name and sub) then
			return false, "missing name or sub (have: " .. table.concat(Stub.texts(t), " | ") .. ")"
		end
		local nameSize, subSize = name.children.Face.props.TextSize, sub.children.Face.props.TextSize
		local _, lines = string.gsub(sub.children.Face.props.Text, "%c", "")
		lines += 1
		local boxH = sub.props.Size.Y.Offset
		return nameSize * sc.scale >= ML.MIN_TEXT_PX and subSize * sc.scale >= ML.MIN_TEXT_PX and lines <= 3 and boxH >= lines * subSize * ML.LINE_HEIGHT,
			`name {nameSize}, sub {subSize} x {lines} lines in {boxH}`
	end)
	case("ItemCell long name reads at the floor in a readableColumns cell", function(_, device)
		local sc = C.scaleValue(device)
		local _, w = ML.readableColumns(560, 6, 10, 10, 8, sc.scale, { "Thunder Hammer" })
		return e(ItemCell, { name = "Thunder Hammer", image = "egg", checked = true, count = 3, size = V2.new(w, math.floor(w * 1.04)) })
	end, function(t, _, device)
		local sc = C.scaleValue(device)
		local name = faceOf(t, "Thunder")
		if not name then
			return false, "no name (have: " .. table.concat(Stub.texts(t), " | ") .. ")"
		end
		local size = name.children.Face.props.TextSize
		return size * sc.scale >= ML.MIN_TEXT_PX, `name {size} x {sc.scale}`
	end)
	case("Window title keeps its margin beside the chips", function()
		return e(Window, {
			title = "Inventory",
			size = "S",
			onClose = noop,
			chips = { { icon = "coin", text = "1,350,000", onPlus = noop }, { icon = "paw", text = "12/12", onPlus = noop }, { icon = "bag", text = "40/50" } },
		}, {})
	end, function(t, preset)
		local title = faceOf(t, "Inventory")
		if not title then
			return false, "no title"
		end
		local titleSize = kit("Core/Theme").build(preset).preset.window.header.titleSize
		local room = t.props.Size.X.Offset + title.props.Size.X.Offset
		local need = ML.titleMin("Inventory", titleSize)
		return room >= need and has(t, "1,350,000"), `room {room} < {need}`
	end)

	------------------------------------------------------------------------------
	-- nav labels that shrink further (HudButton labelFitMin -> StrokedText fitMin, STYLE 5)
	------------------------------------------------------------------------------
	local HudButton = kit("Components/HudButton")
	local StrokedText = kit("Primitives/StrokedText")
	local function minTextOf(node)
		local found = Stub.find(node, function(n)
			return n.type == "UITextSizeConstraint"
		end)
		return found and found.props.MinTextSize
	end
	case("StrokedText fitMin lowers fit's floor (default 70%)", function()
		return e("Frame", {}, {
			A = e(StrokedText, { Text = "Seventy", TextSize = 40, fit = true, Size = UDim2.fromOffset(100, 46) }),
			B = e(StrokedText, { Text = "Half", TextSize = 40, fit = true, fitMin = 0.5, Size = UDim2.fromOffset(100, 46) }),
		})
	end, function(t, _, device)
		local sc = C.scaleValue(device)
		local a, b = minTextOf(faceOf(t, "Seventy")), minTextOf(faceOf(t, "Half"))
		local wantA, wantB = math.max(1, math.floor(40 * 0.7 * sc.scale)), math.max(1, math.floor(40 * 0.5 * sc.scale))
		return a == wantA and b == wantB, `min {a}/{wantA}, {b}/{wantB}`
	end)
	case("HudButton labelOverhang + labelFitMin reach the label", function()
		return e(HudButton, { label = "Wardrobe", icon = "shop", variant = "gold", size = 108, labelOverhang = -0.1, labelFitMin = 0.5 })
	end, function(t, _, device)
		local sc = C.scaleValue(device)
		local label = faceOf(t, "Wardrobe")
		if not label then
			return false, "no label"
		end
		local w = label.props.Size
		local min = minTextOf(label)
		return w.X.Scale == 1 and w.X.Offset == math.floor(108 * -0.1) and min == math.max(1, math.floor(31 * 0.5 * sc.scale)), `box {w.X.Scale} {w.X.Offset}, min {min}`
	end)
	case("HudButton without labelFitMin keeps fit's 70%", function()
		return e(HudButton, { label = "Shop", icon = "shop", variant = "gold", size = 108 })
	end, function(t, _, device)
		local sc = C.scaleValue(device)
		local min = minTextOf(faceOf(t, "Shop"))
		return min == math.max(1, math.floor(31 * 0.7 * sc.scale)), tostring(min)
	end)

	------------------------------------------------------------------------------
	-- the HUD corner's small labels on a phone (MenuLayout.touchLabel): a bare live-op's label
	-- ("Friends" drew 10 px), a labelled toggle ("DEV" 9 px), a counter's "+" (9 px)
	------------------------------------------------------------------------------
	local IconButtonK = kit("Components/IconButton")
	-- the smallest a text node may draw, in screen px (a fitted label: its MinTextSize)
	local function drawnPx(node, scale)
		local face = node.children and node.children.Face or node
		if face.props.TextScaled then
			local min = minTextOf(face)
			return min or 1
		end
		return face.props.TextSize * scale
	end
	for _, c in
		{
			{ "IconButton bare label", "Friends", function()
				return e(IconButtonK, { icon = "gift", bare = true, label = "Friends", size = 84 })
			end },
			{ "IconButton toggle label", "DEV", function()
				return e(IconButtonK, { icon = "settings", label = "DEV", on = true, size = 66 })
			end },
			{ "CurrencyCounter +", "+", function()
				return e(CurrencyCounter, { value = 10, icon = "coin", onPlus = noop, height = 54 })
			end },
		}
	do
		case(c[1] .. " >= the text floor on a phone", c[3], function(t, _, device)
			local sc = C.scaleValue(device)
			local node = faceOf(t, c[2])
			if not node then
				return false, "no " .. c[2] .. " (have: " .. table.concat(Stub.texts(t), " | ") .. ")"
			end
			local px = drawnPx(node, sc.textScale or sc.scale)
			if device ~= "phone" then
				return true
			end
			return px >= ML.MIN_TEXT_PX - 1e-6, `{c[2]} {px} px`
		end)
	end
	local BadgeK = kit("Components/Badge")
	case("Badge dot text >= the text floor on a phone", function()
		return e(BadgeK, { kind = "dot", text = "!", size = 26 })
	end, function(t, _, device)
		local sc = C.scaleValue(device)
		local node = faceOf(t, "!")
		if not node then
			return false, "no ! (have: " .. table.concat(Stub.texts(t), " | ") .. ")"
		end
		local px = drawnPx(node, sc.textScale or sc.scale)
		if device ~= "phone" then
			return node.children.Face.props.TextSize == math.floor(26 * 0.72), "desktop dot changed"
		end
		return px >= ML.MIN_TEXT_PX - 1e-6, `! {px} px`
	end)
	ok(ML.touchLabel(20, { touch = false, scale = 0.48 }) == 20, "MenuLayout.touchLabel: off touch the size passes through")
	do
		local size, fitMin = ML.touchLabel(17, { touch = true, scale = 52 / 108 })
		ok(size == ML.minText(52 / 108) and fitMin ~= nil and math.floor(size * fitMin * 52 / 108) >= ML.MIN_TEXT_PX, "MenuLayout.touchLabel: a phone label at the floor never fits under it", `{size} {fitMin}`)
		local big, none = ML.touchLabel(40, { touch = true, scale = 1 })
		ok(big == 40 and none == nil, "MenuLayout.touchLabel: room to spare keeps fit's 70%")
	end

	------------------------------------------------------------------------------
	-- ListRow wrap (MenuLayout.listRowFit / chipRows / chipWidth)
	------------------------------------------------------------------------------
	local CH = ML.CHIP
	do
		local chips = {}
		for i = 1, 7 do
			table.insert(chips, { icon = "coin", text = "+" .. (i * 250) .. " Coins", done = i % 3 == 0 })
		end
		local placed, lines = ML.chipRows(chips, 300)
		local inside, ordered = true, true
		for i, at in placed do
			inside = inside and at.x >= 0 and at.x + at.w <= 300 and at.w == ML.chipWidth(chips[i]) and at.y == (at.line - 1) * (CH.h + CH.lineGap)
			if i > 1 then
				local p = placed[i - 1]
				ordered = ordered and (at.line == p.line and at.x == p.x + p.w + CH.gap or at.line == p.line + 1 and at.x == 0)
			end
		end
		ok(lines > 1 and inside and ordered, "MenuLayout.chipRows: left to right, a chip that would pass the width starts the next line", `{lines} lines`)
		local _, none = ML.chipRows({}, 300)
		ok(none == 0, "MenuLayout.chipRows: no chips, no lines")
		local wide = ML.chipRows({ { text = string.rep("W", 40) } }, 100)
		ok(wide[1].x == 0 and wide[1].line == 1, "MenuLayout.chipRows: a chip wider than the row still starts it")
		ok(ML.chipWidth({ text = "x" }) < ML.chipWidth({ text = "x", icon = "coin" }) and ML.chipWidth({ text = "x", icon = "coin" }) < ML.chipWidth({ text = "x", icon = "coin", done = true }), "MenuLayout.chipWidth: the icon and the check add their width")
		local plain = ML.listRowFit(760, 200, { title = "T" }, 48)
		ok(plain.height == 200 and plain.lines == 0 and plain.sub == nil, "MenuLayout.listRowFit: a short row keeps its least height")
		local long = ML.listRowFit(760, 200, { title = "T", sub = string.rep("Collect every shiny pebble ", 6), chips = chips, progress = { current = 1, max = 2 }, action = { text = "Go" } }, 48)
		ok(long.height > 200 and long.sub.lines <= ML.ROW_FIT.subLines and long.lines >= 2 and long.barY == long.chipsY + long.lines * (CH.h + CH.lineGap), "MenuLayout.listRowFit: a long row grows (sub <= 3 lines, chips wrapped, then the bar)", `{long.height} {long.sub.lines} {long.lines}`)
		local priced = ML.listRowFit(760, 200, { title = "T", chips = chips, price = { { amount = 5 } } }, 48)
		ok(priced.chipsW == priced.textW, "MenuLayout.listRowFit: a price stack keeps the chips in the text column")
		local under = ML.listRowFit(760, 120, { title = "T", sub = string.rep("Collect every shiny pebble ", 6), chips = chips, action = { text = "Go" } }, 48)
		ok(under.chipsW == 760 - under.textX - 18, "MenuLayout.listRowFit: chips below the button use the whole width", `{under.chipsW}`)

		local SUB = "Collect every shiny pebble in the cave, then bring them all back to the camp before dark"
		local function rowProps(extra)
			local p = { tone = "blue", icon = "trophy", title = "Collector", sub = SUB, chips = chips, progress = { current = 3, max = 10 }, action = { text = "Claim" }, wrap = true, size = V2.new(760, 200) }
			for k, v in extra or {} do
				p[k] = v
			end
			return p
		end
		local function checkWrap(t, preset, full)
			local th = kit("Core/Theme").build(preset)
			local fit = ML.listRowFit(760, 200, rowProps(), th.textSize.lg)
			local size = t.props.Size
			if size.Y.Offset ~= fit.height or fit.height <= 200 then
				return false, `height {size.Y.Offset} / {fit.height}`
			end
			if full and size.X.Scale ~= 1 then
				return false, "lost the full width"
			end
			local chipsFrame = Stub.find(t, function(n)
				return n.props.Name == "Chips"
			end)
			if not chipsFrame then
				return false, "no Chips"
			end
			local n = 0
			for _, c in chipsFrame.children do
				n += 1
				local x = c.props.Position.X.Offset
				if x < 0 or x > fit.chipsW then
					return false, `chip at {x} past {fit.chipsW}`
				end
			end
			for i = 1, #chips do
				if not has(t, chips[i].text) then
					return false, "missing " .. chips[i].text
				end
			end
			local sub = faceOf(t, "Collect")
			local _, breaks = string.gsub(sub and sub.children.Face.props.Text or "", "\n", "")
			return n == #chips and sub ~= nil and breaks >= 1 and has(t, "Claim") and has(t, "3/10"), `{n} chips, {breaks} breaks`
		end
		case("ListRow wrap grows to show it all", function()
			return e(ListRow, rowProps())
		end, function(t, preset)
			return checkWrap(t, preset, false)
		end)
		case("ListRow wrap with a full-width Size grows too", function()
			return e(ListRow, rowProps({ Size = UDim2.new(1, 0, 0, 200) }))
		end, function(t, preset)
			return checkWrap(t, preset, true)
		end)
		case("ListRow without wrap keeps its height", function()
			return e(ListRow, rowProps({ wrap = false }))
		end, function(t)
			return t.props.Size.Y.Offset == 200, tostring(t.props.Size.Y.Offset)
		end)
	end

	------------------------------------------------------------------------------
	-- ItemCard shop: the gold sub line, a tag that stays inside the card
	------------------------------------------------------------------------------
	case("ItemCard shop sub is one gold line above the price", function()
		return e(ItemCard, { layout = "shop", name = "Coin Pack", sub = "+2,500 Coins", price = { amount = 99 }, size = V2.new(220, 260) })
	end, function(t)
		local sub = faceOf(t, "+2,500 Coins")
		if not sub then
			return false, "no sub"
		end
		local slot = math.floor(220 * 0.25)
		local gold = Stub.find(sub, function(n)
			return n.type == "UIGradient"
		end) ~= nil
		return sub.props.Position.Y.Scale == 1 and sub.props.Position.Y.Offset == -8 - slot - 2 and gold and has(t, "99"), "position / style"
	end)
	case("ItemCard shop locked hides the sub", function()
		return e(ItemCard, { layout = "shop", name = "Coin Pack", sub = "+2,500 Coins", state = "locked", price = { amount = 99 }, size = V2.new(220, 260) })
	end, function(t)
		return none(t, { "+2,500 Coins" })
	end)
	local function tagSize(t, text)
		local n = Stub.find(t, function(n)
			return n.type == "TextLabel" and n.props.Text == text
		end)
		return n and n.props.TextSize
	end
	case("ItemCard shop tag stays inside the card", function()
		return e("Frame", {}, {
			Long = e(ItemCard, { layout = "shop", name = "Mega Pack", badge = { text = "BEST VALUE" }, price = { amount = 499 }, size = V2.new(220, 260) }),
			Short = e(ItemCard, { layout = "shop", name = "Mini Pack", badge = { text = "NEW" }, price = { amount = 49 }, size = V2.new(220, 260) }),
			Set = e(ItemCard, { layout = "shop", name = "Set Pack", badge = { text = "BEST VALUE", TextSize = 50 }, price = { amount = 49 }, size = V2.new(220, 260) }),
		})
	end, function(t)
		local long, short = tagSize(t.children.Long, "BEST VALUE"), tagSize(t.children.Short, "NEW")
		local set = tagSize(t.children.Set, "BEST VALUE")
		if not (long and short and set) then
			return false, "missing a tag"
		end
		local r = math.rad(12)
		local tilted = World.textWidth("BEST VALUE", long) * 1.12 * math.cos(r) + long * 1.15 * math.sin(r)
		return long < math.floor(260 * 0.17) and long >= 12 and tilted <= 220 - 16 and short == math.floor(260 * 0.17) and set == 50, `long {long} ({tilted} px tilted), short {short}, set {set}`
	end)
end
