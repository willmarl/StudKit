--!nocheck
-- tools/lib/worncases.luau
-- The Worn slots draw what they promise (tools/lib/componentcheck): the texture tile in place of
-- the studs, the 9-slice frame on windows, cards and nav buttons, the accent tokens in the
-- components that used to hard-code them, and the icon swaps. Toy draws none of it.

local roblox = require("@lune/roblox")
local Enum = roblox.Enum

return function(C, ok)
	local e, kit, Stub = C.e, C.kit, C.Stub
	local Provider = kit("Core/Provider")
	local Theme = kit("Core/Theme")
	local TEX, FRAME, CHECK = "rbxassetid://111", "rbxassetid://222", "rbxassetid://333"

	local wornOver = {
		preset = {
			texture = { image = TEX, tile = 128, transparency = 0.75 },
			frame = { image = FRAME, slice = { 40, 40, 88, 88 }, scale = 0.75, small = 0.45 },
		},
		icons = { check = CHECK },
	}
	local function render(theme, device, element)
		Provider.ThemeContext.current = theme
		Provider.ScaleContext.current = C.scaleValue(device)
		local good, tree = pcall(Stub.render, element)
		Provider.ThemeContext.current = nil
		Provider.ScaleContext.current = nil
		return if good then tree else nil, if good then nil else tostring(tree)
	end
	local function count(tree, pred)
		return Stub.count(tree, pred)
	end
	local function image(id, scaleType)
		return function(n)
			return n.type == "ImageLabel" and n.props.Image == id and (scaleType == nil or n.props.ScaleType == scaleType)
		end
	end
	local function colour(prop, c)
		return function(n)
			return n.props[prop] == c
		end
	end

	local worn = Theme.build("Worn", wornOver)
	local toy = Theme.build("Toy", { icons = {} })
	local Window = kit("Components/Window")
	local HudButton = kit("Components/HudButton")
	local ItemCard = kit("Components/ItemCard")
	local IconButton = kit("Components/IconButton")
	local PriceChip = kit("Components/PriceChip")
	local Chevron = kit("Primitives/Chevron")
	local Badge = kit("Components/Badge")
	local Toggle = kit("Components/Toggle")
	local CloseButton = kit("Components/CloseButton")
	local Toast = kit("Components/Toast")
	local Button = kit("Components/Button")

	for _, device in { "desktop", "phone" } do
		local tag = `(Worn, {device})`
		local t, err = render(worn, device, e(Window, { title = "Plate", icon = "star", visible = true, size = "M" }))
		ok(t ~= nil, "Worn Window renders " .. tag, err)
		if t then
			ok(count(t, image(FRAME, Enum.ScaleType.Slice)) >= 2, "Worn Window: frame trim on the body and the header " .. tag)
			ok(count(t, image(TEX, Enum.ScaleType.Tile)) >= 2, "Worn Window: texture on the body and the header " .. tag)
		end
		t, err = render(worn, device, e(HudButton, { label = "Shop", icon = "coin", variant = "gold" }))
		ok(t ~= nil and count(t, image(FRAME, Enum.ScaleType.Slice)) == 1, "Worn HudButton: one trim " .. tag, err)
		ok(t ~= nil and count(t, function(n)
			return n.type == "ImageLabel" and n.props.SliceScale == 0.45
		end) == 1, "Worn HudButton: the trim at the small scale " .. tag)
		t, err = render(worn, device, e(ItemCard, { name = "Bolt", rarity = "Rare", state = "owned" }))
		ok(t ~= nil and count(t, image(FRAME)) == 1, "Worn ItemCard: trim " .. tag, err)
		ok(t ~= nil and count(t, image(CHECK)) >= 1, "Worn ItemCard: the owned check is the theme's swap " .. tag)
		t = render(worn, device, e(Button, { text = "Go", variant = "success" }))
		ok(t ~= nil and count(t, image(TEX)) == 1 and count(t, image(FRAME)) == 0, "Worn Button: texture, no trim " .. tag)
		ok(t ~= nil and count(t, function(n)
			return n.type == "UIGradient" and n.props.Transparency ~= nil and n.props.Rotation == 90 and n.props.Color ~= nil
				and #n.props.Transparency.Keypoints == 4
		end) >= 1, "Worn Button: the rim lights the top edge only " .. tag)
		-- accents
		local acc = worn.accents
		t = render(worn, device, e(IconButton, { icon = "music", on = false }))
		ok(t ~= nil and count(t, colour("BackgroundColor3", acc.slash.fill)) >= 1, "Worn IconButton slash colour " .. tag)
		t = render(worn, device, e(Chevron, {}))
		ok(t ~= nil and count(t, colour("ImageColor3", acc.chevron.outline)) == 1, "Worn Chevron outline " .. tag)
		t = render(worn, device, e(PriceChip, { amount = 10, old = 20, style = "cash" }))
		ok(t ~= nil and count(t, colour("BackgroundColor3", acc.price.discount)) == 1, "Worn PriceChip discount " .. tag)
		ok(t ~= nil and count(t, colour("ImageColor3", acc.price.cashIcon)) >= 1, "Worn PriceChip cash icon tint " .. tag)
		t = render(worn, device, e(Badge, { kind = "stamp", text = "SOLD OUT" }))
		ok(t ~= nil and count(t, colour("BackgroundColor3", acc.badge.stampFill)) == 1, "Worn Badge stamp " .. tag)
		t = render(worn, device, e(Toggle, { on = true, onChange = function() end }))
		ok(t ~= nil, "Worn Toggle renders " .. tag)
		t = render(worn, device, e(CloseButton, {}))
		ok(t ~= nil and count(t, function(n)
			return n.props.strokeColor == acc.closeStroke or (n.type == "UIStroke" and n.props.Color == acc.closeStroke)
				or (n.type == "TextLabel" and n.props.TextStrokeColor3 == acc.closeStroke)
		end) >= 1, "Worn CloseButton stroke " .. tag)
		t = render(worn, device, e(Toast, { kind = "success", text = "Saved", persist = true }))
		ok(t ~= nil and Stub.hasText(t, "Saved"), "Worn Toast success renders " .. tag)
		-- Toy draws none of the Worn slots
		t = render(toy, device, e(Window, { title = "Plate", icon = "star", visible = true, size = "M" }))
		ok(t ~= nil and count(t, function(n)
			return n.type == "ImageLabel" and n.props.ScaleType == Enum.ScaleType.Slice
		end) == 0, "Toy Window: no trim " .. tag)
	end
end
