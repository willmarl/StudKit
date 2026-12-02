-- Gallery page: world text (docs/STYLE.md 10). Builds a small 3D scene in Workspace and points
-- the camera at it: two landmark WorldSigns (gold and blue), a row of eight training dummies
-- with tier labels (plain -> hot -> the one scrolling rainbow on the best Robux item), two
-- WorldPads with their floating text (the x2 pass pad with its Robux price, the Return pad),
-- and a zone name with flourish icons. LocalPlayer attribute WorldView = "front" | "pads" |
-- "far" | "side" moves the camera (for screenshots).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Kit = ReplicatedStorage:WaitForChild("StudKit")
local React = require(Kit.Packages).React
local World = require(Kit.Core.World)
local WorldText = require(Kit.Components.WorldText)
local WorldSign = require(Kit.Components.WorldSign)
local WorldPad = require(Kit.Components.WorldPad)

local e = React.createElement

local DUMMIES = {
	{ "STARTER", "#FFC21A" },
	{ "x1.5 STRENGTH", "#FD285D" },
	{ "x2 STRENGTH", "#2FCCFF" },
	{ "x3 STRENGTH", "#9D2BFF" },
	{ "x9 STRENGTH", "#FF6715", 65 },
	{ "x18 STRENGTH", "#FFE600", 149 },
	{ "x36 STRENGTH", "#FF2437", 299 },
	{ "x100 STRENGTH", "#3BF24A", 799 },
}

local VIEWS = {
	front = { CFrame.new(0, 14, 62), Vector3.new(0, 10, 0) },
	pads = { CFrame.new(-6, 16, 46), Vector3.new(-6, 4, 16) },
	far = { CFrame.new(0, 30, 150), Vector3.new(0, 10, 0) },
	side = { CFrame.new(-60, 12, 30), Vector3.new(0, 10, 0) },
}

local function block(parent: Instance, name: string, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material?)
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.Parent = parent
	return p
end

local function build(): Folder
	local folder = Instance.new("Folder")
	folder.Name = "WorldGallery"
	-- the floor and a wall behind the signs
	block(folder, "Floor", Vector3.new(120, 1, 80), CFrame.new(0, 0.5, 10), Color3.fromHex("#8C86C8"))
	block(folder, "Wall", Vector3.new(120, 26, 2), CFrame.new(0, 13, -22), Color3.fromHex("#6F7BD8"))
	-- two landmark signs on the wall (their faces look south, +Z)
	local south = CFrame.Angles(0, math.pi, 0)
	WorldSign.new({ parent = folder, name = "ShopSign", cframe = CFrame.new(-24, 18, -20.4) * south, size = Vector2.new(30, 8), title = "Scythe Shop", icon = "trophy", variant = "gold" })
	WorldSign.new({ parent = folder, name = "TrainSign", cframe = CFrame.new(24, 18, -20.4) * south, size = Vector2.new(30, 8), title = "Train Power", sub = "Every hit trains you, even AFK!", icon = "boost", variant = "blue" })
	-- the dummies: a coloured block each, its tier label over it
	local n = #DUMMIES
	for i, d in DUMMIES do
		local x = (i - (n + 1) / 2) * 7
		local color = Color3.fromHex(d[2])
		local dummy = block(folder, "Dummy" .. i, Vector3.new(3, 5, 3), CFrame.new(x, 3.5, -8), color, Enum.Material.Plastic)
		local robux = d[3] ~= nil
		WorldText.new({
			parent = dummy,
			offset = Vector3.new(0, 5, 0),
			title = d[1],
			style = World.tier(i, n, { color = color, robux = robux, best = i == n }),
			price = if robux then { amount = d[3], currency = "robux" } else nil,
		})
	end
	-- the two pads and their text
	local pass = WorldPad.new({ parent = folder, name = "PassPad", cframe = CFrame.new(-14, 1.2, 16), size = Vector3.new(10, 0.4, 22), variant = "purple" })
	WorldText.new({ parent = pass, offset = Vector3.new(0, 4, 0), title = "x2 WINS", style = "purple", strip = true, price = { amount = 72, currency = "robux" }, priceAbove = true })
	local ret = WorldPad.new({ parent = folder, name = "ReturnPad", cframe = CFrame.new(2, 1.2, 16), size = Vector3.new(10, 0.4, 22), variant = "orange" })
	WorldText.new({ parent = ret, offset = Vector3.new(0, 4, 0), top = "Return", title = "+400 WINS", style = "orange", strip = true })
	-- a zone name with flourishes
	local zone = block(folder, "Zone", Vector3.new(1, 1, 1), CFrame.new(22, 1, 14), Color3.new(1, 1, 1))
	zone.Transparency = 1
	WorldText.new({ parent = zone, offset = Vector3.new(0, 7, 0), size = "zone", title = "AFK Area", style = "gold", flourish = "timer", sub = "Train while not moving!" })
	folder.Parent = Workspace
	return folder
end

local function WorldPage()
	local view, setView = React.useState(Players.LocalPlayer:GetAttribute("WorldView") or "front")
	React.useEffect(function()
		local folder = build()
		local stop = World.drive()
		local conn = Players.LocalPlayer:GetAttributeChangedSignal("WorldView"):Connect(function()
			setView(Players.LocalPlayer:GetAttribute("WorldView") or "front")
		end)
		return function()
			conn:Disconnect()
			stop()
			folder:Destroy()
		end
	end, {})
	React.useEffect(function()
		local cam = Workspace.CurrentCamera
		local v = VIEWS[view] or VIEWS.front
		cam.CameraType = Enum.CameraType.Scriptable
		cam.CFrame = CFrame.lookAt(v[1].Position, v[2])
		return nil
	end, { view })
	return nil
end

return WorldPage
