# Teardown: game4 (motorcycle speed sim) — menus, HUD buttons, cards, rows, motion

Source: 38 screenshots in a private `menus\game4\` folder (not in the repo; all opened and looked at). One game4
fullscreen shot from `fullscreen UI\` (`20261119231450`, 1902x1000) was also opened to anchor scale and HUD layout.
Crops: `references/game4/` (git-ignored, 24 files, listed at the end).

This game and game3 are the user's favourites. game4's look is **saturated vertical gradients, a fixed-width dark
outline in a darkened tint of the fill colour, a 2-3 px light inner rim, a thicker bottom outline (the lip), a faint
Lego-stud texture on everything, and white heavy text with a black stroke and a small drop shadow.**

**How the numbers were made.** Pillow + numpy scripts (`python -I`) in the scratchpad `teardown\g4\`:
- `runs.py`: run-length colour scans along a row or column. Outlines, rims, gradient stops and text strokes come from these.
- `corner.py`: fits a circle to the outline's outer edge to get corner radius.
- `period.py` / `phase.py` / `tile.py`: autocorrelation and ASCII maps of the stud texture.
- `bbox2.py`, `tilt.py`, `raydiff.py`, `bikeshift.py`, `hue.py`: sizes, hover scale, and what changed between frames.

**Scale.** The game4 fullscreen shot is a 1902x1000 windowed capture. The HUD crop (#28) matches it 1:1: level bar 687x58
in both, boost buttons 193x62 in both. So the menu crops are raw captures from a viewport about **1000 px tall**.
- **Sizes are normalised to a 1080 px tall screen (raw × 1.08)** unless marked *raw*.
- #1 is the same Daily Rewards window as #33, but 0.89× the size (the game window was smaller). #33 is the reference.
- **Outline and text-stroke widths are the same raw px in both #1 and #33** (3 px), although the windows differ in size by
  12%. So strokes are fixed-pixel `UIStroke`s that do not scale. Stroke values below are raw (3 raw ≈ 3.2 at 1080, so use 3).
- Colours are exact samples (hex). "→" means a vertical gradient, top → bottom, unless it says otherwise.

---

## 1. Inventory

Files are `Pasted image 2026111923xxxx.png`, numbered in sort order. Timestamps (hhmmss) are in the names:
#4 → #5 are 87 s apart, #1 → #2 about 3 s apart (shown by the countdown timers).

| # | File (time) | Screen / menu | Components visible |
|---|---|---|---|
| 1 | 231210 | Daily Rewards (smaller capture) | Window with cyan header and calendar icon (tilted), red close button; 7 day cards: orange (wins), blue (speed), diagonal rainbow (Day 6), tall rainbow Day 7 (bike); "Claim!" label on Day 1; countdown timers |
| 2 | 231225 | Daily Rewards a moment after claiming Day 1, over gameplay | Claimed Day 1 card (dark teal, big green check, grey text); floating gold popups "+1.5k Speed!" and "Level Up! (0 > 13)" over the window; big top hint text "Ride up the hill to the WIN pad!"; pointer hovering the close button; no backdrop dim |
| 3 | 233418 | "Gift Phoenix Bike!" player picker | Cyan header with gift icon; full-width blue player rows (round avatar headshot, @name, green "GIFT!" button); grey scrollbar |
| 4 | 233434 | Exclusive Shop (top) | Gold header with basket icon; centred section label "Exclusive Motorcycles"; featured banner card (gold gradient, sunburst, bike art, "Phoenix Bike" gold title, pink "1,591/2,500 Remaining", aqua gift button, green Robux price button "1080"); 3 item cards (teal Police, red Lava, pink Dragon) with sunburst, name on top, gift button and Robux price |
| 5 | 233601 | Exclusive Shop (scrolled) | Same item cards; "Win Packs" section; orange win-pack cards (trophy, triple trophy, treasure chest) with gift and price |
| 6 | 233646 | Trails (top) | Magenta header with trail icon; trail rows: green Hacker ("Admin Abuse" pink tag), rainbow Rainbow Trail (red struck-through old price "1599" + purple Robux button "180"), orange Flaming; shoe icon + "x5 Speed" stat |
| 7 | 233701 | Trails rows | Purple row with pink "Daily Reward" source tag; orange row with green "Equip" button |
| 8 | 233712 | Trails rows | Lime and blue rows, each with **two stacked price buttons**: orange wins price (trophy "1.5k") over purple Robux price ("27") |
| 9 | 233804 | Rebirth | Pink-red header; red warning text; "Rebirth 3 → Rebirth 4" compare rows (blue speed chips, orange max-level chips, light-blue chevron arrows, icons overlapping chips); orange progress bar "Level 65/100"; **disabled** dark-green "Rebirth" button; rainbow premium "Skip Rebirth" with "KEEP LEVELS!" straddling its bottom edge |
| 10 | 233833 | Pets | Cyan header with counters (paw "3/3", backpack "4/50"), each with a tiny green "+" button; white pet cards with an equipped check overhanging the corner; grey inset side panel (name, big card, green "Unequip", red "Delete"); footer "Equip Best" (green) and "Unequip All" (red) |
| 11 | 233845 | Titles (top, Death Milestones) | Gold header with crown icon; centred section label; red rows (trophy, title, requirement, green progress bar on grey track, grey "Locked" button); scrollbar |
| 12 | 233916 | Titles (scrolled) | Red rows (long title squeezed to a smaller size), section "Speed Milestones", blue row with red "Unequip!" |
| 13 | 233931 | Titles: Speed rows | Blue rows: "Owned" text, red "Unequip!", green "Equip" |
| 14 | 233954 | Titles | Blue row with progress "6.86m/20m" + Locked; section "World Unlocks"; lime row |
| 15 | 234010 | Titles: World rows | Lime rows: Equip; progress "2/3" + Locked |
| 16 | 234022 | Titles: Rebirth Milestones | **Damaged PNG** (bad chunk; opened from a re-encoded copy; the bottom 40 px are black). Purple rows, progress 3/5, 3/10 |
| 17 | 234025 | Titles: Rebirth Milestones (complete copy of #16) | Purple rows with progress + Locked |
| 18 | 234041 | Titles | Purple row Eternal Rider (3/15); section "Distance Traveled"; orange row (Equip) |
| 19 | 234136 | Titles (top, "Currently Using") | Blue row with red "Unequip!"; Death Milestones red row |
| 20 | 234151 | Titles: Speed Milestones | Blue rows |
| 21 | 234202 | Titles: World Unlocks | Lime rows |
| 22 | 234216 | Titles: Distance Traveled | Orange rows |
| 23 | 234225 | Titles: Boulder Survival | Grey rows (grey also means a neutral category) |
| 24 | 234239 | Titles: Playtime | Red-to-orange rows (gradient runs the other way: red top, orange bottom); progress 100/120. **Bottom of file is black (truncated)** |
| 25 | 234252 | Titles: Wins Earned | Orange rows. **Bottom 120 px black (truncated)** |
| 26 | 234254 | Titles: Wins Earned (complete) | Orange rows |
| 27 | 234310 | Titles: Motorcycle Collection | Magenta rows |
| 28 | 234340 | HUD bottom bar | "Speed: 7.42m" text, purple "x2.8 Multiplier" / "x2 Speed" side labels, white level bar with a small cyan fill ("Level 69", "7.26k/301.71k"), boost buttons +100K (blue), +1M (purple), +10M Speed (orange, **hovered, 6% bigger**), "+" (green) with a shoe icon behind each label |
| 29 | 234347 | "More Speed" window | Cyan header with shoe icon; 4 full-width product buttons (orange, green, purple, rainbow), label centred over a shoe icon |
| 30 | 234359 | HUD wins counter (tiny crop) | Trophy icon with a green "+" badge on its corner; gold gradient number "2.11k" with dark brown stroke |
| 31 | 234445 | Inventory (empty) | Orange-red header with backpack icon; empty white body showing the L-stud texture and the frame |
| 32 | 234523 | Fullscreen gameplay: Trolls + spectate | Right-docked panel (purple header with devil icon, 5 stacked action buttons orange/blue/purple/red/grey); bottom-centre spectate bar (blue arrow buttons, blue name pill, "Spectating:" label, standalone red close above); world popups "+560" with shoe icons |
| 33 | 234623 | Daily Rewards (reference capture) | Same as #1 at full size; Day 1 claimed state |
| 34 | 234647 | Spin wheel | Lava-ring wheel (6 segments with % odds and item art), crystal pointer on top; buy ladder right of the wheel (blue 27 "Buy 1", orange 45 "Buy 3", purple 72 "Buy 5", rainbow 180 "Buy 10" + tilted green "BEST!" tag), middle two pushed right to follow the wheel's curve; big green "Spin (0)"; gold countdown "+1 Free Spin in: 17:25:22"; standalone close |
| 35 | 234718 | Free Rewards | Cyan header with gift icon; blue sunburst "FREE REWARD" card (green gradient text, shoe art, "+1,000 Speed"); "Complete:" with 2 grey task buttons (thumbs-up, star icons overhanging the left edge); green "Claim" |
| 36 | 234801 | Dog Egg odds + keybinds | White panel with no header, title "Dog Egg" straddling its top edge; 6 white odds cards (name, pet art, %); trophy + gold "220" cost; keybind tiles E (blue) "Open", R (orange) "x3 Open", Q (red) "Auto" with labels straddling the bottom edge; standalone close outside the panel's top-right |
| 37 | 234828 | Crab Egg odds | Same layout, cost "11k"; **pointer on the close button (4% bigger than in #36)** |
| 38 | 234838 | Cow Egg odds | Same layout, cost "3.2k" |

---

## 2. Component anatomy

### 2.0 The shared "stud bevel" recipe (applies to every coloured surface)

Layers, back to front:
1. **Lip.** The bottom part of the outline is thicker than the top: top 2-3 raw px, bottom 4-5 raw px (small and medium
   controls), up to 7-8 raw px on big controls (Spin, spectate arrows). Same colour as the outline. Build it as a copy of
   the shape in the outline colour, offset down by +2 px (small/medium) or +4 px (large). No soft drop shadow anywhere.
2. **Outline.** 3 raw px on all sides (2 on small cards and chips, 4 on title rows and the Spin button). The colour is
   **the fill hue darkened to about 15-25% brightness** (green `#003E00`, red `#3E0000`, blue `#001144`, orange `#432100`,
   purple `#2A003C`). Pure black `#000000` is used for windows, title rows, white cards, grey and rainbow pieces.
3. **Fill gradient.** Vertical, 3 stops. The top is lighter and shifts toward yellow or cyan; the bottom is the most
   saturated. The steps between the three stops are about the same size.
4. **Stud texture** (see §3.7). Tiled over the fill: a square stud with a dark "L" (left and bottom edges) and a light
   top-right. About 6-10% black for the L and 6-10% white for the highlight on coloured fills; only the L shows on white.
5. **Inner rim.** 2-3 raw px band just inside the outline on all four sides, in a **pale tint of the fill** (e.g. green
   `#BBFF77`). It reads as a bevel edge and is the main "glossy plastic" cue. Title rows use a 2 px rim *darker* than the
   fill instead (flatter look for big surfaces).
6. **Shine sweep** (animated, §5). Not caught in any still. Overlay clipped to the shape.
7. **Content.** Icons, then label. Labels are white, 3 px black stroke, plus a 2 px downward drop shadow (see §2.14).

### 2.1 Window (Daily Rewards, Shop, Trails, Rebirth, Pets, Titles, Inventory, More Speed, Free Rewards, Gift)

- **Structure: a header bar sitting on top of a narrower body.** The header is full width. The body is inset
  **15 px** (14 raw) on the left and right, so the header sticks out on both sides like a lid (#31: header x 13→710, body
  x 27→702). The body's top edge is hidden under the header.
- **Overall size.** #31 Inventory 697x585 raw → **753x632**. #9 Rebirth about 770x575 raw. #11 Titles about 940x710 raw
  (largest). Aspect 1.2-1.35:1. That is 36-50% of screen width and 58-71% of screen height. Centred.
- **Header.** Height 86 raw → **93** (75-103 raw across windows; 14.7% of the window height in #31). Radius 18 raw
  → **19**. Black outline 3 raw. Inner rim 2-3 px top and bottom (lighter tint). 3-stop gradient. Square stud texture,
  tile 22 raw → **24**. Header colour depends on the menu (see tokens).
  - **Icon:** left, inside the header, about 80% of header height (70 raw in an 86 header), 9 raw from the left edge.
    Usually tilted a little (calendar ≈ -12°). Icon art has a **dark navy/purple outline** (`#0D1032`-`#191133`), not black.
    The trail icon in #6 sticks out past the header's left edge.
  - **Title:** left-aligned, about 12 raw after the icon, vertically centred. White, cap height 28-29 raw (TextSize ≈ 43
    at 1080), 3 px black stroke + 2 px down shadow. Optional header content: counters with icons and "+" buttons (#10).
  - **Close button:** square, inside the header on the right, 56x60 raw → **60x65**, about 13 raw from the header's top and
    right edges. See §2.4.
- **Body.** White `#FFFFFF` with the grey L-stud texture (`#EBEBEB`-`#ECECEC` L lines, tile 24-26 raw → **26-28**). Black
  outline 3 raw on the sides, **4-5 raw at the bottom** (lip). Light grey inner rim 2-3 raw (`#C8C9C8`-`#CACACA`) inside the
  outline. Radius 14 raw → **15**. Padding to content 16-17 raw (Pets, Daily) to 30 raw (Titles rows, beside the scrollbar).
- **No drop shadow, no backdrop dim, no blur.** The world stays fully visible and bright behind every menu (#2, #3, #4, #34).

| Window | Header gradient (rim / top / mid / bottom / bottom rim) |
|---|---|
| Cyan (Daily, Gift, Pets, Free Rewards, More Speed) | `#6EE5FF` / `#5EFAE8` (teal-ish) / `#2FCCFF` / `#08AAFC`-`#09BEFF` / `#50E9FF`-`#6DFEFF` |
| Gold (Exclusive Shop, Titles) | `#FFEF6B` / `#FCEB6D` / `#FFD742`-`#FFBD2D` / `#FE9613`-`#FD8801` / `#FFEE66` |
| Pink-red (Rebirth) | `#FF6B7C` / `#FC3E87` / `#FD285D` / `#FC0536` / `#FF6C6F` |
| Magenta (Trails, Trolls panel) | `#FF6CE3` / `#F95FF9` / `#D427FD` / `#BE07FF` / `#FE6CE2` |
| Orange-red (Inventory) | `#FF926A` / `#FB853F` / `#FF6715` / `#FD5502` / `#FF9665` |

### 2.2 Inset side panel (Pets detail)
Grey `#A6A6A6` flat fill, rim `#CACACA` 2 raw, black outline 3 raw, bottom 6 raw, radius 19 raw → **20**. Holds a title
(white text), a big white item card, and stacked full-width buttons (Unequip green, Delete red), 70 raw tall with a 10 raw gap.

### 2.3 Buttons (text buttons, all colours)

- **Size.** Standard row/action button 70-72 raw tall → **76-78** (Equip 241x71, Locked 242x72, Trolls 318x70).
  Price buttons 68 raw → **73**. HUD boost 62 raw → **67** (193 wide → 208). Buy ladder 84 raw → **91** (272 wide → 294).
  Primary CTA "Spin" 340x101 raw → **367x109**.
- **Radius.** 14-16 raw → **15-17**. A larger CTA uses 21 raw → **23**.
- **Outline** 3 raw (Spin 4). Bottom lip 4-5 raw (Spin 7). **Rim** 3 raw (2 on small HUD buttons).
- **Label.** Centred, white, cap height 26 raw (37% of button height; TextSize ≈ 40 at 1080), 3 px black stroke, 2 px shadow.
- **Icon in a button.** Robux and trophy icons sit left of the number, about 0.55× button height, with their own black
  outline. On product buttons (More Speed #29, HUD #28, chips #9) a big icon (shoe, star, rebirth orb) sits **centred
  behind the label**, about 1.0-1.2× the button height, and pokes out above the top edge. The label is drawn over it.

| Variant (meaning) | Outline | Rim | Top | Mid | Bottom | Seen in |
|---|---|---|---|---|---|---|
| Green — buy, claim, equip, confirm | `#003E00` | `#BBFF77` | `#E6FC47` | `#7FFD4A` | `#18FD4A` | Equip, Claim, Equip Best, Unequip, price 1080 |
| Green lime — big CTA | `#003E04` | `#B8FF76` | `#EBFA17` | `#C3FC01` → `#85FD00` | `#4CF101` | Spin, GIFT! (`#EDFB01`→`#9BFD00`→`#59FE07`) |
| Red — danger, delete, unequip | `#3E0000` | `#FC7474` | `#FF4464` | `#FF2437` | `#FD070E` | Delete, Unequip All, Unequip!, Kill (`#FF5583`→`#FF2B48`→`#FD090F`, rim `#FF6B72`) |
| Blue — info, secondary, navigation | `#001144` / `#001C3E` | `#65E0FF` / `#77DDFF` | `#56F0FF` | `#2BBEFF` | `#068BF8` | Freeze, Buy 1 (`#4BF4FF`→`#34D1FE`→`#0E9CF0`), +100K, spectate |
| Orange-gold — in-game currency (wins) | `#432100` / `#3E1C00` | `#FECE78` | `#FDEA46` | `#FDC42F` | `#FB980D` | Wins price, Fling (`#F6EA67`→`#FFBB2D`→`#F88D06`), Buy 3, +10M |
| Purple — Robux / premium | `#2A003C` / `#330044` | `#EE76FF` | `#FD44FE` | `#D423FA` | `#B40FFC` | Robux price, Jumpscare, Buy 5, +1M |
| Grey — locked, neutral | `#000000` / `#272727` | `#CCCCCC` | `#EBEBEB`-`#F7F7F7` | `#D6D6D6` | `#AFAFAF`-`#ADADAD` | Locked, Slow, task buttons |
| Rainbow — best value | `#1E0000` (near black) | none visible | horizontal: `#E81200` `#FF4C00` `#FFAF00` `#FFF200` `#00FD69` `#00FFD8` `#0976F6` `#A400FF` `#D800FE` `#FA00DA` `#FD0076` `#E70029` | | | Buy 10, Skip Rebirth, +1B Speed |
| Aqua — gift (send to a friend) | `#001C3E` | `#77FFEE` | `#1DF9C6` | `#08F2CF` | `#0AC2EA` | square gift-icon button |
| **Disabled** (green that can't be pressed) | `#002402` | `#6D9645` | `#89942B` | `#4B952C` | `#119630` | "Rebirth" when the level is too low (#9) |

Disabled = the same button with its fill **darkened to about 55% and desaturated**. The rim gets the same treatment. The
label stays white. There is no grey overlay and no lock icon.

### 2.4 Close button
- **In a header:** 56x60 raw, radius 13 raw → **14**. Outline dark maroon `#440000`-`#470000` (2-3 raw), bottom 4 raw.
  Fill `#FF5496` (pink-red) → `#FF4C8C` → `#FE2848`. Bottom inner rim `#FD8A98`.
  **Square stud texture**, a tile of about 19 raw (4x4 studs on the face). "X" glyph white, with a maroon stroke
  (`#350707`-`#471A1A`, 3 raw) and a deeper maroon shadow underneath.
- **Standalone** (spin wheel, egg odds, spectate): the same design, larger: 83x86 raw → **90x93** (#32), 67x72 raw (#36).
  It floats just outside the top-right corner of the thing it closes.
- **Hover:** in #37 the egg close is 70x75 raw against 67x72 when not hovered (**+4-5%**). Colour does not change.

### 2.5 Square keybind tiles (egg E / R / Q)
110x113 raw → **119x122**, radius 14 raw → **15**, gap about 55 raw between tiles. Outline 2 raw (navy `#001F3F`, brown
`#462603`, maroon `#400000`), rim 2 raw. Square stud texture. Fills: blue `#59EEFE`→`#3DD5F7`→`#098FFF`, orange
`#FDE854`→`#FFB82D`→`#FF960D`, pink-red `#FF559A`→`#FE2C6D`→`#FF0437`.
The key letter is white, cap 49 raw → **53** (TextSize ≈ 75), black stroke 5-6 raw. The action label ("Open", "x3 Open",
"Auto") is white with a **dark navy-purple stroke `#160227`** and **straddles the bottom edge** (half outside).

### 2.6 HUD buttons
- **Boost buttons** (#28): 193x62 raw, outline 2 raw top / 4 bottom, rim 2 raw. Blue `#5BF8F8`→`#29BEF8`→`#0C8EFF`,
  purple `#F159FB`→`#C41EFC`→`#B407FE`, orange `#FFEA58`→`#FFDC47`→`#FF7006` (outline `#3E0B00`). A square "+" button
  (58x64 raw, green `#ECF64A`→`#29FA07`, outline `#0A3D00`) ends the row. Gap 13 raw.
- **Menu grid tiles** (fullscreen shot): about 100x98 raw coloured squares, 2 columns x 3 rows on the left edge, gap about
  14 raw. Icon fills the tile, white label **straddles the bottom edge**.
- **Wins counter** (#30): trophy icon (navy outline) with a small green "+" badge overlapping its bottom-right corner,
  then a big gold number.
- **Level bar** (#28): 687x58 raw → **742x63**, radius about 15. Track white `#F8F8F8`→`#D9D9D9`→`#BBBBBB` with studs, rim
  `#D9D9D9`, black outline 3 raw top / 4 bottom. Fill cyan `#04CCFE` (a blue gradient in the fullscreen shot) with a 2 raw
  black edge. Labels are inside the bar: "Level 69" on the left, "7.26k/301.71k" on the right, white with black stroke.
- **Stat label** above the bar: "Speed: 7.42m", white, cap about 26 raw. Side labels "x2.8 Multiplier" and "x2 Speed" are
  purple `#C600FF` with a 2 raw black stroke, cap about 14 raw.

### 2.7 Daily reward card (#33)
Card 162 raw wide (→ **175**), tall card 215x337 raw (→ 232x364), gap 20 raw, radius 13 raw → **14**. The outline matches
the hue: orange `#432200`, blue `#001143`, rainbow `#000000`. Top 2 raw, bottom 4 raw. Light rim 2-4 raw (`#FBEA62` orange,
`#72E2FE` blue).
- Orange (wins reward) `#FFF154`→`#FFB32B`→`#FF7503`. Blue (speed reward) `#54EFFF`→`#2FBBFD`→`#028AFF`.
- Day 6 is a **diagonal rainbow**. Day 7 is a **vertical rainbow** (red top → yellow → green → cyan → blue → purple → pink
  bottom; hue 9° → 331°). It was measured in #1, #2 and #33 and is **identical every time**, so it is static.
- Content: "Day N" label **straddles the top edge**. Countdown "(1d 23:59:20)" under it, white with black stroke. Reward art
  in the centre, about 60% of the card width. Reward text along the bottom ("+5,000 Speed", "+15 Wins", "Metalline Bike").
- **Claimed state:** fill becomes dark teal `#18343B`→`#032238` with outline `#000410`, the art is greyed out with a big
  green check on top, and the reward text turns grey `#7F7F7F` (still with a black stroke).

### 2.8 Shop item card (#4/#5)
About 220x225 raw (→ 238x243), radius 16 raw → **17**, black outline 2-3 raw, light rim 2 raw.
- Fills: teal `#48FCD4`→`#40DDE4`, red-orange `#FF7725`→`#FF5420`, pink `#FF4588`→`#FF3B66`, orange (win packs).
- Each has a **sunburst**: lighter rays (about +20-30 brightness, e.g. `#74E2EE` on teal) fanning out from behind the art.
- Name centred at the top (white, black stroke). Art is big and overflows the name line. Bottom-left: aqua gift button
  56x56 raw. Bottom-right: Robux glyph + price as **bare white text** (no button).
- **Featured banner** (Phoenix Bike): full width, gold `#FCF704`→`#FFCB00`→`#FF9E02`, rim `#FFD369`, black outline 3 raw,
  sunburst. Gold title text with black stroke on the right. "Remaining" limited-stock text in hot pink `#FF035C` with black
  stroke. Gift button + wide green Robux price button.
- **Item art moves between frames.** #4 and #5 are 87 s apart. Their sunburst and gift buttons are pixel-identical, but
  every bike's edges differ (mean error 4-23 after the best shift, rotation or scale). So the art is animated (idle wobble or
  a turning 3D ViewportFrame) while the card and rays stay still.

### 2.9 Pet / odds card (white card)
Pets grid card 110x112 raw (→ 119x121), pitch 121 raw (gap 11). Egg odds card about 113 raw square. Radius 14 raw → **15**.
White with L studs, black outline 2 raw, bottom 4 raw, **light grey rim `#DCDCDC` 2-3 raw**.
- Name at the top: white, black stroke, cap 14 raw. Long names shrink ("Boston Terrier" and "Golden Retriever" are tiny).
- Art in the middle. Stat at the bottom: shoe icon + "x1.08", or the odds "54%".
- **Equipped:** a green check icon **overhangs the top-right corner**. There is no border change.
- The odds cards use **no rarity colours** at all: rarity is only shown by the % and the egg's world label.

### 2.10 Title / trail / player rows (full-width list rows)
- **Title rows:** about 204 raw tall (→ **220**), radius 21 raw → **23**, black outline 4 raw on all sides (no lip), rim
  2 raw *darker* than the fill. Gap between rows 11 raw. Category gradients:

| Category | Top → mid → bottom |
|---|---|
| Death (red) | `#F85B5B` → `#FF4445` → `#FF060A` |
| Speed (blue) | `#00E8FF` → `#00B2FF` → `#0078F9` |
| World (lime) | `#F6FF00` → `#8AFF00` → `#1FFF00` |
| Rebirth (purple) | `#DF00F8` → `#9D00FF` → `#6F00FF` |
| Distance / Wins (orange) | `#FFDA5F` → `#FF9932` → `#FF5806` |
| Playtime (red → orange, reversed) | `#FF0300` → `#FF2901` → `#FF4F02` |
| Boulder (grey) | `#C7C7C7` → `#9B9A9B` → `#676767` |
| Motorcycle (magenta) | `#F952FE` → `#FD18E5` → `#FF06DE` |

  Layout: trophy art on the left (about 0.6× row height, navy outline). Title (cap about 29 raw) and requirement (cap
  about 25 raw) stacked. Then either "Owned" (white) or a progress bar (§2.11). The action button is top-right (242x72 raw):
  green Equip, red "Unequip!", or grey Locked.
- **Trail rows** (#6-#8): about 180 raw tall, same build. Fill matches the trail's colour (green, horizontal rainbow,
  purple `#E000FF`-ish, orange, lime, blue). Name top-left (big). Art centre-left. Shoe icon + "x2.5 Speed" bottom-left.
  Right side has one of: a price stack (orange wins button over purple Robux button, each 221x62 raw, gap 13), a single
  "Equip", a struck-through old price + new Robux button, or a source tag ("Daily Reward", "Admin Abuse": hot-pink
  `#FF07A1`→`#FF0244` gradient text with black stroke).
- **Player rows** (#3): 140 raw tall, blue `#53F4FE`→`#2ABFFD`→`#038DFA`, outline navy `#001141` 3 raw / 4 bottom, light rim
  `#67E0FF` 3 raw, radius about 16. Round avatar headshot (no frame) on the left, "@name" top, green "GIFT!" button
  bottom-right.

### 2.11 Progress bar
About 492x59 raw (titles, → 531x64) and 642x60 raw (rebirth), radius 15 raw → **16**.
- **Track:** black outline 3 raw (bottom 4), rim `#D3D3D3` 2 raw, `#F4F4F4`-`#F7F7F7` → `#D8D8D8` → `#BDBDBD`, with studs.
- **Fill:** a separate rounded bar on top of the track, with its own dark outline (green `#0D3103` / orange `#311701`,
  3 raw), its own light rim (`#9CFE81` / `#FFEB7C`, 3 raw) and gradient (green `#EAFE12`→`#86FE01`→`#34FD0B`, orange
  `#FEE10C`→`#FEA801`→`#F3780A`). Studs show on the fill too. At low % the fill is a short capsule, about 40 raw minimum.
- **Label:** "6/10", centred on the whole bar (not on the fill), white with a 2-3 raw black stroke, cap about 22 raw.

### 2.12 Stat chips + arrows (Rebirth compare)
Chips 246x73 raw, radius about 14. Blue: outline `#001C3E`, rim `#77DDFF`, `#46F4FE`→`#23CAFE`→`#09A6FF`. Orange: outline
`#422100`, rim `#FFCF7A`, `#FEEC41`→`#FF990D`. The icon (shoe, star) sits behind the centre of the text. Between old and new
value: a light chevron arrow (white `#FDFFFF` → `#58D2FF` gradient, navy outline `#111133`).

### 2.13 Badges, tags, labels
- **"BEST!" tag** (#34): no plate. Lime gradient text `#BBFF00`→`#5FFF00`, black stroke, **rotated about +15°**, overhanging
  the top-right corner of the rainbow Buy 10 button.
- **Under-button caption** ("Buy 1", "Buy 3"...): orange `#FFA700` flat text with a 3 raw black stroke. It **straddles the
  bottom edge** of its button.
- **"KEEP LEVELS!"**: green gradient text `#C6FF00`→`#44FF00`, 2 raw black stroke, straddling the bottom of Skip Rebirth.
- **Strike-through old price:** red `#FF0124` text with dark `#2B0000` stroke and a red diagonal line through it, set above
  the new price button.
- **Limited stock** "1,591/2,500 Remaining": pink `#FF035C`, black stroke 3 raw.
- **Counter in a header** (#10): icon + "3/3" white big text + tiny green "+" button (35x35 raw, outline about 2 raw `#043A00`).
- **Section label** ("Death Milestones", "Win Packs"): centred white text on the body, cap 33 raw (TextSize ≈ 51), black
  stroke 3 raw. No divider lines.
- **Overlay text that straddles an edge** is a signature: day labels, egg title, keybind labels, Buy captions, KEEP
  LEVELS, menu-tile labels.

### 2.14 Text
- **Font look:** heavy geometric sans, Montserrat Black / ExtraBold (Roblox built-in Montserrat; GothamBlack-like). Not
  rounded. Mixed case for titles and buttons; ALL CAPS only for shouty tags (GIFT!, BEST!, KEEP LEVELS!, FREE REWARD).
- **Default style:** fill `#FFFFFF`. Stroke `#000000` 3 raw (2 raw when cap < 20). **Plus a 2 raw drop shadow straight
  down**: the stroke measures 3 raw at the top and sides but 5-6 raw at the bottom of every white label.
- **Accent text has a vertical gradient fill:**
  - gold numbers and popups: `#FEC600`→`#FFA600`→`#FF8400`, stroke dark brown `#2D0100` / `#1E1500` 3-4 raw;
  - floating "+1.5k Speed!" / "Level Up!": `#FED351`→`#F0C322`, stroke `#4C2800`;
  - free-spin countdown: `#FFCC00`→`#FFBF00`, black stroke.
- **Cap heights** (raw → 1080; TextSize ≈ cap / 0.70): window title 28 → 30 (≈43); section label 33 → 36 (≈51); row title
  29 → 31 (≈45); row subtitle 25 → 27 (≈38); button 26 → 28 (≈40); price 25 → 27 (≈38); day label 20 → 22 (≈31); small
  card name 14 → 15 (≈21); keybind letter 49 → 53 (≈75).
- Long text shrinks to fit (TextScaled-like): "Professional Survivorn't" is about 70% of the size of the other row titles.

### 2.15 Scrollbar
Plain: thumb flat grey `#7F7F7F`, 8 raw wide, about 31 raw tall, no outline, no track, about 8 raw inside the body's right
edge. This is the Roblox default look. It is the one un-styled piece.

### 2.16 Popups / feedback
- **Reward popups** (#2): gold gradient text "+1.5k Speed!" then "Level Up! (0 > 13)", stacked, drawn **over** the window,
  roughly at window-title size. In the fullscreen shot "Level Up! (28 > 29)" is at the top-centre.
- **World popups** (#32): "+560" white with a black stroke, with a shoe icon, several stacked and fading (one faded copy
  visible behind).
- **Top hint** (#2): a very large white sentence with a black stroke at the top-centre ("Ride up the hill to the WIN pad!").

### 2.17 Spin wheel (#34)
Custom art (lava ring with rocks, crystal pointer). Segment labels are rotated along the radius, white or tinted, with a
black stroke. % odds near the hub. The buy ladder sits beside the wheel. Spin CTA below, countdown below that. Standalone
close at the top-right.

---

## 3. Tokens (proposed, 1080-normalised)

### 3.1 Semantic colours
"Outline" = stroke colour; "rim" = 2-3 px inner highlight.

| Token | Outline | Rim | Top | Mid | Bottom | Use |
|---|---|---|---|---|---|---|
| `success` (green) | `#003E00` | `#BBFF77` | `#E6FC47` | `#7FFD4A` | `#18FD4A` | buy, claim, equip, confirm |
| `success.cta` (lime) | `#003E04` | `#B8FF76` | `#EBFA17` | `#C3FC01` | `#4CF101` | the one big CTA per screen |
| `danger` (red) | `#3E0000` | `#FC7474` | `#FF4464` | `#FF2437` | `#FD070E` | delete, unequip, kill |
| `close` (pink-red) | `#460000` | `#FD8A98` (bottom) | `#FF5699` | `#FF3C6D` | `#FD2344` | close X only |
| `info` (blue) | `#001144` | `#65E0FF` | `#56F0FF` | `#2BBEFF` | `#068BF8` | secondary, navigation, speed |
| `currency` (orange-gold) | `#432100` | `#FECE78` | `#FDEA46` | `#FDC42F` | `#FB980D` | in-game currency price |
| `premium` (purple) | `#2A003C` | `#EE76FF` | `#FD44FE` | `#D423FA` | `#B40FFC` | Robux |
| `neutral` (grey) | `#272727` / `#000000` | `#CCCCCC` | `#F7F7F7` | `#D6D6D6` | `#ADADAD` | locked, neutral |
| `rainbow` | `#1E0000` | — | horizontal 12-stop hue gradient (§2.3) | | | best value, top tier |
| `gift` (aqua) | `#001C3E` | `#77FFEE` | `#1DF9C6` | `#08F2CF` | `#0AC2EA` | gift-to-friend |
| `disabled` | darken ×0.55, desaturate | | (green → `#89942B` / `#4B952C` / `#119630`) | | | can't press yet |
| `claimed` | `#000410` | — | `#18343B` | — | `#032238` | collected reward card |
| `surface` (window body) | `#000000` | `#CACACA` | `#FFFFFF` | | | + L studs `#EBEBEB` |
| `surface.inset` | `#000000` | `#CACACA` | `#A6A6A6` | | | side panel |
| `track` | `#000000` | `#D3D3D3` | `#F7F7F7` | `#D8D8D8` | `#BDBDBD` | progress track |

Header themes: see the table in §2.1 (cyan default; gold shop; pink-red rebirth; magenta cosmetics; orange-red inventory).

### 3.2 Rarity ladder (proposal)
game4 never shows a rarity frame; its colours come from category or theme. A ladder built from its exact gradients:

| Rarity | Gradient (top → bottom) | Outline |
|---|---|---|
| Common | `#C7C7C7` → `#676767` | `#000000` |
| Uncommon | `#F6FF00` → `#1FFF00` | `#003E00` |
| Rare | `#00E8FF` → `#0078F9` | `#001144` |
| Epic | `#DF00F8` → `#6F00FF` | `#2A003C` |
| Legendary | `#FFDA5F` → `#FF5806` | `#432100` |
| Mythic | `#FF4588` → `#FF3B66` (+ sunburst) | `#3E0000` |
| Secret / Best | rainbow (horizontal or diagonal) | `#000000` |

### 3.3 Outline / stroke widths (raw px, fixed, not scaled)
`stroke.sm` 2 (small cards, chips, HUD buttons) · `stroke.md` 3 (default: windows, buttons, headers, bars) · `stroke.lg` 4
(title rows, big CTA) · `lip.sm` +2 (bottom only) · `lip.md` +3 · `lip.lg` +4-5 (big CTA, spectate arrows) · `rim` 2-3
· `text.stroke` 3 (2 for small text) · `text.shadow` 0,+2.

### 3.4 Radii (1080)
`radius.sm` 14 (cards, close, keybind tiles, chips) · `radius.md` 16 (buttons, bars) · `radius.lg` 20 (window header,
panels) · `radius.xl` 23 (title rows, big CTA). These are fixed offsets, not a share of the height: a 63 px bar and a
364 px card both use about 14-16.

### 3.5 Spacing (1080)
Measured: card gap 12 (pets, rows) and 22 (daily), body padding 17-18 (pets, daily) to 32 (titles), header icon inset 10,
close inset 14, button stack gap 11-14, keybind gap 59.
Scale: `4, 8, 12, 16, 20, 24, 32, 48`. Defaults: list gap 12, grid gap 12-20, body padding 16 (24 for wide lists).

### 3.6 Text sizes (1080, Montserrat Black)
`text.xs` 21 (card names) · `text.sm` 31 (card labels, timers) · `text.md` 38-40 (buttons, prices, row subtitles) ·
`text.lg` 43-45 (window title, row title) · `text.xl` 51 (section label) · `text.key` 75 (keybind letter) · `text.hero`
about 60-70 (HUD stat, popups).

### 3.7 Texture assets needed
1. **Stud tile:** one square stud per tile; the stud is about 45% of the tile. A dark "L" on the left and bottom edges
   (2-3 px at 1080) and a light top-right face. Tile **24 px** on buttons and headers (21-22 raw), **26-28 px** on the white
   window body (24-26 raw). Opacity: L about 8% black on white (`#EBEBEB` on `#FFFFFF`), about 8-10% black + 8% white
   highlight on colour. Ship as a white-on-transparent and a black-on-transparent tile so it works on any fill.
2. **Square stud tile** for the close button and keybind tiles (bigger studs: a 4x4 grid on the face).
3. **Sunburst rays** (white, about 20-30% opacity, 12-16 rays) for item cards, featured banners and free-reward cards.
4. **Shine streak:** a soft white diagonal band (UIGradient transparency, see §5).
5. Icons with **navy outlines** (`#0D1032`): trophy, shoe, gift, Robux, paw, backpack, check, "+".

### 3.8 Shadow
None. No soft drop shadows on windows, buttons or cards. Depth comes only from the lip, the dark outline and the rim.

---

## 4. Layout and placement

Percentages are of the 1902x1000 game4 fullscreen capture.
- **Left edge:** wins counter (trophy + gold "2.11k") at y 29-34%, x 1-11%. Under it a **2x3 menu grid** (Shop, Rebirth,
  Trails, Pets, Worlds, Titles): x 1-12%, y 37-69%, tiles about 108x106 at 1080, gap about 15.
- **Top-right:** unframed icon shortcuts with labels (Daily Rewards calendar, Spin! wheel), x 90-99%, y 2-9%.
- **Right edge:** "Custom Speed" MAX input (blue, pencil icon overhanging its left), a rainbow "4x Speed" offer and an
  orange "2x Wins" offer (Robux price chip on the top-left corner), y 29-58%. Inventory and Troll tiles at y 60-70%.
- **Bottom-centre:** "Speed: x" stat text, purple multiplier labels, level bar (36% of screen width), boost buttons row.
  This is the only HUD in the middle of the screen, about 2% from the bottom.
- **Top-centre:** level-up and reward popups. The big hint sentence sits just below the Roblox topbar.
- **Menus** are centred windows (36-50% width, 46-71% height). **No dim, no blur.** The HUD stays visible around them.
- **Side panel** (Trolls #32): docked right, about 470x590 at 1080, about 2% from the right edge, vertically centred.
- **Spectate bar** (#32): bottom-centre. Arrow buttons 127 square, name pill 524x127 between them, gap about 25.
  "Spectating:" label straddles the pill's top. Standalone close (90x93) centred above.
- **Spin wheel** (#34): wheel centre-left. The buy ladder hugs the wheel's right side and **follows its curve** (middle two
  buttons 18-20 raw further right). CTA under the wheel; close top-right.
- **Egg odds** (#36-38): a white panel at about 45% width × 41% height, above a bottom row of 3 keybind tiles. Close
  floats outside the panel's top-right. The title straddles the panel's top edge.
- **Mobile:** every control is ≥ 60 px tall at 1080 (smallest: "+" counter buttons 38). Keybind tiles double as tap
  targets. The 2x3 left grid and the right offers leave the centre free. Keep the bottom bar clear of the thumbstick (the
  game puts it centred, not left).

---

## 5. Motion and sound

Stills can't show motion, but they constrain it. What the screenshots prove:
- **Hover scales up about 5-6% with no colour change.** #28: hovered "+10M Speed" is 207x66 raw against 193-195 x 62 for
  its unhovered neighbours and the same button in the fullscreen shot. #37: hovered close is 70x75 against 67x72.
  Nothing is rotated (top edges measured level), the outline and colours are unchanged, and the neighbours don't move.
- **Item art animates while the card stays still** (#4 → #5, 87 s apart: rays identical, bikes changed in a way no shift
  explains).
- **Rainbows are static** (Day 7 hue profile identical in #1, #2 and #33, minutes and hours apart).
- **Rewards produce stacked gold popups over the UI** (#2), and the claimed card swaps straight to its claimed style.
- **No shine band was caught** in 38 stills that include about 60 bevelled buttons. So the sweep is short and rare: it is
  on screen less than about 1/60 of the time.

Proposed timings (the user says game4 has a bevel shine, a slow galaxy-like background, and hover sound + animation):

| Effect | Spec |
|---|---|
| **Bevel shine sweep** | White overlay clipped to the button (CanvasGroup or the button's own UICorner), UIGradient with transparency 1 → 0.55 → 1 (peak about 45% white), band about 20% of the width, **rotation 20°**. Offset −1.2 → +1.2 over **0.55 s, Sine InOut**. Repeats every **4-6 s**, each button with a random 0-2 s phase so they never fire together. Window headers get the same effect at 0.9 s every 7 s. A hover fires one sweep at once. |
| **Galaxy background** | Behind the window body, item cards and featured banners. Two layers: (1) the stud texture pans diagonally, **1 tile per 8 s, linear, looping** (≈ 3 px/s at 1080); (2) a faint nebula/star layer (soft cyan, magenta and violet blobs plus small white stars, 6-10% opacity) that **rotates 360° in 90 s** and breathes ±4% scale over 6 s. Keep it under the 8% texture contrast so text stays clean. Sunburst rays: static, or 360° in 40 s or more. |
| **Hover** | Scale **1.00 → 1.06 in 0.12 s, Back Out** (overshoot about 1.2). Unhover 1.06 → 1.00 in 0.10 s, Quad Out. Play the shine once. Sound: a short soft "tick/pop" (30-60 ms), volume about 0.35, pitch random 0.95-1.05. Only on mouse/gamepad hover, not on touch. |
| **Press** | Scale to **0.94 in 0.06 s, Quad Out**. Optionally shift the face down by the lip height (2-3 px) so the lip shrinks. Release → 1.06 (if still hovered) in 0.14 s, Back Out. Click sound: a slightly lower, louder "plop" (volume about 0.5). |
| **Window open** | Scale 0.85 → 1.0 + fade in, **0.22 s Back Out**. Children stagger in 0.03 s apart (cards pop 0.9 → 1.0). Whoosh/pop sound. Close: 1.0 → 0.9 + fade out, 0.14 s Quad In. |
| **Item art idle** | Rotate ±4° (sine, 2.4 s period) and bob 3 px, phase offset per card. 3D art: ViewportFrame turning 360° in 8 s. |
| **Reward popup** | Gold text pops 0.6 → 1.1 → 1.0 (0.18 s), rises 50 px over 1.1 s, fades over the last 0.35 s. A second line follows 0.15 s later. Claimed card: art scales down + desaturates over 0.2 s, then the green check pops 0 → 1.15 → 1.0 (0.25 s Back Out). |
| **Number roll-up** | Counters (wins, speed) tween their value over 0.4-0.6 s, Quad Out, with a 1.0 → 1.12 → 1.0 pulse on the number. |
| **Progress fill** | Width tween 0.35 s Quad Out. When full, the bar flashes white (0.15 s). |
| **Countdown timers** | Tick every second, no animation. |
| **Badges** ("BEST!", "+" on counters) | Gentle pulse 1.0 ↔ 1.08 every 1.2 s, Sine InOut. "BEST!" can also wobble ±3° around its +15° tilt. |
| **Rainbow fills** | Static by default (matches the stills). Optional premium mode: UIGradient offset scroll, one full cycle in 6 s. |

---

## 6. Nuances and rules

**Do**
1. **Do** make the outline a darkened version of the fill hue (about 15-25% brightness: green `#003E00`, red `#3E0000`,
   blue `#001144`). Use pure black only for white, grey, rainbow and window surfaces.
2. **Do** add a 2-3 px **light inner rim** in a pale tint of the fill on every button, chip, header and card. It is the
   single biggest "polished plastic" cue in game4.
3. **Do** make the bottom outline 2-4 px thicker than the top (the lip). Never use a soft blurred shadow.
4. **Do** use 3-stop vertical gradients that get lighter and warmer/yellower at the top and fully saturated at the bottom
   (green goes yellow-lime → green; blue goes cyan → royal blue).
5. **Do** put the stud texture on every surface, white ones included, but faint (6-10%). On white show only the dark L.
6. **Do** keep stroke widths fixed in pixels (3 px). Scale sizes, not strokes.
7. **Do** give every white label a 3 px black stroke **and** a 2 px downward shadow. Gold numbers get a dark-brown stroke and
   a vertical gold gradient.
8. **Do** let labels straddle edges: day labels across the top, keybind/Buy captions across the bottom, tags across
   corners, icons poking out of buttons.
9. **Do** put a big themed icon behind a product button's label (shoe behind "+100M Speed") and let it break the top edge.
10. **Do** use colour by meaning consistently: green = do it / buy with currency, purple = Robux, orange-gold = in-game
    currency, aqua = gift, red = danger and close, grey = locked, rainbow = best value / top tier.
11. **Do** build windows as a header bar that sticks out 15 px past both sides of the white body, with the icon left
    (tilted), title left, close inside the header on the right.
12. **Do** show two price buttons stacked (currency over Robux) when an item can be bought both ways. Show a red
    struck-through old price above a discounted Robux button.
13. **Do** follow a curve when items hug a round element (the spin buy ladder bows out around the wheel).
14. **Do** show disabled as the same button darkened and desaturated (about ×0.55) with the label still white, and
    claimed as a dark teal card with a big green check and grey text.
15. **Do** keep the world visible behind menus (no dim or blur) and keep the HUD on screen.

**Don't**
1. **Don't** draw black outlines around saturated buttons. That is the flatter look the weaker games have.
2. **Don't** leave a gradient surface flat without the rim and the lip. Without them game4's buttons look like stickers.
3. **Don't** make radii a share of the height. Use fixed 14-23 px corners even on tall cards.
4. **Don't** use thin or rounded-bubbly fonts. Use heavy geometric (Montserrat Black), mixed case, white with a stroke.
5. **Don't** make the stud texture strong. Above about 10% contrast it fights the text.
6. **Don't** play shine sweeps on all buttons at once. Stagger them randomly and keep them rare (every 4-6 s, about 0.5 s long).
7. **Don't** change colour on hover. game4 only scales up (+5-6%) and plays a sound.
8. **Don't** use divider lines. Sections are separated by a centred big white section label and spacing.
9. **Don't** style the scrollbar as the hero, but do theme it. game4's grey default bar is its one un-styled piece, and
   the kit can do better (a thin rounded thumb in the header colour's outline tone).
10. **Don't** let long text overflow. Shrink it to fit (as "Professional Survivorn't" does), but not below about 70% of
    its row's normal size.

---

## Reference crops (`references\game4\`)

`window_rebirth_best.png`, `window_daily_rewards.png`, `window_titles_rows_progress.png`,
`window_inventory_empty_frame_texture.png`, `window_pets_header_counters_side_panel.png`, `window_free_rewards.png`,
`buttons_trolls_colour_set.png`, `buttons_more_speed_with_icon.png`, `buttons_buy_ladder_best_tag.png`,
`button_spin_primary_large.png`, `hud_level_bar_boost_buttons.png`, `hud_spectate_controls_close.png`,
`cards_shop_items_sunburst_price.png`, `cards_egg_odds_keybind_tiles.png`, `rows_trails_wins_robux_price_buttons.png`,
`rows_trails_rainbow_strike_price.png`, `row_title_progress_bar_locked.png`, `badge_wins_counter_gold_text.png` (4x),
and zooms: `zoom_close_button.png` (6x), `zoom_button_equip_bevel.png` (3x), `zoom_header_stud_texture.png` (5x),
`zoom_body_L_stud_texture.png` (6x), `zoom_window_corner_header_overhang.png` (6x), `zoom_gold_number_text.png` (6x).
