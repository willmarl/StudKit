--!nocheck
-- tools/lib/worldcheck.luau
-- The world-space components (Components/WorldText, WorldSign, WorldPad, WorldBoard and Core/World) built
-- for real with @lune/roblox instances: what they draw, the docs/STYLE.md 10 rules they keep
-- (fills per tier, the rainbow only for Robux, sizes and draw distances, no "R$", no z-fighting
-- in a sign's frame), and in-place updates. Called from tools/check.luau with its ok() reporter
-- and its sandboxed `kit` loader.

local roblox = require("@lune/roblox")
local Instance = roblox.Instance
local V2, V3, CF = roblox.Vector2, roblox.Vector3, roblox.CFrame

return function(ok, kit)
	local function close(a, b)
		return (a - b).Magnitude < 1e-3
	end
	local World = kit("Core/World")
	local WorldText = kit("Components/WorldText")
	local WorldSign = kit("Components/WorldSign")
	local WorldPad = kit("Components/WorldPad")
	local Theme = kit("Core/Theme")
	local theme = Theme.build("Toy")

	--[[ fills and the tier ladder ]]
	local white = World.fill(nil, theme)
	ok(#white.stops == 1 and white.stops[1] == roblox.Color3.new(1, 1, 1), "world fill: white by default")
	local gold = World.fill("gold", theme)
	ok(#gold.stops == 3 and gold.rotation == 90, "world fill: a text style is vertical")
	local rb = World.fill("rainbowAnimated", theme)
	ok(rb.animate == "rainbow" and rb.rotation == 0 and #rb.stops == 12, "world fill: the animated rainbow scrolls across")
	ok(World.fill("rainbow", theme).animate == nil, "world fill: the plain rainbow is static")
	local tinted = World.fill(roblox.Color3.fromHex("#FF3D6E"), theme)
	ok(#tinted.stops == 2 and tinted.rotation == 90 and tinted.stroke ~= tinted.stops[2], "world fill: a colour gets a vertical tint and a dark tinted stroke")
	local hot = World.fill({ hot = roblox.Color3.fromHex("#B347FF") }, theme)
	ok(#hot.stops == 3 and hot.rotation == 0, "world fill: hot gradients run across")
	-- the ladder: low tiers one colour, the top quarter hot, Robux hot, only the best Robux item rainbow
	local n = 8
	local lows, hots = 0, 0
	for i = 1, n do
		local s = World.tier(i, n, { theme = theme })
		if typeof(s) == "Color3" then
			lows += 1
		elseif type(s) == "table" and s.hot then
			hots += 1
		end
		ok(s ~= "rainbowAnimated", "tier ladder: no rainbow without Robux (tier " .. i .. ")")
	end
	ok(lows == 6 and hots == 2, "tier ladder: 8 tiers -> 6 plain, the top 2 hot", `{lows}/{hots}`)
	ok(World.tier(5, n, { robux = true, theme = theme }).hot ~= nil, "tier ladder: a Robux item is hot")
	ok(World.tier(8, n, { robux = true, best = true, theme = theme }) == "rainbowAnimated", "tier ladder: the best Robux item scrolls the rainbow")
	local own = roblox.Color3.fromHex("#2EE87A")
	ok(World.tier(1, n, { color = own, theme = theme }) == own, "tier ladder: an item's own colour wins")
	ok(World.tier(1, 1, { theme = theme }) ~= nil, "tier ladder: a row of one")
	ok(World.textWidth("x100 STRENGTH", 2) > World.textWidth("x9", 2) and World.textWidth("AB", 2) == 2 * World.textWidth("AB", 1), "text width grows with the text and the height")

	--[[ WorldText ]]
	local anchor = Instance.new("Part")
	local gui = WorldText.new({
		parent = anchor,
		offset = V3.new(0, 6, 0),
		top = "Return",
		title = "+400 WINS",
		style = "orange",
		strip = true,
		sub = "opens World 2",
		price = { amount = 1299, currency = "robux" },
		theme = theme,
	})
	ok(gui:IsA("BillboardGui") and gui.Parent == anchor and gui:HasTag(World.TAG), "WorldText: a tagged BillboardGui on its part")
	ok(gui.LightInfluence == 0 and gui.AlwaysOnTop == false and gui.MaxDistance == World.sizes.station.maxDistance, "WorldText: unlit, behind walls, a station's draw distance", gui.MaxDistance)
	ok(gui.StudsOffsetWorldSpace == V3.new(0, 6, 0) and gui.Size.Y.Offset == 0 and gui.Size.Y.Scale > 0, "WorldText: sized in studs (shrinks with distance), no pixel floor by default")
	local order = {}
	for _, row in gui:GetChildren() do
		if row:IsA("Frame") then
			order[row.LayoutOrder] = row.Name
		end
	end
	ok(table.concat(order, ",") == "top,title,sub,price", "WorldText: lines top, title, sub, price in order", table.concat(order, ","))
	local title = gui:FindFirstChild("title")
	local sub = gui:FindFirstChild("sub")
	ok(title and sub and math.abs(title.Size.Y.Scale / sub.Size.Y.Scale - 2) < 1e-6, "WorldText: the sub is half the headline")
	local text = title and title:FindFirstChild("Text")
	ok(text and text.TextScaled and text.Text == "+400 WINS" and text:FindFirstChildOfClass("UIGradient") ~= nil, "WorldText: the headline is scaled text with its gradient")
	local drop = title and title:FindFirstChild("Drop")
	ok(drop and drop.Position.Y.Scale > 0 and drop.ZIndex < text.ZIndex, "WorldText: a drop under the headline")
	local stroke = text and text:FindFirstChildOfClass("UIStroke")
	ok(stroke and type(stroke:GetAttribute("WorldShare")) == "number" and stroke.Color == World.fill("orange", theme).stroke, "WorldText: a tinted stroke the driver can scale")
	ok(title:FindFirstChild("Strip") ~= nil, "WorldText: the strip behind the headline")
	local price = gui:FindFirstChild("price"):FindFirstChild("Text").Text
	ok(string.find(price, World.robux, 1, true) ~= nil and string.find(price, "1,299", 1, true) ~= nil and string.find(price, "R$", 1, true) == nil, "WorldText: Robux as the glyph + number, never \"R$\"", price)
	ok(gui.Size.X.Scale >= World.textWidth("+400 WINS", World.sizes.station.unit), "WorldText: wide enough for its headline")
	-- a trophy price is an icon + number
	local wins = WorldText.new({ parent = anchor, title = "+5/hit", price = { amount = 2500, currency = "trophy" }, theme = theme })
	local priceRow = wins:FindFirstChild("price")
	ok(priceRow:FindFirstChild("Icon") ~= nil and priceRow:FindFirstChild("Text").Text == "2,500", "WorldText: a trophy price is an icon + a short number (commas below 10,000)")
	local free = WorldText.new({ parent = anchor, top = "A Very Long Excavator Name Indeed", title = "+1/hit", price = { text = "FREE", currency = false, style = "cash" }, maxWidth = 12, theme = theme })
	ok(free.price:FindFirstChild("Icon") == nil and free.price.Text.Text == "FREE" and free.Size.X.Scale <= 12, "WorldText: a plain price line and a width cap for rows")
	-- rainbow only where asked, marked for the driver
	local robux = WorldText.new({ parent = anchor, title = "x150 STRENGTH (2x BEST)", style = "rainbowAnimated", strip = true, size = "feature", theme = theme })
	local g = robux.title.Text:FindFirstChildOfClass("UIGradient")
	ok(g and g:GetAttribute("WorldAnimate") == "rainbow" and robux.MaxDistance == World.sizes.feature.maxDistance, "WorldText: the animated rainbow is marked for the one driver")
	local plain = gui.title.Text:FindFirstChildOfClass("UIGradient")
	ok(plain:GetAttribute("WorldAnimate") == nil, "WorldText: other gradients are static")
	-- flourishes either side
	local zone = WorldText.new({ parent = anchor, title = "AFK Area", flourish = "timer", sub = "Train while not moving!", size = "zone", theme = theme })
	ok(zone.title:FindFirstChild("FlourishL") and zone.title:FindFirstChild("FlourishR") and zone.title.FlourishL.Position.X.Scale < 0.5 and zone.title.FlourishR.Position.X.Scale > 0.5, "WorldText: flourish icons either side of the headline")
	-- in-place updates
	WorldText.set(gui, "sub", "x")
	ok(gui.sub.Text.Text == "x" and gui.sub.Drop.Text == "x", "WorldText.set: a line's text (and its drop)")
	local rev = gui:GetAttribute("WorldRev")
	WorldText.set(gui, "title", { style = "rainbowAnimated" })
	ok(gui:GetAttribute("WorldRev") == rev + 1 and gui.title.Text:FindFirstChildOfClass("UIGradient"):GetAttribute("WorldAnimate") == "rainbow", "WorldText.set: a style swap bumps WorldRev for the driver")
	WorldText.set(gui, "title", { style = "white" })
	ok(gui.title.Text:FindFirstChildOfClass("UIGradient") == nil, "WorldText.set: back to white drops the gradient")
	WorldText.set(gui, "price", { price = { amount = 5, currency = "robux" } })
	ok(string.find(gui.price.Text.Text, "5", 1, true) ~= nil, "WorldText.set: a price")
	WorldText.set(gui, "top", { visible = false })
	ok(gui.top.Visible == false, "WorldText.set: hide a line")
	ok(WorldText.drive == World.drive and type(World.drive) == "function", "WorldText.drive is the one shared driver")

	--[[ WorldSign ]]
	local folder = Instance.new("Model")
	local board = WorldSign.new({ parent = folder, name = "ShopSign", size = V2.new(30, 8), title = "Scythe Shop", sub = "Best scythes!", icon = "trophy", variant = "gold", theme = theme })
	ok(board.Name == "ShopSign" and close(board.Size, V3.new(30, 8, 0.6)) and board:GetAttribute("WorldSign") == true, "WorldSign: the board keeps its name and size", `{board.Name} {board.Size} {board:GetAttribute("WorldSign")}`)
	local face = board:FindFirstChild("Face")
	ok(face and face:IsA("SurfaceGui") and face.Face == roblox.Enum.NormalId.Front and face.LightInfluence == 0 and face.SizingMode == roblox.Enum.SurfaceGuiSizingMode.PixelsPerStud, "WorldSign: an unlit PixelsPerStud SurfaceGui on the front")
	ok(face:FindFirstChild("Studs") ~= nil and face:FindFirstChild("IconLeft") ~= nil and face:FindFirstChild("IconRight") == nil, "WorldSign: studded face, one icon on the left")
	ok(face.Text.Title.Text.Text == "Scythe Shop" and face.Text.Sub.Visible and not face.Text.Note.Visible, "WorldSign: title and sub, no note")
	local glows, neon = 0, 0
	local parts = {}
	for _, p in folder:GetChildren() do
		if p:IsA("BasePart") then
			table.insert(parts, p)
			if string.find(p.Name, "Glow", 1, true) then
				glows += 1
				if p.Material == roblox.Enum.Material.Neon and not p.CanCollide and not p.CastShadow then
					neon += 1
				end
			end
		end
	end
	ok(glows == 4 and neon == 4 and folder:FindFirstChild("ShopSignPlate") ~= nil, "WorldSign: four Neon frame bars (no collision, no shadow) and the plate behind")
	-- no two parts with a face in one plane, facing the same way, overlapping (they'd z-fight)
	local function faces(p)
		local c, h = p.CFrame.Position, p.Size / 2
		return {
			{ "x", 1, c.X + h.X, c.Y - h.Y, c.Y + h.Y, c.Z - h.Z, c.Z + h.Z },
			{ "x", -1, c.X - h.X, c.Y - h.Y, c.Y + h.Y, c.Z - h.Z, c.Z + h.Z },
			{ "y", 1, c.Y + h.Y, c.X - h.X, c.X + h.X, c.Z - h.Z, c.Z + h.Z },
			{ "y", -1, c.Y - h.Y, c.X - h.X, c.X + h.X, c.Z - h.Z, c.Z + h.Z },
			{ "z", 1, c.Z + h.Z, c.X - h.X, c.X + h.X, c.Y - h.Y, c.Y + h.Y },
			{ "z", -1, c.Z - h.Z, c.X - h.X, c.X + h.X, c.Y - h.Y, c.Y + h.Y },
		}
	end
	local function zfights(list)
		local hits = {}
		for i = 1, #list do
			for j = i + 1, #list do
				for _, a in faces(list[i]) do
					for _, b in faces(list[j]) do
						if a[1] == b[1] and a[2] == b[2] and math.abs(a[3] - b[3]) < 0.02 then
							local ou = math.min(a[5], b[5]) - math.max(a[4], b[4])
							local ov = math.min(a[7], b[7]) - math.max(a[6], b[6])
							if ou > 0.01 and ov > 0.01 and ou * ov > 0.01 then
								table.insert(hits, list[i].Name .. "/" .. list[j].Name)
							end
						end
					end
				end
			end
		end
		return hits
	end
	local zs = zfights(parts)
	ok(#zs == 0, "WorldSign: no z-fighting between its board, plate and frame bars", table.concat(zs, ", "))
	for _, h in { 3, 5, 10.5, 20 } do
		local f = Instance.new("Model")
		WorldSign.new({ parent = f, size = V2.new(h * 4, h), title = "A", theme = theme })
		local list = {}
		for _, p in f:GetChildren() do
			table.insert(list, p)
		end
		ok(#zfights(list) == 0, `WorldSign: no z-fighting at {h} studs tall`)
	end
	local title = face.Text.Title.Text
	ok(not title.TextScaled and title.TextSize >= 40 and title.TextSize <= 100, "WorldSign: the title has a worked-out TextSize (no TextScaled), big on its row", title.TextSize)
	ok(WorldSign.fit("A very long line that has to wrap onto two rows of text here", 40, 400, true) > WorldSign.fit("A very long line that has to wrap onto two rows of text here", 40, 400, false), "WorldSign: a wrapping line may use two rows")
	local both = WorldSign.new({ parent = Instance.new("Model"), size = V2.new(40, 6), title = "THE MINE", icon = "gem", icons = "both", theme = theme })
	ok(both.Face:FindFirstChild("IconRight") ~= nil, "WorldSign: icons = \"both\" mirrors the icon")
	local before = face.Text.Title.Text.TextSize
	WorldSign.set(board, { title = "Sale", sub = "" })
	ok(face.Text.Title.Text.TextSize >= before, "WorldSign.set: a shorter title fits bigger (capped)")
	ok(face.Text.Title.Text.Text == "Sale" and face.Text.Title.Drop.Text == "Sale" and not face.Text.Sub.Visible, "WorldSign.set: new title, an empty sub hides")
	local pal = WorldSign.palette("info", theme)
	ok(pal.glow ~= pal.plate and #pal.face == 3, "WorldSign: palette from one base")

	--[[ WorldPad ]]
	local padFolder = Instance.new("Model")
	local cf = CF.new(5, 0.2, -40)
	local pad = WorldPad.new({ parent = padFolder, name = "ReturnPad1", cframe = cf, size = V3.new(24, 0.4, 10), variant = "orange", theme = theme })
	ok(pad.Name == "ReturnPad1" and close(pad.Size, V3.new(24, 0.4, 10)) and close(pad.CFrame.Position, cf.Position) and pad.Parent == padFolder, "WorldPad: the pad keeps its name, size and place (triggers unchanged)", `{pad.Name} {pad.Size} {pad.CFrame} {pad.Parent}`)
	local rim = padFolder:FindFirstChild("ReturnPad1Rim")
	ok(rim and math.abs(rim.Size.X - (24 + 1.8)) < 1e-3 and math.abs(rim.CFrame.Position.Y - (0.2 - 0.1)) < 1e-4 and not rim.CanTouch, "WorldPad: a dark rim round it, 0.1 lower, not a trigger", rim and `{rim.Size} {rim.CFrame.Position} {rim.CanTouch}`)
	ok(#zfights({ pad, rim }) == 0, "WorldPad: no z-fighting between the pad and its rim")
	local tiles = 0
	for _, d in pad.Checker:GetChildren() do
		if d.Name == "Tile" then
			tiles += 1
		end
	end
	ok(pad.Checker.Face == roblox.Enum.NormalId.Top and tiles == 11, "WorldPad: a checker on top (7 x 3 squares, 11 light)", tiles)

	--[[ WorldBoard ]]
	local WorldBoard = kit("Components/WorldBoard")
	local post = Instance.new("Part")
	post.Size = V3.new(12, 20, 1)
	local postSize = V2.new(post.Size.X, post.Size.Y)
	-- a plain board: the bars sit on the gui itself, no scrolling list
	local plainLook = WorldBoard.layout(postSize, { rows = 10, footer = true })
	ok(plainLook.list == nil and plainLook.scroll == nil and plainLook.rows[1].y >= plainLook.title.y + plainLook.title.h, "WorldBoard: a plain board has no list band, its bars under the title")
	local plainBoard = WorldBoard.build(post, { title = "Top", color = roblox.Color3.fromHex("#FFC21A"), rows = 10, footer = "Your rank: -", theme = theme })
	ok(plainBoard.Parent == post and plainBoard.Active and plainBoard:FindFirstChild("Rows") == nil and plainBoard:FindFirstChild("Row1") ~= nil, "WorldBoard: a plain board is on its part, the bars on the gui directly")
	ok(WorldBoard.row(plainBoard, 1) == plainBoard:FindFirstChild("Row1") and WorldBoard.row(plainBoard, 10) ~= nil and WorldBoard.row(plainBoard, 11) == nil, "WorldBoard.row: finds a plain board's bars, nil past them")
	WorldBoard.fill(plainBoard, { { name = "Ann", value = "5" }, { name = "Bo", value = "4" }, { name = "Cy", value = "3" } })
	local allShown = true
	for i = 1, 10 do
		allShown = allShown and WorldBoard.row(plainBoard, i).Visible
	end
	ok(allShown, "WorldBoard.fill: a plain board keeps all its bars showing (the empty ones dimmed)")
	-- a scrolling top 50, 10 at once
	local look = WorldBoard.layout(postSize, { rows = 50, visible = 10, footer = true })
	ok(look.list ~= nil and look.scroll ~= nil and #look.rows == 50, "WorldBoard: visible < rows gives a list band and a scroll")
	ok(look.list.y >= look.title.y + look.title.h and look.list.y + look.list.h <= look.footer.y, "WorldBoard: the list band sits under the title, above the footer", `{look.list.y} {look.list.h}`)
	local r10, r11 = look.rows[10], look.rows[11]
	ok(r10.y + r10.h <= look.list.h + 1e-6 and r11.y + r11.h > look.list.h, "WorldBoard: exactly `visible` bars fit the window", `{r10.y + r10.h} {r11.y + r11.h} / {look.list.h}`)
	ok(look.scroll.bar > 0 and look.scroll.pad + look.inner + look.scroll.bar <= look.width - 2 * look.pad, "WorldBoard: room for the scroll bar right of the bars", `{look.scroll.pad + look.inner + look.scroll.bar} / {look.width - 2 * look.pad}`)
	ok(look.inner < plainLook.inner, "WorldBoard: a scrolling board's bars are narrower (the bar's room)")
	local scrolling = WorldBoard.build(post, { title = "Top 50", color = roblox.Color3.fromHex("#FFC21A"), rows = 50, visible = 10, footer = "Your rank: -", theme = theme })
	local list = scrolling:FindFirstChild("Rows")
	ok(list and list:IsA("ScrollingFrame") and list.ScrollingDirection == roblox.Enum.ScrollingDirection.Y and list.ScrollBarThickness == look.scroll.bar, "WorldBoard: the bars are in the ScrollingFrame \"Rows\" with a slim bar")
	ok(scrolling:FindFirstChild("Row1") == nil and WorldBoard.row(scrolling, 1) ~= nil and WorldBoard.row(scrolling, 1).Parent == list and WorldBoard.row(scrolling, 50) ~= nil and WorldBoard.row(scrolling, 51) == nil, "WorldBoard.row: finds a scrolling board's bars in the list")
	WorldBoard.fill(scrolling, { { name = "Ann", value = "5" }, { name = "Bo", value = "4" }, { name = "Cy", value = "3" } })
	local tenShown = true
	for i = 1, 10 do
		tenShown = tenShown and WorldBoard.row(scrolling, i).Visible
	end
	ok(tenShown and not WorldBoard.row(scrolling, 11).Visible, "WorldBoard.fill: 3 entries show the 10 visible bars, row 11 hidden")
	ok(list.CanvasSize.Y.Offset <= list.Size.Y.Offset + 1e-6, "WorldBoard.fill: 3 entries, the canvas no taller than the window", `{list.CanvasSize.Y.Offset} / {list.Size.Y.Offset}`)
	local fifty = {}
	for i = 1, 50 do
		fifty[i] = { name = "P" .. i, value = tostring(100 - i) }
	end
	WorldBoard.fill(scrolling, fifty)
	local all50 = true
	for i = 1, 50 do
		all50 = all50 and WorldBoard.row(scrolling, i).Visible
	end
	local last = WorldBoard.row(scrolling, 50)
	ok(all50, "WorldBoard.fill: 50 entries show all 50 bars")
	ok(list.CanvasSize.Y.Offset >= last.Position.Y.Offset + last.Size.Y.Offset - 1e-6, "WorldBoard.fill: 50 entries, the canvas reaches row 50", `{list.CanvasSize.Y.Offset} / {last.Position.Y.Offset + last.Size.Y.Offset}`)
	ok(scrolling:FindFirstChild("Footer") ~= nil and scrolling.Footer.Parent == scrolling, "WorldBoard: the footer stays outside the scroll")
	-- into: mounted in a container (a client's PlayerGui) with Adornee = the part
	local container = Instance.new("Folder")
	local mounted = WorldBoard.build(post, { title = "Top 50", color = roblox.Color3.fromHex("#FFC21A"), rows = 50, visible = 10, into = container, theme = theme })
	ok(mounted.Parent == container and mounted.Adornee == post and mounted.Active, "WorldBoard: into = a container mounts there with Adornee = the part, Active")
end
