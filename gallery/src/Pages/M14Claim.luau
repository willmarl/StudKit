-- Pattern M14 Claim popup (docs/MENUS.md M14): one line, the rewards as inset rows with huge
-- numbers, the free Claim and the premium Claim x3 (Robux tag on its corner). Claim flies the
-- reward icons to the HUD counters (flyTo) and the counters roll up. Here the popup comes back
-- after a moment so it can be claimed again.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = ReplicatedStorage:WaitForChild("StudKit")
local React = require(Kit.Packages).React
local ClaimPopup = require(Kit.Components.ClaimPopup)
local CurrencyCounter = require(Kit.Components.CurrencyCounter)
local e = React.createElement

local function M14()
	local coins, setCoins = React.useState(1250)
	local open, setOpen = React.useState(true)
	local counterRef = React.useRef(nil)
	return e("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, {
		-- the HUD counter the icons fly to (HudLayout's counter zone)
		Counter = e("Frame", {
			ref = counterRef,
			Position = UDim2.new(0, 40, 0.3, 0),
			Size = UDim2.fromOffset(66, 66),
			BackgroundTransparency = 1,
		}, {
			Counter = e(CurrencyCounter, { value = coins, icon = "coin", style = "gold", onPlus = function() end }),
		}),
		Popup = e(ClaimPopup, {
			title = "Welcome Back!",
			icon = "star",
			line = "While you were away you earned:",
			rewards = {
				{ icon = "coin", text = "+51.8K", style = "gold" },
				{ icon = "gem", text = "+36", style = "purple" },
			},
			primary = {
				text = "Claim",
				onActivated = function()
					setCoins(coins + 51800)
					setOpen(false)
					task.delay(2.5, function()
						setOpen(true)
					end)
				end,
			},
			premium = { text = "Claim x3", price = 45 },
			flyTo = function()
				return counterRef.current
			end,
			visible = open,
		}),
	})
end

return M14
