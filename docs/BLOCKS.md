# StudKit blocks: whole screens, ready-made

A **component** is one widget (a `Button`, a `Window`, a `ListRow`). A **block** is a whole screen
built from those components: a settings window, the HUD frame. It works like shadcn/ui's blocks.
You copy a block into the game with `lune run add`, it draws at once on dummy data, and the game
fills it in through **one data table**. From then on the game owns its copy.

The aim: the next game needs almost no UI prompts. An agent adds the block, sees it run with
Foo / Bar / Baz, and swaps the dummies for the game's own table. The layout, the phone fit and
the style rules are already in the block, and `lune run check` tests them.

| Block | What it draws | Replaces |
|---|---|---|
| `SettingsMenu` | a Settings window: one full-width row per setting, each in its own colour, with a big icon, a bold title, a one-line subtitle and an ON / OFF slide switch (or a segmented choice, or a button) | hand-built settings lists (MENUS 1.23, M15) |
| `HudShell` | the default HUD frame: the currency counters top left, the core nav grid on the left, and the top-right row (labelled live-ops icons with a red "!", then square icon toggles, then the gear) | hand-placed HUD corners and nav grids (STYLE 5, MENUS 1.22) |

The gallery has one page per block (`Page = "Settings"` / `"HudShell"`, the Blocks group of the
second chrome row), drawn on the dummy data.

## 1. The contract

- **A block module is a table; its component is `.Block`.** React-lua only takes a function as a
  function component, and the block's helpers live on the same table. Always draw
  `e(<Block>.Block, props)`, never `e(<Block>, props)`.
- **One data table per slot.** Each slot of the screen (the rows of a settings window; the
  counters, nav, live-ops, toggles and gear of the HUD) is one plain table of entries. An entry
  has an `id` (a stable React key) and the props of the component it becomes.
- **nil = the dummy, false = empty.** A slot you leave nil draws the block's `DUMMY` data
  (Foo / Bar / Baz), so a block mounted with no props at all still runs. `false` draws nothing.
  An entry with `hidden = true` is left out (a trailer shot, a feature that isn't unlocked).
- **Dummy state is local.** A dummy toggle flips in the block's own state, so the demo works. A
  game's own entries are controlled: the block shows `on` / `value` and calls `onChange`; the
  game saves the setting and passes the new value back.
- **Pure geometry.** Every block has a pure `layout(...)` that returns its rects in design px.
  The checks test it at every device size; a game reads it to place its own widgets beside the
  block (toasts under the HUD row, a pill beside the nav).
- **Kit rules hold.** Colours by meaning, no hotkeys on side menus or HUD corner buttons
  (MENUS 1.20), the phone floors (text >= 11 screen px, taps >= 36 screen px), nothing on the
  touch zones, nothing flush with an edge.

### 1.1 SettingsMenu

```lua
local SettingsMenu = require(StudKit.Blocks.SettingsMenu)

e(SettingsMenu.Block, {
	title = "Settings", icon = "settings", headerVariant = "cyan",
	visible = open, onClose = close,
	size = "M",                     -- a class (default "M") or a Vector2
	rows = {
		{ id = "music", icon = "music", title = "Music", sub = "The background tracks",
		  on = musicOn, onChange = setMusic },                         -- kind "toggle" (default)
		{ id = "sfx", icon = "sfx", title = "Sound effects", sub = "Hits, pickups, buttons",
		  hue = "blue", on = sfxOn, onChange = setSfx },
		{ id = "quality", kind = "choice", icon = "star", title = "Quality", sub = "Lower is faster",
		  options = { { id = "low", label = "Low" }, { id = "high", label = "High" } },  -- or { "Low", "High" }
		  value = quality, onChange = setQuality },
		{ id = "reset", kind = "action", icon = "lock", title = "Reset tutorial", sub = "Show the hints again",
		  action = { text = "Reset", variant = "danger", onActivated = reset } },
	},
})
```

- **Row:** `id`, `icon`, `title`, `sub` (one line), `hue` (optional), `kind`, `disabled`, `busy`.
  - `kind = "toggle"` (the default): `on`, `onChange(on)`. The switch on the right is the kit's
    `Toggle`: a green track with "ON", or grey with "OFF".
  - `kind = "choice"`: `options` (`{ id, label }` tables or plain strings), `value`,
    `onChange(id)`: a segmented control.
  - `kind = "action"`: `action = { text, variant? ("info"), icon?, onActivated }`: a button.
- **Colour:** a row without `hue` takes the next one of `SettingsMenu.PALETTE` (purple, blue,
  orange, gold, green, pink, cyan, magenta), cycling and never repeating the row above or an
  explicit hue below: `SettingsMenu.hueFor(i, row, prev?, nextHue?)` / `SettingsMenu.hues(rows)`.
  A control whose colour would vanish on its row (a green ON on a green row, a blue info button
  on a blue row) sits on a dark well (`SettingsMenu.needsWell`).
- **Wide controls:** a control takes at most 55% of the row (`CTRL_SHARE`), the title keeps at
  least `TEXT_MIN`. A choice that doesn't fit drops its check icon, then shrinks its labels (never
  under 70% or the phone text floor), then moves to its own line under the text (that row grows).
- **Window props:** `title`, `icon`, `headerVariant`, `size`, `visible`, `onClose`, `Position`,
  `AnchorPoint`, `ZIndex`.
- **Exports:** `PALETTE`, `DUMMY` (Foo "Fizzes the foo" and Bar toggles, Baz a Low | High
  choice), `hueFor`, `hues`, `keyOf`, `metrics(sc)`, `layout(sc, theme, rows or n, size?)` -> `{ size,
  rowH, rowW, gap, pad, scroll, visibleRows, main, metrics, hues, plans, heights }`.
- **Fit:** desktop: the M width, as tall as the rows need up to the L height (5 rows without
  scrolling). Galaxy A06: 3 rows fit, 4 or more scroll. The switch is 150 x 64 on desktop and
  176 x 75 on the A06 (the 36 px tap floor).

### 1.2 HudShell

```lua
local HudShell = require(StudKit.Blocks.HudShell)

e(HudShell.Block, {
	counters = { { id = "coins", icon = "coin", value = coins, style = "gold", onPlus = openShop } },
	nav = {                                      -- CORE menus only (MENUS 1.22)
		{ id = "shop", label = "Shop", icon = "shop", variant = "gold", badge = "!", onActivated = openShop },
		{ id = "pets", label = "Pets", icon = "pets", variant = "cyan", onActivated = openPets },
	},
	liveOps = {                                  -- the top-right row, first
		{ id = "daily", label = "Daily", icon = "daily", badge = dailyReady, onActivated = openDaily },
		{ id = "spin", label = "Spin!", icon = "spin", badge = spinReady, onActivated = openSpin },
	},
	toggles = {                                  -- then the square toggles
		{ id = "music", icon = "music", on = musicOn, tooltip = "Music", onActivated = toggleMusic },
	},
	gear = { onActivated = openSettings },       -- then the gear, last (false = none)
	hidden = { nav = windowOpen and touch, liveOps = trailerShot },
})
```

- **counters** `{ id, icon, value, style?, format?, prefix?, onPlus? }`: `CurrencyCounter`s top
  left, over the nav (STYLE's currency slot). On touch a counter with `onPlus` is one whole tap
  target (`wholeTap`).
- **nav** `{ id, label, icon, variant, badge?, onActivated }`: `HudButton`s in the left grid, 2
  columns. Desktop: up to 6 (2 x 3); with more, 5 and a "More" that pages through the rest.
  Touch: 2 x 2 (3 and "More" past 4). "More" carries a "!" when a hidden item has one.
  Neighbouring buttons never share a hue. Labels never touch (STYLE 5, "Nav labels never
  touch"): each button gets `labelOverhang = HudShell.labelOverhang(cells, i,
  HudShell.labelRoom(theme, w, sc))` (its drawn outline, `LABEL_SPACE` 4 px and a hovered neighbour fit in
  the gap; never under `LABEL_MIN` -0.2) and `labelFitMin = HudShell.labelFitMin(labelSize,
  scale)` (shrink to the 11 px screen floor, never under half).
- **liveOps** `{ id, label, icon, badge?, tooltip?, onActivated }`: bare, labelled `IconButton`s
  (no plate), 84 design px: Daily, Spin!, an event, free rewards. `badge = true` or `"!"` is the
  red "!" dot; a number shows the number.
- **toggles** `{ id, icon, on, label?, tooltip?, tooltipText?, onActivated }`: square
  `IconButton`s, 66 design px; `on = false` draws the icon slashed.
- **gear** `{ icon? ("settings"), tooltip? ("Settings"), onActivated }`: the rightmost square,
  66 px. It opens the game's `SettingsMenu`.
- **hidden** `{ nav, topRight, counters, liveOps }`: hide a slot (an open window on a phone, a
  trailer shot). Hidden live-ops close up: the toggles and the gear keep their places.
- **Exports:** `DUMMY`, `resolve(props)` (the data it draws: dummies filled in, hidden entries
  dropped), `layout(sc, theme, data)` -> `{ counters, countersAt ("column" | "bar" | "beside"),
  nav = { cells, rect, slots, perPage, pages }, liveOps, toggles, gear, row, rowInBar, tap, thumb,
  fits }`, `topRight(design, safe, scale, touch, nLive, nToggles, hasGear, opts?)` -> `{ gear,
  toggles, liveOps, row, inBar }`, `rects(layout)`, `fits(layout, sc)`, `sizes(scale, touch)`,
  `topbarLeft(sc)`, `badgeOf(badge)`, and the nav-label fit: `labelOverhang(cells, i, room?)`,
  `labelRoom(theme, w, sc?)` -> `{ hover, stroke }` (with `sc` the drawn stroke, `Scale.crisp`), `labelSize(w)`, `labelFitMin(labelSize, scale)`,
  `LABEL_OVERHANG` (0.36), `LABEL_MIN` (-0.2), `LABEL_SPACE` (4).
- **The top bar rule.** Roblox's top bar is the top 58 raw px of the screen. Roblox's own buttons
  sit at its left end only, up to `Provider.useScale().topbarLeft` (`HudShell.TOPBAR_LEFT_FALLBACK`
  = 260 raw px when it's unknown). The rest of the band is free, so the top-right row sits in the
  band, `layout.edge.top` (12) from the top, as long as its left end stays `TOPBAR_GAP` (24) right
  of Roblox's buttons. Otherwise it drops below the band, to `safe.top`. Counters stay below the
  band, except on a short phone (below).
- **Phone fit (checked at the Galaxy A06 706 x 339, iPhone 7, iPhone 14 and an iPad).** Every
  corner button is at least `MenuLayout.minTap(scale)` (75 design px on the A06: the gear and
  toggles grow from 66, the live-ops stay 84). The left column (counters + the 2 x 2 grid) must
  end `touchGap` above the thumbstick zone (`layout.thumbZone`). When it can't, the column moves
  up. When it still can't (the A06), the counters move into the band, stacked right of Roblox's
  buttons, or, if that meets the top-right row, beside the grid's top. Then the grid moves up. No
  two rects overlap, none touches an edge, none sits on the resting thumbstick or jump button.

## 2. Adopting a block in a game

1. From the StudKit repo: `lune run add SettingsMenu HudShell --into ../Game --dir src/shared/UI/StudKit`.
   It copies the blocks and their whole dependency closure (the components, primitives and core
   modules they draw with), exactly like components. `lune run add --list` lists the blocks in
   their own section.
2. Files the game already has are skipped. **Never `--force` over a kit file the game has edited
   without diffing first** (`diff -r` against the StudKit copy). Take the kit's version, then
   re-apply the game's change, or keep the game's file.
3. Mount the block with no data and look at it: it runs on Foo / Bar / Baz.
4. Replace the dummies one slot at a time with the game's table. Wire `onChange` / `onActivated`
   to the game's existing state and remotes: the block only draws.
5. Delete the hand-built screen it replaces, and move its checks to the block's data (rows
   render, live-ops in the top-right row, phone fit).

## 3. Adding a new block

1. `src/StudKit/Blocks/<Name>.luau`: a table module with `.Block` (the component), a `DUMMY`
   (Foo / Bar / Baz) used for every nil slot, and a pure `layout(...)` in design px. Build it only
   from kit components. It must stay game-agnostic (`lune run check` fails on a game's name).
2. `gallery/src/Pages/<Name>.luau`: the block on its dummy data; register it in
   `gallery/src/App.luau` (`PAGES` and `BLOCK_ORDER`).
3. `tools/lib/blockcases/<name>.luau`: `return function(C, ok) ... end` (the same `C` as
   `tools/lib/componentcases.luau`). Render it with no data and with real data, in both presets on
   desktop and phone (`C.case`), and test `layout()` at the phone sizes (the A06 first). The
   runner (`tools/lib/componentcheck.luau`) picks up every file in that folder.
4. Document its contract here, add a row to the table at the top, and add it to README.md and
   SKILL.md.
