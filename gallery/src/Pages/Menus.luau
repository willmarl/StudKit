-- Gallery page: the menu components (docs/MENUS.md 4). A window with header chips, the one
-- line and a pinned ActionBar (a disabled action with its reason) around every ItemCell state;
-- an empty window with header tabs and outside tabs; pills, chevrons and a maxed ComparePills;
-- key tiles; source / stamp badges, a ProgressBar with icon + unit, a Countdown and TextFields.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = ReplicatedStorage:WaitForChild("StudKit")
local React = require(Kit.Packages).React
local Window = require(Kit.Components.Window)
local ActionBar = require(Kit.Components.ActionBar)
local ItemCell = require(Kit.Components.ItemCell)
local Pill = require(Kit.Components.Pill)
local ComparePills = require(Kit.Components.ComparePills)
local KeyTile = require(Kit.Components.KeyTile)
local Badge = require(Kit.Components.Badge)
local ProgressBar = require(Kit.Components.ProgressBar)
local Countdown = require(Kit.Components.Countdown)
local TextField = require(Kit.Components.TextField)
local Tabs = require(Kit.Components.Tabs)
local SectionLabel = require(Kit.Components.SectionLabel)
local Chevron = require(Kit.Primitives.Chevron)
local Util = require(script.Parent.Parent.Util)
local e = React.createElement

local function Menus()
	local tab, setTab = React.useState("inbox")
	local side, setSide = React.useState("pets")
	local code, setCode = React.useState("")
	local note, setNote = React.useState("Love the rockets!")
	local endsAt = React.useMemo(function()
		return workspace:GetServerTimeNow() + 2 * 86400 + 3600 * 5 + 61
	end, {})
	local noop = function() end

	local cells = {
		e(ItemCell, { name = "Chicken", image = "egg", stat = { icon = "speed", text = "x1.08" }, checked = true }),
		e(ItemCell, { name = "Maltese", image = "heart", stat = { icon = "speed", text = "x1.02" }, selected = true, selectedVariant = "cyan" }),
		e(ItemCell, { name = "Rocket Pup", image = "rocket", stat = { icon = "speed", text = "x1.25" }, tag = "LIMITED", new = true }),
		e(ItemCell, { name = "Frosty", image = "snowflake", stat = { icon = "speed", text = "x1.12" }, count = 3 }),
		e(ItemCell, { name = "Mole", image = "key", stat = { text = "x2" }, state = "locked" }),
		e(ItemCell, { name = "Secret", image = "gem", state = "undiscovered" }),
		e(ItemCell, { name = "Ember", image = "fire", rarity = "Mythic", stat = { icon = "speed", text = "x3" } }),
	}
	local cellRow: any = {
		Layout = e("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 12),
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
		}),
	}
	for i, c in cells do
		cellRow["C" .. i] = e("Frame", { Size = UDim2.fromOffset(120, 124), BackgroundTransparency = 1, LayoutOrder = i }, { C = c })
	end

	return e("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, {
		Pets = e(Window, {
			title = "Pets",
			icon = "paw",
			headerVariant = "cyan",
			size = Vector2.new(960, 470),
			AnchorPoint = Vector2.new(0, 0),
			Position = UDim2.fromOffset(40, 40),
			onClose = noop,
			chips = {
				{ icon = "paw", text = "3/3", onPlus = noop, warn = true, tooltip = "Pets out" },
				{ icon = "bag", text = "7/50", onPlus = noop, plusTag = { price = 99 } },
			},
			line = "Equip up to 3 pets!",
			footer = e(ActionBar, {
				size = "md",
				actions = {
					{ text = "Equip Best", disabled = true, reason = "YOUR BEST ARE OUT" },
					{ text = "Unequip All", variant = "danger" },
				},
			}),
		}, {
			Cells = e("Frame", { Size = UDim2.new(1, 0, 0, 130), Position = UDim2.fromOffset(0, 8), BackgroundTransparency = 1 }, cellRow),
		}),
		Inbox = e(Window, {
			title = "Mail",
			icon = "mail",
			headerVariant = "purple",
			size = Vector2.new(740, 420),
			AnchorPoint = Vector2.new(0, 0),
			Position = UDim2.fromOffset(260, 590),
			onClose = noop,
			headerContent = e(Tabs, {
				placement = "header",
				items = { { id = "inbox", label = "Inbox", variant = "blue" }, { id = "sent", label = "Sent", variant = "orange" } },
				selected = tab,
				onSelect = setTab,
			}),
			overlay = {
				Side = e(Tabs, {
					placement = "outside",
					items = {
						{ id = "pets", label = "Pets", icon = "paw", variant = "cyan" },
						{ id = "codes", label = "Codes", icon = "codes", variant = "lime" },
						{ id = "quests", label = "Quests", icon = "quests", variant = "orange" },
					},
					selected = side,
					onSelect = setSide,
				}),
			},
			empty = { icon = "mail", text = "No mail yet", action = { text = "Find Codes", icon = "codes" } },
		}, {}),

		Right = e("Frame", {
			Position = UDim2.fromOffset(1060, 30),
			Size = UDim2.fromOffset(820, 1020),
			BackgroundTransparency = 1,
		}, {
			L1 = e(SectionLabel, { text = "Pills + chevrons", TextSize = 34, gap = 0, Size = UDim2.new(1, 0, 0, 40) }),
			Pills = e("Frame", { Position = UDim2.fromOffset(0, 56), Size = UDim2.new(1, 0, 0, 100), BackgroundTransparency = 1 }, {
				A = e(Pill, { text = "x3 Speed", icon = "speed", variant = "info", size = "sm", Position = UDim2.fromOffset(0, 20) }),
				C = e(Chevron, { size = 56, pulse = true, Position = UDim2.fromOffset(218, 20) }),
				B = e(Pill, { text = "Max Lvl. 125", icon = "star", variant = "orange", Position = UDim2.fromOffset(300, 10) }),
				D = e(Pill, { text = "Locked", icon = "lock", variant = "grey", size = "sm", width = 190, disabled = true, Position = UDim2.fromOffset(600, 20) }),
			}),
			Max = e(ComparePills, {
				width = 560,
				maxed = true,
				before = { title = "Rebirth 9" },
				rows = { { icon = "speed", before = "x9 Speed", variant = "info" } },
				Position = UDim2.fromOffset(0, 160),
			}),
			Keys = e("Frame", { Position = UDim2.fromOffset(0, 330), Size = UDim2.new(1, 0, 0, 160), BackgroundTransparency = 1 }, {
				E = e(KeyTile, { letter = "E", label = "Open", icon = "egg", variant = "info", keyCode = Enum.KeyCode.E }),
				R = e(KeyTile, { letter = "R", label = "x3 Open", icon = "egg", variant = "gold", Position = UDim2.fromOffset(180, 0), tag = { text = "BEST!", style = "best", rotation = 12 } }),
				Q = e(KeyTile, { letter = "Q", label = "Auto: ON", icon = "boost", variant = "pink", selected = true, Position = UDim2.fromOffset(360, 0) }),
				X = e(KeyTile, { letter = "F", label = "Locked", variant = "neutral", disabled = true, Position = UDim2.fromOffset(540, 0) }),
			}),
			Badges = e("Frame", { Position = UDim2.fromOffset(0, 520), Size = UDim2.new(1, 0, 0, 80), BackgroundTransparency = 1 }, {
				Source = e(Badge, { kind = "source", text = "Daily Reward", TextSize = 38, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5) }),
				Stamp = e(Badge, { kind = "stamp", text = "SOLD OUT", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 370, 0.5, 0) }),
				Time = e(Countdown, { endsAt = endsAt, prefix = "Ends in ", style = "pink", TextSize = 30, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0) }),
			}),
			Bar = e(ProgressBar, {
				current = 2100,
				max = 3420,
				icon = "trophy",
				unit = "Wins",
				variant = "currency",
				size = Vector2.new(640, 62),
				Position = UDim2.fromOffset(0, 620),
			}),
			Code = e(TextField, {
				value = code,
				onChange = setCode,
				placeholder = "Enter a code",
				maxLength = 20,
				counter = true,
				size = Vector2.new(640, 80),
				Position = UDim2.fromOffset(0, 710),
			}),
			Note = e(TextField, {
				value = note,
				onChange = setNote,
				multiline = true,
				counter = true,
				size = Vector2.new(640, 190),
				Position = UDim2.fromOffset(0, 810),
			}),
		}),
	})
end

return Menus
