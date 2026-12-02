-- Gallery page: the default HUD layout map (docs/STYLE.md "Layout map"), built only from kit
-- components and Theme.layout tokens. On touch devices it applies the mobile rules (2x2 + More,
-- max 2 offers, no bottom corners, smaller CTA) and shows the thumbstick / jump zones.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = ReplicatedStorage:WaitForChild("StudKit")
local React = require(Kit.Packages).React
local Provider = require(Kit.Core.Provider)
local Button = require(Kit.Components.Button)
local HudButton = require(Kit.Components.HudButton)
local CurrencyCounter = require(Kit.Components.CurrencyCounter)
local ProgressBar = require(Kit.Components.ProgressBar)
local Toast = require(Kit.Components.Toast)
local StrokedText = require(Kit.Primitives.StrokedText)
local Icon = require(Kit.Primitives.Icon)
local HudLayout = require(Kit.Core.HudLayout)
local e = React.createElement

local NAV = {
	{ "Shop", "coin", "gold", "!" },
	{ "Rebirth", "star", "pink" },
	{ "Trails", "sparkle", "purple" },
	{ "Pets", "gift", "cyan" },
	{ "Worlds", "trophy", "green" },
	{ "Titles", "star", "magenta" },
}

local function Hud()
	local theme = Provider.useTheme()
	local sc = Provider.useScale()
	local L = theme.layout
	local design: Vector2 = sc.design
	local safe = sc.safe
	local touch = sc.touch
	local children: any = {}

	-- currency counter above the nav grid (positions from Core/HudLayout)
	local count = if touch then 3 else 6
	local hud = HudLayout.compute(design, safe, L, sc.scale, {
		touch = touch,
		navCount = if touch then 4 else 6,
		counters = { L.counter.height },
		offerCount = 3,
		rightSquares = 2,
	})
	children.Counter = e(CurrencyCounter, {
		value = 2110,
		icon = "trophy",
		onPlus = function() end,
		Position = HudLayout.position(hud.counters[1]),
	})
	local nav = {}
	for i = 1, count do
		local n = NAV[i]
		nav["N" .. i] = e(HudButton, {
			label = n[1],
			icon = n[2],
			variant = n[3],
			badge = n[4],
			Position = HudLayout.position(hud.nav.cells[i]),
		})
	end
	if touch then
		nav.More = e(HudButton, {
			label = "More",
			icon = "plus",
			variant = "grey",
			Position = HudLayout.position(hud.nav.cells[4]),
		})
	end
	children.Nav = e("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, nav)

	-- right column (Core/HudLayout `right`): offers with the price over the top-left corner, then
	-- the squares (touch: they collapse into "More")
	local offers = {
		{ "4x Speed", "rainbow", "star", 99 },
		{ "2x Wins", "currency", "trophy", 45 },
		{ "Starter", "premium", "gift", 27 },
	}
	for i, r in hud.right.offers do
		local o = offers[i]
		children["Offer" .. i] = e(Button, {
			text = o[1],
			variant = o[2],
			bigIcon = o[3],
			glow = true,
			size = "md",
			textSize = 36,
			Size = UDim2.fromOffset(r.w, r.h),
			Position = HudLayout.position(r),
			tag = { price = o[4], TextSize = if touch then 26 else 30, AnchorPoint = Vector2.new(0.12, 0.62), Position = UDim2.fromOffset(0, 0), rotation = 0 },
			animateRainbow = true,
		})
	end
	local squares = { { "Troll", "lock", "purple" }, { "Items", "gift", "orange" } }
	for i, r in hud.right.squares do
		local q = squares[i]
		children["Square" .. i] = e(HudButton, {
			label = q[1],
			icon = q[2],
			variant = q[3],
			size = r.w,
			Position = HudLayout.position(r),
		})
	end
	if hud.right.more then
		children.MoreRight = e(HudButton, {
			label = "More",
			icon = "plus",
			variant = "dark",
			size = hud.right.more.w,
			Position = HudLayout.position(hud.right.more),
		})
	end

	-- top centre: one CTA + secondary chip, status line
	local cta = if touch then L.cta.sizeTouch else L.cta.size
	children.Cta = e(Button, {
		text = "FIGHT",
		variant = "cta",
		size = "xl",
		Size = UDim2.fromOffset(cta.X, cta.Y),
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, L.cta.y),
	})
	children.Auto = e(Button, {
		text = "AUTO: OFF",
		variant = "danger",
		size = "sm",
		Size = UDim2.fromOffset(L.cta.secondary.X, L.cta.secondary.Y),
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0.5, cta.X / 2 + 16, 0, L.cta.y + cta.Y / 2),
	})
	children.Status = e(StrokedText, {
		Text = "Your bot earns $615.96K/day offline!",
		style = "lime",
		TextSize = 30,
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, L.statusY),
		AutomaticSize = Enum.AutomaticSize.XY,
	})
	children.Announce = e("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0, math.max(design.Y * L.announceY, L.statusY + 44) + 28),
		Size = UDim2.fromOffset(900, 56),
		BackgroundTransparency = 1,
	}, { T = e(Toast, { kind = "info", text = "Saved to Slot 1!", icon = "check", persist = true, width = 900 }) })

	-- top-right unframed icons (daily, spin)
	local tr = {}
	for i, it in { { "Daily", "gift" }, { "Spin!", "star" } } do
		tr["I" .. i] = e("Frame", { Size = UDim2.fromOffset(84, 100), BackgroundTransparency = 1, LayoutOrder = i }, {
			Icon = e(
				Icon,
				{ image = it[2], size = 76, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0) }
			),
			Label = e(StrokedText, {
				Text = it[1],
				TextSize = 22,
				AnchorPoint = Vector2.new(0.5, 1),
				Position = UDim2.fromScale(0.5, 1),
				AutomaticSize = Enum.AutomaticSize.XY,
			}),
		})
	end
	tr.Layout = e("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		Padding = UDim.new(0, 10),
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
	})
	children.TopRight = e("Frame", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -safe.right + 2, 0, L.cta.y),
		Size = UDim2.fromOffset(200, 100),
		BackgroundTransparency = 1,
	}, tr)

	-- bottom-centre stack: stat line, bar, quick-buy row (bar width == row width)
	local barW = math.min(L.bar.size.X, design.X * (if touch then L.bar.maxWidthTouch else L.bar.maxWidth))
	local rowH = L.buyRow.height
	local bottom = design.Y - safe.bottom
	-- on touch the stack moves right so it clears the thumbstick zone (left 40%, lower 40%)
	local stackX = if touch then math.max(design.X / 2, design.X * L.thumbZone.width + barW / 2 + 16) else design.X / 2
	local plusW = rowH
	local nBuy = if touch then 2 else 3
	local buyW = (barW - plusW - nBuy * L.buyRow.gap) / nBuy
	local buys = {}
	local labels = { { "+100K", "info" }, { "+1M", "premium" }, { "+10M", "currency" } }
	for i = 1, nBuy do
		buys["B" .. i] = e(Button, {
			text = labels[i][1],
			variant = labels[i][2],
			bigIcon = "star",
			size = "sm",
			Size = UDim2.fromOffset(buyW, rowH),
			Position = UDim2.fromOffset((i - 1) * (buyW + L.buyRow.gap), 0),
		})
	end
	buys.Plus = e(Button, {
		text = "+",
		variant = "success",
		size = "sm",
		Size = UDim2.fromOffset(plusW, rowH),
		Position = UDim2.new(1, -plusW, 0, 0),
	})
	children.BuyRow = e("Frame", {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.fromOffset(stackX, bottom),
		Size = UDim2.fromOffset(barW, rowH),
		BackgroundTransparency = 1,
	}, buys)
	children.Bar = e(ProgressBar, {
		value = 0.42,
		leftLabel = "Level 69",
		rightLabel = "7,260/301.71K",
		label = false,
		variant = "info",
		size = Vector2.new(barW, L.bar.size.Y),
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.fromOffset(stackX, bottom - rowH - L.bottomGap),
	})
	children.Stat = e(StrokedText, {
		Text = "Speed: 7.42M",
		TextSize = 44,
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.fromOffset(stackX, bottom - rowH - L.bar.size.Y - 2 * L.bottomGap),
		AutomaticSize = Enum.AutomaticSize.XY,
	})
	children.Sat = e(StrokedText, {
		Text = "x2.8 Multiplier",
		style = "purple",
		TextSize = 24,
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromOffset(stackX - barW / 2 + 6, bottom - rowH - L.bar.size.Y - L.bottomGap + 4),
		AutomaticSize = Enum.AutomaticSize.XY,
	})

	if not touch then
		children.Friend = e("Frame", {
			AnchorPoint = Vector2.new(1, 1),
			Position = UDim2.new(1, -safe.right, 0, bottom),
			Size = UDim2.fromOffset(110, 110),
			BackgroundTransparency = 1,
		}, {
			Icon = e(Icon, { image = "gift", size = 100, Position = UDim2.fromOffset(5, 0) }),
			Pct = e(StrokedText, {
				Text = "+0%",
				style = "error",
				TextSize = 36,
				AnchorPoint = Vector2.new(0.5, 1),
				Position = UDim2.fromScale(0.5, 1),
				AutomaticSize = Enum.AutomaticSize.XY,
			}),
		})
	else
		-- visualise the zones the HUD must keep clear on touch
		children.Thumb = e("Frame", {
			Position = UDim2.fromOffset(0, design.Y * L.thumbZone.fromY),
			Size = UDim2.new(L.thumbZone.width, 0, 1 - L.thumbZone.fromY, 0),
			BackgroundColor3 = Color3.fromRGB(255, 60, 60),
			BackgroundTransparency = 0.8,
			BorderSizePixel = 0,
			ZIndex = 0,
		})
		children.Jump = e("Frame", {
			AnchorPoint = Vector2.new(1, 1),
			Position = UDim2.fromScale(1, 1),
			Size = UDim2.fromOffset(L.jumpZoneSmall.X / sc.scale, L.jumpZoneSmall.Y / sc.scale),
			BackgroundColor3 = Color3.fromRGB(255, 60, 60),
			BackgroundTransparency = 0.8,
			BorderSizePixel = 0,
			ZIndex = 0,
		})
	end

	return e("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, children)
end

return Hud
