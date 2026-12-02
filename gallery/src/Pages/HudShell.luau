-- Gallery page (Blocks): the HudShell block (docs/BLOCKS.md) with no data at all, so it draws its
-- dummies (Foo / Bar / Baz): counters top left, the core nav grid, the top-right row (live-ops
-- with "!" badges, a toggle, the gear). On touch it also shows the thumbstick zone it keeps clear.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = ReplicatedStorage:WaitForChild("StudKit")
local React = require(Kit.Packages).React
local Provider = require(Kit.Core.Provider)
local HudShell = require(Kit.Blocks.HudShell)
local e = React.createElement

local function Page()
	local theme = Provider.useTheme()
	local sc = Provider.useScale()
	local L = theme.layout
	local children: any = {
		Shell = e(HudShell.Block, { ZIndex = 2 }),
	}
	if sc.touch then
		children.Thumb = e("Frame", {
			Position = UDim2.fromOffset(0, sc.design.Y * L.thumbZone.fromY),
			Size = UDim2.new(L.thumbZone.width, 0, 1 - L.thumbZone.fromY, 0),
			BackgroundColor3 = Color3.fromRGB(255, 60, 60),
			BackgroundTransparency = 0.8,
			BorderSizePixel = 0,
			ZIndex = 0,
		})
	end
	return e("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, children)
end

return Page
