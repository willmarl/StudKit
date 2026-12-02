-- Pattern M4 Reward calendar (docs/MENUS.md M4): a Wide window filled by the calendar. The
-- claimable day is the button (it breathes); claimed days are teal with a check; later days count
-- down on server time to when they unlock; the grand prize is the one rainbow card. Card colours
-- are the reward's kind (orange wins, blue speed). Clicking today's card claims it here.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = ReplicatedStorage:WaitForChild("StudKit")
local React = require(Kit.Packages).React
local Window = require(Kit.Components.Window)
local RewardCalendar = require(Kit.Components.RewardCalendar)
local Provider = require(Kit.Core.Provider)
local MenuLayout = require(Kit.Core.MenuLayout)
local e = React.createElement

local DAYS = {
	{ reward = "+1,500 Speed", image = "speed", variant = "info" },
	{ reward = "+15 Wins", image = "trophy", variant = "orange" },
	{ reward = "+5,000 Speed", image = "speed", variant = "info" },
	{ reward = "+50 Wins", image = "trophy", variant = "orange" },
	{ reward = "Magic Trail", image = "trails", variant = "purple" },
	{ reward = "+10,000 Speed", image = "speed", variant = "info" },
	{ reward = "Mega Rocket", image = "rocket" },
}

local function M4()
	local theme = Provider.useTheme()
	local sc = Provider.useScale()
	local claimed, setClaimed = React.useState({ true })
	local nextAt = React.useMemo(function()
		return workspace:GetServerTimeNow() + 17 * 3600 + 25 * 60 + 44
	end, {})
	local size = MenuLayout.windowRect(theme.layout, "Wide", sc).size -- (touch: as Window places it, clear of the controls)
	local main = MenuLayout.windowRegions(size, theme.preset.window, {}).main
	-- (the day labels straddle the cards' top edges: leave them room)
	local top = 22
	return e("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, {
		Window = e(Window, {
			title = "Daily Rewards",
			icon = "calendar",
			headerVariant = "cyan",
			size = "Wide",
			onClose = function() end,
		}, {
			Calendar = e(RewardCalendar, {
				days = DAYS,
				today = 2,
				claimed = claimed,
				nextAt = nextAt,
				size = Vector2.new(main.w, main.h - top),
				Position = UDim2.fromOffset(0, top),
				onClaim = function(i)
					local c = table.clone(claimed)
					c[i] = true
					setClaimed(c)
				end,
			}),
		}),
	})
end

return M4
