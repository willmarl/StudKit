# StudKit

[![CI](https://github.com/willmarl/StudKit/actions/workflows/ci.yml/badge.svg)](https://github.com/willmarl/StudKit/actions/workflows/ci.yml)

StudKit is a reusable "stud look" UI kit for Roblox games, built on React-lua. It works like
shadcn/ui: you copy the components, or whole ready-made screens (blocks), into your game, and from
then on the game owns them.

The kit draws chunky plastic bevel buttons with a lip, faint Lego studs, heavy white stroked text
with a drop, studded or glass windows with frame-breaking icons, rarity cards, a default HUD layout,
and motion: hover pop and tick, shine sweeps, a slow galaxy background, number roll-ups and toasts.

![Toy windows](docs/gallery/toy-windows.png)
![Glass windows](docs/gallery/glass-windows.png)

## Presets

| Toy (default) | Glass |
|---|---|
| White studded window bodies. The header overhangs the body. Outlines are a dark tint of the fill. 3-stop gradients, pale inner rim, radii 14-23. | 44% black window bodies with a white inner ring. Near-black outlines, small radii, diagonal sheen bands. The lip is the bottom colour x 0.565. |

Every shade comes from **one base colour per meaning** (green = buy/claim, purple = Robux, gold =
currency, aqua = gift, red = danger, blue = info, grey = neutral, rainbow = best). The formulas are
in [`docs/STYLE.md`](docs/STYLE.md), which is the source of truth for every rule and token.

A third preset, **Worn**, is for serious or eerie games: the Glass family with a matte bevel (no hue
shift, a lit top edge, dark low-saturation outlines), a grain texture in place of the studs, a
muted palette and Oswald Bold. Its slots (`texture`, a 9-slice `frame` for rivets or tape, the
component `accents`, `icons` swaps) work on any preset; see [docs/STYLE.md 12](docs/STYLE.md#12-worn-serious-or-eerie-games)
and the example GameTheme `gallery/src/Themes/WornWasteland.luau`.

## Components

`Button`, `CloseButton`, `Window`, `HudButton`, `IconButton`, `ItemCard`, `Badge`, `PriceChip`, `ProgressBar`,
`Toast` / `ToastStack`, `CurrencyCounter`, `Tabs`, `Tooltip`, `Toggle`, `ScrollGrid`, `CompareRow`,
`OddsRow` and `HexMap`, and the menu components from [`docs/MENUS.md`](docs/MENUS.md): `StatChip` /
`HeaderChip`, `ActionBar`, `SectionLabel`, `EmptyState`, `ComparePills`, `Pill`, `ItemCell`,
`MasterDetail`, `DetailPanel`, `Confirm`, `FeaturedCard`, `KeyTile`, `ClaimPopup`, `DayCard`,
`RewardCalendar`, `SpinWheel`, `BuyLadder`, `ListRow`, `PlayerRow`, `Countdown` and `TextField`. The world-space
builders `WorldSign` (a framed, glowing landmark sign), `WorldText` (floating station labels: tier colours,
hot gradients, the Robux-only scrolling rainbow, one shared client driver) `WorldPad` (a checker claim pad
with a studded rim) follow [docs/STYLE.md 10](docs/STYLE.md#10-world-text-signs-floating-labels-pads), and `WorldBoard` (a
leaderboard post: gold, silver and bronze bars, avatars, a value icon) follows [docs/STYLE.md 11](docs/STYLE.md#11-leaderboards-worldboard). They are built on the primitives `Surface` (the bevel stack), `Panel`,
`Inset`, `StrokedText`, `Pressable`, `Icon`, `ModelView` (a game's 3D model as item art), `Chevron`, `Galaxy`,
`Sunburst` and `Sparkles`, and on the core modules `Theme`, `Color`, `Motion`, `Sound`, `Scale`,
`Format`, `Hooks` (cheap HUD re-renders: per-attribute subscriptions, memo), `Assets`, `HudLayout` (the HUD map as rects), `MenuLayout` (menu geometry), `Geometry` and `Provider`. [`SKILL.md`](SKILL.md) has usage examples for each one.

## Blocks

A block is a whole screen built from the components, like shadcn's blocks: it runs on dummy data
(Foo / Bar / Baz) the moment it is mounted, and a game fills it in through one data table per slot.
The contract, the dummies and how a game adopts one are in [`docs/BLOCKS.md`](docs/BLOCKS.md).

| Block | What it draws |
|---|---|
| `SettingsMenu` | a Settings window: one coloured row per setting, a big icon, a bold title, a one-line subtitle and an ON / OFF slide switch (or a choice, or a button) |
| `HudShell` | the default HUD frame: counters top left, the core nav grid, and the top-right row (labelled live-ops icons with a red "!", square toggles, the gear) |

```lua
local SettingsMenu = require(StudKit.Blocks.SettingsMenu)
e(SettingsMenu.Block, { rows = { { id = "music", icon = "music", title = "Music", sub = "The background tracks", on = on, onChange = set } } })
local HudShell = require(StudKit.Blocks.HudShell)
e(HudShell.Block, {}) -- no data: the dummy HUD (Foo / Bar / Baz)
```

## Tooling

[Rokit](https://github.com/rojo-rbx/rokit) installs the pinned tools: rojo 7.7.1, lune 0.11.1,
wally 0.3.2 and stylua 2.0.2.

```
rokit install
wally install                                   # React-lua into Packages/ (git-ignored)
lune run check                                  # compile everything + unit tests (colour maths, scale, layouts, resolver)
                                                #   + renders every component in a React stand-in (both presets, desktop + phone)
lune run add --list                             # list components, then blocks
lune run add Button Window --into ../MyGame     # copy components + their dependencies into a game
lune run add SettingsMenu HudShell --into ../MyGame   # copy blocks (whole screens) the same way
rojo build gallery.project.json -o build/gallery.rbxl   # the gallery place
python -I tools/textures.py                     # regenerate the texture PNGs (needs Pillow + numpy)
python -I tools/thumbgen/research.py art/research --genre Tycoon --q factory   # what the niche's top vs bottom thumbnails do
python -I tools/thumbgen/gen_images.py job.json out/   # game thumbnails + icons via any Atlas Cloud image model
```

[`tools/thumbgen`](tools/thumbgen/README.md) makes a game's page art (16:9 thumbnails, 1:1 icons):
first a niche study (the genre's most- vs least-played thumbnails, from a free public library),
then prompt templates built from studies of top thumbnails, reference images with roles, any
image model with one Atlas Cloud key. `tools/icons` makes UI icons on a local ComfyUI (Flux).
`tools/analytics/analytics.py` pulls a game's Roblox analytics (Analytics Query API) into a
SQLite file in the game's repo and prints a per-day report with before/after numbers for each
release; the game supplies `analytics.json` (see the script's header).

CI ([`.github/workflows/ci.yml`](.github/workflows/ci.yml)) runs on every push and pull request, on
ubuntu-latest: `rokit install` (via `CompeyDev/setup-rokit`), `wally install`, `lune run check`, then
`rojo build` of `default.project.json` and `gallery.project.json`, so a broken project file fails too.
The Rokit tools and `Packages/` are cached (keyed on `rokit.toml` and `wally.lock`). The checks only use
repo-relative `/` paths and `.gitattributes` keeps every text file LF, so Windows and Linux see the same
bytes.

### Using it in a game

1. Add React-lua to the game's `wally.toml` (`jsdotlua/react@17.2.1`,
   `jsdotlua/react-roblox@17.2.1`) and run `wally install`.
2. From this repo, run `lune run add <Component|Block...> --into <gameRoot>`. Files land in
   `<gameRoot>/src/shared/UI/StudKit/` (change this with `--dir`). `Packages.luau` (where React lives)
   and `GameTheme.luau` (preset, colour overrides, sound ids, reduced motion) are copied once and
   never overwritten.
3. Mount one `Provider` per ScreenGui (`ZIndexBehavior = Sibling`, `IgnoreGuiInset = true`):

```lua
local StudKit = ReplicatedStorage.Shared.UI.StudKit
local React = require(StudKit.Packages).React
local Provider = require(StudKit.Core.Provider)
local Button = require(StudKit.Components.Button)
local e = React.createElement

e(Provider.Provider, Provider.fromGameTheme(require(StudKit.GameTheme)), {
	Buy = e(Button, { text = "Buy", variant = "success", price = { amount = 250, currency = "coin" } }),
})
```

Every size is in design px on a 1080-tall canvas. The provider adds one `UIScale` (viewport height /
1080, with a touch floor so tap targets stay at least 52 pt).

## Gallery

`gallery.project.json` builds a place that renders every component in every variant and state, for
both presets, with a device switcher (desktop 1920 x 1080, tablet 1180 x 820, phone 844 x 390). You
can drive it from the Studio MCP with player attributes (`Preset`, `Page`, `Device`, `Chrome`,
`Zoom`). Besides the component pages there is one page per menu pattern (M1 Compare, M2 Shop,
M3 Inventory, M4 Daily, M5 Odds panel, M6 Wheel, M14 Claim), composed from the kit with dummy data,
one page per block (**Settings**, **HudShell**) on its dummy data,
and a **World** page that builds a 3D scene (two signs, a row of tier labels, two pads, a zone name;
`WorldView` = front / pads / far / side moves the camera).
Menu renders are in [`docs/gallery/menus/`](docs/gallery/menus). `tools/manifest.luau` together with `tools/studio-sync.luau` hot-syncs the sources into an
open gallery place over a local HTTP server. Renders live in [`docs/gallery/`](docs/gallery).

## Layout

```
src/StudKit/        the kit (what gets copied)
  Core/             Theme, Color, Motion, Sound, Scale, Format, Assets, Provider, HudLayout, MenuLayout, Geometry, Icons, World
  Primitives/       Surface, Panel, Inset, StrokedText, Pressable, Icon, ModelView, Chevron, Galaxy, Sunburst, Sparkles
  Components/       the components
  Blocks/           the blocks: whole ready-made screens (SettingsMenu, HudShell; docs/BLOCKS.md)
  Packages.luau     game-owned: where React lives
  GameTheme.luau    game-owned: preset, overrides, sounds
gallery/            the gallery app (not shipped)
tools/              check, add, manifest, studio-sync, textures.py
assets/             texture PNGs (ids in src/StudKit/Core/Assets.luau)
docs/STYLE.md       the style guide
docs/MENUS.md       how menus are composed (principles, patterns, the menu components' API)
docs/BLOCKS.md      the blocks: the data-table contract, the dummies, adopting one in a game
docs/teardown/      measured teardowns of the reference screenshots
SKILL.md            Claude Code skill: how to build UI with StudKit
```

`references/` holds private crops of other games' UI. It is git-ignored and is never shipped.
