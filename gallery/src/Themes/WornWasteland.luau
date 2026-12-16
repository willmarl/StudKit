-- An example GameTheme.luau on the Worn preset (docs/STYLE.md 12): a muted wasteland palette.
-- Rust, ash grey, ochre and a dim oxide teal; bone-white condensed type (Oswald Bold, a font
-- Roblox ships); one warm amber call to action. Copy it over a game's StudKit/GameTheme.luau and
-- change the colours; the gallery shows it as the "Wasteland" preset button.
local hex = Color3.fromHex

return {
	preset = "Worn", -- the Glass family with a matte bevel, a texture in place of studs, no sheen
	overrides = {
		preset = {
			font = "rbxasset://fonts/families/Oswald.json",
			fontWeight = "Bold",
			-- the kit's grain, tinted rust (a game can put its own rust / scanline / paper id here)
			texture = { image = "grain", tile = 128, transparency = 0.74, color = hex("#C8956A") },
			-- the kit's rivet plate trim: 128 px image, corners 40 px; windows at 1, cards and
			-- nav buttons at 0.5 (`small`)
			frame = { image = "rivetFrame", slice = { 40, 40, 88, 88 }, scale = 1, small = 0.5 },
			metrics = { sm = { radius = 4 }, md = { radius = 4 }, lg = { radius = 5 }, xl = { radius = 5 } },
			selectedOutline = hex("#EDE3D1"),
			text = { stroke = hex("#120F0C"), titleStroke = hex("#120F0C") },
			window = {
				body = hex("#2B2925"),
				bodyTransparency = 0.06,
				bodyOutline = hex("#120F0C"),
				bodyRim = hex("#6E6658"),
				bodyRimTransparency = 0.55,
				header = { radius = 4, titleStroke = hex("#120F0C") },
			},
			track = {
				top = hex("#2A2622"),
				mid = hex("#221F1C"),
				bottom = hex("#1A1815"),
				rim = hex("#4A443C"),
				outline = hex("#120F0C"),
			},
			scroll = { color = hex("#8A7F70") },
		},
		baseColors = {
			success = hex("#6E9B4E"),
			cta = hex("#E39A35"), -- amber: the only warm, bright note
			premium = hex("#7E5A8E"),
			currency = hex("#C98F35"), -- ochre
			danger = hex("#A8432E"), -- rust red
			close = hex("#A6402F"),
			info = hex("#587A93"),
			neutral = hex("#77726A"), -- ash grey
			gift = hex("#4E9C93"), -- oxide teal
			dark = hex("#3A3833"),
		},
		hues = {
			purple = hex("#7D5A8C"),
			aqua = hex("#3E9C93"), -- dim oxide teal
			blue = hex("#4F6F8F"),
			green = hex("#6B8A47"),
			orange = hex("#B0632F"), -- rust
			gold = hex("#C89A3E"), -- ochre
			red = hex("#9E3F2E"),
			grey = hex("#6E6A62"), -- ash
		},
		textStyles = {
			white = { stops = { hex("#EDE3D1") }, stroke = hex("#120F0C") }, -- bone white
			gold = { stops = { hex("#F6CF7E"), hex("#E0A040") }, stroke = hex("#201004") },
		},
		accents = {
			chevron = { top = hex("#EDE3D1"), bottom = hex("#C9A77A"), outline = hex("#120F0C") },
			claimed = { top = hex("#25332F"), bottom = hex("#121C1A") }, -- oxide teal, dimmed
		},
		-- icons = { check = "rbxassetid://...", lock = "rbxassetid://..." }, -- the game's own glyphs
	},
}
