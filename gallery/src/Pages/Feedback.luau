-- Gallery page: toasts (3 styles), tooltip, badges, price chips, counters (live roll-up),
-- progress bars.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = ReplicatedStorage:WaitForChild("StudKit")
local React = require(Kit.Packages).React
local Toast = require(Kit.Components.Toast)
local Tooltip = require(Kit.Components.Tooltip)
local Badge = require(Kit.Components.Badge)
local PriceChip = require(Kit.Components.PriceChip)
local CurrencyCounter = require(Kit.Components.CurrencyCounter)
local ProgressBar = require(Kit.Components.ProgressBar)
local Util = require(script.Parent.Parent.Util)
local e = React.createElement

local function Feedback()
	local coins, setCoins = React.useState(2110)
	local progress, setProgress = React.useState(0.3)
	React.useEffect(function()
		local alive = true
		task.spawn(function()
			while alive do
				task.wait(2.5)
				if not alive then
					break
				end
				setCoins(function(c)
					return c + math.random(150, 900)
				end)
				setProgress(function(p)
					return if p >= 1 then 0.1 else math.min(1, p + 0.3)
				end)
			end
		end)
		return function()
			alive = false
		end
	end, {})

	return Util.page({
		Util.label("Toasts: info / error / level up"),
		e(Toast, { kind = "info", text = "Saved to Slot 1!", icon = "check", persist = true, width = 900 }),
		e(Toast, { kind = "error", text = "You don't have enough levels to rebirth", persist = true, width = 1300 }),
		e(Toast, {
			kind = "levelUp",
			text = "Level Up! (69)",
			subtext = "New kart speed: 146 -> 148",
			persist = true,
			width = 900,
		}),
		Util.label("Tooltip, badges"),
		Util.row({
			Util.box(Vector2.new(340, 150), {
				Tip = e(Tooltip, {
					title = "Friend Bonus +0%",
					text = "+10% cash per friend here. Click to invite!",
					Position = UDim2.new(0.5, 0, 1, 0),
				}),
			}),
			Util.box(Vector2.new(300, 150), {
				Tip = e(Tooltip, {
					title = "Rubber Wheel",
					titleStyle = "white",
					stats = { { icon = "trophy", text = "+30", style = "cash" }, { icon = "star", text = "155" } },
					width = 240,
					Position = UDim2.new(0.5, 0, 1, 0),
				}),
			}),
			e(Badge, { text = "OP!", style = "hype", TextSize = 56, AnchorPoint = Vector2.new(0, 0) }),
			e(Badge, { text = "BEST!", style = "best", rotation = 15, TextSize = 48, AnchorPoint = Vector2.new(0, 0) }),
			e(Badge, { text = "1 FREE", style = "free", TextSize = 44, AnchorPoint = Vector2.new(0, 0) }),
			e(Badge, { kind = "dot", text = "!", AnchorPoint = Vector2.new(0, 0) }),
			e(Badge, { kind = "dot", text = "12", AnchorPoint = Vector2.new(0, 0) }),
			e(Badge, { kind = "pill", text = "NEW", AnchorPoint = Vector2.new(0, 0), rotation = -6 }),
			e(Badge, { kind = "pill", text = "LIMITED", variant = "premium", AnchorPoint = Vector2.new(0, 0) }),
		}, { gap = 28 }),
		Util.label("Price chips"),
		Util.row({
			e(PriceChip, { amount = 1080 }),
			e(PriceChip, { amount = 45, style = "lime" }),
			e(PriceChip, { amount = 1500, currency = "coin", style = "gold" }),
			e(PriceChip, { amount = 138320, currency = "coin", style = "cash" }),
			e(PriceChip, { amount = 249, old = 499 }),
		}, { gap = 40 }),
		Util.label("Currency counters (live roll-up)"),
		Util.row({
			e(CurrencyCounter, { value = coins, icon = "trophy", onPlus = function() end }),
			e(CurrencyCounter, { value = coins * 61, icon = "coin", style = "cash", prefix = "$" }),
			e(CurrencyCounter, { value = coins, icon = "star", style = "white", format = "commas", height = 52 }),
		}, { gap = 48 }),
		Util.label("Progress bars"),
		Util.row({
			e(ProgressBar, { value = progress, label = math.floor(progress * 100) .. "%", variant = "success" }),
			e(ProgressBar, { current = 6, max = 10, variant = "currency", striped = true }),
			e(ProgressBar, { value = 0.02, label = "Level 69", variant = "info", size = Vector2.new(400, 64) }),
		}, { gap = 24 }),
	})
end

return Feedback
