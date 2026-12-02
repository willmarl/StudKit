-- Pattern M6 Spin wheel with a buy ladder (docs/MENUS.md M6): no window. The wheel with real
-- chances (the rarest at rest under the pointer), the ladder of paid spins bowing around it
-- (colours climbing, the best deal rainbow), the one Spin CTA centred under the wheel with the
-- free-spin countdown under it, and the close floating top-right. The result comes from the
-- "server" (here: a random slice) and the wheel eases onto it.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = ReplicatedStorage:WaitForChild("StudKit")
local React = require(Kit.Packages).React
local SpinWheel = require(Kit.Components.SpinWheel)
local BuyLadder = require(Kit.Components.BuyLadder)
local Button = require(Kit.Components.Button)
local CloseButton = require(Kit.Components.CloseButton)
local Countdown = require(Kit.Components.Countdown)
local e = React.createElement

local SEGMENTS = {
	{ name = "Astral Wing", percent = 1, image = "rocket", variant = "rainbow" },
	{ name = "100K Speed", percent = 10, image = "speed", variant = "orange" },
	{ name = "10K Speed", percent = 20, image = "speed", variant = "cyan" },
	{ name = "Magic Trail", percent = 15, image = "trails", variant = "orange" },
	{ name = "1,000 Speed", percent = 39, image = "speed", variant = "blue" },
	{ name = "100 Wins", percent = 15, image = "trophy", variant = "gold" },
}

local function M6()
	local spins, setSpins = React.useState(2)
	local spin, setSpin = React.useState({ key = 0, target = nil :: number? })
	local busy, setBusy = React.useState(false)
	local nextFree = React.useMemo(function()
		return workspace:GetServerTimeNow() + 17 * 3600 + 25 * 60 + 22
	end, {})
	local size = 600
	return e("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, {
		Toy = e("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(size + 420, size + 230),
			BackgroundTransparency = 1,
		}, {
			Wheel = e(SpinWheel, {
				segments = SEGMENTS,
				size = size,
				target = spin.target,
				spinKey = if spin.key > 0 then spin.key else nil,
				Position = UDim2.fromOffset(30, 40),
				onDone = function()
					setBusy(false)
				end,
			}),
			Ladder = e(BuyLadder, {
				items = {
					{ price = 27, caption = "Buy 1" },
					{ price = 45, caption = "Buy 3" },
					{ price = 72, caption = "Buy 5" },
					{ price = 180, caption = "Buy 10" },
				},
				best = 4,
				curveRadius = size / 2 + 120,
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.fromOffset(30 + size + 36, 40 + size / 2),
			}),
			Close = e(CloseButton, {
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, -60, 0, 0),
			}),
			Spin = e(Button, {
				text = `Spin ({spins})`,
				variant = "cta",
				size = "xl",
				disabled = spins <= 0 or busy,
				AnchorPoint = Vector2.new(0.5, 0),
				Position = UDim2.fromOffset(30 + size / 2, 40 + size + 50),
				onActivated = function()
					setBusy(true)
					setSpins(spins - 1)
					setSpin({ key = spin.key + 1, target = math.random(1, #SEGMENTS) })
				end,
			}),
			Free = e(Countdown, {
				endsAt = nextFree,
				prefix = "+1 Free Spin in: ",
				style = "gold",
				TextSize = 34,
				AnchorPoint = Vector2.new(0.5, 0),
				Position = UDim2.fromOffset(30 + size / 2, 40 + size + 50 + 118),
			}),
		}),
	})
end

return M6
