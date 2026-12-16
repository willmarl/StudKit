--!strict
-- StudKit/Core/Theme
-- Tokens + the presets ("Toy" = game 4 style, default; "Glass" = game 3 style; "Worn" = matte, for
-- serious or eerie games) + resolution.
-- Pure: no services, no React. A game overrides it through StudKit/GameTheme.luau.
-- Source of truth for every number here: docs/STYLE.md.

local Color = require(script.Parent.Color)

local Theme = {}

local hex = Color3.fromHex

--------------------------------------------------------------------------------
-- Shared tokens (identical in both presets)
--------------------------------------------------------------------------------

-- One base colour per semantic role. Every other shade is derived (Color.deriveToy / deriveGlass).
Theme.baseColors = {
	success = hex("#7FFD4A"), -- buy with currency, claim, equip, confirm, yes
	cta = hex("#C3FC01"), -- the ONE big call to action on a screen
	danger = hex("#FF2437"), -- delete, unequip, kill, no
	close = hex("#FF3C6D"), -- close X only
	info = hex("#2BBEFF"), -- secondary, navigation, info
	currency = hex("#FDC42F"), -- in-game currency prices, gold
	premium = hex("#D423FA"), -- Robux, premium
	gift = hex("#08F2CF"), -- gift to a friend
	neutral = hex("#D6D6D6"), -- locked, neutral, back
	dark = hex("#5A5D6B"), -- tool buttons, quiet secondary
}

-- Category hues for nav buttons, headers and rows. Neighbours must never share a hue.
Theme.hues = {
	red = hex("#FF2437"),
	pink = hex("#FD285D"),
	orange = hex("#FF6715"),
	gold = hex("#FFBD2D"),
	lime = hex("#8AFF00"),
	green = hex("#3BF24A"),
	aqua = hex("#08F2CF"),
	cyan = hex("#2FCCFF"),
	blue = hex("#1E90FF"),
	purple = hex("#9D2BFF"),
	magenta = hex("#D427FD"),
	grey = hex("#9B9A9B"),
}

-- One rarity ladder, used everywhere (cards, odds rows, rarity words, setting chips).
Theme.rarityOrder = { "Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic", "Secret", "Prismatic" }
Theme.rarity = {
	Common = { base = hex("#A9B1BC") },
	Uncommon = { base = hex("#5BEA2A") },
	Rare = { base = hex("#22B8FF") },
	Epic = { base = hex("#B347FF") },
	Legendary = { base = hex("#FFC21A") },
	Mythic = { base = hex("#FF3D6E") },
	Secret = { base = hex("#2B2C35"), special = "chrome" },
	Prismatic = { base = hex("#C06BFF"), special = "rainbow" },
}

-- Gradient text styles: vertical stops + dark tinted stroke.
Theme.textStyles = {
	white = { stops = { hex("#FFFFFF") }, stroke = nil },
	gold = { stops = { hex("#FEC600"), hex("#FFA600"), hex("#FF8400") }, stroke = hex("#2D0100") },
	lime = { stops = { hex("#C6FF00"), hex("#5FFF00") }, stroke = hex("#0A2A00") },
	cash = { stops = { hex("#9BF440"), hex("#69E72D") }, stroke = hex("#053701") },
	hype = { stops = { hex("#FF6A6C"), hex("#E12B34") }, stroke = hex("#170607") },
	orange = { stops = { hex("#FFC400"), hex("#FF8E00") }, stroke = hex("#190D00") },
	pink = { stops = { hex("#FF4D94"), hex("#FF035C") }, stroke = hex("#2B0010") },
	purple = { stops = { hex("#E36BFF"), hex("#C600FF") }, stroke = hex("#1C0028") },
	silver = { stops = { hex("#EBECF0"), hex("#B5B6BA") }, stroke = hex("#121212") },
	error = { stops = { hex("#FF5C5C") }, stroke = hex("#46080C") },
	warning = { stops = { hex("#FFA200") }, stroke = hex("#000000") },
	success = { stops = { hex("#39E50C") }, stroke = hex("#002500") },
	info = { stops = { hex("#FFFFFF") }, stroke = hex("#005A87") },
	grey = { stops = { hex("#9A9A9A") }, stroke = hex("#000000") },
}

Theme.space = { xxs = 4, xs = 8, sm = 12, md = 16, lg = 20, xl = 24, xxl = 32, xxxl = 48 }

-- TextSize at the 1080-tall design canvas (cap height ~ 0.70 x TextSize).
Theme.textSize = {
	xs = 21, -- card names, badges
	sm = 28, -- captions, timers, small labels
	md = 38, -- buttons, prices, row subtitles
	lg = 45, -- window title, row title
	xl = 51, -- section label
	hero = 64, -- HUD stats, popups, counters
	key = 75, -- keybind letters
}

-- Back -> front.
Theme.z = {
	world = 0,
	hud = 10,
	popup = 20,
	backdrop = 30,
	window = 40,
	toast = 50,
	tooltip = 55,
	fx = 60,
	-- the Provider's top layer (tooltips; Provider.useLayer): over everything in its ScreenGui
	layer = 1000,
}

-- Default HUD zones (1920x1080 design canvas; see STYLE.md "Layout map").
Theme.layout = {
	canvasHeight = 1080,
	edge = { side = 18, top = 12, bottom = 18 },
	topbarReserve = 58, -- raw px, never scaled: Roblox's own buttons
	nav = { size = 108, gap = 14, cols = 2, maxRows = 3, centerY = 0.53, centerYTouch = 0.45 },
	counter = { height = 66, topY = 0.30, gap = 6 },
	-- the right column (game 4, raw x 1.08): offers 240 x 72 with a 30 gap, the squares 40 under
	-- them, the whole block centred at 52% (touch: 2 smaller offers at 36%; the squares become "More")
	offers = {
		size = Vector2.new(240, 72),
		step = 102,
		gap = 30,
		centerY = 0.52,
		centerYTouch = 0.36,
		max = 3,
		maxTouch = 2,
		sizeTouch = Vector2.new(204, 54),
		gapTouch = 18, -- (room for the next offer's price over its corner)
		topClearTouch = 100,
		squareTop = 40,
		squareGap = 20,
		moreHeight = 56,
		topClear = 110, -- below the top-right row of bare corner buttons
	},
	cta = { size = Vector2.new(400, 88), secondary = Vector2.new(210, 64), y = 12, sizeTouch = Vector2.new(300, 72) },
	statusY = 110,
	announceY = 0.13,
	bar = { size = Vector2.new(740, 64), maxWidth = 0.36, maxWidthTouch = 0.46 },
	buyRow = { height = 66, gap = 14 },
	bottomGap = 14, -- (game 4: 13 raw between the Level bar and the quick-buy row)
	window = {
		width = 0.55,
		height = 0.66,
		centerY = 0.48,
		phoneWidth = 0.9,
		phoneHeight = 0.84,
		-- size classes (docs/MENUS.md 1.14): pick one, then scale the content up to fill it.
		-- On a phone every class but Dialog becomes phoneWidth x phoneHeight (Core/MenuLayout).
		classes = {
			S = Vector2.new(720, 620), -- free rewards, quick buy, gift
			M = Vector2.new(850, 630), -- rebirth, pets, shop
			L = Vector2.new(1015, 770), -- long lists (titles)
			Wide = Vector2.new(920, 510), -- daily rewards
			Dialog = Vector2.new(620, 420), -- confirm, stacked over its parent
			Panel = Vector2.new(860, 440), -- frameless world panels (crate odds)
		},
	},
	touch = { navMin = 52, closeMin = 48, scaleFloor = 52 / 108 },
	thumbZone = { width = 0.40, fromY = 0.60 }, -- bottom-left: where a thumb walks (HUD while moving)
	-- the touch controls AT REST, measured in Studio's Device Simulator (raw px from the
	-- viewport's corners, a 12 px margin included): what a window, its action row or a panel must
	-- never sit under (Scale.touchZones). "Small" = the viewport's short side <= smallTouchMax
	-- (Roblox's own rule: a 70 px jump button and a 74 px stick there, 120 / 148 px above it).
	thumbRest = Vector2.new(120, 110), -- the stick's resting ring: x 29-103, 19-93 up from the bottom
	thumbRestLarge = Vector2.new(220, 200), -- tablets: x 58-206, 38-186 up
	jumpZone = Vector2.new(180, 220), -- bottom-right on touch, large screens (raw px; 120 px button at W-170, H-210)
	jumpZoneSmall = Vector2.new(110, 110), -- bottom-right on phones (raw px; 70 px button at W-95, H-90)
	smallTouchMax = 500,
	touchGap = 16, -- design px between a zone and what avoids it
}

-- Motion tokens (seconds). Motion.luau turns these into tweens.
Theme.motion = {
	hoverIn = 0.12,
	hoverOut = 0.10,
	press = 0.06,
	release = 0.14,
	openIn = 0.22,
	openFrom = 0.85,
	closeOut = 0.14,
	closeTo = 0.9,
	stagger = 0.03,
	shine = { duration = 0.55, periodMin = 4, periodMax = 6, angle = 20, peak = 0.55 },
	headerShine = { duration = 0.9, period = 7 },
	galaxy = { panSeconds = 8, rotateSeconds = 90, breatheSeconds = 6, breathe = 0.04 },
	rollUp = 0.5,
	rollPulse = 1.12,
	badgePulse = { period = 1.2, scale = 1.08, wobble = 3 },
	rainbowCycle = 6,
	progress = 0.35,
	toast = { info = 1.5, error = 1.8, levelUp = 1.6, fadeOut = 0.3 },
	popup = { rise = 50, life = 1.1 },
}

-- Accent tokens: the colours components used to hard-code. A preset changes them with its own
-- `accents` table, a game with `overrides.accents` (resolved into theme.accents).
-- The defaults are the Toy / Glass look (docs/STYLE.md 2.1).
Theme.accents = {
	-- Primitives/Chevron (ComparePills' "becomes" arrow): fill top -> bottom, outline
	chevron = { top = hex("#FFFFFF"), bottom = hex("#B9E4FF"), outline = hex("#0D1032") },
	-- Components/PriceChip: the currency icon tint per style, the struck-through old price
	price = {
		limeIcon = hex("#A4FF00"),
		cashIcon = hex("#7BEA3A"),
		old = hex("#E8E8E8"),
		discount = hex("#FF3737"), -- the strike-through bar
		discountStroke = hex("#2B0000"),
	},
	-- Components/ItemCell: the plain cell. `variant` (a Color3 / role) = a slab of that colour;
	-- nil = the white Toy cell drawn from the stops below
	cell = {
		variant = nil :: any,
		top = hex("#FFFFFF"),
		bottom = hex("#F1F1F1"),
		outline = hex("#000000"),
		rimTop = hex("#E2E2E2"),
		rimBottom = hex("#C4C4C4"),
		textStroke = hex("#000000"),
	},
	-- Components/ItemCard state = "claimed": the dark teal fill top -> bottom
	claimed = { top = hex("#18343B"), bottom = hex("#032238") },
	toastSuccessStroke = hex("#0B5A00"), -- Components/Toast kind = "success" text stroke
	closeStroke = hex("#3A0707"), -- Components/CloseButton's "X" stroke
	badge = { stamp = hex("#FF2437"), stampFill = hex("#1A0004") }, -- Components/Badge kind = "stamp"
	slash = { fill = hex("#FF2437"), outline = hex("#3E0006") }, -- Components/IconButton's off slash
	knob = hex("#F4F4F4"), -- Components/Toggle's knob (a slab variant)
}

--------------------------------------------------------------------------------
-- Presets
--------------------------------------------------------------------------------

-- Deep merge: tables merge key by key; a list (gradient stops) and any other value (Color3,
-- Vector2...) replaces, so a 2-stop override never keeps a 3-stop default's last stop.
local function deepMergeEarly(base: any, over: any): any
	if type(over) ~= "table" then
		return over
	end
	local out = table.clone(base)
	for k, v in over do
		if type(v) == "table" and type(out[k]) == "table" and v[1] == nil then
			out[k] = deepMergeEarly(out[k], v)
		else
			out[k] = v
		end
	end
	return out
end

export type Metrics = { outline: number, lip: number, rim: number, radius: number }

Theme.presets = {}

Theme.presets.Toy = {
	name = "Toy",
	recipe = "toy", -- the component family: "toy" (light windows) or "glass" (dark windows)
	bevel = nil, -- how a colour becomes a slab: nil = the recipe's own; "worn" = matte (Worn)
	texture = nil, -- { image, tile, transparency }: drawn in place of the studs (Worn: grain)
	frame = nil, -- { image, slice, transparency?, color?, scale? }: 9-slice trim on windows, cards, nav buttons
	font = "rbxasset://fonts/families/Montserrat.json",
	fontWeight = "Heavy",
	-- per size: outline, extra bottom lip, inner rim, corner radius (design px at 1080).
	-- Measured on the game 4 HUD (docs/parity.md): nav tiles and quick-buy buttons have a 3 px
	-- outline (2 dark + 1 anti-aliased), a 2-3 px pale rim and 5 px under the face.
	metrics = {
		xs = { outline = 2, lip = 2, rim = 2, radius = 10 },
		sm = { outline = 3, lip = 2, rim = 2, radius = 14 },
		md = { outline = 3, lip = 2, rim = 3, radius = 16 },
		lg = { outline = 3, lip = 3, rim = 3, radius = 20 },
		xl = { outline = 4, lip = 4, rim = 3, radius = 23 },
	},
	card = { outline = 2, rim = 2, radius = 15, outlineNeutral = hex("#000000") },
	neutralOutline = hex("#000000"),
	text = {
		stroke = hex("#000000"),
		titleStroke = hex("#000000"),
		width = 3, -- labels from TextSize `bigFrom` up get at least this (game 4: 3 px on HUD labels)
		bigFrom = 22,
		smallWidth = 2,
		-- grows with big text (~0.08 x TextSize: 3 px at TextSize 22-40, 5 at 64 on a 1080p
		-- screen); strokes keep their screen px when the HUD scales down (strokeKeep)
		ratio = 0.08,
		drop = 2,
		dropRatio = 0.06,
	},
	minStroke = 2, -- screen px: no outline or text stroke renders thinner, at any UI scale
	-- strokes (outlines, rims, text strokes) don't shrink below their 1080 width when the UI scales
	-- down: game 4's are fixed pixels (the same 3 px in a 1000 px and a 890 px tall window)
	strokeKeep = 1,
	strokeKeepTouch = 0.75, -- (touch: a phone's ~0.5 scale would make 3 px strokes heavy on small labels)
	studs = { image = "studToy", tile = 24, bodyTile = 28, onColor = 0.86, onWhite = 0.9, coarseTile = 34 },
	sheen = false, -- no static diagonal bands
	shineAll = true, -- shine sweep on every pressable (staggered, rare)
	hoverScale = 1.06,
	cardHoverScale = 1.06,
	labelScale = 1, -- button label TextSize multiplier (Toy cap ~37% of the button height)
	selectedOutline = hex("#FFFFFF"),
	window = {
		style = "studded",
		body = hex("#FFFFFF"),
		bodyTransparency = 0,
		bodyOutline = hex("#000000"),
		bodyOutlineWidth = 3,
		bodyLip = 2,
		bodyRim = hex("#CACACA"),
		bodyRimWidth = 3,
		bodyRadius = 15,
		inset = hex("#A6A6A6"),
		header = {
			height = 93,
			radius = 19,
			outline = hex("#000000"),
			outlineWidth = 3,
			rimWidth = 3,
			lip = 0,
			overhang = 15, -- header sticks out past the body on both sides
			iconScale = 0.8,
			iconInside = true,
			iconRotation = -12,
			titleSize = 43,
			titleStroke = hex("#000000"),
		},
		close = Vector2.new(60, 65),
		padding = 18,
		ink = "light", -- content on the body is drawn for a light surface
	},
	track = {
		top = hex("#F7F7F7"),
		mid = hex("#D8D8D8"),
		bottom = hex("#BDBDBD"),
		rim = hex("#D3D3D3"),
		outline = hex("#000000"),
	},
	tooltip = {
		fill = hex("#000000"),
		fillTransparency = 0.1,
		ring = hex("#FFFFFF"),
		ringWidth = 3,
		outline = hex("#191919"),
		radius = 10,
	},
	scroll = { thickness = 8, color = hex("#7F7F7F"), transparency = 0.2 },
}

Theme.presets.Glass = {
	name = "Glass",
	recipe = "glass",
	accents = {
		cell = { variant = hex("#3B4150") }, -- the blue-grey Glass cell
		closeStroke = hex("#0F1133"),
	},
	font = "rbxasset://fonts/families/Montserrat.json",
	fontWeight = "Heavy",
	metrics = {
		xs = { outline = 3, lip = 3, rim = 2, radius = 4 },
		sm = { outline = 3, lip = 4, rim = 3, radius = 5 },
		md = { outline = 4, lip = 5, rim = 4, radius = 6 },
		lg = { outline = 5, lip = 6, rim = 4, radius = 7 },
		xl = { outline = 5, lip = 7, rim = 4, radius = 8 },
	},
	card = { outline = 5, rim = 3, radius = 6, outlineNeutral = hex("#0C0C10") },
	neutralOutline = hex("#16181C"),
	minStroke = 2, -- screen px floor for outlines and text strokes
	strokeKeep = 1,
	strokeKeepTouch = 0.75,
	text = {
		stroke = hex("#121212"),
		titleStroke = hex("#0F1133"),
		width = nil,
		smallWidth = 2,
		ratio = 0.077, -- 0.11 x cap height, cap ~ 0.7 x TextSize
		drop = nil,
		dropRatio = 0.063, -- 0.09 x cap height
	},
	studs = { image = "studGlass", tile = 20, bodyTile = 20, onColor = 0.84, onWhite = 0.9, coarseTile = 43 },
	sheen = true, -- static diagonal sheen bands on slabs
	shineAll = false, -- sweep only on CTA / premium
	hoverScale = 1.10,
	cardHoverScale = 1.12,
	labelScale = 1.2, -- game 3 labels are bigger: cap ~45% of the button height
	selectedOutline = hex("#FFFFFF"),
	window = {
		style = "glass",
		body = hex("#000000"),
		bodyTransparency = 0.56,
		bodyOutline = hex("#16181C"),
		bodyOutlineWidth = 5,
		bodyLip = 0,
		bodyRim = hex("#FFFFFF"),
		bodyRimTransparency = 0.5,
		bodyRimWidth = 4,
		bodyRadius = 4,
		inset = hex("#000000"),
		insetTransparency = 0.5,
		header = {
			height = 104,
			radius = 4,
			outline = hex("#16181C"),
			outlineWidth = 5,
			rimWidth = 4,
			lip = 7,
			overhang = 0,
			iconScale = 1.3,
			iconInside = false, -- overhangs the top-left corner
			iconRotation = -10,
			titleSize = 56,
			titleStroke = hex("#0F1133"),
		},
		close = Vector2.new(72, 72),
		padding = 22,
		ink = "dark",
	},
	track = {
		top = hex("#3A3A44"),
		mid = hex("#2A2A33"),
		bottom = hex("#1C1C22"),
		rim = hex("#6B6B75"),
		outline = hex("#16181C"),
	},
	tooltip = {
		fill = hex("#000000"),
		fillTransparency = 0.1,
		ring = hex("#FFFFFF"),
		ringWidth = 2,
		outline = hex("#191919"),
		radius = 6,
	},
	scroll = { thickness = 6, color = hex("#FFFFFF"), transparency = 0.5 },
}

-- Worn: the Glass family (dark plates, small radii, the header icon over the corner, dark-ink
-- branches in components) with a matte bevel, a texture in place of studs, no sheen, no shine
-- but on the CTA, Oswald Bold type and a muted palette. For serious or eerie games
-- (docs/STYLE.md 12). A game restyles it through GameTheme overrides like any preset.
Theme.presets.Worn = deepMergeEarly(Theme.presets.Glass, {
	name = "Worn",
	recipe = "glass",
	bevel = "worn",
	font = "rbxasset://fonts/families/Oswald.json",
	fontWeight = "Bold",
	metrics = {
		xs = { outline = 3, lip = 3, rim = 2, radius = 3 },
		sm = { outline = 3, lip = 4, rim = 2, radius = 4 },
		md = { outline = 4, lip = 4, rim = 3, radius = 4 },
		lg = { outline = 4, lip = 5, rim = 3, radius = 5 },
		xl = { outline = 5, lip = 6, rim = 3, radius = 6 },
	},
	card = { outline = 4, rim = 2, radius = 4, outlineNeutral = hex("#0B0A09") },
	neutralOutline = hex("#0E0D0B"),
	text = { stroke = hex("#141210"), titleStroke = hex("#141210") },
	-- studs off; a grain tile in their place (Assets.grain; a game swaps in rust, scanlines, paper)
	studs = { image = "none" },
	texture = { image = "grain", tile = 128, transparency = 0.8 },
	sheen = false,
	shineAll = false,
	hoverScale = 1.05,
	cardHoverScale = 1.06,
	selectedOutline = hex("#EDE3D1"),
	window = {
		body = hex("#23221F"),
		bodyTransparency = 0.08,
		bodyOutline = hex("#0E0D0B"),
		bodyOutlineWidth = 4,
		bodyRim = hex("#6A6458"),
		bodyRimTransparency = 0.6,
		bodyRimWidth = 3,
		bodyRadius = 4,
		inset = hex("#000000"),
		insetTransparency = 0.55,
		header = {
			radius = 4,
			outline = hex("#0E0D0B"),
			outlineWidth = 4,
			rimWidth = 3,
			lip = 5,
			titleStroke = hex("#141210"),
			shine = false, -- no sweep across a matte header
		},
	},
	track = {
		top = hex("#2C2A27"),
		mid = hex("#24221F"),
		bottom = hex("#1B1A18"),
		rim = hex("#4A463F"),
		outline = hex("#0E0D0B"),
	},
	tooltip = {
		fill = hex("#15130F"),
		fillTransparency = 0.08,
		ring = hex("#6A6458"),
		ringWidth = 2,
		outline = hex("#0E0D0B"),
		radius = 4,
	},
	scroll = { color = hex("#8A8273"), transparency = 0.4 },
	-- a muted palette: the same meanings at low saturation (Theme.build merges it under the
	-- game's overrides). Every role and hue still has its own hue.
	palette = {
		baseColors = {
			success = hex("#5E9A4A"),
			cta = hex("#D99A38"), -- amber: the one warm call to action
			danger = hex("#B0413A"),
			close = hex("#A8443F"),
			info = hex("#4F7FA0"),
			currency = hex("#C99A3E"),
			premium = hex("#8A5AA6"),
			gift = hex("#3F9C91"),
			neutral = hex("#8A8780"),
			dark = hex("#3C3D42"),
		},
		hues = {
			red = hex("#A8433A"),
			pink = hex("#A8506A"),
			orange = hex("#B8683A"),
			gold = hex("#C29A44"),
			lime = hex("#8A9E44"),
			green = hex("#5A8E4A"),
			aqua = hex("#3F9A90"),
			cyan = hex("#4A8CA6"),
			blue = hex("#4D6E9C"),
			purple = hex("#74589A"),
			magenta = hex("#93578F"),
			grey = hex("#7A7873"),
		},
		rarity = {
			Common = { base = hex("#8E939A") },
			Uncommon = { base = hex("#6E9A4E") },
			Rare = { base = hex("#4F80A8") },
			Epic = { base = hex("#8460A8") },
			Legendary = { base = hex("#C9963A") },
			Mythic = { base = hex("#A8475A") },
		},
		textStyles = {
			white = { stops = { hex("#EEE8DC") } }, -- bone, not pure white
			gold = { stops = { hex("#F2CC78"), hex("#D99A3C") }, stroke = hex("#1E1004") },
			lime = { stops = { hex("#D2DC86"), hex("#A6B44E") }, stroke = hex("#141A04") },
			cash = { stops = { hex("#B4D88A"), hex("#86B45A") }, stroke = hex("#0C1A04") },
			hype = { stops = { hex("#E07A66"), hex("#B8452F") }, stroke = hex("#1A0804") },
			error = { stops = { hex("#E0705A") }, stroke = hex("#2A0A06") },
			warning = { stops = { hex("#E0A040") }, stroke = hex("#140A00") },
			success = { stops = { hex("#9CC878") }, stroke = hex("#0C1A04") },
		},
	},
	accents = {
		chevron = { top = hex("#E9E1D0"), bottom = hex("#B5A88E"), outline = hex("#15120E") },
		price = {
			limeIcon = hex("#C2CC6E"),
			cashIcon = hex("#9CC870"),
			old = hex("#BDB6A8"),
			discount = hex("#B8452F"),
			discountStroke = hex("#1E0905"),
		},
		cell = { variant = hex("#3A3732") },
		claimed = { top = hex("#22342F"), bottom = hex("#0F1B19") },
		toastSuccessStroke = hex("#1F3A12"),
		closeStroke = hex("#1E0B07"),
		badge = { stamp = hex("#B8452F"), stampFill = hex("#160805") },
		slash = { fill = hex("#B8452F"), outline = hex("#1E0705") },
		knob = hex("#D9D2C3"),
	},
})

Theme.defaultPreset = "Toy"

--------------------------------------------------------------------------------
-- Resolution
--------------------------------------------------------------------------------

export type Slab = {
	key: string,
	base: Color3,
	outline: Color3,
	lip: Color3,
	rimTop: Color3,
	rimBottom: Color3,
	rimTransparency: number,
	fill: ColorSequence,
	fillRotation: number,
	textStroke: Color3,
	rainbow: boolean,
	disabled: boolean,
	rimTopOnly: boolean?, -- (worn bevel) the rim lights the top edge only
}

local deepMerge = deepMergeEarly
Theme.deepMerge = deepMerge

-- Resolve a variant (role name, hue name, rarity name or Color3) to a base colour.
function Theme.baseOf(theme: any, variant: any): Color3?
	if typeof(variant) == "Color3" then
		return variant
	end
	if type(variant) ~= "string" then
		return nil
	end
	local c = theme.baseColors[variant] or theme.hues[variant]
	if c then
		return c
	end
	local r = theme.rarity[variant]
	return r and r.base or nil
end

local function makeSlab(theme: any, variant: any, disabled: boolean): Slab
	local preset = theme.preset
	local key = (if typeof(variant) == "Color3" then variant:ToHex() else tostring(variant))
		.. (if disabled then ":disabled" else "")

	if variant == "rainbow" then
		local outline = hex("#1E0000")
		return {
			key = key,
			base = hex("#FFAF00"),
			outline = outline,
			lip = if preset.recipe == "glass" then hex("#3A0020") else outline,
			rimTop = hex("#FFFFFF"),
			rimBottom = hex("#FFFFFF"),
			rimTransparency = 0.55,
			fill = if disabled
				then (function()
					local list = {}
					for i, h in Color.RAINBOW do
						list[i] = Color.disabled(Color3.fromHex(h))
					end
					return Color.sequenceOf(list)
				end)()
				else Color.sequence(Color.RAINBOW, true),
			fillRotation = 0,
			textStroke = hex("#000000"),
			rainbow = true,
			disabled = disabled,
		}
	end

	local base = Theme.baseOf(theme, variant) or theme.baseColors.neutral
	-- disabled: derive the normal slab, then darken EVERY shade (rim and outline included)
	local D = if disabled
		then Color.disabled
		else function(c: Color3): Color3
			return c
		end

	-- the bevel is chosen apart from the recipe, so any preset can be matte
	if preset.bevel == "worn" then
		local w = Color.deriveWorn(base)
		return {
			key = key,
			base = D(base),
			outline = D(w.outline),
			lip = D(w.lip),
			rimTop = D(w.rim),
			rimBottom = D(w.rim),
			rimTransparency = Color.K.wornRimTransparency,
			rimTopOnly = true,
			fill = Color.sequenceOf({ D(w.top), D(w.bottom) }),
			fillRotation = 90,
			textStroke = preset.text.stroke,
			rainbow = false,
			disabled = disabled,
			tint = D(w.tint),
		} :: any
	end

	if preset.recipe == "glass" then
		local g = Color.deriveGlass(base)
		return {
			key = key,
			base = D(base),
			outline = g.outline,
			lip = D(g.lip),
			rimTop = D(g.hlTop),
			rimBottom = D(g.hlBottom),
			rimTransparency = 0,
			fill = Color.sequenceOf({ D(g.top), D(g.bottom) }),
			fillRotation = 90,
			textStroke = preset.text.stroke,
			rainbow = false,
			disabled = disabled,
			tint = D(g.outlineTint),
		} :: any
	end

	local t = Color.deriveToy(base)
	return {
		key = key,
		base = D(base),
		outline = D(t.outline),
		lip = D(t.lip),
		rimTop = D(t.rim),
		rimBottom = D(t.rim),
		rimTransparency = 0,
		fill = Color.sequenceOf({ D(t.top), D(t.mid), D(t.bottom) }),
		fillRotation = 90,
		textStroke = preset.text.stroke,
		rainbow = false,
		disabled = disabled,
		tint = D(t.outline),
	} :: any
end

--[[
	Theme.build(presetName?, overrides?) -> resolved theme table.
	overrides may contain: preset fields (deep-merged into the preset), baseColors, hues,
	rarity, textStyles, space, textSize, layout, motion, accents, icons.
	Colours resolve in three layers: the shared tokens, then the preset's own `palette`
	(baseColors / hues / rarity / textStyles) and `accents`, then the game's overrides.
]]
function Theme.build(presetName: string?, overrides: any?): any
	overrides = overrides or {}
	local name = presetName or Theme.defaultPreset
	local preset = Theme.presets[name]
	assert(preset, "StudKit: unknown theme preset " .. tostring(name))
	preset = deepMerge(preset, overrides.preset or {})
	local palette = preset.palette or {}
	local function layered(shared: any, key: string): any
		return deepMerge(deepMerge(shared, palette[key] or {}), overrides[key] or {})
	end

	local theme: any = {
		name = name,
		preset = preset,
		baseColors = layered(Theme.baseColors, "baseColors"),
		hues = layered(Theme.hues, "hues"),
		rarity = layered(Theme.rarity, "rarity"),
		rarityOrder = Theme.rarityOrder,
		textStyles = layered(Theme.textStyles, "textStyles"),
		-- the accent colours components draw (Theme.accents < preset.accents < overrides.accents)
		accents = deepMerge(deepMerge(Theme.accents, preset.accents or {}), overrides.accents or {}),
		-- icon swaps: key -> id / element, looked up by Primitives/Icon before Assets and Icons
		icons = deepMerge(preset.icons or {}, overrides.icons or {}),
		space = deepMerge(Theme.space, overrides.space or {}),
		textSize = deepMerge(Theme.textSize, overrides.textSize or {}),
		z = deepMerge(Theme.z, overrides.z or {}),
		layout = deepMerge(Theme.layout, overrides.layout or {}),
		motion = deepMerge(Theme.motion, overrides.motion or {}),
		_slabs = {},
	}

	-- theme:slab(variant, disabled?) -> Slab (cached)
	function theme.slab(self: any, variant: any, disabled: boolean?): Slab
		local key = (if typeof(variant) == "Color3" then variant:ToHex() else tostring(variant))
			.. (if disabled then ":disabled" else "")
		local cached = self._slabs[key]
		if cached then
			return cached
		end
		local s = makeSlab(self, variant, disabled == true)
		self._slabs[key] = s
		return s
	end

	function theme.metrics(self: any, size: string?): Metrics
		return self.preset.metrics[size or "md"] or self.preset.metrics.md
	end

	-- Text stroke width and drop for a TextSize, following the preset's rule.
	function theme.textStroke(self: any, textSize: number): (number, number)
		local t = self.preset.text
		local width, drop
		if t.ratio then
			local floor = if t.bigFrom and textSize >= t.bigFrom then t.width else t.smallWidth
			width = math.max(floor, math.floor(textSize * t.ratio + 0.5))
		else
			width = if textSize < 28 then t.smallWidth else t.width
		end
		if t.dropRatio then
			drop = math.max(2, math.floor(textSize * t.dropRatio + 0.5))
		else
			drop = t.drop
		end
		return width, drop
	end

	-- Rarity info: base, slab, stripe pair, text style.
	function theme.rarityInfo(self: any, name: string): any
		local r = self.rarity[name] or self.rarity.Common
		local light, dark = Color.stripes(r.base)
		return {
			name = name,
			base = r.base,
			special = r.special,
			slab = self:slab(r.base),
			stripeLight = light,
			stripeDark = dark,
			rank = table.find(self.rarityOrder, name) or 1,
		}
	end

	function theme.font(self: any): Font
		return Font.new(self.preset.font, (Enum.FontWeight :: any)[self.preset.fontWeight])
	end

	return theme
end

return Theme
