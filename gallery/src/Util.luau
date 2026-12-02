-- Gallery helpers: layout shorthands and section titles.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = ReplicatedStorage:WaitForChild("StudKit")
local React = require(Kit.Packages).React
local StrokedText = require(Kit.Primitives.StrokedText)
local e = React.createElement

local Util = {}

-- Horizontal / vertical auto-sized row. items = array of elements (order kept).
function Util.row(items: { any }, opts: any?)
	local o = opts or {}
	local children: any = {
		Layout = e("UIListLayout", {
			FillDirection = if o.vertical then Enum.FillDirection.Vertical else Enum.FillDirection.Horizontal,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, o.gap or 16),
			VerticalAlignment = o.valign or Enum.VerticalAlignment.Center,
			HorizontalAlignment = o.halign or Enum.HorizontalAlignment.Left,
			Wraps = o.wrap,
		}),
	}
	for i, item in items do
		children["I" .. string.format("%03d", i)] = e("Frame", {
			AutomaticSize = Enum.AutomaticSize.XY,
			BackgroundTransparency = 1,
			LayoutOrder = i,
		}, { Item = item })
	end
	return e("Frame", {
		AutomaticSize = if o.width then Enum.AutomaticSize.Y else Enum.AutomaticSize.XY,
		Size = if o.width then UDim2.new(0, o.width, 0, 0) else UDim2.new(),
		BackgroundTransparency = 1,
		LayoutOrder = o.order,
		Position = o.Position,
	}, children)
end

-- Section label: centred-ish white stroked text, no divider lines (STYLE rule).
function Util.label(text: string, order: number?)
	return e(StrokedText, {
		Text = text,
		TextSize = 30,
		AutomaticSize = Enum.AutomaticSize.XY,
		TextXAlignment = Enum.TextXAlignment.Left,
		LayoutOrder = order,
	})
end

-- A vertical scrolling page that fills its parent.
function Util.page(items: { any }, opts: any?)
	local o = opts or {}
	local children: any = {
		Layout = e("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, o.gap or 12),
		}),
		Pad = e("UIPadding", {
			PaddingLeft = UDim.new(0, 40),
			PaddingTop = UDim.new(0, 20),
			PaddingRight = UDim.new(0, 40),
			PaddingBottom = UDim.new(0, 60),
		}),
	}
	for i, item in items do
		children["S" .. string.format("%03d", i)] = e("Frame", {
			AutomaticSize = Enum.AutomaticSize.XY,
			BackgroundTransparency = 1,
			LayoutOrder = i,
		}, { Item = item })
	end
	return e("ScrollingFrame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
		ScrollBarThickness = 8,
		ScrollBarImageColor3 = Color3.new(1, 1, 1),
		ScrollBarImageTransparency = 0.5,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ClipsDescendants = true,
	}, children)
end

-- Fixed-size absolute box (for composites that need exact positions).
function Util.box(size: Vector2, children: any)
	return e("Frame", { Size = UDim2.fromOffset(size.X, size.Y), BackgroundTransparency = 1 }, children)
end

return Util
