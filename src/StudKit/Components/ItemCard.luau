-- StudKit/Components/ItemCard
-- Collection / shop / odds card on a rarity background. Cards don't press, so no lip.
-- Backgrounds: "stripes" (2-tone diagonal, Glass default), "sunburst" (rays behind the art,
-- Toy default), "plain". Secret = black chrome with a glint; Prismatic = scrolling pastel
-- rainbow + sparkles. States: normal, owned/equipped (green check overhangs the top-right),
-- locked (lock icon + "Locked", art dimmed), undiscovered (black silhouette + "???"),
-- claimed (dark teal, greyed art, big check).
-- `layout = "shop"` (docs/MENUS.md M2, 4.10): the name at the top, the art centred, an aqua gift
-- button bottom-left (`onGift`), the price as a bare icon + number bottom-right, and the whole
-- card is the buy button. In the price's place instead: "Owned" (state owned), a SOON pill
-- (`soon`), a neutral requirement pill (`requires = "Needs x4"`), a pink source line (`source =
-- "Wheel prize"`, for what can't be bought here) or, sold out, a SOLD OUT stamp (state soldOut).

local Packages = require(script.Parent.Parent.Packages)
local React = Packages.React
local Provider = require(script.Parent.Parent.Core.Provider)
local Assets = require(script.Parent.Parent.Core.Assets)
local Color = require(script.Parent.Parent.Core.Color)
local Motion = require(script.Parent.Parent.Core.Motion)
local Surface = require(script.Parent.Parent.Primitives.Surface)
local Pressable = require(script.Parent.Parent.Primitives.Pressable)
local StrokedText = require(script.Parent.Parent.Primitives.StrokedText)
local Icon = require(script.Parent.Parent.Primitives.Icon)
local Sunburst = require(script.Parent.Parent.Primitives.Sunburst)
local Sparkles = require(script.Parent.Parent.Primitives.Sparkles)
local Badge = require(script.Parent.Badge)
local PriceChip = require(script.Parent.PriceChip)
local IconButton = require(script.Parent.IconButton)
local MenuLayout = require(script.Parent.Parent.Core.MenuLayout) -- (the sub line's fit)
local World = require(script.Parent.Parent.Core.World) -- (a shop tag's width: it clears the name and fits the card)

local e = React.createElement
local PRISMATIC = Color.hexList(Color.PRISMATIC)

local SECRET_FILL = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromHex("#1E1E24")),
	ColorSequenceKeypoint.new(0.55, Color3.fromHex("#5A5C68")),
	ColorSequenceKeypoint.new(1, Color3.fromHex("#CBCDD7")),
})

--[[
	props:
	  name, image (Assets key / id, or an element such as Primitives/ModelView), rarity
	                (default "Common")
	  sub           second line ("1 in 1,008", "54%", "x1.08"); shop: one gold line over the art's
	                foot, above the price row (what a pack gives: "+2,500 Coins")
	  count         number -> "x2" top-right
	  state         "normal" | "owned" | "equipped" | "locked" | "undiscovered" | "claimed"
	                | "soldOut" (shop)
	  layout        "card" (default) | "shop" (see above)
	  hideName      no name line (a detail panel already titles the card)
	  onGift        shop: shows the gift button bottom-left
	  soon, requires, source   shop: what shows in the price's place (see above)
	  background    "stripes" | "sunburst" | "plain"   (default per preset)
	  variant       colour override (shop cards by colour instead of rarity)
	  badge         Badge props overhanging the top-right ({ text = "OP!" }); shop: under the name
	                line, low enough that a long tilted tag never covers the name, and with no
	                TextSize sized so the tilted tag stays inside the card's width (badgeSize)
	  price         { amount, currency?, style?, format?, old? } PriceChip straddling the bottom edge
	  selected      white outline (the picked card)
	  size          Vector2 (default 180 x 210)
	  minText       design px the name and sub line never draw under (a phone's text
	                floor, MenuLayout.minText): the sub wraps onto up to three lines, the art moves up
	  onActivated
	  Position, AnchorPoint, LayoutOrder, ZIndex
]]
--[[
	badgeSize(text, size, rotation?) -> TextSize: a shop card's tag at the usual 17% of the card's
	height, smaller when its tilted box (text width + 12%, the tilt's overhang) would pass the
	card's width less 16 ("BEST VALUE" ran past a 220-wide card). Never under 12.
]]
local function badgeSize(text: string?, size: Vector2, rotation: number?): number
	local w1 = math.max(World.textWidth(text or "", 1), 0.5)
	local r = math.rad(math.abs(rotation or 12))
	local per = w1 * 1.12 * math.cos(r) + 1.15 * math.sin(r) -- (the box's width per px of TextSize)
	return math.max(12, math.floor(math.min(size.Y * 0.17, (size.X - 16) / per)))
end

local function ItemCard(props: any)
	local theme = Provider.useTheme()
	local glass = theme.preset.recipe == "glass"
	local size: Vector2 = props.size or Vector2.new(180, 210)
	local rarity = theme:rarityInfo(props.rarity or "Common")
	local state = props.state or "normal"
	local background = props.background or (if glass then "stripes" else "sunburst")
	local prismatic = rarity.special == "rainbow" and props.variant == nil
	local secret = rarity.special == "chrome" and props.variant == nil
	local prismaticFill = Motion.useCycle(PRISMATIC, 4, prismatic)
	local card = theme.preset.card

	local slab = if props.variant then theme:slab(props.variant) else rarity.slab
	local fill, fillRotation = nil, nil
	if state == "claimed" then
		-- (theme.accents.claimed: Toy / Glass dark teal #18343B -> #032238)
		fill, fillRotation = ColorSequence.new(theme.accents.claimed.top, theme.accents.claimed.bottom), 90
	elseif prismatic then
		fill, fillRotation = prismaticFill, 45
	elseif secret then
		fill, fillRotation = SECRET_FILL, 45
	elseif glass and background == "stripes" and props.variant == nil then
		fill, fillRotation = ColorSequence.new(rarity.stripeDark), 90
	end

	local nameSize = math.max(20, math.floor(size.Y * 0.11), props.minText or 0) -- (minText: the text floor)
	local subSize = math.max(16, math.floor(size.Y * 0.075), props.minText or 0) -- (minText: the text floor)
	-- with a text floor the sub line wraps onto up to three lines (MenuLayout.wrapText)
	local subFit = if props.minText and props.sub then MenuLayout.wrapText(props.sub, subSize, size.X - 10, 3) else nil
	local subH = if subFit then math.ceil(subFit.lines * subFit.size * MenuLayout.LINE_HEIGHT) + 4 else subSize + 4
	local dimArt = state == "locked" or state == "claimed"
	local silhouette = state == "undiscovered"
	local name = if silhouette then "???" else props.name
	local hasCheck = state == "owned" or state == "equipped"
	local priceSize = math.max(24, math.floor(size.Y * 0.13))
	local shop = props.layout == "shop"
	local soldOut = state == "soldOut"
	local lift = if props.price and not shop then math.floor(priceSize * 0.55) else 0
	if soldOut then
		dimArt = true
	end

	return e(Pressable, {
		Size = UDim2.fromOffset(size.X, size.Y),
		Position = props.Position,
		AnchorPoint = props.AnchorPoint,
		LayoutOrder = props.LayoutOrder,
		ZIndex = props.ZIndex,
		hoverScale = theme.preset.cardHoverScale,
		pressScale = 0.97,
		onActivated = if soldOut then nil else props.onActivated,
		render = function(press)
			local face: any = {}
			if background == "stripes" and state ~= "claimed" and Assets.has(Assets.stripes) then
				face.Stripes = e("ImageLabel", {
					Size = UDim2.fromScale(1, 1),
					BackgroundTransparency = 1,
					Image = Assets.stripes,
					ScaleType = Enum.ScaleType.Tile,
					TileSize = UDim2.fromOffset(72, 72),
					ImageColor3 = if secret
						then Color3.fromHex("#B0B2BC")
						elseif glass then rarity.stripeLight
						else Color3.new(1, 1, 1),
					ImageTransparency = if secret then 0.82 elseif glass then 0.15 elseif prismatic then 0.8 else 0.86,
					ZIndex = 1,
				}, { Corner = e("UICorner", { CornerRadius = UDim.new(0, card.radius - card.outline - card.rim) }) })
			end
			if background == "sunburst" and state ~= "claimed" then
				-- clipped to the face (rays must never spill outside the card)
				face.Rays = e("Frame", {
					Size = UDim2.fromScale(1, 1),
					BackgroundTransparency = 1,
					ClipsDescendants = true,
					ZIndex = 1,
				}, {
					Rays = e(Sunburst, {
						Size = UDim2.fromScale(1.5, 1.5),
						Position = UDim2.fromScale(0.5, 0.45),
						transparency = if secret then 0.85 else 0.72,
					}),
				})
			end
			if props.image then
				face.Art = e("Frame", {
					Size = UDim2.fromScale(1, 1),
					BackgroundTransparency = 1,
					ZIndex = 2,
					ClipsDescendants = false,
				}, {
					Art = e(Icon, {
						image = props.image,
						Size = if props.minText and not shop then UDim2.fromScale(0.5, 0.5) else UDim2.fromScale(0.66, 0.66), -- (minText: the art makes room for the sub lines)
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.fromScale(0.5, if shop then 0.5 elseif props.minText then 0.32 else 0.44),
						color = if silhouette
							then Color3.new(0, 0, 0)
							elseif dimArt then Color3.fromRGB(110, 110, 110)
							else nil,
						transparency = if state == "claimed" then 0.35 else nil,
					}),
				})
			end
			if prismatic then
				face.Sparkles = e(Sparkles, {
					points = { { 0.2, 0.22, 26 }, { 0.82, 0.3, 20 }, { 0.7, 0.68, 24 } },
					color = Color3.new(1, 1, 1),
					ZIndex = 3,
				})
			end
			if state == "locked" then
				face.Lock = e(Icon, {
					image = "lock",
					size = math.floor(size.X * 0.34),
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.42),
					ZIndex = 4,
				})
			end
			face.Name = if props.hideName then nil else e(StrokedText, {
				Text = name or "",
				TextSize = if shop then math.max(20, math.floor(size.Y * 0.13)) else nameSize,
				AnchorPoint = if shop then Vector2.new(0.5, 0) else Vector2.new(0.5, 1),
				Position = if shop
					then UDim2.new(0.5, 0, 0, 4)
					else UDim2.new(0.5, 0, 1, -lift - (if props.sub or state == "locked" then subH + 6 else 6)),
				Size = UDim2.new(1, -10, 0, (if shop then math.max(20, math.floor(size.Y * 0.13)) else nameSize) + 4),
				fit = true,
				rainbow = prismatic and silhouette,
				ZIndex = 5,
			})
			local sub = if state == "locked" then "Locked" else props.sub
			if props.sub and shop and state ~= "locked" then
				-- a shop card's sub: one gold line over the art's foot, above the price row
				local slot = math.floor(size.X * 0.25)
				local ts = math.max(18, math.floor(size.Y * 0.1))
				face.Sub = e(StrokedText, {
					Text = props.sub,
					TextSize = ts,
					AnchorPoint = Vector2.new(0.5, 1),
					Position = UDim2.new(0.5, 0, 1, -8 - slot - 2),
					Size = UDim2.new(1, -10, 0, ts + 6),
					fit = true,
					style = "gold",
					ZIndex = 5,
				})
			end
			if sub and not shop then
				face.Sub = e(StrokedText, {
					Text = if subFit and sub == props.sub then subFit.text else sub,
					TextSize = if subFit and sub == props.sub then subFit.size else subSize,
					AnchorPoint = Vector2.new(0.5, 1),
					Position = UDim2.new(0.5, 0, 1, -4 - lift),
					Size = UDim2.new(1, -10, 0, subH),
					fit = true,
					style = if state == "locked" then "grey" else "white",
					ZIndex = 5,
				})
			end
			if props.count then
				face.Count = e(StrokedText, {
					Text = "x" .. tostring(props.count),
					TextSize = math.max(18, math.floor(size.Y * 0.1)),
					AutomaticSize = Enum.AutomaticSize.XY,
					AnchorPoint = Vector2.new(if hasCheck then 0 else 1, 0),
					Position = if hasCheck then UDim2.fromOffset(6, 2) else UDim2.new(1, -6, 0, 2),
					ZIndex = 5,
				})
			end

			local overlay: any = {}
			if shop then
				-- bottom-left: gift; bottom-right: the price or what replaces it
				local slot = math.floor(size.X * 0.25)
				if props.onGift and not soldOut then
					overlay.Gift = e(IconButton, {
						icon = "gift",
						variant = "gift",
						size = slot,
						onActivated = props.onGift,
						AnchorPoint = Vector2.new(0, 1),
						Position = UDim2.new(0, 8, 1, -8),
						ZIndex = 8,
					})
				end
				local corner = { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 1, -8 - math.floor(slot / 2)) }
				local small = math.max(18, math.floor(size.Y * 0.1))
				if soldOut then
					overlay.Stamp = e(Badge, {
						kind = "stamp",
						text = "SOLD OUT",
						TextSize = math.max(20, math.floor(size.Y * 0.11)),
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.fromScale(0.5, 0.52),
						ZIndex = 9,
					})
				elseif state == "owned" or state == "equipped" then
					-- (the check sits beside "Owned", not over the name)
					overlay.Owned = e("Frame", {
						AutomaticSize = Enum.AutomaticSize.X,
						Size = UDim2.fromOffset(0, priceSize + 8),
						AnchorPoint = corner.AnchorPoint,
						Position = corner.Position,
						BackgroundTransparency = 1,
						ZIndex = 8,
					}, {
						Layout = e("UIListLayout", {
							FillDirection = Enum.FillDirection.Horizontal,
							VerticalAlignment = Enum.VerticalAlignment.Center,
							SortOrder = Enum.SortOrder.LayoutOrder,
							Padding = UDim.new(0, 4),
						}),
						Text = e(StrokedText, {
							Text = "Owned",
							TextSize = priceSize,
							style = "success",
							AutomaticSize = Enum.AutomaticSize.XY,
							LayoutOrder = 1,
						}),
						Check = e(Icon, { image = "check", size = math.floor(priceSize * 1.3), LayoutOrder = 2 }),
					})
				elseif props.source then
					overlay.Source = e(Badge, {
						kind = "source",
						text = props.source,
						Size = UDim2.new(1, -(if props.onGift then slot + 24 else 20), 0, small + 8),
						TextSize = small + 4,
						AnchorPoint = corner.AnchorPoint,
						Position = corner.Position,
						ZIndex = 8,
					})
				elseif props.soon or props.requires then
					overlay.Pill = e(Badge, {
						kind = "pill",
						text = if props.soon then "SOON" else props.requires,
						variant = "neutral",
						size = math.floor(slot * 0.74),
						notify = false,
						AnchorPoint = corner.AnchorPoint,
						Position = corner.Position,
						ZIndex = 8,
					})
				elseif props.price then
					overlay.Price = e(PriceChip, {
						amount = props.price.amount,
						currency = props.price.currency,
						style = props.price.style or "plain",
						format = props.price.format,
						old = props.price.old,
						TextSize = priceSize,
						AnchorPoint = corner.AnchorPoint,
						Position = corner.Position,
						ZIndex = 8,
					})
				end
			end
			if (state == "owned" or state == "equipped" or state == "claimed") and not shop then
				local big = state == "claimed"
				overlay.Check = e(Icon, {
					image = "check",
					size = if big then math.floor(size.X * 0.55) else math.floor(size.X * 0.3),
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = if big then UDim2.fromScale(0.5, 0.45) else UDim2.new(1, -8, 0, 8),
					Rotation = if big then 0 else 8,
					ZIndex = 7,
				})
			end
			if props.price and not shop then
				overlay.Price = e(PriceChip, {
					amount = props.price.amount,
					currency = props.price.currency,
					style = props.price.style or "gold",
					format = props.price.format,
					old = props.price.old,
					TextSize = priceSize,
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.new(0.5, 0, 1, -2),
					ZIndex = 8,
				})
			end
			if props.badge then
				local b = table.clone(props.badge)
				-- (shop cards live in scrolls, which clip: keep the tag inside the card's width)
				if shop then
					b.AnchorPoint = b.AnchorPoint or Vector2.new(1, 0.5)
					b.rotation = b.rotation or 12
				end
				b.TextSize = b.TextSize or (if shop then badgeSize(tostring(b.text or ""), size, b.rotation) else math.floor(size.Y * 0.17))
				-- (shop: under the name line, over the art's top-right corner. A long tag tilts its
				-- left end up: its centre goes under the name by the tag's tilted half-height, the
				-- pulse and the wobble included, so "x2 FIRST BUY" never covers the name)
				local shopY = math.floor(size.Y * 0.24)
				if shop then
					local ts = if type(b.TextSize) == "number" then b.TextSize else (theme.textSize[b.TextSize] or 32)
					local pulse = theme.motion.badgePulse
					local w = World.textWidth(tostring(b.text or ""), ts) * pulse.scale
					local tilt = math.rad(math.abs(b.rotation or 0) + pulse.wobble)
					local half = (w / 2) * math.sin(tilt) + (ts * 1.2 * pulse.scale / 2) * math.cos(tilt)
					local nameBottom = 4 + math.max(20, math.floor(size.Y * 0.13)) + 4
					shopY = math.max(shopY, math.ceil(nameBottom + half))
				end
				b.Position = b.Position or (if shop then UDim2.new(1, -6, 0, shopY) else UDim2.new(1, -10, 0, 0))
				overlay.Badge = e(Badge, b)
			end

			return e(Surface, {
				slab = slab,
				flat = true,
				frame = "small", -- (the preset's 9-slice trim, if it has one)
				outline = card.outline,
				rim = card.rim,
				radius = card.radius,
				outlineColor = if props.selected or (press.selected and not press.hovered)
					then theme.preset.selectedOutline
					elseif glass then card.outlineNeutral
					else nil,
				fill = fill,
				fillRotation = fillRotation,
				studs = theme.preset.studs.coarseTile,
				sheen = if glass then true else false,
				Size = UDim2.fromScale(1, 1),
				overlay = overlay,
			}, face)
		end,
	})
end

return ItemCard
