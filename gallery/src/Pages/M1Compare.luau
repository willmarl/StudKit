-- Pattern M1 Compare (docs/MENUS.md M1): a rebirth / tier-up screen.
-- One warning line, two column titles, one pill pair per stat that improves joined by chevrons,
-- the requirement bar right above the darkened action, and the premium alternative beside it
-- (same size, its benefit as the caption, its price on the corner). The action row spans exactly
-- the pill columns (MenuLayout.compare -> ActionBar.columns). Copy this composition.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = ReplicatedStorage:WaitForChild("StudKit")
local React = require(Kit.Packages).React
local Window = require(Kit.Components.Window)
local ActionBar = require(Kit.Components.ActionBar)
local ComparePills = require(Kit.Components.ComparePills)
local MenuLayout = require(Kit.Core.MenuLayout)
local Provider = require(Kit.Core.Provider)
local e = React.createElement

local ROWS = {
	{ icon = "speed", before = "x2.5 Speed", after = "x3 Speed", variant = "info" },
	{ icon = "star", before = "Max Lvl. 100", after = "Max Lvl. 125", variant = "orange" },
}
local function M1()
	-- the column grid fills the window's body (a phone's window is 90% of the screen)
	local theme = Provider.useTheme()
	local sc = Provider.useScale()
	local size = MenuLayout.windowRect(theme.layout, "M", sc).size -- (touch: as Window places it, clear of the controls)
	local main = MenuLayout.windowRegions(size, theme.preset.window, {}).main
	local WIDTH = math.clamp(math.floor(main.w * 0.8), 660, 1000)
	local level, setLevel = React.useState(65)
	local tier, setTier = React.useState(3)
	local ready = level >= 100
	local grid = MenuLayout.compare(WIDTH, #ROWS)
	local bar = {
		columns = grid.columns,
		requirement = { current = level, max = 100, label = `Level {level}/100`, icon = "star", variant = "currency" },
		actions = {
			{
				text = "Rebirth",
				disabled = not ready,
				onActivated = function()
					setTier(tier + 1)
					setLevel(0)
				end,
			},
		},
		premium = { text = "Skip Rebirth", price = 45, caption = "REBIRTH NOW", variant = "rainbow" },
	}
	bar.Size = UDim2.fromOffset(WIDTH, MenuLayout.actionBarHeight(bar))
	bar.AnchorPoint = Vector2.new(0.5, 0)
	bar.Position = UDim2.fromScale(0.5, 0)
	-- (demo: click the bar's area to fill the requirement)
	return e("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, {
		Window = e(Window, {
			title = "Rebirth",
			icon = "rebirth",
			headerVariant = "pink",
			size = "M",
			onClose = function() end,
			line = "Rebirth resets your level!",
			footer = e(ActionBar, bar),
		}, {
			Compare = e(ComparePills, {
				width = WIDTH,
				before = { title = `Rebirth {tier}` },
				after = { title = `Rebirth {tier + 1}` },
				rows = ROWS,
				ready = ready,
				tierKey = tier,
				wave = true,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
			}),
			Fill = e("TextButton", {
				Text = "",
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 0, 30),
				AnchorPoint = Vector2.new(0, 1),
				Position = UDim2.fromScale(0, 1),
				[React.Event.Activated] = function()
					setLevel(if level >= 100 then 65 else 100)
				end,
			}),
		}),
	})
end

return M1
