# StudKit style guide

This is the source of truth for the "stud look". The numbers here are the ones in
`src/StudKit/Core/Color.luau` and `src/StudKit/Core/Theme.luau`, and `lune run check` tests them.
If you change a number, change it in both places.

It is based on measured teardowns of two reference games (`docs/teardown/game4.md`,
`docs/teardown/game3.md`, `docs/teardown/layout-and-misc.md`). Those games are only references:
StudKit belongs to no game.

All sizes are **design px on a 1080 px tall canvas**. One `UIScale` (viewport height / 1080)
scales the whole UI (see [Scale](#scale-and-devices)).

---

## 1. Philosophy

1. **Toy plastic, not flat UI.** Every surface you can press is a little plastic brick. It has a
   darker outline, a pale inner rim, a gradient face, faint studs and a lip at the bottom. Depth comes
   from these layers, **never from soft drop shadows**.
2. **One base colour per meaning.** Each shade (gradient stops, outline, rim, lip) comes from one
   base colour through a fixed formula. Pick a base and you get a whole slab. You never hand-pick a
   shade.
3. **Colour is meaning.** Green means do it / buy with currency, purple means Robux, gold means
   in-game currency, aqua means gift, red means danger or close, grey means locked or neutral, and
   rainbow means the single best or top-tier thing. Use the same mapping on every screen.
4. **Break the frame.** Every polished widget has one overhang: a header icon over the corner, a
   price tag on a corner, a caption across the bottom edge, or a badge tilted over the top-right.
5. **Heavy white text.** Labels are white Montserrat Heavy with a dark stroke and a small drop of the
   same colour straight down. Coloured text is always a vertical gradient and only carries meaning.
6. **Faint texture, clean text.** Studs stay at 6-14% contrast and the sheen at 12-18% white. Text
   must always sit cleanly on top of them.
7. **Motion is a reward.** Hover scales up and plays a tick. Bevels shine now and then. Windows pop
   open. The galaxy background drifts slowly. All of it is short, staggered and optional (reduced
   motion).
8. **The world speaks the same language.** A landmark gets one framed, glowing sign; an item gets
   floating text in its own colour; the top tiers get a gradient and only Robux items the moving
   rainbow. World text shrinks with distance, hides behind walls and is cut by MaxDistance
   ([World text](#10-world-text-signs-floating-labels-pads)).

## 2. The presets

Toy and Glass below are the cheerful looks. **Worn** (the Glass family with a matte bevel, for
serious or eerie games) is in [section 12](#12-worn-serious-or-eerie-games).

| | **Toy** (default, game 4) | **Glass** (game 3) |
|---|---|---|
| Window body | white `#FFFFFF`, faint grey L-studs, black outline 3 + lip 2, grey rim `#CACACA` 3 | **black at 44%** (Transparency 0.56), near-black outline `#16181C` 5, **white-50% inner ring** 4 |
| Header | full-width bar **overhanging the body 15 px on both sides**, black outline, no lip, radius 19 | the same width as the body, slab with a 7 px lip, radius 4 |
| Header icon | inside, left, 0.8 x header height, tilted -12 deg | **overhangs the top-left corner**, 1.3 x header height, tilted -10 deg |
| Gradients | 3 stops (top / mid / bottom) | 2 stops (top / bottom) |
| Outline of slabs | a **dark tint of the fill** (value 0.25) | one neutral near-black `#16181C` (tinted variant for tabs/chips) |
| Inner rim | pale tint of the fill, the same on all sides | top ring = top stop + 50% white, bottom row = bottom stop + 50% white |
| Lip | outline colour, 2-4 px under the face | **bottom stop x 0.565**, 3-7 px, then the outline |
| Radii | 14 / 16 / 20 / 23 (window body 15, header 19) | 4-8 (inset panels 10) |
| Static sheen | none | 3 narrow diagonal white bands (leaning "/", 69 deg) |
| Shine sweep | every pressable (rare, staggered) | CTA / premium / rainbow only |
| Text stroke | 0.08 x TextSize (3 px at 34-40, 5 at 64), drop 0.06 x TextSize (min 2) | 0.11 x cap height (about 0.077 x TextSize), drop 0.09 x cap |
| Hover | scale 1.06 | scale 1.10 (cards 1.12) |
| Studs | square stud, dark L bottom-left + light top-right, tile 24 (body 28) | rounded-square bevel ring, tile 20 (cards 43) |

Every preset shares: the lip only on things you can press (Glass headers keep their measured 7 px
lip as the one exception), faint low-contrast studs, white heavy text with a dark stroke and a small
same-colour drop, semantic colours, icons and tags that break the frame, and one rarity ladder.

## 3. Bevel recipes (exact formulas)

Hue `h` is in degrees, and saturation `s` and value `v` run from 0 to 1. The **base** is the semantic
colour. Greys are colours with `s < 0.15`.

### 3.1 Shared hue rule

The top stop leans toward the **nearest bright secondary hue** (yellow 60, cyan 180, magenta 300).
The bottom stop leans the other way. This is why green fades to yellow-lime at the top and blue fades
to cyan.

```
d       = signed shortest distance from h to the nearest of {60, 180, 300}
shift   = d * 0.8   if |d| <= 45
        = d * 0.1   otherwise           (red barely moves: it is far from every secondary)
topHue  = h + shift
botHue  = h - 0.8 * shift
```

### 3.2 Toy (game 4)

```
top     = HSV(topHue, s * 0.9,                         min(1, v * (1 + 0.16 * (1 - s))))
mid     = base
bottom  = HSV(botHue, s + (1 - s) * 0.7 * min(1, s / 0.3), v * (1 - 0.19 * (1 - s)))
outline = HSV(botHue, 1, 0.25)            grey: HSV(0, 0, 0.15) = #262626
rim     = HSV(h, min(s, 0.55), 1)         grey: HSV(0, 0, 0.8)  = #CCCCCC
lip     = outline                         (a thicker bottom outline)
fill    = vertical gradient top -> mid -> bottom
```
Check: base `#7FFD4A` gives a top near `#E6FC47`, a bottom near `#18FD4A`, outline `#003E00`-ish and
rim `#BBFF77`-ish. These are the measured game 4 values, and `lune run check` tests them.

Windows, title rows, white cards, greys and rainbow use a **black** outline instead.

### 3.3 Glass (game 3)

```
top       = HSV(topHue, s, min(1, v * (1 + 0.12 * (1 - s))) * 0.86)
bottom    = HSV(botHue, min(1, s * 1.12), v * 0.86 * (1 - 0.35 * (1 - s)))
hlTop     = mix(top, white, 0.5)          inner highlight ring (top and sides)
hlBottom  = mix(bottom, white, 0.5)       lower highlight row
lip       = bottom (RGB) x 0.565          measured: #D6050D -> #790307
outline   = #16181C                       the ONE neutral outline
tint      = HSV(botHue, 1, 0.30)          tinted outline for tabs, chips, HUD toggles
fill      = vertical gradient top -> bottom
```

### 3.3b Worn (matte; `preset.bevel = "worn"`, any preset)

```
top     = HSV(h, s, min(1, v * 1.14))     NO hue shift: muted palettes stay muted
bottom  = HSV(h, s, v * 0.74)
rim     = HSV(h, s, min(1, v * 1.5)), top edge only, 55% opacity (rimTransparency 0.45)
lip     = HSV(h, s, v * 0.42)
outline = HSV(h, min(s, 0.3), 0.1)        a dark, low-saturation edge (greys: HSV(0, 0, 0.1))
tint    = HSV(h, min(s, 0.5), 0.22)       tabs, chips, HUD toggles
fill    = vertical gradient top -> bottom
```
The constants are `Color.K.worn*`; `lune run check` tests each line.

### 3.4 Layer stack (`Primitives/Surface`)

Back to front:

1. **Base**: the whole rect in the lip colour, ringed by the outline (an inner `UIStroke`).
2. **Face**: the rect minus the lip at the bottom, with the 2-stop or 3-stop gradient. The base
   shows under it as the lip.
3. **Studs**: tiled at a constant screen size, rounded with the face. A preset with a `texture`
   (Worn) draws that tile here instead.
4. **Sheen** (Glass): the static diagonal bands.
5. **Shine**: the animated white band sweep.
6. **Rim**: over the face, an inner `UIStroke` of outline + rim width with the rimTop to rimBottom
   gradient.
7. **Edge**: over the rim, an inner `UIStroke` of the outline width in the outline colour.
   `frame = true` (windows) or `"small"` (cards, nav buttons) lays the preset's 9-slice `frame`
   over it (Worn games: rivets, tape).
8. **Content**: centred on the face. The lip is excluded, so labels sit visually centred.
9. **Overlay**: overhangs such as tags, captions and badges, positioned against the whole slab.

**Outlines and rims are `UIStroke`s, never inset frames.** `UIStroke.Thickness` is a float and
`UIScale` multiplies it, so a 3 px outline draws exactly 3 screen px at any UI scale. A `UDim`
offset is a whole number: a crisp width of 2.84 design px (2 screen px at scale 0.705) truncated
to 2, which drew 1.4 px and snapped to 1. That was the "no outline" HUD (docs/parity.md). Only
whole-px things (the lip, the content inset, the text drop) are offsets, from `Scale.whole`.

**Pressed** sinks the slab. The top moves down by `lip - 1`, so the face drops and the lip shrinks to
1 px.

### 3.5 Widths per size (design px)

| size | Toy outline / lip / rim / radius | Glass outline / lip / rim / radius | used by |
|---|---|---|---|
| xs | 2 / 2 / 2 / 10 | 3 / 3 / 2 / 4 | badges, "+" buttons |
| sm | 3 / 2 / 2 / 14 | 3 / 4 / 3 / 5 | small buttons, HUD squares, close |
| md | 3 / 2 / 3 / 16 | 4 / 5 / 4 / 6 | default buttons, tabs |
| lg | 3 / 3 / 3 / 20 | 5 / 6 / 4 / 7 | large buttons |
| xl | 4 / 4 / 3 / 23 | 5 / 7 / 4 / 8 | the big CTA |

Cards: Toy outline 2, rim 2, radius 15, with a tinted outline. Glass outline 5, rim 3, radius 6,
with outline `#0C0C10`. **Strokes render as whole screen pixels and keep their 1080 width when
the UI scales down** (`preset.strokeKeep = 1`, game 4's strokes are fixed pixels: the same 3 px in
a 1000 px and an 890 px tall window; on touch `strokeKeepTouch = 0.75`, so a phone's ~0.5 scale
doesn't make 3 px heavy on 14 pt labels). They grow above 1080 and never go under
`preset.minStroke` (2). Measured against the reference: a HUD square is 3 / 2 / 5 (outline / rim /
outline + lip) at 1920 x 1080 and at 1150 x 761 alike.

### 3.6 States

- **Disabled**: the same colour with value x 0.58 and saturation x 0.95. The label stays white. No
  grey overlay and no lock icon.
- **Selected**: a **white outline**, and the colour stays the same (tabs, segmented controls,
  gamepad selection).
- **Locked card**: art dimmed to grey, a lock icon, and one line "Locked". **Undiscovered**: a black
  silhouette with "???" (Prismatic uses rainbow "???"). **Claimed**: dark teal
  `#18343B -> #032238`, greyed art and a big green check. **Owned/equipped**: a green check overhangs
  the top-right corner.

## 4. Tokens

### 4.1 Semantic base colours (`Theme.baseColors`)

| role | base | meaning |
|---|---|---|
| `success` | `#7FFD4A` | buy with currency, claim, equip, confirm, yes |
| `cta` | `#C3FC01` | the ONE big call to action on a screen |
| `premium` | `#D423FA` | Robux, premium, revive |
| `currency` | `#FDC42F` | in-game currency prices, gold |
| `gift` | `#08F2CF` | gift to a friend |
| `danger` | `#FF2437` | delete, unequip, kill, no |
| `close` | `#FF3C6D` | the close X only |
| `info` | `#2BBEFF` | secondary, navigation, info |
| `neutral` | `#D6D6D6` | locked, neutral, back |
| `dark` | `#5A5D6B` | tool buttons (the colourful icon pops) |
| `rainbow` | 12-stop horizontal `#E81200 ... #E70029`, outline `#1E0000` | the single best value / top tier |

**Category hues** (`Theme.hues`) for nav buttons, headers and rows: red `#FF2437`, pink `#FD285D`,
orange `#FF6715`, gold `#FFBD2D`, lime `#8AFF00`, green `#3BF24A`, aqua `#08F2CF`, cyan `#2FCCFF`,
blue `#1E90FF`, purple `#9D2BFF`, magenta `#D427FD`, grey `#9B9A9B`. **Neighbouring buttons never
share a hue, and the left nav goes further: every button gets its own hue family.** Two oranges
and a gold read as one colour at a glance (a playtest found Book, Menu and Shop buttons that did),
so check the whole column, not pairs. Any `Color3` also works as a variant and is derived the same way.

### 4.2 Rarity ladder (one everywhere)

| rank | rarity | base | stripes (light / dark = base + 60% / 40% white) | special |
|---|---|---|---|---|
| 1 | Common | `#A9B1BC` | | |
| 2 | Uncommon | `#5BEA2A` | | |
| 3 | Rare | `#22B8FF` | | |
| 4 | Epic | `#B347FF` | | |
| 5 | Legendary | `#FFC21A` | | |
| 6 | Mythic | `#FF3D6E` | | |
| 7 | Secret | `#2B2C35` | silver stripes | black chrome diagonal `#1E1E24 -> #CBCDD7` + glints |
| 8 | Prismatic | `#C06BFF` | | pastel rainbow `#FF5C80 ... #C06BFF`, scrolling (4 s) + sparkles |

The same ladder colours odds cards, index cards, rarity words and setting chips. To emphasise the
rarest option, make it **1.33x** size, let it overhang the row, and give it a hype badge ("OP!") and
the animated rainbow.

### 4.3 Text

| token | TextSize | use |
|---|---|---|
| `xs` | 21 | card names, badges |
| `sm` | 28 | captions, timers |
| `md` | 38 | buttons, prices, row subtitles |
| `lg` | 45 | window title (Toy 43), row titles |
| `xl` | 51 | section labels |
| `hero` | 64 | HUD stats, popups, counters |
| `key` | 75 | keybind letters |

- One font: `Montserrat` at weight `Heavy`. Use mixed case. Use ALL CAPS only for shouty tags and
  HUD toggles (GIFT!, BEST!, AUTO: OFF).
- Stroke: Toy is black, at least 3 px from TextSize 22 up (game 4's HUD labels), 0.08 x TextSize
  above that (5 at 64), 2 px under 22, with a 0.06 x TextSize drop (min 2). Glass is `#121212`
  (titles navy `#0F1133`), 0.11 x cap, with a 0.09 x cap drop. Like outlines, text strokes keep
  their 1080 width in a smaller window (`preset.strokeKeep`), so a label scaled down to 20 px
  keeps its 3 px stroke the way the reference does.
- Gradient text styles (`Theme.textStyles`): gold `#FEC600 -> #FFA600 -> #FF8400` / stroke `#2D0100`,
  lime `#C6FF00 -> #5FFF00`, cash `#9BF440 -> #69E72D` / `#053701`, hype `#FF6A6C -> #E12B34` /
  `#170607`, orange `#FFC400 -> #FF8E00`, pink `#FF4D94 -> #FF035C`, purple, silver, error `#FF5C5C`
  / `#46080C`, warning `#FFA200`, success `#39E50C` / `#002500`, info white / `#005A87`.
- Text never overflows. Use `fit` to shrink it to fit, but never below 70%. Siblings in one row use
  one fixed size (game 3's weak spot was a different TextScaled size on every label). The one
  exception is the left nav's labels (below): they may go lower (`fitMin`), never under the 11 px
  screen floor or half their size.

### 4.4 Spacing, sizes, z-order

- Spacing scale: `4, 8, 12, 16, 20, 24, 32, 48`. Use one gap token both ways in a grid.
- Buttons (height x default width): sm 56 x 170, md 76 x 240, lg 91 x 294, xl 109 x 367.
- HUD nav square: 108 (large 148). Close: Toy 60 x 65, Glass 72. Progress bar: 531 x 64 (HUD 740 x 64).
- Z-order, back to front: world 0, HUD 10, popups 20, backdrop 30, windows 40, toasts 50, tooltips
  55, full-screen FX 60. Roblox CoreGui sits above all of them.

### 4.5 Textures (`assets/`, ids in `Core/Assets.luau`)

The textures are `stud_toy`, `stud_glass`, `stripes` (63 deg, tileable), `sunburst` (16 rays),
`sheen`, `gloss`, `sparkle`, `glow`, `galaxy` (nebula + stars), `stars` (tileable), and the glyphs
`robux`, `coin`, `check`, `lock`, `gift`, `star`, `trophy` and `plus`. All are white or black on
transparent, so they work on any fill. Set their strength with `ImageTransparency`. Glyph outlines
are navy `#0D1032`, like the reference icon art.

## 5. Layout map (default HUD)

Canvas 1920 x 1080. The positions are in `Theme.layout`, and the gallery's **Hud** page renders them.

```
 y%  0 ┌──────────────┬──────────────────────────────────────────┬───────────────────┐
       │ ROBLOX TOPBAR│  TOP-CENTRE: one CTA (400x88, y 12)       │ TOP-RIGHT: icons  │
       │ (no game UI) │  + secondary chip (210x64) to its right   │ (daily, spin)     │
  10   │              │  status line (y 110, one sentence)        │ unframed, max 3   │
  13   │              ANNOUNCE BAND: toasts, Level Up! (max 2)                        │
  28   │ CURRENCY COUNTER (icon 66 + gold number, optional "+")   (keep 6-24% of the  │
  37   │ NAV GRID 2 cols x <=3 rows, 108 sq, gap 14,               right edge free for │
       │ centre y 53%, x = safe left + 18                         the player list)    │
       │                                    OFFERS: <=3, 240x72, gap 30, at the right │
       │        (WORLD: keep 18-82% w x 16-78% h clear)  edge, price over the top-left│
  70   │                                    corner; RIGHT SQUARES 2 x 108, 40 under   │
       │                                    them; the block centred at 52%            │
  78   │                STAT TEXT + bar satellites                                    │
  84   │                PROGRESS BAR 740x64 (<= 36% width)                            │
  92   │                QUICK BUY 3 x 206 + 66 "+" (row width == bar width)           │
 100   └─ corner widget (desktop only) ─────────────────── corner widget ─────────────┘
```

- **Edges:** sides 18, top 12 (never under 8), bottom 18. Nothing is ever flush with the screen edge.
- **Top-left belongs to Roblox** (58 raw px tall, not scaled). Only add pills that look like Roblox's
  own controls there.
- **Top-right row** (the `HudShell` block, docs/BLOCKS.md): live-ops first (labelled bare icons with a
  red "!": Daily, Spin!, events, free rewards; never in the nav, docs/MENUS.md 1.22), then the square
  icon toggles, then the gear. Roblox's buttons take only the left end of the top bar band
  (`topbarLeft`), so the row sits in the band at `edge.top`, and drops below it only when it would
  reach them.
- **Align columns:** bar width equals buy-row width, the right squares' bottom lines up with the nav
  grid's bottom, and the gaps are the same both ways.
- **Mode changes reuse slots** (FIGHT becomes RETURN in the same place and size, with a new colour).
- **Nav labels never touch.** A nav label may overhang its button (up to 36% of its width), but
  never so far that it reaches a neighbour's label in the same row. Each label's width leaves room
  for its own outline, a 4 px space and a hovered neighbour growing by the preset's hover scale (6%
  Toy, 10% Glass: the button a window was opened from stays hovered under the mouse). A label
  that doesn't fit shrinks, down to the 11 px screen floor or half its size, whichever is bigger
  (`HudShell.labelOverhang` / `labelFitMin`; from a playtest where "Build-Off" and "Wardrobe"
  read "Build-Of" and "/ardrobe" with a window open).
- **No hotkeys on side menus**: the persistent left / right nav of HUD buttons has
  no key chips and no key bindings (no `keybind` / `keyCode` on its `HudButton`s). Hotkeys belong to
  the open window's own actions (docs/MENUS.md 1.20). Tool and mode buttons may keep a key hint.
- **Menus:** windows are centred at y 48% and take a **size class** (`Theme.layout.window.classes`,
  docs/MENUS.md 1.14): S 720 x 620, M 850 x 630, L 1015 x 770, Wide 920 x 510, Dialog 620 x 420 and
  Panel 860 x 440 (frameless world panels); pick one and scale the content up to fill it. How a menu
  is composed (header chips, the one line, the pinned action bar, master-detail, heroes) is
  docs/MENUS.md. While a window is open, hide the nav grid, offers and bottom stack (0.12 s fade). Keep the currency counters and the
  toast band. Backdrop: `none` (default, like both references), `blur` 16-24 for reward popups, or
  `dim` 0.6 only for full-screen overlays (skill trees).

### Mobile rules (touch)

- **Scale floor** `52/108`. A nav button is never under 52 pt, and close buttons are at least 48 pt.
- The nav grid becomes **2 x 2 + "More"**, centred at y 45%.
- At most **2 offers** (204 x 60), centred at y 36%, under the top-right row. The right squares'
  bottom moves to 62%. The right column's squares collapse into one **"More"** square at the right
  end of that row (`HudLayout` `right.more`); the game shows them when it's tapped. A widget the
  game keeps under the top-right row (an event pill) is passed as `rightTopReserve`: only the
  offers that still fit stay in the column, and "More" shows every offer.
- The **bottom corners stay empty**. The bottom stack is at most 46% wide and moves right so it
  clears the **thumbstick zone** (left 40% x lower 40%: where a walking thumb drags the stick) and
  the **jump zone** (bottom-right, 110 x 110 raw on small touch screens, 180 x 220 on large ones).
  `Scale.hitsTouchZones` checks this (pass the UI `scale`: the jump zone is raw px). "Small" is
  Roblox's own rule: the viewport's short side is at most 500 raw px (`Scale.smallTouch`).
- **On a phone nothing overlaps.** On touch, **windows and their action rows stay clear of the
  thumbstick and jump zones; pills shrink, shorten or drop before they reach the buttons.**
  - The zones a menu avoids are the controls **at rest** (`Scale.touchZones`: the resting stick
    ring bottom-left, `thumbRest` 120 x 110 raw / `thumbRestLarge` 220 x 200, and the jump button,
    `jumpZoneSmall` / `jumpZone`, each measured in Studio's Device Simulator plus a 12 px margin).
    `Provider.useScale().zones` has them on touch; `touchJump = false` on the Provider drops the
    jump zone when the game hides Roblox's jump button.
  - `Window` places itself with `MenuLayout.windowRect`: under the topbar (`safe.top`), on screen
    (the panel frame's floating close included) and off the zones through
    `MenuLayout.clearOfZones`, which takes the bigger of two ways out: the full height between the
    two corner zones (what phones get: about the desktop M size), or the full width above them. A
    window that sizes its content (a cell grid) reads the same `windowRect`. Any other panel near
    the bottom (a prompt, a host panel) goes through `clearOfZones` too; a row of cards fits
    between the thumb zones with `MenuLayout.rowFit`. Desktop is unchanged.
  - A window that got narrower drops its **last** header chips until the title fits at 70% (the
    first chip, the currency, stays).
  - `DetailPanel` measures itself and gives way in steps: the card shrinks first, then the pills
    shorten (52 -> 40 px), then the **last** pill goes, then the next (the first pill, a goal or a
    requirement, stays longest). A pill label is one line at >= 70% of its size, else two lines in
    a 24 px taller pill (`MenuLayout.pillText`). Keep pill labels short (about 26 characters).
  - Toasts that share the top with a counter or a window header take `ToastStack` `maxWidth`: the
    band narrows and a longer toast shrinks to fit (`ToastStack.fitScale`). Toasts that start
    under a corner button (a music toggle) take `y` = that button's bottom + 4 px (in design px
    over the canvas height, never a fixed share of the screen: a phone's canvas is shorter) and
    `maxHeight` = the room down to the tallest window's header: a taller kind (error, levelUp)
    shrinks the same way (`ToastStack.heightScale`).
  - `lune run check` proves all of this at seven device sizes (`tools/lib/touchcheck.luau`).
- **Phone floors: text draws at least 11 screen px, a tap target is at least 36 screen px**
  (`MenuLayout.MIN_TEXT_PX` / `MIN_TAP_PX`; `MenuLayout.minText(scale)` / `minTap(scale)` give the
  same floors in design px at the UI scale, e.g. 23 / 75 at the 52/108 floor).
  - A cell grid takes its column count from `MenuLayout.readableColumns(innerW, maxCount, gap, pad,
    scrollbar, scale, names?)`: the most columns (at most `maxCount`) whose `ItemCell` names still
    read at the floor; fewer, bigger cells on a phone, the same count on desktop. Pass the names
    shown: a long name with both corners taken needs a wider cell.
  - `ItemCell` wraps a name that would shrink under 85% onto two lines (`MenuLayout.nameFit`); the
    art shrinks and moves down. `ItemCard` takes `minText` (= `minText(scale)`): the name and sub
    line never draw under it, the sub wraps onto up to three lines (`MenuLayout.wrapText`).
  - A small "+" is not a tap target: give a `CurrencyCounter` with `onPlus` `wholeTap = true` (the
    whole counter, plus `hitPad` px round it, opens the shop). A `StatChip` with `onPlus` does this
    by itself on touch: the whole chip, padded, is its "+".
  - Header tabs on a narrow window take `MenuLayout.headerTabs(...)`: they fit between the title
    and the close button and are at least `minTap` tall.
  - A window title keeps a margin beside its header chips (`MenuLayout.titleMin`: 70% of the
    estimated width x 1.25; the estimate runs short and a short title wrapped mid-word beside a
    wide chip): the last chips drop first.
  - Keep labels short so the floor holds: a cell name of one or two words (about 14 characters).
  - `lune run check` proves the floors at the same seven device sizes.
- **Warm up new visuals once on a phone** (`Core/WarmUp`): the first draw of a new particle
  texture, material, light or image can freeze a phone for about a second, and Studio never shows
  it. `WarmUp.onSpawn` + `WarmUp.run` draw each one nearly invisible (0.97) in front of the camera
  for two frames, a second after spawning; kit compositions go through `WarmUp.gui` (`Sparkles`
  takes `transparency` for this). No loading screen.
- The CTA shrinks to 300 x 72. Windows are at most 90% x 84% (every class but Dialog), placed
  between the corner controls as above. Tooltips open on tap. Key tiles hide their letter and
  become tap targets.
- Use the device safe insets (`ScreenInsets.CoreUISafeInsets` on HUD ScreenGuis).

## 6. Motion spec (`Core/Motion`, tokens in `Theme.motion`)

| effect | spec |
|---|---|
| Hover | scale to 1.06 (Glass 1.10, cards 1.06 / 1.12) in **0.12 s Back Out**, back in 0.10 s Quad Out. **No colour change.** Fires one shine sweep and the `hover` sound. Not on touch. The hovered item draws above its neighbours, which don't move. One `UIScale` scales the whole item, label included (fitted labels follow it too); never resize a layout child or widen an `AutomaticSize` parent on hover. |
| Press | scale 0.94 in 0.06 s Quad Out, and the slab sinks (the lip shrinks to 1 px). Release: back to hover scale, 0.14 s Back Out. `click` sound. |
| Shine sweep | a white band (peak 45% white, about 13% of the width, rotated 20 deg) sweeps across in **0.55 s Sine InOut**. It repeats every **4-6 s** with a random phase per slab, so slabs never flash together. Toy: every pressable. Glass: CTA / premium / rainbow only. Headers sweep too. |
| Galaxy background | the nebula **turns 360 deg in 90 s** and breathes +-4% every 6 s, stars drift one tile per 40 s, and studs pan **one tile per 8 s**. It stays under about 10% contrast on white bodies. |
| Window open / close | pops 0.85 -> 1.0 in **0.22 s Back Out** with the `open` sound. Close: 1.0 -> 0.9 in 0.14 s Quad In, then hidden, with the `close` sound. Lists that pop in stagger children by 0.03 s (`motion.stagger`). |
| Number roll-up | **0.5 s Quad Out** to the new value, with a 1.0 -> 1.12 -> 1.0 pulse. |
| Progress | the width tweens in 0.35 s Quad Out. When it reaches full, it flashes white for 0.15 s. Stripes scroll one tile per 1.2 s. |
| Badges | pulse 1.0 <-> 1.08 every 1.2 s (Sine) and wobble +-3 deg around their tilt. |
| Rainbow | static by default. Animated rainbow scrolls one cycle per 6 s (Prismatic: 4 s) by cycling the ColorSequence, which never shows clamped edge colours. |
| Toasts | info slides down 12 px and fades in over 0.15 s, then holds 1.5 s. Error shakes +-6 px twice and holds 1.8 s. Level up pops 0.6 -> 1.0 (0.25 s Back Out) and holds 1.6 s. Every toast fades out over 0.3 s. |
| Tooltip | fades in and rises 6 px in 0.12 s. Drawn in the Provider's top layer (over every window, whatever the ZIndexBehavior); it never resizes what it hangs off. |
| Sparkles | scale 0.6 -> 1.1, fade in and out, 1.0-1.3 s, random phase, slow drift. |

**Reduced motion** is on when `GameTheme.reducedMotion` is set or the player's Roblox setting is on.
Every loop then stops and stays static, and tweens jump to their end state. Hover scale still
applies instantly.

All loops share **one** Heartbeat connection (`Motion.onFrame`), and every hook cleans up on unmount.

## 7. Sound hooks (`Core/Sound`)

The hooks are `hover` (soft tick, 30-60 ms, volume 0.35, +-5% pitch), `click` (a lower plastic plop,
0.5), `open` (pop or whoosh), `close` (low thunk), `reward` (coin chime), `error` (bonk), `toggle`,
`tick` and `badge` (a notification badge appears; at most one per 0.5 s). Every id defaults to **empty (silent)**. Set them in `GameTheme.sounds`, or pass a
function to `Sound.configure`. Hover sounds are rate-limited to one per 45 ms.

## 8. Do / don't

**Do**
1. Build every pressable from `Surface`: outline, rim, gradient, studs, lip, and stroked white text.
2. Derive shades from one base. Pass a role, hue or `Color3`, never a hand-picked gradient.
3. Use a tinted outline in Toy (value 0.25 of the fill). Use pure black only for windows, white
   cards, greys and rainbow.
4. Put the lip only on things you can press. Cards, bars, tracks, tiles and price bars are flat.
5. Give every white label a stroke **and** the downward drop.
6. Let one element per widget break the frame: a header icon, a corner price tag, a tilted tag, a
   caption across the bottom edge, or a big icon poking out of a button.
7. Show selection with a white outline, and keep the item's own colour.
8. Show a price as **icon + number**. Show two prices stacked (currency over Robux) when both exist.
   Put a struck-through old price before a discounted one. Numbers (`Format.short`): commas below
   10,000 ("1,900", never "1.9k"), uppercase suffixes from 10,000 with one decimal at most ("10K",
   "12.3K", "10.3M", "1B"). Money (`Format.money`) is always whole: never cents.
9. Put the positive action on the right (green) and the negative on the left (danger).
10. Keep the world visible behind menus (no dim by default), and keep the HUD's currency visible.
11. Mark value with a tag (BEST!, OP!, LIMITED), not with a bigger button.
12. Keep stroke widths in whole screen pixels, never under 2 and never thinner than at 1080 when
    the UI scales down. Draw them with `UIStroke`, never with inset frames.
13. Theme the scrollbar: a thin rounded thumb, no track (Toy grey 8 px, Glass white-50% 6 px; tokens in
    `preset.scroll`, used by `Components/ScrollGrid`).

**Don't** (anti-patterns from the weaker games and the references' weak spots)
1. Don't draw black outlines around saturated buttons in Toy. It is the flat "sticker" look.
2. Don't leave a gradient without its rim and lip, and **never** use a soft blurred drop shadow.
3. Don't make radii a share of the height. Use fixed corners (Toy 14-23, Glass 4-8). No pills in
   Glass.
4. Don't use thin or bubbly fonts or mix families. Use one heavy geometric font.
5. Don't push stud contrast above about 10% on bodies or 14% on slabs. Never use strong studs on a
   large light surface (game 2).
6. Don't flash all the shines at once, and don't change colour on hover.
7. Don't put mid-grey cards inside a light window (game 1). Tint cards with a rarity or the window
   colour.
8. Don't draw a dark X on red. The close X is white with a dark stroke.
9. Don't leave a full-screen window (a tech tree, a map) with only its corner X. Put a second
   `CloseButton` beside the header title, at the window header's size: the corner one is far from
   where the eye is and players hunt for it (`examples/hud-and-settings.md`).
10. Don't type "R$" or mix price formats in one list.
11. Don't lay a "locked" overlay text over the original text. Use the lock icon and one line.
12. Don't use divider lines. Separate sections with a big stroked section label and space.
13. Don't let TextScaled give siblings different sizes. Don't shrink text below 70%.
14. Don't pin HUD to the screen edge (0-6 px), grow buttons in a row to show value, or use uneven
    grid gaps.
15. Don't let hover move anything: no resizing a layout child, no tooltip parented into an
    `AutomaticSize` row (it widens it: header chips jumped), no scale-sized child in an
    `AutomaticSize` frame (it keeps whatever width the frame once had), no label that stays put while its button
    grows. Don't parent a popup under a header and hope ZIndex lifts it: under `ZIndexBehavior.Sibling`
    it stays behind the window body. Use `Components/Tooltip` (the Provider's top layer).
16. Don't use emoji as icons, placeholder grey on dark fields, or rainbow behind white text without
    a heavy stroke. **No flat images** (hard rule): every picture is a detailed, shaded icon
    (`Core/Icons` or a generated one), never a flat glyph; an `Assets` key that `Icons` also has must
    be the same image (`lune run check` enforces it).
17. Don't use the same header colour for every side panel. A side panel takes its parent's hue or a
    neutral one.
18. Don't mix outline blacks at random. Glass uses one neutral `#16181C` plus derived tints.
19. Don't put hotkeys or key chips on a side menu (the left nav grid, the right squares). Keys go on
    the open window's actions.

## 9. Scale and devices

- `scale = clamp(viewportHeight / 1080, floor, 1.5)`. The floor is 0.5 on desktop and 52/108 on
  touch.
- Design size = viewport / scale. Layouts fit into that size, so a phone (844 x 390) lays out on a
  1754 x 810 design canvas.
- `Scale.crisp(px, scale, min, keep)` returns the design px that render as whole screen px, for
  `UIStroke.Thickness` only (a fraction: never a `UDim` offset, which truncates it).
  `Scale.whole` returns the matching whole design px for offsets. `Provider.useCrisp` /
  `useWhole` apply the preset's `minStroke` and `strokeKeep`.
- `fit` text (shrink to fit, never under 70%) sets its size limits in **screen** px (TextScaled works
  there), from `Provider.useScale().textScale` = the UI scale times any `outerScale` the host applies
  outside the Provider (the gallery's fit-to-window). Without it, an outer scale makes the 70% floor
  too big and TextScaled wraps the second word onto a hidden line. Buttons in a row whose width the
  layout decides take `fitText = true`.
- `Scale.device` returns phone (touch with short side under 500), tablet (other touch) or desktop.
  `Scale.readTouch` uses `UserInputService.PreferredInput` when it exists.

## 10. World text (signs, floating labels, pads)

Text in the 3D world follows the same look as the HUD (heavy white text, a dark stroke and a drop,
colour only for meaning) but obeys the world: it gets smaller with distance, it is seen from any
angle and on a phone, and there can be dozens of it. The components are `Components/WorldSign`,
`Components/WorldText` and `Components/WorldPad`, on `Core/World`. They are **plain builders, not
React**: a sign or a station label belongs to the world, so the server builds what everyone sees
(it replicates and streams with its part) and a client builds only what is its own. Each client
calls `WorldText.drive()` once.

### 10.1 A sign or floating text? Decide by role

| role | what | example |
|---|---|---|
| **Landmark**: a place you walk to | a `WorldSign`: one framed panel per area, on posts or a wall, readable from across the map | the mine's entrance, a shop, a training ground, the events stage, a workshop |
| **Item station**: a thing on the floor you step onto or buy | `WorldText` floating over it, one label per item | training dummies, ore nodes, pads, an item on a ring |
| **Zone name** without a building | `WorldText` at `size = "zone"`: a headline + one line, flourish icons either side | "AFK Area / Train while not moving!" |

- One landmark, one sign. Never a sign per item and never a second sign for the same area. The items
  in front of a sign get floating text, not more panels.
- A sign says **what the place is** (and at most one line of why). Prices, tiers and states are
  the items' floating text.
- Text is never printed on the floor. A pad's text floats over the pad.

### 10.2 Landmark signs (`WorldSign`)

- A flat panel in **one colour** with the stud texture on its face (its own gradient: the Toy slab
  derivation, `WorldSign.palette`), a **glowing bevelled frame** (Neon bars in the colour's top stop
  lifted toward white, 0.2 studs proud, so the game's bloom haloes them), a dark plate behind
  (the slab's tinted outline) and a pale inner rim. The icon (a full-colour `Icons` key) sits on the
  left, tilted -8 deg; `icons = "both"` mirrors it on the right for symmetric gateways.
- Text: white heavy text with a **navy** stroke (`#141B3C`, the icon art's outline) at 8.5% of the
  text size and a 6% drop. A title fills 72% of the panel's height alone, 56% with a sub (the
  sub wraps onto two lines when it must), 48% with a note too. No emoji: the icon slot carries the
  picture. Sign text has a worked-out TextSize, never TextScaled: in a SurfaceGui built on the
  server TextScaled can settle at its minimum and stay there, and TextSize stops at 100, so the
  panel's PixelsPerStud is ~150 / its height (a title row of ~110 px).
- Colour by the area's meaning: gold for shops, rewards and the way on; blue / cyan for training;
  purple for events; steel or aqua for crafting. Neighbouring signs never share a colour.
- Size: height 5-10 studs, width 3-5 x the height. It must read from the map's spawn: at least 4%
  of the screen's height at 16:9.
- No two faces in one plane: the bars sink 0.1 into the board and stand 0.2 out, the side bars
  are 0.06 shallower than the long ones, the plate reaches 0.15 further out than the bars.
- `light = true` adds a SurfaceLight; leave it off (bloom on the Neon is the glow; lights cost on
  phones).

### 10.3 Floating text (`WorldText`): lines and sizes

A label is a stack of lines, top to bottom: an optional **top** line (0.55: a name, "Return"), the
**headline** (1: the value, "x9 STRENGTH", "+400 WINS"), an optional **sub** (0.5: "Train while
not moving!"), the **price** (0.62: icon + number) and a **note** (0.42). A price may go on top
(`priceAbove`) when the headline is the reward (a pass pad: the price, then "x2 WINS").

| size | headline (unit) | MaxDistance | for |
|---|---|---|---|
| `station` | 2.6 studs | 110 | a row of items (pads, nodes, dummies) |
| `feature` | 3.4 studs | 200 | one big thing on its own (a chest, a wheel, a limited item) |
| `zone` | 5 studs | 320 | an area's name |

- BillboardGuis are **sized in studs**, so they shrink with distance like the world, and
  **MaxDistance cuts them** before they are unreadable (about 40 x the headline height). Rows of
  stations never get a pixel floor (a floor makes far labels pile into each other); a lone feature
  may (`minPx`).
- `LightInfluence = 0` (labels never go dark at night) and `AlwaysOnTop = false`: a wall hides the
  label behind it. Only a label that must read through walls (a quest marker) is always on top.
- A dark see-through **strip** (black, 42% at the middle, fading out at both ends) goes behind the
  headline on busy floors and behind Robux items, as in the references; not behind every label.
- Prices are an icon + number: Robux as Roblox's own glyph (`utf8.char(0xE002)`) and commas,
  in-game currencies as their full-colour icon and `Format.short`. Never "R$".
- The label is centred over its item, its bottom 3-5 studs over the item's top.

### 10.4 Colour per tier, gradients and the rainbow

`World.tier(i, n, opts)` gives tier `i` of a row of `n` its style:

1. **Its colour.** The item's own colour when it has one (the dummy's paint, the ore, the pad), so
   the label and the thing match; otherwise the rarity ladder (Common .. Mythic) spread over the row.
   Every tier on a row has its own colour.
2. **Plain tiers** are that colour as a soft vertical tint (lighter on top), with a dark stroke of
   the same hue (`Color.textStroke`), so it reads as one colour from far away.
3. **Hot tiers**: the top quarter of the row (at least one) gets a gradient **across** the text,
   from the hue's two neighbours (`World.hot`: -28 deg, the tint, +28 deg). A gradient is a reward:
   lower tiers never get one.
4. **The animated rainbow** (the 12-stop rainbow scrolling once per `motion.rainbowCycle`, 6 s) is
   **reserved for Robux and limited items**, on a strip, and only the best Robux item of a row
   scrolls (`opts.best`); the row's other Robux items are hot. In-game-currency items never get the
   rainbow, so it stays special. Rainbow text always has its heavy near-black stroke.
5. White is for neutral words (names, "Return", "Train while not moving!") and gold for in-game
   prices, as on the HUD.

### 10.5 Pads (`WorldPad`)

A claim pad is a slab in one colour (pass pads purple, return / reward pads orange or gold) with
a **checker** of lighter tiles over its studs (the colour mixed 55% toward white at 60%
transparency, about three squares across the short side), a pale inner rim, and a **dark studded
rim** (`#2B2F3A`, 0.9 studs) 0.1 lower round it. The pad Part keeps its size and CFrame, so
triggers built on it don't change.

### 10.6 Readable on a phone

- A phone's screen is about 390 px tall: a 2.6-stud headline is ~18 px at 40 studs. Keep station
  headlines at 2.5 studs or more, one short phrase (2-3 words), and let MaxDistance hide them past
  ~110 studs instead of shrinking further.
- **Strokes scale with the label**: the driver sets each text stroke to 11% of its line's on-screen
  height (1.5-7 px), 5 times a second. A fixed 3 px stroke is a blob on a far label and a hairline
  on a near one. Signs' strokes are in SurfaceGui pixels, so they scale with the panel already.
- Never more than 4 lines on a station label (a lone feature may carry a status block), and never
  two sizes of headline on one row of stations.

### 10.7 Performance

- **One driver**: `World.drive()` on each client watches every tagged label (`World.TAG`) and runs
  on Core/Motion's one shared Heartbeat. Labels never run loops, tweens or `RenderStepped`
  connections of their own.
- **Distance culling**: the driver works only on labels inside their MaxDistance (re-checked 5
  times a second). Rainbow gradients get one ColorSequence computed per frame and shared, and none
  at all when no rainbow label is near. Reduced motion freezes the rainbow.
- Billboards are cheap only when few are drawn: set MaxDistance on every one, keep station rows
  at 110 studs, never `AlwaysOnTop` by default.
- Signs: one SurfaceGui each; pads: one SurfaceGui with a few frames (`MaxDistance` 220). No lights
  by default, no particles in the text components (effects are the game's).

### 10.8 Do / don't

**Do**: one sign per landmark; floating text per item; the item's own colour; a gradient only on the
top tiers; the rainbow only on Robux / limited items; icon + number for prices; MaxDistance on
every label; `WorldText.drive()` once per client.

**Don't**: emoji as a sign's picture; a sign per item; text painted on the floor; a pixel floor on
rows of labels; `AlwaysOnTop` to "make it pop"; rainbow on a currency item; a gradient on every
tier; "R$"; a loop per label.

## 11. Leaderboards (`WorldBoard`)

A leaderboard is a ranked list on a wall-mounted post: a big, toy-like board that a player reads
from the plaza and looks for their own name on. `Components/WorldBoard` builds its SurfaceGui on
the post's part (a plain builder like the other world components: the server builds and refills
it, a client writes only its own footer line). `WorldBoard.layout` is the pure layout the game's
checks can test.

```
 ┌──────────────────────────────┐   dark navy panel, faint studs, a chunky dark edge
 │      [icon]  Top Score       │   the title: huge, in the board's own colour
 │ ▓#1 (◕) Name        [i] 5.2M▓│   gold bar
 │ ▓#2 (◕) Name        [i]  40K▓│   silver bar
 │ ▓#3 (◕) Name        [i]  900▓│   bronze bar
 │ ░#4 (◕) Name        [i]   75░│   the calm colour (4 and below)
 │  ...                         │
 │ ┌ Your rank: #12 ──────────┐ │   footer: each client writes its own
 └──────────────────────────────┘
```

**A longer top-N scrolls.** For a top 50 (`rows = 50, visible = 10`) the board shows 10 bars at a
time in a ScrollingFrame ("Rows") with a slim white scroll bar on the right; the title and the
"Your rank" footer stay outside the scroll, always in view. The list scrolls only as far as the
filled rows (at least the 10), never down a long run of empty bars. Find a bar with
`WorldBoard.row(gui, i)`, on a plain board or a scrolling one. **A scrolling board is mounted in
each client's PlayerGui** (`into = PlayerGui`, `Adornee` = the post's part; the SurfaceGui is
`Active`): Roblox sends mouse wheel and touch input only to SurfaceGuis in PlayerGui, never to one
parented to a part. The part needs `CanQuery` on and nothing in front of it (an invisible wall or
trigger swallows the input). Gamepad scrolling of a world ScrollingFrame is unreliable, so the top
10 (the first window) must be what matters; a plain server-built board on the part is fine when
nothing needs to scroll.

### 11.1 Podium and the rest

- Ranks 1, 2 and 3 are whole **bars** in gold `#FFC21A`, silver `#D9E0EA` and bronze `#FF8A3D`
  (`WorldBoard.podium`). Colour the bar, not just the number: the podium must read at a glance from
  across the plaza.
- Every other rank is **one calm, light colour** (`WorldBoard.rest`, light cyan `#7FDBFF`). Never
  alternate tints or give each rank its own hue: below the podium nothing competes with it.
- Each bar is a Toy slab: the colour's `Color.deriveToy` top, mid and bottom as a vertical
  gradient, its tinted dark outline, fixed rounded corners. Flat: a bar is not pressable, so no lip.
- An empty rank (fewer players than bars) keeps its bar, dimmed (60% transparent) with its rank
  label faded and no avatar or icon, so the board's shape never changes as it fills.

### 11.2 Each bar, left to right

1. **Rank label** `#N`: heavy white text, navy stroke, in a column sized for the widest rank
   (`#10`). The number is never on a separate badge.
2. **Avatar**: a round icon on a pale seat with a navy ring. See 11.5 for whose face it may show.
3. **Name**: heavy white text, navy stroke, left-aligned. It shrinks to fit (never under 70%) and
   then truncates with an ellipsis. Prefix `@` (`namePrefix`) only when the names are usernames;
   a display name never gets an `@`.
4. **Value**, right-aligned, in the board's value colour (a `World.fill` style with its own dark
   stroke) with its **icon just before it**: the icon moves with the value's width, it never
   floats at a fixed spot. Format numbers the way the game's HUD does (`Format.short`), never "R$":
   Robux is Roblox's glyph (`World.robux`).

### 11.3 Title and colour per board

- The title is the biggest text on the board (about 2.6 studs of band, the text up to 100 px):
  heavy, in the **board's own colour** as a vertical tint, a thick dark stroke of that hue and a navy
  drop. Its icon (the same one as the values') sits on its left, tilted -8 deg. No emoji.
- Neighbouring boards never share a title colour, and the colour means the board: use the colour
  the game already gives that stat on its HUD and menus (gold for wins and trophies, `premium`
  purple for Robux, the stat's own hue for the rest), so a player knows the board before reading it.
- The value text takes the board's colour too (a `World.fill` style), so **no board's colour may be
  close to the rest bars' colour**: cyan values on the light cyan bars vanish. Pick another hue
  for the board, or another rest colour for every board.
- The frame or trim behind the post may take the board's colour.

### 11.4 Outlines and contrast

- Everything on the board is white or coloured text with a **dark stroke** (0.1 x the text size,
  at least 2 px; the title 0.12), so it reads on gold, silver and cyan bars alike. Never dark text
  on a bar, never text without a stroke.
- The panel is dark navy (`#24326A` -> `#141B3C`) so every bar and the title pop; studs on it stay
  under 10% contrast.
- Sizes are in studs (`SizingMode.PixelsPerStud`, 50 px a stud by default). At the post's normal
  viewing distance the bar text must be at least about 18 px tall on a 1080 px screen; for a
  14 x 19 stud post with 10 rows that is bars of about 1.3 studs and text of about 0.86 studs.
  Text has a worked-out TextSize, never TextScaled (10.2).

### 11.5 Privacy and placeholders

- A **real player's row** shows their headshot from the content id
  `rbxthumb://type=AvatarHeadShot&id=<userId>&w=150&h=150` (`WorldBoard.headshot`): no yielding,
  no web call on the server, clipped round.
- **Made-up rows** (previews, trailers, mock data, any `userId <= 0`) and any row standing in for
  someone who isn't shown as themself (a trailer's "You") get the **neutral placeholder**: a plain
  silhouette on the pale seat. Never put a real account's face beside a made-up name, and never
  pick a random real user to fill a preview.
- Honour the game's opt-outs before the list reaches the board (a player who hides themself from a
  board is left out and the rest re-ranked), and the "your rank" footer says "hidden" for them, not
  a number.
- Show display names, not usernames, unless the game has a reason to (and then with `@`).

### 11.6 Do / don't

**Do**: gold, silver, bronze bars for 1-3 and one calm colour after; `#N`, avatar, name, icon +
value on every bar; the title in the board's colour; a dark stroke on all text; placeholders for
every made-up or `userId <= 0` row; the footer written by each client.

**Don't**: emoji in the title; a rainbow of row colours; alternating tints; a value without its
icon or an icon at a fixed spot far from its value; a real face on a fake name; TextScaled on a
server-built board; thin text without a stroke.


## 12. Worn: serious or eerie games

The Toy look is colourful and bubbly; that's right for a cheerful game and wrong for a grim one.
**A game with a serious or eerie mood (horror, survival, a wasteland, a war, a mystery) uses the
Worn preset.** It keeps everything else in the kit: the blocks, the layout map, phone sizes,
behaviour, motion and the rules (one hue per nav button, colour is meaning, no emoji, no flat
images, hit areas). Only the material and the palette change.

```lua
-- GameTheme.luau
return { preset = "Worn", overrides = { ... } }
```

![Worn windows](gallery/worn-windows.jpg)
![The Wasteland example: settings](gallery/wasteland-settings.jpg)

Worn is the **Glass family** (`recipe = "glass"`: dark plates, small radii 3-6, the header icon
over the top-left corner, every component's dark-ink branch) plus:

| field | Worn | what it does |
|---|---|---|
| `bevel` | `"worn"` | how a colour becomes a slab, chosen apart from `recipe` so any preset can be matte (`Toy` + `bevel = "worn"` gives matte buttons on Toy's light windows). The recipe is [3.3b](#33b-worn-matte-presetbevel--worn-any-preset): no hue shift, a lit top edge only, a dark low-saturation outline, lip = value x 0.42. Toy and Glass leave it nil (their own glossy recipes) |
| `texture` | `{ image = "grain", tile = 128, transparency = 0.8 }` | a tile drawn **in place of the studs** on every slab and window body: grain, rust, scanlines, paper. `image` is an `Assets` key or an `rbxassetid`; `color` tints it. Studs are off (`studs.image = "none"`) |
| `frame` | nil (the example sets the kit's `rivetFrame`) | a **9-slice overlay** on window bodies and headers (`scale`), item cards and nav buttons (`small`): rivets, brackets, tape, end caps. `{ image, slice = { x0, y0, x1, y1 } or Rect, scale, small, color, transparency }` |
| `palette` | muted `baseColors`, `hues`, `rarity`, `textStyles` | the preset's own colours, merged between the shared tokens and the game's overrides. Every meaning keeps its own hue at low saturation; bone text instead of pure white; the amber `cta` is the one warm note |
| `accents` | dark, dim versions | the colours components used to hard-code (below) |
| `sheen`, `shineAll`, `window.header.shine` | `false` | no glossy bands, no sweep but on the CTA, no sweep on a matte header |
| `font` | Oswald Bold | condensed: long labels fit, and it reads serious. Roblox ships it (`rbxasset://fonts/families/Oswald.json`; also Builder Sans, Builder Mono) |

**Accent tokens** (`theme.accents`; every preset has them, a game changes them with
`overrides.accents`). Toy and Glass keep the old values exactly:

| token | used by | Toy / Glass |
|---|---|---|
| `chevron.top / bottom / outline` | `Primitives/Chevron` (ComparePills) | `#FFFFFF -> #B9E4FF`, navy `#0D1032` |
| `price.limeIcon / cashIcon` | `PriceChip` icon tint | `#A4FF00` / `#7BEA3A` |
| `price.old / discount / discountStroke` | `PriceChip` struck-through old price | `#E8E8E8`, `#FF3737`, `#2B0000` |
| `cell.variant` or `cell.top / bottom / outline / rimTop / rimBottom / textStroke` | `ItemCell`'s plain cell | Toy white `#FFFFFF -> #F1F1F1`; Glass `variant = #3B4150` |
| `claimed.top / bottom` | `ItemCard` state `claimed` | `#18343B -> #032238` |
| `toastSuccessStroke` | `Toast` kind `success` | `#0B5A00` |
| `closeStroke` | `CloseButton`'s X | Toy `#3A0707`, Glass `#0F1133` |
| `badge.stamp / stampFill` | `Badge` kind `stamp` | `#FF2437`, `#1A0004` |
| `slash.fill / outline` | `IconButton`'s off slash | `#FF2437`, `#3E0006` |
| `knob` | `Toggle`'s knob | `#F4F4F4` |

**Icon swaps** (`overrides.icons = { check = "rbxassetid://...", lock = MyLockElement }`): the kit
draws a few shared cartoon glyphs by itself (check, lock, plus, coin, star...). `Primitives/Icon`
looks a key up in `theme.icons` first, so a grim game swaps them in one place.

**The example** `gallery/src/Themes/WornWasteland.luau` is a whole GameTheme on Worn: rust, ash
grey, ochre and a dim oxide teal, bone-white Oswald, an amber CTA, the kit's grain tinted rust and
the rivet frame. Copy it over a game's `GameTheme.luau` and change the colours. The gallery shows
it as the **Wasteland** preset next to **Worn**.

Do: mock 3-4 directions before picking the colours; keep one hue family per nav button; keep the
CTA the brightest thing on screen; check text over the texture on a phone. Don't: put a candy
accent back in (a lime price, a white-blue chevron) by hand-colouring a component; use a texture
stronger than ~25% (transparency under 0.75); hide the hue meanings under a single brown.
