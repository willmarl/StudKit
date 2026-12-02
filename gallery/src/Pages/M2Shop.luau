-- Pattern M2 Featured + grid shop (docs/MENUS.md M2): one scroll of sections. Each section is a
-- centred label, at most one hero (FeaturedCard: the limited item with its stock), then a grid
-- of shop cards (name on top, art, gift bottom-left, bare price bottom-right; the card is the
-- buy button). Items that can't be bought say why in the price's place. No paragraph anywhere.
-- The cells are sized to fill the scroll's width exactly (MenuLayout.windowRegions + fitCell).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = ReplicatedStorage:WaitForChild("StudKit")
local React = require(Kit.Packages).React
local Window = require(Kit.Components.Window)
local ScrollGrid = require(Kit.Components.ScrollGrid)
local ItemCard = require(Kit.Components.ItemCard)
local FeaturedCard = require(Kit.Components.FeaturedCard)
local IconButton = require(Kit.Components.IconButton)
local Provider = require(Kit.Core.Provider)
local MenuLayout = require(Kit.Core.MenuLayout)
local e = React.createElement

local GAP = 16

local function M2()
	local theme = Provider.useTheme()
	local sc = Provider.useScale()
	local owned, setOwned = React.useState({ lava = true })
	local size = MenuLayout.windowRect(theme.layout, "M", sc).size -- (touch: as Window places it, clear of the controls)
	local main = MenuLayout.windowRegions(size, theme.preset.window, {}).main
	local cols = if main.w > 1100 then 5 else 3
	local cellW = MenuLayout.fitCell(main.w, cols, GAP, GAP, theme.preset.scroll.thickness)
	local cell = Vector2.new(cellW, math.floor(cellW * 1.05))
	local noop = function() end

	local function card(id, p)
		p.layout = "shop"
		p.size = cell
		p.state = if owned[id] then "owned" else p.state
		p.onActivated = function()
			local copy = table.clone(owned)
			copy[id] = true
			setOwned(copy)
		end
		return e(ItemCard, p)
	end

	return e("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, {
		Window = e(Window, {
			title = "Exclusive Shop",
			icon = "shop",
			headerVariant = "gold",
			size = "M",
			onClose = noop,
			headerContent = e(IconButton, { icon = "gift", variant = "gift", size = 62, tooltip = "Gift mode" }),
		}, {
			Grid = e(ScrollGrid, {
				cell = cell,
				gap = GAP,
				sections = {
					{
						title = "Exclusive Rockets",
						hero = e(FeaturedCard, {
							name = "Phoenix Rocket",
							image = "rocket",
							variant = "gold",
							stock = { remaining = 1591, max = 2500 },
							price = { amount = 1080 },
							onBuy = noop,
							onGift = noop,
							badge = { text = "LIMITED", style = "limited", rotation = -8 },
							Size = UDim2.new(1, 0, 0, 200),
						}),
						items = {
							card("police", { name = "Ice Rocket", image = "snowflake", variant = "cyan", price = { amount = 90 }, onGift = noop }),
							card("lava", { name = "Lava Rocket", image = "fire", variant = "red", price = { amount = 135 }, onGift = noop }),
							card("dragon", { name = "Love Rocket", image = "heart", variant = "pink", price = { amount = 360 }, onGift = noop, badge = { text = "BEST!", style = "best" } }),
						},
					},
					{
						title = "Win Packs",
						items = {
							card("w1", { name = "+100 Wins", image = "trophy", variant = "orange", price = { amount = 25 } }),
							card("w2", { name = "+1,000 Wins", image = "trophy", variant = "orange", price = { amount = 199, old = 250 } }),
							card("w3", { name = "+10K Wins", image = "chest", variant = "orange", price = { amount = 990 } }),
						},
					},
					{
						title = "Trails",
						items = {
							card("t1", { name = "Spark Trail", image = "trails", variant = "magenta", source = "Wheel prize" }),
							card("t2", { name = "Frost Trail", image = "snowflake", variant = "blue", requires = "Needs x4" }),
							card("t3", { name = "Gold Trail", image = "star", variant = "gold", soon = true }),
						},
					},
				},
			}),
		}),
	})
end

return M2
