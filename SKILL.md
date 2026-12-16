---
name: studkit
description: Build Roblox game UI with StudKit, a shadcn-style "stud look" React-lua kit (plastic bevel buttons, studded windows, rarity cards, HUD layout, and blocks - whole ready-made screens such as SettingsMenu and HudShell filled in from one data table). Use whenever you create or change any Roblox UI (menus, windows, HUD, shop, buttons, cards, toasts, tooltips) in a game that has, or should get, StudKit; also to add StudKit components to a game or to check UI against the style rules.
---

# StudKit

StudKit lives in its own repo (the folder that holds this file). Games get **copies** of the
components (shadcn-style), so each game owns and may edit its copies. The full rules are in
`docs/STYLE.md`, which is the source of truth. This file is the short form.

## When building any Roblox UI

### Blocks (start here for whole screens)

A **block** is a whole screen, ready-made (docs/BLOCKS.md): it runs on dummy data (Foo / Bar /
Baz) as soon as it is mounted, and the game fills it in through one data table per slot. Before
composing a screen by hand, check `lune run add --list` (the blocks section) and reach for a block:

| block | example |
|---|---|
| `Blocks/SettingsMenu` | `e(SettingsMenu.Block, { visible = open, onClose = close, rows = { { id = "music", icon = "music", title = "Music", sub = "The background tracks", on = music, onChange = setMusic }, { id = "q", kind = "choice", icon = "star", title = "Quality", sub = "Lower is faster", options = { "Low", "High" }, value = q, onChange = setQ }, { id = "r", kind = "action", icon = "lock", title = "Reset", sub = "Show the hints again", action = { text = "Reset", variant = "danger", onActivated = reset } } } })`. One coloured row per setting (hue cycles `SettingsMenu.PALETTE` unless `hue` is set): big icon, bold title, one-line `sub`, an ON / OFF switch. A06-fit, scrolls past 3 rows there. `rows = nil` = the dummy rows |
| `Blocks/HudShell` | `e(HudShell.Block, { counters = { { id, icon, value, onPlus } }, nav = { { id, label, icon, variant, badge, onActivated } }, liveOps = { { id = "daily", label = "Daily", icon = "daily", badge = ready, onActivated = f } }, toggles = { { id = "music", icon = "music", on = on, onActivated = f } }, gear = { onActivated = openSettings }, hidden = { nav, topRight, counters, liveOps } })`. Counters top left, the core nav grid (2 cols; touch 2 x 2 + More), the top-right row (live-ops, toggles, gear) in Roblox's top bar band right of Roblox's buttons. `HudShell.layout(sc, theme, HudShell.resolve(props))` gives every rect |

- A block module is a table: draw `e(<Block>.Block, props)`. A nil slot draws the dummy, `false`
  draws nothing, an entry with `hidden = true` is left out.
- Adopt: `lune run add SettingsMenu HudShell --into ../Game --dir src/shared/UI/StudKit`, mount it
  with no data, then swap the dummies for the game's tables. Never `--force` over kit files the
  game has edited without diffing first.
- Live-ops (Daily, Spin, events, free rewards) go in HudShell's `liveOps` (the top-right row),
  never in `nav` (docs/MENUS.md 1.22). Settings is a SettingsMenu (1.23).

### Components

1. **Use StudKit components only.** Never hand-build a button, window or card from raw Frames. If
   something is missing, compose it from `Primitives/Surface` + `Primitives/StrokedText` +
   `Primitives/Pressable`, or add a new kit component in the StudKit repo first. Then copy it in.
2. Wrap the UI tree in one `Provider` (theme + one UIScale, 1080 design canvas). Author every size
   in **design px at 1080 tall**.
3. Pick colours by **meaning**, never by taste. Pass a role name and the kit derives every shade.

| variant | meaning |
|---|---|
| `success` | buy with in-game currency, claim, equip, confirm, yes |
| `cta` | the ONE big action on screen |
| `premium` | Robux / premium |
| `currency` | in-game currency price, gold |
| `gift` | gift to a friend |
| `danger` | delete, unequip, no |
| `close` | close X only (use `CloseButton`) |
| `info` | secondary, navigation |
| `neutral` | locked, back |
| `dark` | tool buttons |
| `rainbow` | the single best value / top tier only |

You can also pass a hue (`red pink orange gold lime green aqua cyan blue purple magenta grey`) or any
`Color3`. Neighbouring nav buttons never share a hue.

## Rules (short form of docs/STYLE.md)

- Presets: **Toy** (default; white studded window, header overhangs the body by 15 px, tinted
  outlines, 3-stop gradients, radii 14-23), **Glass** (44% black window with a white-50% ring,
  near-black outlines, small radii 4-8, sheen bands, icon overhangs the top-left) and **Worn**
  (for serious or eerie games: the Glass family with a matte bevel, a grain texture instead of
  studs, a muted palette, Oswald Bold; `texture`, `frame` (9-slice rivets / tape), `accents` and
  `icons` restyle the rest; docs/STYLE.md 12, example `gallery/src/Themes/WornWasteland.luau`).
  Every component supports all three. Set the preset in `GameTheme.luau`.
- Put a lip only on pressables. Cards, bars and tiles are flat. Never use soft drop shadows.
- Text is white Montserrat Heavy with a dark stroke (Toy: 3 px from TextSize 22, 0.08 x TextSize above; strokes never thinner than at 1080 when the UI scales down) plus a small drop. Coloured text is a gradient
  style (`gold`, `lime`, `cash`, `hype`, `pink`, ...) and only carries meaning. Never put two sizes
  on sibling labels, and never shrink text below 70% (`fit = true`).
- Every widget gets one overhang: a header icon, a price `tag` on a corner, a tilted `Badge`, a
  `caption` across the bottom edge, or a `bigIcon` poking out of a button.
- Show a price as icon + number (`PriceChip` or `price = {...}`). Never type "R$".
- Disabled = the same colour darkened (`disabled = true`). Selected = white outline. Locked = lock
  icon + one line. Undiscovered = black silhouette + "???".
- A disabled buy button should still answer a click: `onDisabledActivated` (Pressable, Button,
  KeyTile, ActionBar and DetailPanel actions) runs on a click while disabled, so it can say why
  or offer the way out (e.g. prompt the cheapest currency pack that covers the price). Without
  it a disabled click only plays the error sound.
- Positive action on the right, negative on the left. Show value with tags (BEST!, OP!), not with
  bigger buttons. Rainbow only for the single best thing.
- Don't dim menus by default (the world stays visible). Don't use divider lines; use a stroked
  section label. Don't pin HUD to the screen edges.
- Layout: use the zones in `Theme.layout` (nav grid left at 53%, offers right at 43%, one CTA top
  centre, bar + quick-buy row bottom centre with equal widths, toasts at 13%). On touch: 2 x 2 +
  "More", at most 2 offers, empty bottom corners, keep clear of the thumbstick and jump zones.
- **No hotkeys on side menus**: the nav grid and the right squares get no key chips and
  no key bindings. Hotkeys belong to the open window's actions (docs/MENUS.md 1.20).
- **Live-ops live top right** (docs/MENUS.md 1.22): Daily, Spin, events and free rewards are
  labelled bare icons with a red "!" in the top-right row (before the toggles and the gear), never
  in the left nav; the nav is for core menus (shop, inventory, upgrades, pets). Use `HudShell`.
- **Settings is a `SettingsMenu`** (docs/MENUS.md 1.23): one coloured row per setting, icon +
  title + subtitle + switch.
- **On a phone nothing overlaps.** On touch, windows and their action rows stay clear of the
  thumbstick and jump zones (`Window` places itself with `MenuLayout.windowRect`; other bottom
  panels use `MenuLayout.clearOfZones`, card rows `MenuLayout.rowFit`); pills shrink, shorten or
  drop before they reach the buttons (`DetailPanel` measures itself). Pass `touchJump = false` to
  the Provider when the game hides the jump button.
- **Phone floors:** text >= 11 screen px, taps >= 36 screen px (`MenuLayout.minText(scale)` /
  `minTap(scale)` in design px). Grids take `MenuLayout.readableColumns`, `ItemCard` `minText`,
  a counter's "+" `wholeTap = true`, header tabs `MenuLayout.headerTabs`. Warm new visuals up once
  at spawn on a phone (`Core/WarmUp`).
- Motion and sound come from the kit. Don't add your own tweens to kit components. Set sound ids in
  `GameTheme.sounds`.
- **World text** (docs/STYLE.md 10): a landmark (a place you walk to) gets ONE `WorldSign` (framed
  glowing panel, icon left, white text with a navy stroke); an item on the floor gets `WorldText`
  floating over it in its own colour. Only the top tiers of a row get a gradient
  (`World.tier`), and only Robux / limited items the scrolling rainbow. Billboards are sized in
  studs, MaxDistance on every one (stations 110), `AlwaysOnTop` off, prices as icon + number.
  Call `WorldText.drive()` once per client (one shared driver: no loop per label).

## Component catalogue

```lua
local StudKit = ReplicatedStorage.Shared.UI.StudKit -- wherever the game keeps its copy
local React = require(StudKit.Packages).React
local Provider = require(StudKit.Core.Provider)
local e = React.createElement

-- root (once per ScreenGui; ScreenGui.ZIndexBehavior = Sibling, IgnoreGuiInset = true)
e(Provider.Provider, Provider.fromGameTheme(require(StudKit.GameTheme)), { App = e(App) })
```

| component | example |
|---|---|
| Blocks (docs/BLOCKS.md) | `Blocks/SettingsMenu`, `Blocks/HudShell`: whole screens, see "Blocks" above; draw `e(<Block>.Block, props)` |
| `Components/Button` | `e(Button, { text = "Equip", variant = "success", size = "md", onActivated = f })` sizes `sm md lg xl`. Slots: `icon`, `bigIcon = "star"` (+ `bigIconScale`, `glow = true` for HUD offers), `sideIcon` (overhangs the left edge, tilted: game 4's "MAX" pencil), `price = { amount = 45, currency = "robux", old = 99 }`, `tag = { price = 45 }` (move it with `Position` / `AnchorPoint`: offers hang it over the top-left corner) or `tag = { text = "BEST!", style = "best", rotation = 15 }`, `caption = { text = "KEEP LEVELS!" }`, `textSize`, `disabled`, `keyCode`, `animateRainbow`, `width` / `Size` |
| `Components/CloseButton` | `e(CloseButton, { onActivated = close })`. It sits inside window headers automatically; float it outside a composite's top-right corner otherwise |
| `Components/Window` | `e(Window, { title = "Rebirth", icon = "star", headerVariant = "pink", size = Vector2.new(780, 600), visible = open, onClose = close, galaxy = true, headerContent = {...} }, bodyChildren)` |
| `Components/HudButton` | `e(HudButton, { label = "Shop", icon = "coin", variant = "gold", badge = "!", size = 108 })` (no `keybind` / `keyCode` on a side-menu nav button: MENUS 1.20; `keybind` is for tool / mode buttons only; the icon, 80% of the button, may poke out of the top but is clipped at the sides and bottom; a heavy 3 px-stroke label sits inside the bottom of the face; `iconScale`, `iconLift`, `labelOverhang`, `labelFitMin`: HudShell passes both so nav labels never touch) |
| `Components/IconButton` | `e(IconButton, { icon = glyph, on = musicOn, tooltip = "Music", onActivated = toggle })` small square icon-only button (settings / HUD corner); as a toggle the icon carries the state (off = dimmed + red slash), optional `label` on the bottom edge, `size` (default 64); `bare = true` drops the slab (corner "Daily" / "Spin!" style), `badge` |
| `Components/ItemCard` | `e(ItemCard, { name = "Mini Drill", image = id, rarity = "Legendary", sub = "1 in 1,000", count = 2, state = "owned", background = "stripes", badge = { text = "OP!" } })` states `normal owned equipped locked undiscovered claimed` |
| `Components/Badge` | `e(Badge, { text = "OP!", style = "hype" })`, `{ kind = "dot", text = "!" }`, `{ kind = "pill", text = "NEW" }`, `{ kind = "pill", countdownTo = serverTime }` (ticks itself each second, gone at zero; `format`, `now`) |
| `Components/PriceChip` | `e(PriceChip, { amount = 1080, currency = "robux", style = "plain" })` styles `plain lime gold cash`, `old = 1599` |
| `Components/ProgressBar` | `e(ProgressBar, { current = 6, max = 10, variant = "currency", striped = true })` or `{ value = 0.4, leftLabel = "Level 69", rightLabel = "7,260/301.71K", label = false }` |
| `Components/Toast` / `ToastStack` | `local t = ToastStack.useToasts(); t.push({ kind = "info", text = "Saved!", icon = "check" })`, then `e(ToastStack.Stack, { toasts = t })` (`align = "right"`: top right, for owners who want toasts there; `maxWidth` = design px a toast may take: the band narrows and a long toast shrinks, `ToastStack.fitScale`; `maxHeight` with it: a taller kind shrinks too). Kinds `info success error levelUp` |
| `Components/CurrencyCounter` | `e(CurrencyCounter, { value = coins, icon = "coin", style = "gold", onPlus = openShop, height = 80 })` (rolls up on change; the "+" sits on the icon's corner, `plusBeside = true` puts it after the number; `wholeTap = true` makes the whole counter the tap target, for touch) |
| `Components/Tabs` | `e(Tabs, { items = { { id = "a", label = "Weapons", variant = "red" } }, selected = id, onSelect = set, vertical = false })` |
| `Components/Tooltip` | `e(Tooltip, { title = "Friend Bonus +0%", text = "...", visible = hovered, Position = ... })` or `stats = { { icon = "trophy", text = "+30", style = "cash" } }`. Position is relative to where you mount it, but it draws in the Provider's top layer (over every window; `layer = false` to opt out), so mount it anywhere, even in a header. Never parent a tooltip into an `AutomaticSize` row (it widens it) |
| `Components/Toggle` | `e(Toggle, { on = music, onChange = setMusic, label = "Music" })` |
| `Components/ScrollGrid` | `e(ScrollGrid, { items = cards, cell = Vector2.new(180, 210), gap = 16 })` themed scrollbar, cells pop in staggered; `list = true` stacks items of their own height (window bodies with sections); `direction = "x"` one sideways row |
| `Components/CompareRow` | `e(CompareRow, { label = "Strength per hit", icon = "star", before = "x2", after = "x3", tone = "pink", TextSize = 34 })` before -> after rows (rebirth, upgrades); `afterStyle = "error", arrowVariant = "danger"` when it gets worse |
| `Components/OddsRow` | `e(OddsRow, { entries = { { name = "Mole", rarity = "Common", chance = 70, image = art } } })` one rarity card per drop with its real chance; the rarest featured 1.33x + "OP!" |
| Menus (docs/MENUS.md: read it before building any menu) | `Window` takes `size = "S" "M" "L" "Wide" "Dialog" "Panel"`, `chips = { { icon = "paw", text = "3/3", onPlus = f, warn = full } }`, `line = "Rebirth resets your level!"`, `footer = e(ActionBar, {...})`, `empty = { icon, text, action }`, `frame = "panel"`, `overlay`. `StatChip` (= `HeaderChip`; on touch the whole chip is its "+"), `ActionBar` (`actions` with `reason`, `premium = { text, price, caption }`, `requirement = { current, max, icon, unit }`, `columns`), `SectionLabel`, `EmptyState`, `ComparePills` (`width`, `before/after = { title }`, `rows`, `ready`, `tierKey`, `maxed`, `wave`) + `Pill` + `Primitives/Chevron`, `ItemCell` (select-only cell), `MasterDetail` (`master, detail, footer`), `DetailPanel` (`title, card, actions` (each may carry `price`, `tag`, `keyCode`, `onDisabledActivated`), `destructive = { text, confirm }`), `Confirm`, `FeaturedCard` (the one hero: `stock`, `price`, `onGift`, `state = "soldOut"`), `ItemCard { layout = "shop", onGift, soon, requires, source }`, `ScrollGrid { sections = { { title, hero, items } }, empty }`, `KeyTile { letter = "E", label = "Open", keyCode }` (not `key`), `ClaimPopup { rewards, primary, premium, flyTo }`, `RewardCalendar { days, today, claimed, nextAt, size }` / `DayCard`, `SpinWheel { segments, target, spinKey }` + `BuyLadder { items, best, curveRadius }`, `ListRow`, `PlayerRow`, `Countdown { endsAt }` (server time), `TextField`, `Tabs { placement = "header" / "outside" }`, `Badge { kind = "source" / "stamp" }`, `ProgressBar { icon, unit }`, `Button { fitText = true }`. Geometry: `Core/MenuLayout` (`compare`, `gridColumns`, `fitCell`, `actionBarHeight`, `windowSize`, `windowRegions`; touch: `windowRect`, `clearOfZones`, `rowFit`, `detailFit`, `detailStack`, `pillText`; phone floors: `minText`, `minTap`, `readableColumns`, `nameFit`, `wrapText`, `headerTabs`, `titleMin`; `ListRow { wrap = true }`: `listRowFit`, `chipRows`, `chipWidth`). Final props: docs/MENUS.md 4.20; copyable compositions: `gallery/src/Pages/M*.luau` |
| `Components/HexMap` | `e(HexMap, { nodes = { { id, q, r } }, getLook = fn, renderContent = fn, selected = id, onSelect = set, gridRadius = 7, labels = {...}, blockers = { cardRef } })` pannable / zoomable skill-tree map of kit hex slabs (drag, wheel, pinch, exact taps and hover: pointer positions are used as given, never shifted by the topbar inset, and the screen scale is measured); slabs keep a gap (`fill`, default 0.94) and the hover pop never overlaps a neighbour; `apiRef` exposes `setView` / `nodeAt` / `centreOf` for tests |
| World (plain builders, not React: server or client; docs/STYLE.md 10) | `WorldSign.new({ parent, name, cframe, size = Vector2.new(30, 8), title, sub?, note?, icon = "trophy", icons = "both"?, variant = "gold", frame?, glow?, light?, ppu?, maxDistance? })` -> the board Part (its LookVector = where the face looks), `WorldSign.set(board, { title, sub, note })`. `WorldText.new({ parent = part, offset = Vector3, size = "station" / "feature" / "zone" / studs, top?, title, style?, strip?, flourish?, sub?, price = { amount, currency = "robux" / "trophy" / icon }?, priceAbove?, note?, lines?, width?, maxDistance?, alwaysOnTop?, minPx? })` -> BillboardGui; `WorldText.set(gui, "sub", "03:12")` or `(gui, "title", { text, style, visible })`; styles: `"white"`, a text style, a hue / rarity / `Color3`, `{ hot = color }`, `"rainbowAnimated"` (Robux only); `World.tier(i, n, { color, robux, best })`; `WorldText.drive()` once per client. `WorldPad.new({ parent, name, cframe, size, variant, rim?, tile? })` -> the pad Part (checker top, dark studded rim). `WorldBoard.build(part, { title, color, icon, valueStyle?, rows = 10, visible?, footer?, namePrefix?, ppu?, maxDistance?, face?, into? })` -> the leaderboard SurfaceGui (podium bars, docs/STYLE.md 11; `rows = 50, visible = 10` = a scrolling top 50, which must be mounted `into = PlayerGui` on a client so it takes wheel / touch input), `WorldBoard.fill(gui, { { name, value, avatar? } })`, `WorldBoard.row(gui, i)` (a bar, scrolling or not), `WorldBoard.setFooter(gui, text)`, `WorldBoard.headshot(userId)` (nil for made-up ids: the placeholder) |
| Primitives | `Surface` (bevel slab), `Panel` (translucent), `Inset` (stat box), `StrokedText`, `Pressable` (hover/press/sound/gamepad/keybind), `Icon` (key, id such as `Icons.gem`, or any element; `outline` rings a flat glyph; a key is looked up in `Core/Assets` before `Core/Icons`, and the shared keys coin, check, lock, gift, star, trophy, plus are the detailed icons: no flat images, the check enforces it), `ModelView` (a 3D model as art: `e(ModelView, { model = buildFn, key = "pet1", yaw = 35, spin = 30 })`, framed to its bounds; pass it as any `icon` / `image`), `Galaxy`, `Sunburst`, `Sparkles` (`transparency`: the least a sparkle reaches) |
| Core | `Theme` (tokens, presets, `theme:slab(variant)`), `Color` (derivation), `Motion` (tweens and hooks), `Sound`, `Scale`, `Format` (`short`, `commas`, `clock`, `percent`), `Hooks` (cheap HUD re-renders: `Hooks.useAttributes(player, { "Coins", "Badge" })` re-renders only when one of those names changes, never on every attribute; `Hooks.memo(component)` = React.memo with a shallow compare; `Hooks.same` for save slices. A component subscribes to the few values it draws, never the HUD root to every attribute or every save push: a whole-HUD re-render costs ~20 ms, and HP regen writes an attribute ~5x a second), `Assets`, `Icons` (45 full-colour cartoon icons, key -> id, also resolved by name in any `icon` slot (`icon = "gem"`), plus the menu aliases `paw bag calendar wheel clock flame speed crown medal`: `shop rebirth pets trophy coin gem gift star lock unlock check daily spin trails worlds titles inventory settings music sfx plus timer boost potion chest mail achievements leaderboard friends quests codes vip x2 magnet rocket compass skillTree workshop map heart fire snowflake egg key shield`; `e(Icon, { image = Icons.coin })`, any `icon` / `image` slot; see assets/README.md), `HudLayout` (the HUD map as rects: `HudLayout.compute(design, safe, theme.layout, scale, { touch, navCount, counters, sideCount })`), `Geometry` (camera framing, hex maths), `WarmUp` (client: draws new visuals once, nearly invisible, a second after spawning, so a phone never hitches on a first draw: `WarmUp.onSpawn(function() WarmUp.run({ { name, build = fn(at, folder) } }) end)`; `WarmUp.gui(element)` for kit compositions). HudLayout's `offerCount` / `rightSquares` give the right column (`right.offers`, `right.squares`; touch: `right.more`); `rightTopReserve` keeps room under the top-right row for a game's own widget (on a phone fewer offers fit: show the rest under More) |

Hooks: `Provider.useTheme()`, `Provider.useScale()` (`scale`, `touch`, `device`, `design`, `safe`, `zones` on touch, `topbarLeft`),
`Provider.useLayer()` (the top layer frame: portal popups there), `Provider.PressScaleContext`,
`Motion.useRollUp`, `Motion.usePulse`, `Motion.useShine`, `Motion.useLoop`, `Motion.useCycle`,
`Motion.usePopIn`.

Kit-wide slots that take your own formatting / art: `format` (a function) on `CurrencyCounter`,
`PriceChip`, `Button.price` and `ItemCard.price` (keep one number style per game); any `icon` /
`image` accepts a React element (a `ModelView`, a glyph). Sound hooks: `hover click open close
reward error toggle tick badge` (`badge` = a dot / pill badge appeared; `Badge.notifyKey`
replays it). `Toast.silent` when the game plays its own sound. Lay a HUD out with
`Core/HudLayout` and tag each cluster for anything that must avoid it. Roblox's own Robux icon
is `Assets.robux` (`rbxasset://textures/ui/common/robux@3x.png`, built into the client; in text,
`utf8.char(0xE002)`).

## Add the kit to a game

From the StudKit repo root:

```
lune run add --list                                            # components, then blocks
lune run add Button Window ItemCard --into ../MyGame          # -> ../MyGame/src/shared/UI/StudKit
lune run add SettingsMenu HudShell --into ../MyGame           # blocks: copied with their whole closure
lune run add all --into ../MyGame --dir src/shared/UI/StudKit --force   # update kit files
```

- Dependencies are resolved automatically, for blocks too (a block pulls every component it draws). `Packages.luau` and `GameTheme.luau` are game-owned: they
  are copied only when missing and are never overwritten.
- The game needs React-lua. In its `wally.toml`: `React = "jsdotlua/react@17.2.1"`,
  `ReactRoblox = "jsdotlua/react-roblox@17.2.1"`, then `wally install`. Edit
  `StudKit/Packages.luau` if the packages are not at `ReplicatedStorage.Packages`.
- Set `preset`, colour `overrides` and `sounds` in `GameTheme.luau`.

## Verify with screenshots (do this for every UI change)

1. In the StudKit repo, run `lune run check`. It must print `0 failed`.
2. Build the gallery place with `rojo build gallery.project.json -o build/gallery.rbxl`, then open it
   in its **own** Studio instance. Never use a game's published place.
3. For fast iteration without rebuilding, run `lune run tools/manifest` and serve the repo with
   `python -m http.server 8765 --bind 127.0.0.1`. Paste `tools/studio-sync.luau` into the Studio MCP
   `execute_luau` (Edit datamodel), then start Play.
4. Drive the gallery from `execute_luau` (Client) through `LocalPlayer` attributes: `Preset`
   (Toy / Glass / Worn / Wasteland = Worn + the example GameTheme), `Page` (Buttons / Windows / Cards / Feedback / Hud / More, the menu components
   Menus / Rows, one page per menu pattern M1 M2 M3 M4 M5 M6 M14, and one per block: Settings,
   HudShell), `Device` (desktop / tablet /
   phone), `Chrome` (false hides the control bar), `Zoom` with `FocusX` / `FocusY`, and `Reduced`.
5. Use `screen_capture` for each preset x page (and the phone HUD). Compare against the reference
   crops (private, `references/`) and the rules above. Iterate until it reads like the references.
   Save renders to `docs/gallery/`.
6. In a game, screenshot the real screen too: check the overhangs, that the text stays readable over
   textures, that touch layouts clear the thumbstick and jump zones, and that no element touches a
   screen edge.
