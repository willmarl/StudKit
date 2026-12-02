# HUD and settings: playtest fixes

Five rules that came from playtests, each with the game's code before and after. MENUS 1.20-1.23 and
STYLE don't 9 state the rules.

## No hotkeys on side menus (MENUS 1.20)

HarvestHex's hub had a left nav of four `HudButton`s, each with a key chip and a binding:

```lua
-- before
Barn = e(HudButton, { LayoutOrder = 1, label = "Barn", icon = "shop", variant = "red", keybind = "B", keyCode = Enum.KeyCode.B, onActivated = ... }),
Hats = e(HudButton, { LayoutOrder = 2, label = "Hats", icon = "star", variant = "purple", keybind = "H", keyCode = Enum.KeyCode.H, onActivated = ... }),
Pets = e(HudButton, { LayoutOrder = 3, label = "Pets", icon = "paw", variant = "cyan", keybind = "P", keyCode = Enum.KeyCode.P, onActivated = ... }),
-- U, because O is Roblox's camera zoom-out key: it zoomed instead
Shop = e(HudButton, { LayoutOrder = 4, label = "Shop", icon = "gem", variant = "gold", keybind = "U", keyCode = Enum.KeyCode.U, onActivated = ... }),

-- after
Barn = e(HudButton, { LayoutOrder = 1, label = "Barn", icon = "shop", variant = "red", onActivated = ... }),
Hats = e(HudButton, { LayoutOrder = 2, label = "Hats", icon = "star", variant = "purple", onActivated = ... }),
...
```

The chips cluttered the nav, the letters collided with Roblox's own keys (O zooms the camera), and the
same keys were already used by the match pad panel open next to it. Keys now live only on the open
window's own actions (`ActionBar`, `KeyTile`, a `Button`'s `keyCode`).

## A two-state setting inside a panel (MENUS 1.21)

The hub's match pad panel (the host picks the player count and PVP) first had one row:
`[-] 2 players [+] [T] PVP [toggle]`. Playtesters couldn't tell whether PVP was on, and read the `+` as
changing PVP. The rebuilt panel gives each setting its own labelled row, a segmented `Off | On` for
PVP, and a state chip everyone sees:

```lua
-- the line + a chip:  "1/2 players · 0:08"  [PVP OFF] (grey) / [PVP ON] (red), for everyone
--   a Players row:      Players ........................ [-] 2 [+]
--   a PVP row:          PVP ............................ [Off | On]
Pvp = e(Badge, { kind = "pill", text = chip, variant = if st.pvp then "danger" else "dark", notify = false }),
...
-- a labelled row: the label on the left, the controls grouped on the right
local function row(i: number, label: string, controls: any)
	return e(Inset, { ... }, {
		Label = e(StrokedText, { Text = label, TextSize = 36, TextXAlignment = Enum.TextXAlignment.Left, ... }),
		Controls = e("Frame", { ... }, controls),
	})
end
children.Pvp = row(2, "PVP", {
	Off = e(Button, { LayoutOrder = 1, text = "Off", icon = if st.pvp then nil else "check",
		variant = if st.pvp then "neutral" else "dark", selected = not st.pvp, onActivated = ... }),
	On = e(Button, { LayoutOrder = 2, text = "On", icon = if st.pvp then "check" else nil,
		variant = if st.pvp then "danger" else "neutral", selected = st.pvp, onActivated = ... }),
})
```

## Live-ops in the top-right row (MENUS 1.22)

The hub's left nav had grown to Barn, Hats, Pets, Shop, **Daily, Spin**, Unlocks. Playtest note:
Daily and Spin should not have their own buttons in the left menu; they belong top right, like the
reference HUD's corner.

```lua
-- before: in the nav grid
Daily = e(HudButton, { LayoutOrder = 5, label = "Daily", icon = "daily", variant = "green", badge = navBadge("daily"), onActivated = ... }),
Spin = e(HudButton, { LayoutOrder = 6, label = "Spin", icon = "spin", variant = "orange", badge = navBadge("spin"), onActivated = ... }),

-- after: bare, labelled IconButtons in the top-right row, left of the toggles and the gear
children.LiveDaily = e(IconButton, { icon = "daily", bare = true, label = "Daily", size = dailyRect.w,
	badge = liveBadge("daily"), Position = UDim2.fromOffset(dailyRect.x, dailyRect.y), onActivated = ... })
children.LiveSpin = e(IconButton, { icon = "spin", bare = true, label = "Spin", size = spinRect.w,
	badge = liveBadge("spin"), Position = UDim2.fromOffset(spinRect.x, spinRect.y), onActivated = ... })
```

Today the `HudShell` block draws this corner for you (its `liveOps` slot).

## Settings is a SettingsMenu (MENUS 1.23)

Settings started as label + `Off | On` rows (Music, Sound effects, a leaderboard opt-out). Playtest
note: make it prettier, like the reference game's Settings where every setting is a full-width row in
its own colour. The rows are now plain data, drawn by the `SettingsMenu` block:

```lua
SettingsRows.MUSIC = { id = "music", icon = "music", title = "Music", sub = "The background tracks", hue = "purple" }
SettingsRows.SFX = { id = "sfx", icon = "sfx", title = "Sound effects", sub = "Hits, pickups, buttons", hue = "blue" }
SettingsRows.SPENDERS = { id = "spenders", icon = "leaderboard", title = "Top Spenders board", sub = "Show me on it", hue = "gold" }

local function row(base, on: boolean, onChange: (boolean) -> (), busy: boolean?)
	local r = table.clone(base)
	r.kind = "toggle"
	r.on = on == true
	r.onChange = onChange
	r.busy = busy == true -- (a call in flight: the switch waits; SettingsMenu disables it)
	return r
end
```

Keeping the rows as data (no React) lets the game's checks load them in Lune, and lets two places (a
hub and a match) draw the same rows.

## A second close button on a full-screen window (STYLE don't 9)

DigPower's Tech Tree fills the screen. Its only close button was the corner X, far from where the eye
is, and players hunted for it. The fix puts a second `CloseButton` in the header row, beside the title
and its chips:

```lua
Title = e(Kit.StrokedText, { Text = "Tech Tree", TextSize = 46, AutomaticSize = Enum.AutomaticSize.XY, LayoutOrder = 1 }),
Ore = e(Common.K.StatChip, { icon = HudIcons.get("ore"), text = oreText, style = "ore", size = 60, tooltip = "Ore", LayoutOrder = 2 }),
Hexes = e(Common.K.StatChip, { icon = HudIcons.get("tree"), text = hexText, size = 60, tooltip = "Hexes you own", LayoutOrder = 3 }),
...
HeaderClose = e(Kit.CloseButton, {
	AnchorPoint = Vector2.new(1, 0.5),
	Position = UDim2.new(1, -PhoneFit.TECH_TOP_INSET, 0.5, 0),
	ZIndex = 5,
	onActivated = function() TechTreeUI.Close(true) end,
}),
```
