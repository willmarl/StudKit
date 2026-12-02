-- Gallery page: two composed windows (a Rebirth-style compare window with progress + premium
-- skip, and a Welcome-Back style reward window with an inset stat box) + a galaxy window.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = ReplicatedStorage:WaitForChild("StudKit")
local React = require(Kit.Packages).React
local Window = require(Kit.Components.Window)
local Button = require(Kit.Components.Button)
local ProgressBar = require(Kit.Components.ProgressBar)
local CurrencyCounter = require(Kit.Components.CurrencyCounter)
local ItemCard = require(Kit.Components.ItemCard)
local StrokedText = require(Kit.Primitives.StrokedText)
local Inset = require(Kit.Primitives.Inset)
local Icon = require(Kit.Primitives.Icon)
local Provider = require(Kit.Core.Provider)
local e = React.createElement

local function Arrow(props)
	return e(Icon, { image = "plus", size = 0, Size = UDim2.fromOffset(0, 0), Position = props.Position })
end

local function Rebirth(props)
	local theme = Provider.useTheme()
	local glass = theme.preset.recipe == "glass"
	local ink = if glass then "white" else "white"
	return e(Window, {
		title = "Rebirth",
		icon = "star",
		headerVariant = "pink",
		size = Vector2.new(780, 600),
		Position = props.Position,
		AnchorPoint = Vector2.new(0, 0),
		onClose = function() end,
		ZIndex = 5,
	}, {
		Warn = e(StrokedText, {
			Text = "Rebirth resets your level!",
			style = "error",
			TextSize = 40,
			Size = UDim2.new(1, 0, 0, 46),
		}),
		L = e(StrokedText, {
			Text = "Rebirth 3",
			TextSize = 38,
			style = ink,
			Position = UDim2.fromOffset(0, 50),
			Size = UDim2.new(0.42, 0, 0, 44),
		}),
		R = e(StrokedText, {
			Text = "Rebirth 4",
			TextSize = 38,
			style = ink,
			Position = UDim2.new(0.58, 0, 0, 50),
			Size = UDim2.new(0.42, 0, 0, 44),
		}),
		A1 = e(Button, {
			text = "x2.5 Speed",
			variant = "info",
			bigIcon = "star",
			Size = UDim2.new(0.42, 0, 0, 72),
			Position = UDim2.fromOffset(0, 104),
			shine = false,
		}),
		A2 = e(Button, {
			text = "x3 Speed",
			variant = "info",
			bigIcon = "star",
			Size = UDim2.new(0.42, 0, 0, 72),
			Position = UDim2.new(0.58, 0, 0, 104),
			shine = false,
		}),
		B1 = e(Button, {
			text = "Max Lvl. 100",
			variant = "currency",
			bigIcon = "trophy",
			Size = UDim2.new(0.42, 0, 0, 72),
			Position = UDim2.fromOffset(0, 192),
			shine = false,
		}),
		B2 = e(Button, {
			text = "Max Lvl. 125",
			variant = "currency",
			bigIcon = "trophy",
			Size = UDim2.new(0.42, 0, 0, 72),
			Position = UDim2.new(0.58, 0, 0, 192),
			shine = false,
		}),
		Arrow1 = e(StrokedText, {
			Text = ">",
			TextSize = 64,
			style = "info",
			Position = UDim2.new(0.42, 0, 0, 104),
			Size = UDim2.new(0.16, 0, 0, 72),
		}),
		Arrow2 = e(StrokedText, {
			Text = ">",
			TextSize = 64,
			style = "info",
			Position = UDim2.new(0.42, 0, 0, 192),
			Size = UDim2.new(0.16, 0, 0, 72),
		}),
		Bar = e(ProgressBar, {
			current = 65,
			max = 100,
			label = "Level 65/100",
			variant = "currency",
			size = Vector2.new(690, 60),
			Position = UDim2.fromOffset(0, 288),
		}),
		Go = e(Button, {
			text = "Rebirth",
			variant = "success",
			disabled = true,
			size = "lg",
			Size = UDim2.new(0.47, 0, 0, 91),
			Position = UDim2.new(0, 0, 1, -100),
		}),
		Skip = e(Button, {
			text = "Skip Rebirth",
			variant = "rainbow",
			size = "lg",
			Size = UDim2.new(0.47, 0, 0, 91),
			Position = UDim2.new(0.53, 0, 1, -100),
			caption = { text = "KEEP LEVELS!" },
		}),
	})
end

local function WelcomeBack(props)
	return e(Window, {
		title = "Welcome Back!",
		icon = "star",
		headerVariant = "cyan",
		size = Vector2.new(700, 520),
		Position = props.Position,
		AnchorPoint = Vector2.new(0, 0),
		onClose = function() end,
		ZIndex = 5,
	}, {
		Sub = e(StrokedText, {
			Text = "While you were away you earned:",
			TextSize = 30,
			Size = UDim2.new(1, 0, 0, 40),
		}),
		Box = e(Inset, {
			Position = UDim2.new(0.5, 0, 0, 56),
			AnchorPoint = Vector2.new(0.5, 0),
			Size = UDim2.new(0.86, 0, 0, 150),
		}, {
			Counter = e(CurrencyCounter, {
				value = 115710,
				icon = "coin",
				style = "cash",
				prefix = "$",
				height = 100,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
			}),
		}),
		Claim = e(Button, {
			text = "Claim",
			variant = "success",
			size = "lg",
			Size = UDim2.new(0.46, 0, 0, 87),
			Position = UDim2.new(0, 0, 1, -96),
		}),
		Claim3 = e(Button, {
			text = "Claim 3x",
			variant = "premium",
			size = "lg",
			Size = UDim2.new(0.46, 0, 0, 87),
			Position = UDim2.new(0.54, 0, 1, -96),
			tag = { price = 45 },
		}),
	})
end

local function Daily(props)
	local cards = {}
	local items = {
		{ "Day 1", "coin", "Legendary", "+15 Wins", "claimed" },
		{ "Day 2", "star", "Rare", "+5,000 Speed", "normal" },
		{ "Day 3", "trophy", "Legendary", "+25 Wins", "normal" },
		{ "Day 4", "gift", "Epic", "Mystery Pet", "locked" },
	}
	for i, it in items do
		cards["C" .. i] = e(ItemCard, {
			name = it[1],
			image = it[2],
			rarity = it[3],
			sub = it[4],
			state = it[5],
			size = Vector2.new(150, 190),
			background = "sunburst",
			Position = UDim2.fromOffset((i - 1) * 166, 0),
		})
	end
	return e(Window, {
		title = "Daily Rewards",
		icon = "gift",
		headerVariant = "cyan",
		size = Vector2.new(740, 400),
		Position = props.Position,
		AnchorPoint = Vector2.new(0, 0),
		galaxy = true,
		onClose = function() end,
		ZIndex = 5,
	}, cards)
end

local function Windows()
	return e("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, {
		Rebirth = e(Rebirth, { Position = UDim2.fromOffset(60, 60) }),
		Welcome = e(WelcomeBack, { Position = UDim2.fromOffset(960, 60) }),
		Daily = e(Daily, { Position = UDim2.fromOffset(960, 640) }),
	})
end

return Windows
