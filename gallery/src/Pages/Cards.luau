-- Gallery page: the rarity ladder on both backgrounds, every card state, an odds row with a
-- featured (1.33x) Prismatic card + OP! badge.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = ReplicatedStorage:WaitForChild("StudKit")
local React = require(Kit.Packages).React
local ItemCard = require(Kit.Components.ItemCard)
local Theme = require(Kit.Core.Theme)
local Util = require(script.Parent.Parent.Util)
local e = React.createElement

local ART = { "coin", "star", "gift", "trophy", "sparkle", "check", "lock", "star" }

local function Cards()
	local stripes, rays = {}, {}
	for i, r in Theme.rarityOrder do
		table.insert(
			stripes,
			e(ItemCard, {
				name = r,
				rarity = r,
				image = ART[i],
				sub = "1 in " .. (10 ^ i),
				background = "stripes",
				size = Vector2.new(176, 206),
			})
		)
		table.insert(
			rays,
			e(ItemCard, {
				name = r,
				rarity = r,
				image = ART[i],
				sub = "x" .. (1 + i / 10),
				background = "sunburst",
				size = Vector2.new(176, 206),
			})
		)
	end
	local states = {
		e(ItemCard, { name = "Owned", rarity = "Rare", image = "star", state = "owned", count = 2 }),
		e(ItemCard, { name = "Equipped", rarity = "Epic", image = "gift", state = "equipped" }),
		e(ItemCard, { name = "Mini Drill", rarity = "Legendary", image = "trophy", state = "locked" }),
		e(
			ItemCard,
			{ name = "Secret", rarity = "Secret", image = "star", state = "undiscovered", sub = "1 in 1,008,572" }
		),
		e(ItemCard, {
			name = "Prismatic",
			rarity = "Prismatic",
			image = "sparkle",
			state = "undiscovered",
			sub = "1 in 2,954,496",
		}),
		e(ItemCard, { name = "Day 1", rarity = "Legendary", image = "coin", state = "claimed", sub = "+15 Wins" }),
		e(ItemCard, { name = "Police Bike", variant = "aqua", image = "gift", sub = "1080", background = "sunburst" }),
	}
	local odds = {}
	for i, r in { "Epic", "Legendary", "Mythic", "Secret" } do
		table.insert(
			odds,
			e(ItemCard, {
				name = r,
				rarity = r,
				image = ART[i + 2],
				sub = ({ "60%", "20%", "10%", "7.5%" })[i],
				size = Vector2.new(148, 183),
			})
		)
	end
	table.insert(
		odds,
		e(ItemCard, {
			name = "Prismatic",
			rarity = "Prismatic",
			image = "sparkle",
			sub = "2.5%",
			size = Vector2.new(197, 238),
			badge = { text = "OP!", style = "hype" },
		})
	)
	return Util.page({
		Util.label("Rarity ladder, stripes"),
		Util.row(stripes, { gap = 16 }),
		Util.label("Rarity ladder, sunburst"),
		Util.row(rays, { gap = 16 }),
		Util.label("States: owned / equipped / locked / undiscovered / claimed / colour card"),
		Util.row(states, { gap = 16 }),
		Util.label("Odds row: rarest is 1.33x, overhangs the row, hype badge"),
		Util.row(odds, { gap = 0 }),
	})
end

return Cards
