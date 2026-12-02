-- Block: SettingsMenu (docs/BLOCKS.md). Left: the block with no data (Foo / Bar / Baz, its own
-- state: click the switches and the segments). Right: six rows with all three kinds, so the list
-- scrolls. On a phone only the six-row window shows (one window at a time), placed by Window.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = ReplicatedStorage:WaitForChild("StudKit")
local React = require(Kit.Packages).React
local Provider = require(Kit.Core.Provider)
local SettingsMenu = require(Kit.Blocks.SettingsMenu)
local e = React.createElement

local function Page()
	local sc = Provider.useScale()
	local music, setMusic = React.useState(true)
	local sfx, setSfx = React.useState(true)
	local board, setBoard = React.useState(false)
	local quality, setQuality = React.useState("high")
	local camera, setCamera = React.useState("free")
	local rows = {
		{
			id = "music",
			icon = "music",
			title = "Music",
			sub = "The background tracks",
			on = music,
			onChange = setMusic,
		},
		{
			id = "sfx",
			icon = "sfx",
			title = "Sound effects",
			sub = "Hits, pickups, buttons",
			on = sfx,
			onChange = setSfx,
		},
		{
			id = "board",
			icon = "leaderboard",
			title = "Top board",
			sub = "Show me on it",
			on = board,
			onChange = setBoard,
		},
		{
			id = "quality",
			kind = "choice",
			icon = "star",
			title = "Quality",
			sub = "Effects and shadows",
			options = { { id = "low", label = "Low" }, { id = "high", label = "High" } },
			value = quality,
			onChange = setQuality,
		},
		{
			id = "camera",
			kind = "choice",
			icon = "compass",
			title = "Camera",
			sub = "How it follows you",
			options = { { id = "free", label = "Free" }, { id = "lock", label = "Lock" } },
			value = camera,
			onChange = setCamera,
		},
		{
			id = "codes",
			kind = "action",
			icon = "codes",
			title = "Codes",
			sub = "Redeem a code",
			action = { text = "Redeem", onActivated = function() end },
		},
	}
	local design: Vector2 = sc.design
	if sc.touch then
		return e("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, {
			Full = e(SettingsMenu.Block, { rows = rows, onClose = function() end }),
		})
	end
	return e("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, {
		-- the block with no data: Foo / Bar / Baz
		Dummy = e(SettingsMenu.Block, {
			size = Vector2.new(860, 560),
			onClose = function() end,
			Position = UDim2.fromOffset(math.floor(design.X * 0.26), math.floor(design.Y * 0.5)),
		}),
		-- six rows (toggle, choice, action): the list scrolls
		Full = e(SettingsMenu.Block, {
			size = Vector2.new(880, 640),
			rows = rows,
			onClose = function() end,
			Position = UDim2.fromOffset(math.floor(design.X * 0.74), math.floor(design.Y * 0.5)),
		}),
	})
end

return Page
