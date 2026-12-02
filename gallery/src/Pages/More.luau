-- Gallery page: the list and map pieces. ModelView art (a toy truck and a gem built from
-- parts here), a ScrollGrid of cards in every state, CompareRow before/after rows, an
-- OddsRow with a featured rarest drop, and a small HexMap (drag, scroll, tap).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = ReplicatedStorage:WaitForChild("StudKit")
local React = require(Kit.Packages).React
local ItemCard = require(Kit.Components.ItemCard)
local ScrollGrid = require(Kit.Components.ScrollGrid)
local CompareRow = require(Kit.Components.CompareRow)
local OddsRow = require(Kit.Components.OddsRow)
local HexMap = require(Kit.Components.HexMap)
local Button = require(Kit.Components.Button)
local ModelView = require(Kit.Primitives.ModelView)
local StrokedText = require(Kit.Primitives.StrokedText)
local Inset = require(Kit.Primitives.Inset)
local Util = require(script.Parent.Parent.Util)
local e = React.createElement

local function part(model: Model, name: string, size: Vector3, cf: CFrame, color: Color3, shape: Enum.PartType?)
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = Enum.Material.SmoothPlastic
	if shape then
		p.Shape = shape
	end
	p.Parent = model
	return p
end

-- A toy truck (front = -Z), built once and cloned by every ModelView.
local truckTemplate: Model? = nil
local function truck(): Model
	if not truckTemplate then
		local m = Instance.new("Model")
		m.Name = "Truck"
		part(m, "Body", Vector3.new(4, 1.6, 7), CFrame.new(0, 1.6, 0), Color3.fromHex("#FFB31A"))
		part(m, "Cab", Vector3.new(3.6, 2, 2.4), CFrame.new(0, 3.2, -1.8), Color3.fromHex("#FF8A1A"))
		part(m, "Glass", Vector3.new(3.2, 1.1, 0.2), CFrame.new(0, 3.4, -3.05), Color3.fromHex("#9FE6FF"))
		for i, z in { -2.4, 2.4 } do
			for j, x in { -2.1, 2.1 } do
				part(
					m,
					"Wheel" .. i .. j,
					Vector3.new(0.8, 1.6, 1.6),
					CFrame.new(x, 0.8, z),
					Color3.fromHex("#2B2B2B"),
					Enum.PartType.Cylinder
				)
			end
		end
		truckTemplate = m
	end
	return (truckTemplate :: Model):Clone()
end

local function gem(color: Color3): () -> Model
	return function()
		local m = Instance.new("Model")
		local p = part(m, "Gem", Vector3.new(2, 2, 2), CFrame.Angles(math.rad(45), 0, math.rad(45)), color)
		p.Material = Enum.Material.Glass
		p.Reflectance = 0.2
		return m
	end
end
local GEMS = {
	gem(Color3.fromHex("#A9B1BC")),
	gem(Color3.fromHex("#5BEA2A")),
	gem(Color3.fromHex("#22B8FF")),
	gem(Color3.fromHex("#B347FF")),
	gem(Color3.fromHex("#FFC21A")),
}

local HEX_NODES = {
	{ id = "Start", q = 0, r = 0, name = "Start", hue = "neutral" },
	{ id = "A1", q = 0, r = -1, name = "Power", hue = "red" },
	{ id = "A2", q = 0, r = -2, name = "Power II", hue = "red" },
	{ id = "B1", q = 1, r = -1, name = "Speed", hue = "gold" },
	{ id = "B2", q = 2, r = -2, name = "Speed II", hue = "gold" },
	{ id = "C1", q = 1, r = 0, name = "Bucket", hue = "blue" },
	{ id = "D1", q = 0, r = 1, name = "Luck", hue = "green" },
	{ id = "E1", q = -1, r = 1, name = "Wealth", hue = "purple" },
	{ id = "F1", q = -1, r = 0, name = "Crew", hue = "orange" },
	{ id = "F2", q = -2, r = 0, name = "???", hue = "orange" },
}

local function Hexes()
	local owned, setOwned = React.useState({ Start = true, A1 = true })
	local selected, setSelected = React.useState(nil :: string?)
	local node = nil
	for _, n in HEX_NODES do
		if n.id == selected then
			node = n
		end
	end
	return Util.box(Vector2.new(980, 520), {
		Back = e(Inset, { Size = UDim2.fromScale(1, 1), ZIndex = 0 }),
		Map = e(HexMap, {
			nodes = HEX_NODES,
			radius = 58,
			gridRadius = 3,
			selected = selected,
			onSelect = setSelected,
			labels = { { q = 0, r = -3, text = "POWER", style = "hype", TextSize = 24 } },
			getLook = function(n)
				if n.id == "F2" then
					return { unknown = true }
				end
				local own = owned[n.id] == true
				return { variant = n.hue, owned = own, disabled = not own, fade = if own then 0 else 0.1 }
			end,
			renderContent = function(n, look)
				return {
					Name = e(StrokedText, {
						Text = if look.unknown then "?" else n.name,
						TextSize = if look.unknown then 44 else 22,
						Size = UDim2.fromScale(0.8, 0.4),
						Position = UDim2.fromScale(0.1, 0.3),
						fit = true,
					}),
				}
			end,
			Size = UDim2.fromScale(1, 1),
			ZIndex = 5,
		}),
		Buy = if node
				and not owned[node.id]
				and node.id ~= "F2"
			then e(Button, {
				text = "Buy " .. node.name,
				variant = "success",
				size = "sm",
				width = 260,
				AnchorPoint = Vector2.new(1, 1),
				Position = UDim2.new(1, -16, 1, -16),
				ZIndex = 8,
				onActivated = function()
					local copy = table.clone(owned)
					copy[node.id] = true
					setOwned(copy)
				end,
			})
			else nil,
	})
end

local function More()
	local cards = {}
	for i, st in { "normal", "owned", "equipped", "locked", "undiscovered", "normal", "normal", "normal" } do
		local rarity = ({ "Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic", "Secret", "Prismatic" })[i]
		table.insert(
			cards,
			e(ItemCard, {
				name = "Truck " .. i,
				rarity = rarity,
				image = e(ModelView, { model = truck, yaw = 35 + i * 8 }),
				sub = "+" .. (i * 2) .. "/hit",
				state = st,
				price = if st == "normal" then { amount = 25 * 4 ^ i, currency = "trophy" } else nil,
				size = Vector2.new(170, 210),
			})
		)
	end
	local odds = {}
	for i, r in { "Common", "Uncommon", "Rare", "Epic", "Legendary" } do
		table.insert(odds, {
			name = r .. " Gem",
			rarity = r,
			chance = ({ 70, 24, 5, 0.9, 0.1 })[i],
			image = e(ModelView, { model = GEMS[i], key = r, yaw = 20, pitch = 25, fill = 0.8 }),
		})
	end
	return Util.page({
		Util.label("ModelView art in a ScrollGrid (every card state, PriceChip on the bottom edge)"),
		Util.box(Vector2.new(1200, 470), {
			Back = e(Inset, { Size = UDim2.fromScale(1, 1), tone = "cyan" }),
			Grid = e(ScrollGrid, { items = cards, cell = Vector2.new(170, 210), gap = 16, ZIndex = 5 }),
		}),
		Util.label("CompareRow (rebirth / upgrade before -> after)"),
		Util.row({
			e(CompareRow, { label = "Strength per hit", icon = "star", before = "x2", after = "x3", tone = "pink" }),
			e(CompareRow, {
				label = "Wins",
				icon = "trophy",
				before = "1,200",
				after = "0",
				afterStyle = "error",
				arrowVariant = "danger",
				tone = "pink",
			}),
		}, { vertical = true, gap = 10 }),
		Util.label("OddsRow (real odds, the rarest drop featured)"),
		Util.box(Vector2.new(1200, 270), { Row = e(OddsRow, { entries = odds, Size = UDim2.fromScale(1, 1) }) }),
		Util.label("HexMap (drag to pan, scroll to zoom, tap to select)"),
		e(Hexes),
	}, { gap = 16 })
end

return More
