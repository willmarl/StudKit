-- Gallery page: every Button variant x size x state, close buttons, toggles, tabs, HUD buttons.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = ReplicatedStorage:WaitForChild("StudKit")
local React = require(Kit.Packages).React
local Button = require(Kit.Components.Button)
local CloseButton = require(Kit.Components.CloseButton)
local HudButton = require(Kit.Components.HudButton)
local IconButton = require(Kit.Components.IconButton)
local Toggle = require(Kit.Components.Toggle)
local Tabs = require(Kit.Components.Tabs)
local Util = require(script.Parent.Parent.Util)
local e = React.createElement

local VARIANTS = {
	{ "success", "Equip" },
	{ "cta", "Spin!" },
	{ "premium", "Claim 3x" },
	{ "danger", "Delete" },
	{ "neutral", "Locked" },
	{ "gift", "Gift" },
	{ "info", "Freeze" },
	{ "currency", "Fling" },
	{ "rainbow", "Skip" },
}

local function Buttons()
	local on, setOn = React.useState(true)
	local tab, setTab = React.useState("weapons")

	local variantRow = {}
	for _, v in VARIANTS do
		table.insert(variantRow, e(Button, { text = v[2], variant = v[1], width = 190 }))
	end
	local disabledRow = {}
	for _, v in VARIANTS do
		table.insert(disabledRow, e(Button, { text = v[2], variant = v[1], width = 190, disabled = true }))
	end

	return Util.page({
		Util.label("Variants (colour = meaning)"),
		Util.row(variantRow, { gap = 14 }),
		Util.label("Disabled (same colour, darkened ~58%, label stays white)"),
		Util.row(disabledRow, { gap = 14 }),
		Util.label("Sizes sm / md / lg / xl"),
		Util.row({
			e(Button, { text = "Small", size = "sm", variant = "info" }),
			e(Button, { text = "Medium", size = "md", variant = "success" }),
			e(Button, { text = "Large", size = "lg", variant = "premium" }),
			e(Button, { text = "Spin (0)", size = "xl", variant = "cta" }),
		}, { gap = 18 }),
		Util.label("Slots: price, icon, big icon, tag, caption, strikethrough"),
		Util.row({
			e(Button, { variant = "success", price = { amount = 1080 }, width = 220 }),
			e(Button, { variant = "currency", price = { amount = 1500, currency = "trophy" }, width = 220 }),
			e(Button, {
				text = "Claim 3x",
				variant = "premium",
				width = 260,
				tag = { price = 45 },
			}),
			e(Button, { variant = "premium", price = { amount = 180, old = 1599 }, width = 280 }),
			e(Button, { text = "+100K", variant = "info", bigIcon = "star", width = 220 }),
			e(Button, {
				variant = "rainbow",
				price = { amount = 180 },
				width = 240,
				tag = { text = "BEST!", style = "best", rotation = 15 },
				caption = { text = "Buy 10", style = "orange" },
				animateRainbow = true,
			}),
			e(Button, { text = "Skip Rebirth", variant = "rainbow", width = 300, caption = { text = "KEEP LEVELS!" } }),
			e(Button, { text = "Gift", icon = "gift", variant = "gift", width = 200 }),
		}, { gap = 22 }),
		Util.label("Close buttons, toggles, tabs"),
		Util.row({
			e(CloseButton, {}),
			e(CloseButton, { size = Vector2.new(90, 93) }),
			e(Toggle, { on = on, onChange = setOn, label = "Music" }),
			e(Toggle, {
				on = not on,
				onChange = function(v)
					setOn(not v)
				end,
			}),
			e(Toggle, { on = true, disabled = true }),
		}, { gap = 28 }),
		Util.row({
			e(Tabs, {
				items = {
					{ id = "weapons", label = "Weapons", variant = "red" },
					{ id = "movement", label = "Movement", variant = "blue" },
					{ id = "batteries", label = "Batteries", variant = "gold" },
					{ id = "blocks", label = "Blocks", variant = "grey" },
				},
				selected = tab,
				onSelect = setTab,
			}),
		}),
		Util.label("HUD buttons (nav grid squares, badge, keybind, tool)"),
		Util.row({
			e(HudButton, { label = "Shop", icon = "coin", variant = "gold", badge = "!" }),
			e(HudButton, { label = "Rebirth", icon = "star", variant = "pink" }),
			e(HudButton, { label = "Trails", icon = "sparkle", variant = "purple" }),
			e(HudButton, { label = "Pets", icon = "gift", variant = "cyan", badge = "3" }),
			e(HudButton, { label = "Worlds", icon = "trophy", variant = "green" }),
			e(HudButton, { label = "Titles", icon = "star", variant = "magenta" }),
			e(HudButton, { label = "Build", icon = "lock", variant = "dark", keybind = "B", size = 148 }),
		}, { gap = 14 }),
		Util.label("Icon buttons (toggles: off = dimmed + slash; label, tooltip on hover)"),
		Util.row({
			e(IconButton, { icon = "star", on = true, tooltip = "Music on" }),
			e(IconButton, { icon = "star", on = false, tooltip = "Music off" }),
			e(IconButton, { icon = "lock", on = true, label = "LOCK", tooltip = "Lock" }),
			e(IconButton, { icon = "lock", on = false, label = "LOCK" }),
			e(IconButton, { icon = "gift", variant = "cyan", size = 80 }),
			e(IconButton, { icon = "gift", bare = true, label = "Daily", size = 80, badge = { kind = "pill", text = "SOON" } }),
		}, { gap = 14 }),
	})
end

return Buttons
