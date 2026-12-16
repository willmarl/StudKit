-- StudKit gallery: every component, both presets, three device sizes.
-- State lives in LocalPlayer attributes so it can be driven from the Studio MCP for screenshots:
--   Preset  "Toy" | "Glass" | "Worn" | "Wasteland" (Worn + the example GameTheme in
--           gallery/src/Themes/WornWasteland.luau)
--   Page    "Buttons" | "Windows" | "Cards" | "Feedback" | "Hud" | "More" | "World" | "Menus" | "Rows"
--           (the menu components) | "M1" | "M2" | "M3" | "M4" | "M5" | "M6" | "M14" (one page
--           per docs/MENUS.md pattern, composed from the components with dummy data) | the
--           blocks (docs/BLOCKS.md: whole ready-made screens on their dummy data) "Settings"
--           (SettingsMenu) | "HudShell"
--   Device  "desktop" (1920x1080) | "phone" (844x390, touch) | "tablet" (1180x820, touch)
--   Chrome  false hides the top control bar (clean captures)
--   Zoom    number (1 = fit), FocusX / FocusY 0..1 (where to look when zoomed)
--   Reduced true = reduced motion
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = ReplicatedStorage:WaitForChild("StudKit")
local Packages = require(Kit.Packages)
local React, ReactRoblox = Packages.React, Packages.ReactRoblox
local Provider = require(Kit.Core.Provider)
local Assets = require(Kit.Core.Assets)
local e = React.createElement

local Pages = script.Parent:WaitForChild("Pages")
-- presets the chrome offers: a kit preset name, or an example GameTheme (preset + overrides)
local PRESETS = {
	Toy = { preset = "Toy" },
	Glass = { preset = "Glass" },
	Worn = { preset = "Worn" },
	Wasteland = require(script.Parent:WaitForChild("Themes"):WaitForChild("WornWasteland")),
}
local PRESET_ORDER = { "Toy", "Glass", "Worn", "Wasteland" }
local PAGES = {
	Buttons = require(Pages.Buttons),
	Windows = require(Pages.Windows),
	Cards = require(Pages.Cards),
	Feedback = require(Pages.Feedback),
	Hud = require(Pages.Hud),
	More = require(Pages.More),
	Menus = require(Pages.Menus),
	Rows = require(Pages.Rows),
	M1 = require(Pages.M1Compare),
	M2 = require(Pages.M2Shop),
	M3 = require(Pages.M3Inventory),
	M4 = require(Pages.M4Daily),
	M5 = require(Pages.M5Odds),
	M6 = require(Pages.M6Wheel),
	M14 = require(Pages.M14Claim),
	World = require(Pages.World),
	-- blocks (docs/BLOCKS.md)
	HudShell = require(Pages.HudShell),
	Settings = require(Pages.SettingsMenu),
}
local PAGE_ORDER = { "Buttons", "Windows", "Cards", "Feedback", "Hud", "More", "World" }
local PATTERN_ORDER = { "Menus", "Rows", "M1", "M2", "M3", "M4", "M5", "M6", "M14" }
local BLOCK_ORDER = { "Settings", "HudShell" }
local DEVICES = {
	desktop = { size = Vector2.new(1920, 1080), touch = false },
	phone = { size = Vector2.new(844, 390), touch = true },
	tablet = { size = Vector2.new(1180, 820), touch = true },
}
local DEVICE_ORDER = { "desktop", "tablet", "phone" }
local DEFAULTS = {
	Preset = "Toy",
	Page = "Buttons",
	Device = "desktop",
	Chrome = true,
	Zoom = 1,
	FocusX = 0.5,
	FocusY = 0.5,
	Reduced = false,
}

local player = Players.LocalPlayer
local CHROME_H = 86

local function useAttributes()
	local function read()
		local s = {}
		for k, v in DEFAULTS do
			local a = player:GetAttribute(k)
			s[k] = if a == nil then v else a
		end
		return s
	end
	local state, setState = React.useState(read)
	React.useEffect(function()
		local conn = player.AttributeChanged:Connect(function()
			setState(read())
		end)
		return function()
			conn:Disconnect()
		end
	end, {})
	return state
end

local function set(name: string, value: any)
	player:SetAttribute(name, value)
end

-- A plain sky + studded grass "world" so translucent Glass bodies read like in a real game.
local function World()
	return e(
		"Frame",
		{ Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(120, 200, 255), BorderSizePixel = 0 },
		{
			Sky = e("UIGradient", {
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(110, 190, 255)),
					ColorSequenceKeypoint.new(0.55, Color3.fromRGB(205, 235, 255)),
					ColorSequenceKeypoint.new(0.551, Color3.fromRGB(118, 205, 80)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(86, 170, 60)),
				}),
				Rotation = 90,
			}),
			Studs = e("ImageLabel", {
				Position = UDim2.fromScale(0, 0.55),
				Size = UDim2.fromScale(1, 0.45),
				BackgroundTransparency = 1,
				Image = Assets.studToy,
				ScaleType = Enum.ScaleType.Tile,
				TileSize = UDim2.fromOffset(40, 40),
				ImageTransparency = 0.8,
			}),
			Path = e("Frame", {
				AnchorPoint = Vector2.new(0.5, 0),
				Position = UDim2.fromScale(0.42, 0.55),
				Size = UDim2.fromScale(0.16, 0.45),
				BackgroundColor3 = Color3.fromRGB(230, 220, 235),
				BorderSizePixel = 0,
			}),
			Block1 = e("Frame", {
				Position = UDim2.fromScale(0.08, 0.42),
				Size = UDim2.fromScale(0.07, 0.15),
				BackgroundColor3 = Color3.fromRGB(240, 90, 60),
				BorderSizePixel = 0,
			}),
			Block2 = e("Frame", {
				Position = UDim2.fromScale(0.78, 0.38),
				Size = UDim2.fromScale(0.05, 0.19),
				BackgroundColor3 = Color3.fromRGB(250, 200, 50),
				BorderSizePixel = 0,
			}),
		}
	)
end

local function ChromeButton(props)
	return e("TextButton", {
		Text = props.text,
		TextSize = 16,
		FontFace = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Bold),
		TextColor3 = Color3.new(1, 1, 1),
		BackgroundColor3 = if props.active then Color3.fromRGB(60, 140, 255) else Color3.fromRGB(40, 42, 54),
		AutoButtonColor = true,
		Size = UDim2.fromOffset(props.width or 90, 34),
		LayoutOrder = props.order,
		[React.Event.Activated] = props.onClick,
	}, { Corner = e("UICorner", { CornerRadius = UDim.new(0, 8) }) })
end

local function Chrome(props)
	local s = props.state
	local items: any = {
		Layout = e("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 6),
		}),
		Pad = e("UIPadding", { PaddingLeft = UDim.new(0, 12) }),
	}
	local n = 0
	local function add(key, el)
		n += 1
		items[key] = e(React.Fragment, nil, { [key] = el })
	end
	n = 0
	for _, p in PRESET_ORDER do
		n += 1
		items["P" .. p] = e(ChromeButton, {
			text = p,
			width = if p == "Wasteland" then 100 else nil,
			active = s.Preset == p,
			order = n,
			onClick = function()
				set("Preset", p)
			end,
		})
	end
	n += 1
	items.Gap1 = e("Frame", { Size = UDim2.fromOffset(20, 1), BackgroundTransparency = 1, LayoutOrder = n })
	for _, p in PAGE_ORDER do
		n += 1
		items["G" .. p] = e(ChromeButton, {
			text = p,
			active = s.Page == p,
			order = n,
			onClick = function()
				set("Page", p)
			end,
		})
	end
	n += 1
	items.Gap2 = e("Frame", { Size = UDim2.fromOffset(20, 1), BackgroundTransparency = 1, LayoutOrder = n })
	for _, d in DEVICE_ORDER do
		n += 1
		local dev = DEVICES[d]
		items["D" .. d] = e(ChromeButton, {
			text = d .. " " .. dev.size.X .. "x" .. dev.size.Y,
			width = 150,
			active = s.Device == d,
			order = n,
			onClick = function()
				set("Device", d)
			end,
		})
	end
	n += 1
	items.Reduced = e(ChromeButton, {
		text = "Reduced motion",
		width = 140,
		active = s.Reduced,
		order = n,
		onClick = function()
			set("Reduced", not s.Reduced)
		end,
	})
	-- second row: the menu component pages, the pattern pages and the blocks
	local row2: any = {
		Layout = e("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 6),
		}),
		Pad = e("UIPadding", { PaddingLeft = UDim.new(0, 12) }),
	}
	for i, p in PATTERN_ORDER do
		row2["G" .. p] = e(ChromeButton, {
			text = p,
			width = 76,
			active = s.Page == p,
			order = i,
			onClick = function()
				set("Page", p)
			end,
		})
	end
	-- then the blocks, after a gap
	row2.GapBlocks = e("Frame", { Size = UDim2.fromOffset(20, 1), BackgroundTransparency = 1, LayoutOrder = #PATTERN_ORDER + 1 })
	for i, p in BLOCK_ORDER do
		row2["B" .. p] = e(ChromeButton, {
			text = p,
			width = 110,
			active = s.Page == p,
			order = #PATTERN_ORDER + 1 + i,
			onClick = function()
				set("Page", p)
			end,
		})
	end
	return e("Frame", {
		Size = UDim2.new(1, 0, 0, CHROME_H),
		BackgroundColor3 = Color3.fromRGB(22, 24, 30),
		BorderSizePixel = 0,
		ZIndex = 100,
	}, {
		Row1 = e("Frame", { Size = UDim2.new(1, 0, 0, 44), BackgroundTransparency = 1 }, items),
		Row2 = e("Frame", { Position = UDim2.fromOffset(0, 42), Size = UDim2.new(1, 0, 0, 42), BackgroundTransparency = 1 }, row2),
	})
end

local function App()
	local s = useAttributes()
	local viewport, setViewport = React.useState(workspace.CurrentCamera.ViewportSize)
	React.useEffect(function()
		local cam = workspace.CurrentCamera
		setViewport(cam.ViewportSize)
		local conn = cam:GetPropertyChangedSignal("ViewportSize"):Connect(function()
			setViewport(cam.ViewportSize)
		end)
		return function()
			conn:Disconnect()
		end
	end, {})

	local device = DEVICES[s.Device] or DEVICES.desktop
	local chromeH = if s.Chrome then CHROME_H else 0
	local avail = Vector2.new(viewport.X - 16, viewport.Y - chromeH - 16)
	local fit = math.min(avail.X / device.size.X, avail.Y / device.size.Y) * s.Zoom
	local Page = PAGES[s.Page] or PAGES.Buttons
	if s.Page == "World" then
		-- world text lives in the 3D scene (Pages/World builds it): no backdrop, no device frame
		return e("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, {
			Chrome = if s.Chrome then e(Chrome, { state = s }) else nil,
			Page = e(Page, { key = "World" }),
		})
	end
	-- when zoomed, shift so (FocusX, FocusY) of the device sits in the middle of the view
	local offset = Vector2.new(
		(0.5 - s.FocusX) * device.size.X * fit * (if s.Zoom > 1 then 1 else 0),
		(0.5 - s.FocusY) * device.size.Y * fit * (if s.Zoom > 1 then 1 else 0)
	)

	return e(
		"Frame",
		{ Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(14, 15, 20), BorderSizePixel = 0 },
		{
			Chrome = if s.Chrome then e(Chrome, { state = s }) else nil,
			Stage = e("Frame", {
				Position = UDim2.fromOffset(0, chromeH),
				Size = UDim2.new(1, 0, 1, -chromeH),
				BackgroundTransparency = 1,
				ClipsDescendants = true,
			}, {
				Device = e("Frame", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.new(0.5, offset.X, 0.5, offset.Y),
					Size = UDim2.fromOffset(device.size.X, device.size.Y),
					BackgroundTransparency = 1,
					ClipsDescendants = true,
				}, {
					Fit = e("UIScale", { Scale = fit }),
					World = e(World),
					Kit = e(Provider.Provider, {
						key = s.Preset .. s.Device,
						preset = (PRESETS[s.Preset] or PRESETS.Toy).preset,
						overrides = (PRESETS[s.Preset] or PRESETS.Toy).overrides,
						viewport = device.size,
						touch = device.touch,
						reducedMotion = s.Reduced,
						outerScale = fit,
						ZIndex = 2,
					}, {
						Page = e(Page, { key = s.Page }),
					}),
				}),
			}),
		}
	)
end

return {
	mount = function()
		local gui = Instance.new("ScreenGui")
		gui.Name = "StudKitGallery"
		gui.IgnoreGuiInset = true
		gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		gui.ResetOnSpawn = false
		gui.ScreenInsets = Enum.ScreenInsets.None
		gui.Parent = player:WaitForChild("PlayerGui")
		local root = ReactRoblox.createRoot(gui)
		root:render(e(App))
	end,
}
