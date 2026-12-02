-- Pattern M3 Inventory (docs/MENUS.md M3): header chips with the caps and their [+], a dense
-- grid of select-only cells on the left, the detail panel on the right (the selection big, its
-- actions stacked at the bottom, the destructive one last and confirmed), and the bulk actions
-- under the grid, lined up with the panel's last action (MasterDetail). Empty: the empty state.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = ReplicatedStorage:WaitForChild("StudKit")
local React = require(Kit.Packages).React
local Window = require(Kit.Components.Window)
local ScrollGrid = require(Kit.Components.ScrollGrid)
local ItemCell = require(Kit.Components.ItemCell)
local MasterDetail = require(Kit.Components.MasterDetail)
local DetailPanel = require(Kit.Components.DetailPanel)
local ActionBar = require(Kit.Components.ActionBar)
local Provider = require(Kit.Core.Provider)
local MenuLayout = require(Kit.Core.MenuLayout)
local e = React.createElement

local MAX_OUT = 3
local PETS = {
	{ id = "p1", name = "Chicken", image = "egg", stat = "x1.08", rarity = nil },
	{ id = "p2", name = "Maltese", image = "heart", stat = "x1.02" },
	{ id = "p3", name = "Maltese", image = "heart", stat = "x1.02" },
	{ id = "p4", name = "Maltese", image = "heart", stat = "x1.02", new = true },
	{ id = "p5", name = "Rocket Pup", image = "rocket", stat = "x1.25", tag = "LIMITED" },
	{ id = "p6", name = "Frosty", image = "snowflake", stat = "x1.12", count = 3 },
	{ id = "p7", name = "Mole", image = "key", stat = "x2", state = "locked" },
	{ id = "p8", name = "Secret", image = "gem", stat = "x5", state = "undiscovered" },
	{ id = "p9", name = "Sparky", image = "boost", stat = "x1.04" },
	{ id = "p10", name = "Coin Cat", image = "coin", stat = "x1.03" },
	{ id = "p11", name = "Shelly", image = "shield", stat = "x1.06" },
	{ id = "p12", name = "Mapper", image = "map", stat = "x1.01" },
	{ id = "p13", name = "Gifty", image = "gift", stat = "x1.02" },
	{ id = "p14", name = "Potion Pup", image = "potion", stat = "x1.09" },
}
local COLUMNS = 4
local GAP = 10

local function M3()
	-- the cells fill the grid's width exactly (4 columns), so the grid has no ragged edge
	local theme = Provider.useTheme()
	local sc = Provider.useScale()
	local size = MenuLayout.windowRect(theme.layout, "M", sc).size -- (touch: as Window places it, clear of the controls)
	local main = MenuLayout.windowRegions(size, theme.preset.window, {}).main
	local masterW = math.floor(main.w * (1 - 0.32) - theme.space.lg / 2)
	-- (at most COLUMNS; on a phone fewer, bigger cells so the names stay at the text floor)
	local names = {}
	for _, p in PETS do
		table.insert(names, p.name)
	end
	local _, cellW = MenuLayout.readableColumns(masterW, COLUMNS, GAP, GAP, theme.preset.scroll.thickness, sc.scale, names)
	local cell = Vector2.new(cellW, math.floor(cellW * 1.04))
	local equipped, setEquipped = React.useState({ p1 = true, p2 = true, p3 = true })
	local selected, setSelected = React.useState("p1")
	local deleted, setDeleted = React.useState({})
	local outCount = 0
	for _, on in equipped do
		if on then
			outCount += 1
		end
	end
	local full = outCount >= MAX_OUT
	local pets = {}
	for _, p in PETS do
		if not deleted[p.id] then
			table.insert(pets, p)
		end
	end
	local sel = nil
	for _, p in pets do
		if p.id == selected then
			sel = p
		end
	end
	sel = sel or pets[1] -- never blank: fall back to the first

	local cells = {}
	for _, p in pets do
		table.insert(cells, e(ItemCell, {
			size = cell,
			name = p.name,
			image = p.image,
			stat = { icon = "speed", text = p.stat },
			checked = equipped[p.id],
			selected = sel and p.id == sel.id,
			selectedVariant = "cyan",
			state = p.state,
			count = p.count,
			tag = p.tag,
			new = p.new,
			onActivated = function()
				setSelected(p.id)
			end,
		}))
	end

	local detail = nil
	if sel then
		local isOut = equipped[sel.id] == true
		detail = e(DetailPanel, {
			title = sel.name,
			card = e(ItemCell, {
				name = sel.name,
				image = sel.image,
				stat = { icon = "speed", text = sel.stat },
				checked = isOut,
				state = sel.state,
				size = Vector2.new(176, 182),
			}),
			cardHeight = 196,
			actions = {
				if isOut
					then {
						text = "Unequip",
						variant = "danger",
						onActivated = function()
							local c = table.clone(equipped)
							c[sel.id] = nil
							setEquipped(c)
						end,
					}
					else {
						text = "Equip",
						disabled = full,
						reason = if full then "3/3 OUT" else nil,
						onActivated = function()
							local c = table.clone(equipped)
							c[sel.id] = true
							setEquipped(c)
						end,
					},
			},
			destructive = {
				text = "Delete",
				confirm = `Delete {sel.name}?`,
				onActivated = function()
					local d = table.clone(deleted)
					d[sel.id] = true
					setDeleted(d)
				end,
			},
		})
	end

	return e("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, {
		Window = e(Window, {
			title = "Pets",
			icon = "paw",
			headerVariant = "cyan",
			size = "M",
			onClose = function() end,
			chips = {
				{ icon = "paw", text = `{outCount}/{MAX_OUT}`, onPlus = function() end, warn = full },
				{ icon = "bag", text = `{#pets}/50`, onPlus = function() end },
			},
			empty = if #pets == 0 then { icon = "egg", text = "No pets yet", action = { text = "Find eggs" } } else nil,
		}, {
			Layout = e(MasterDetail, {
				master = e(ScrollGrid, {
					items = cells,
					cell = cell,
					gap = GAP,
					padding = GAP,
					align = Enum.HorizontalAlignment.Left,
				}),
				detail = detail,
				footer = e(ActionBar, {
					size = "md",
					gap = 16,
					actions = {
						{
							text = "Equip Best",
							disabled = full,
							reason = if full then "BEST ARE OUT" else nil,
							onActivated = function()
								setEquipped({ p5 = true, p6 = true, p1 = true })
							end,
						},
						{
							text = "Unequip All",
							variant = "danger",
							disabled = outCount == 0,
							reason = if outCount == 0 then "NONE OUT" else nil,
							onActivated = function()
								setEquipped({})
							end,
						},
					},
				}),
			}),
		}),
	})
end

return M3
