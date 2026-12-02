-- Gallery page: rows and live-feature pieces (docs/MENUS.md M8-M10, M4, M6, M13). ListRows (a
-- milestone with its bar and a locked action, the equipped one selected, a price stack, a source
-- line), PlayerRows (medals, a value, a gift action that can't be taken and why), every DayCard
-- state, a BuyLadder, and a Confirm dialog.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = ReplicatedStorage:WaitForChild("StudKit")
local React = require(Kit.Packages).React
local ListRow = require(Kit.Components.ListRow)
local PlayerRow = require(Kit.Components.PlayerRow)
local DayCard = require(Kit.Components.DayCard)
local BuyLadder = require(Kit.Components.BuyLadder)
local Confirm = require(Kit.Components.Confirm)
local Icons = require(Kit.Core.Icons)
local e = React.createElement

local function Rows()
	local unlockAt = React.useMemo(function()
		return workspace:GetServerTimeNow() + 17 * 3600 + 25 * 60 + 44
	end, {})
	local W = 880
	local H = 170
	local function at(y)
		return UDim2.fromOffset(40, y)
	end
	return e("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, {
		Locked = e(ListRow, {
			tone = "red",
			icon = "trophy",
			title = "Unlucky",
			sub = "Fall 10 Times",
			progress = { current = 6, max = 10 },
			action = { text = "Locked", variant = "neutral", disabled = true },
			size = Vector2.new(W, H),
			Position = at(30),
		}),
		Equipped = e(ListRow, {
			tone = "blue",
			icon = "titles",
			title = "Speed Demon",
			sub = "Reach 10K Speed",
			status = "Owned",
			action = { text = "Unequip!", variant = "danger" },
			selected = true,
			size = Vector2.new(W, H),
			Position = at(30 + (H + 16)),
		}),
		Prices = e(ListRow, {
			tone = "purple",
			icon = "trails",
			title = "Magic Trail",
			sub = "x5 Speed",
			price = { { amount = 1500, currency = "trophy" }, { amount = 180, old = 1599 } },
			size = Vector2.new(W, H),
			Position = at(30 + 2 * (H + 16)),
		}),
		Source = e(ListRow, {
			tone = "orange",
			icon = "fire",
			title = "Ember Trail",
			sub = "x2 Speed",
			chips = { { icon = "spin", text = "+2 spins", done = true }, { icon = "coin", text = "+500" } },
			source = "Wheel prize",
			size = Vector2.new(W, H),
			Position = at(30 + 3 * (H + 16)),
		}),
		P1 = e(PlayerRow, {
			displayName = "Builder Bee",
			name = "builderbee",
			image = Icons.friends,
			rank = 1,
			value = { icon = "trophy", text = "9.1M" },
			size = Vector2.new(W, 120),
			Position = at(30 + 4 * (H + 16)),
		}),
		P2 = e(PlayerRow, {
			displayName = "Rocket Rae",
			name = "rocketrae",
			image = Icons.friends,
			action = { text = "GIFT!", disabled = true, reason = "Has it" },
			size = Vector2.new(W, 120),
			Position = at(30 + 4 * (H + 16) + 136),
		}),
		P3 = e(PlayerRow, {
			displayName = "You",
			name = "player",
			image = Icons.friends,
			rank = 12,
			you = true,
			value = { icon = "trophy", text = "12.4K" },
			action = { text = "GIFT!" },
			size = Vector2.new(W, 120),
			Position = UDim2.fromOffset(1000, 30),
		}),
		Days = e("Frame", { Position = UDim2.fromOffset(1000, 200), Size = UDim2.fromOffset(880, 250), BackgroundTransparency = 1 }, {
			D1 = e(DayCard, { label = "Day 1", reward = "+1,500 Speed", image = "speed", variant = "info", state = "claimed", Position = UDim2.fromOffset(0, 24) }),
			D2 = e(DayCard, { label = "Day 2", reward = "+15 Wins", image = "trophy", variant = "orange", state = "claimable", Position = UDim2.fromOffset(186, 24) }),
			D3 = e(DayCard, { label = "Day 3", reward = "+5,000 Speed", image = "speed", variant = "info", state = "upcoming", unlocksAt = unlockAt, Position = UDim2.fromOffset(372, 24) }),
			D4 = e(DayCard, { label = "Day 4", reward = "+50 Wins", image = "trophy", variant = "orange", state = "missed", Position = UDim2.fromOffset(558, 24) }),
			D7 = e(DayCard, { label = "Day 7", reward = "Mega Rocket", image = "rocket", grand = true, state = "upcoming", unlocksAt = unlockAt + 5 * 86400, size = Vector2.new(150, 226), Position = UDim2.fromOffset(730, 0) }),
		}),
		Ladder = e(BuyLadder, {
			items = {
				{ price = 27, caption = "Buy 1" },
				{ price = 45, caption = "Buy 3" },
				{ price = 72, caption = "Buy 5" },
				{ price = 180, caption = "Buy 10" },
			},
			best = 4,
			curveRadius = 400,
			Position = UDim2.fromOffset(1000, 500),
		}),
		Confirm = e(Confirm, {
			question = "Recycle 2 Moles for 40 Gems?",
			yes = "Recycle",
			no = "Keep",
			yesVariant = "danger",
			onYes = function() end,
			onNo = function() end,
			AnchorPoint = Vector2.new(0, 0),
			Position = UDim2.fromOffset(1290, 600),
			size = nil,
		}),
	})
end

return Rows
