-- StudKit/Primitives/Trim
-- The preset's `frame` slot: a 9-slice image laid over a window, a card or a nav button
-- (rivets, brackets, tape, end caps). Draws nothing when the preset has no frame (Toy, Glass)
-- or its image has no id yet, so it is free to call everywhere.
--   preset.frame = {
--     image        an Assets key ("rivetFrame") or an rbxassetid
--     slice        the 9-slice centre: a Rect, or { x0, y0, x1, y1 } in image px
--     scale        SliceScale (default 1): corner size = image corner px x scale, in design px
--     small        SliceScale on small things (cards, nav buttons: `frame = "small"`; default scale)
--     color        ImageColor3 tint (default white = the image's own colours)
--     transparency ImageTransparency (default 0)
--   }

local Packages = require(script.Parent.Parent.Packages)
local React = Packages.React
local Assets = require(script.Parent.Parent.Core.Assets)

local e = React.createElement

local Trim = {}

local function rectOf(slice: any): Rect?
	if typeof(slice) == "Rect" then
		return slice
	end
	if type(slice) == "table" and #slice == 4 then
		return Rect.new(slice[1], slice[2], slice[3], slice[4])
	end
	return nil
end

-- The trim element for a preset (nil when there is none). `opts`: ZIndex, Size, Position,
-- small (true = the frame's `small` scale).
function Trim.element(preset: any, opts: any?): any
	local f = preset and preset.frame
	if type(f) ~= "table" then
		return nil
	end
	local id = Assets.image(f.image)
	local rect = rectOf(f.slice)
	if not id or not rect then
		return nil
	end
	local o = opts or {}
	return e("ImageLabel", {
		Size = o.Size or UDim2.fromScale(1, 1),
		Position = o.Position,
		BackgroundTransparency = 1,
		Image = id,
		ImageColor3 = f.color,
		ImageTransparency = f.transparency or 0,
		ScaleType = Enum.ScaleType.Slice,
		SliceCenter = rect,
		SliceScale = (if o.small then f.small else nil) or f.scale or 1,
		ZIndex = o.ZIndex or 1,
	})
end

-- The preset's texture (in place of the studs) as a tiled ImageLabel, or nil when there is none.
-- `opts`: radius (rounds it with the face), ZIndex, transparency (override).
function Trim.texture(preset: any, opts: any?): any
	local t = preset and preset.texture
	if type(t) ~= "table" then
		return nil
	end
	local id = Assets.image(t.image)
	if not id then
		return nil
	end
	local o = opts or {}
	local tile = t.tile or 128
	return e("ImageLabel", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Image = id,
		ImageColor3 = t.color,
		ScaleType = Enum.ScaleType.Tile,
		TileSize = UDim2.fromOffset(tile, tile),
		ImageTransparency = o.transparency or t.transparency or 0.8,
		ZIndex = o.ZIndex or 1,
	}, {
		Corner = if o.radius then e("UICorner", { CornerRadius = UDim.new(0, math.max(0, o.radius)) }) else nil,
	})
end

return Trim
