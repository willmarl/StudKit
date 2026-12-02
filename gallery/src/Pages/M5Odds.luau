-- Pattern M5 Odds panel with key actions (docs/MENUS.md M5, 1.19): what you meet in the world
-- drops the window frame. The title straddles the panel's top edge, the close floats outside,
-- the drops are rarity cards with their REAL chance (the rarest featured), the one cost is huge
-- with its icon, and the actions are key tiles under the panel (E / R / Q; on touch they are
-- the tap targets). Q toggles Auto (selected = white outline, "Auto: ON").
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = ReplicatedStorage:WaitForChild("StudKit")
local React = require(Kit.Packages).React
local Window = require(Kit.Components.Window)
local ItemCard = require(Kit.Components.ItemCard)
local KeyTile = require(Kit.Components.KeyTile)
local Provider = require(Kit.Core.Provider)
local MenuLayout = require(Kit.Core.MenuLayout)
local Format = require(Kit.Core.Format)
local StrokedText = require(Kit.Primitives.StrokedText)
local Icon = require(Kit.Primitives.Icon)
local e = React.createElement

local DROPS = {
	{ name = "Pebble Pup", rarity = "Common", chance = 54, image = "egg" },
	{ name = "Leaf Cat", rarity = "Uncommon", chance = 29, image = "heart" },
	{ name = "Frost Fox", rarity = "Rare", chance = 12, image = "snowflake" },
	{ name = "Ember Owl", rarity = "Epic", chance = 3.4, image = "fire" },
	{ name = "Star Lynx", rarity = "Legendary", chance = 1.59, image = "star" },
	{ name = "Void Dragon", rarity = "Secret", chance = 0.01, image = "gem" },
}

local function M5()
	local theme = Provider.useTheme()
	local sc = Provider.useScale()
	local auto, setAuto = React.useState(false)
	local coins = 500 -- (set under 220 to see the can't-afford state)
	local cost = 220
	local afford = coins >= cost
	-- (touch: as Window places it, clear of the controls; the panel's close floats outside its right edge)
	local closeW = if sc.touch then math.max(theme.preset.window.close.X, theme.layout.touch.closeMin / sc.scale) else theme.preset.window.close.X
	local size = MenuLayout.windowRect(theme.layout, "Panel", sc, { extent = { right = 16 + math.ceil(closeW) } }).size
	local main = MenuLayout.windowRegions(size, theme.preset.window, { frame = "panel" }).main
	local costH = 74
	local gap = 14
	local cellH = math.floor((main.h - costH - 2 * gap) / 2)
	local cellW = math.min(math.floor(cellH * 1.25), math.floor((main.w - 2 * 64) / 3))
	local cards: any = {
		Grid = e("UIGridLayout", {
			CellSize = UDim2.fromOffset(cellW, cellH),
			CellPadding = UDim2.fromOffset(64, gap),
			FillDirectionMaxCells = 3,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	}
	for i, d in DROPS do
		cards["D" .. i] = e(ItemCard, {
			name = d.name,
			rarity = d.rarity,
			image = d.image,
			sub = Format.percent(d.chance),
			size = Vector2.new(cellW, cellH),
			badge = if i == #DROPS then { text = "OP!", style = "hype" } else nil,
			LayoutOrder = i,
		})
	end
	local tile = 119
	return e("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, {
		Window = e(Window, {
			title = "Crystal Egg",
			frame = "panel",
			size = "Panel",
			onClose = function() end,
			Position = UDim2.new(0.5, 0, 0.42, 0),
			overlay = {
				Keys = e("Frame", {
					AnchorPoint = Vector2.new(0.5, 0),
					Position = UDim2.new(0.5, 0, 1, 26),
					Size = UDim2.fromOffset(3 * tile + 2 * 59, tile + 30),
					BackgroundTransparency = 1,
				}, {
					E = e(KeyTile, { letter = "E", label = "Open", keyCode = Enum.KeyCode.E, icon = "egg", variant = "info", disabled = not afford }),
					R = e(KeyTile, {
						letter = "R",
						label = "x3 Open",
						keyCode = Enum.KeyCode.R,
						icon = "egg",
						variant = "gold",
						disabled = not afford,
						Position = UDim2.fromOffset(tile + 59, 0),
					}),
					Q = e(KeyTile, {
						letter = "Q",
						label = if auto then "Auto: ON" else "Auto",
						keyCode = Enum.KeyCode.Q,
						icon = "boost",
						variant = "pink",
						selected = auto,
						onActivated = function()
							setAuto(not auto)
						end,
						Position = UDim2.fromOffset(2 * (tile + 59), 0),
					}),
				}),
			},
		}, {
			Cards = e("Frame", { Size = UDim2.new(1, 0, 1, -costH - gap), BackgroundTransparency = 1 }, cards),
			Cost = e("Frame", {
				AnchorPoint = Vector2.new(0.5, 1),
				Position = UDim2.fromScale(0.5, 1),
				AutomaticSize = Enum.AutomaticSize.X,
				Size = UDim2.fromOffset(0, costH),
				BackgroundTransparency = 1,
			}, {
				Layout = e("UIListLayout", {
					FillDirection = Enum.FillDirection.Horizontal,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					SortOrder = Enum.SortOrder.LayoutOrder,
					Padding = UDim.new(0, 18),
				}),
				Icon = e(Icon, { image = "trophy", size = costH + 6, LayoutOrder = 1 }),
				-- can't afford: the cost in the error style (the tiles are darkened)
				Amount = e(StrokedText, {
					Text = Format.commas(cost),
					TextSize = 64,
					style = if afford then "gold" else "error",
					AutomaticSize = Enum.AutomaticSize.XY,
					LayoutOrder = 2,
				}),
			}),
		}),
	})
end

return M5
