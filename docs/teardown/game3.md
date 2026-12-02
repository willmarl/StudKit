# Game 3 teardown (robot-battler / crate-roller, one of the two favourite games)

Source: 28 screenshots in a private `menus\game3\` folder (not in the repo; all opened and inspected).
Crops: `references/game3/` (git-ignored, 19 files, listed at the end).
Measuring scripts: scratchpad `teardown3\` (Pillow + numpy, run with `python -I`).

## 0. How to read the numbers

- All colours are sampled pixel values (`#RRGGBB`), taken as row medians across flat areas or as run-length
  scans across edges. Gradient stops are "first full row under the top highlight" and "last full row above the
  bottom highlight".
- **ref px** = raw pixels in the standard captures (img 1, 2, 3, 14, 15, 16, 20, 24, 25, 26, 27, 28). In these, a
  window outline is 5 px and a window header is 97-105 px tall. Screenshot 24 is a full-height gameplay crop
  (992 px tall, from the top HUD button to the bottom HUD tile). That puts the capture viewport at about 1000-1080 px,
  so **ref px is about the same as 1080p px (within about 8%)**. The kit can use ref px as 1080p values.
- Exceptions: img 4/5 (Shop) are zoomed about 1.2x (outline 7 px, header 123 px), so divide by 1.2. Img 17/18/19/20/21
  are slightly downscaled crops, so ratios are given there.
- Ratios like "0.40 H" mean a fraction of that component's own outer height. Use them when a size must scale.

---

## 1. Inventory

| # | File | Screen / menu | Components visible |
|---|------|---------------|--------------------|
| 1 | 20261119214139 | "Welcome Back!" offline-earnings popup | blue header with 3D star icon overhanging the top-left corner, red square X, white subtitle, inset dark stat panel (cash icon + huge green "$115.71k"), green **Claim** button, purple **Claim 3x** premium button with lime Robux price tag "45" overlapping its top-right corner |
| 2 | 20261119214616 | "Omega Pack" bundle offer popup (in-world reward floating above) | purple **themed** window (purple outline instead of black), omega icon overhang, 3 dark item cards (Prism Beam / Secret, Seeker Missile Pod / Mythic, +150k cash) joined by white "+" glyphs, "Ultimate bundle!", orange gradient "OP WEAPONS!", green price button with struck-through old price 499 and new price 249 |
| 3 | 20261119214800 | "Free Reward" (like/join/play quest) | blue header + gift icon, rainbow gradient "FREE ITEM!", item preview tile (Epic lavender tile with stud texture and light rays), big purple "Epic" rarity word, 3 requirement rows (2 dark, 1 neon-green "done" row with icon), green CLAIM button |
| 4 | 20261119215024 | Shop (top of scroll) | orange header + 3D box icon, purple **GIFT** button with gift icon, red X, Omega Pack card (dark, purple sunburst, animated gradient title), price button with strikethrough, Cosmic Crate card (purple studded panel, crate art, animated gradient title, 5 odds cards, tilted red "OP!" badge), thin scrollbar |
| 5 | 20261119215037 | Shop > Gift: pick a player | **GIFT hovered** (scaled up), opaque dark-indigo sub-panel, "Who do you want to gift to?", secondary small red X, 3 blue player-row buttons with avatar headshot overflowing the top edge |
| 6 | 20261119215106 | Cosmic Crate card close-up | gradient title (frame A), odds row: Epic 60%, Legendary 20%, Mythic 10%, Secret 7.5%, **Prismatic 2.5%** (1.33x larger with an "OP!" badge), 3 green Robux price buttons 90/225/720 with "x1/x3/x10" captions under them, yellow 4-point sparkles |
| 7 | 20261119215118 | same as 6, a moment later | title gradient at a **different phase** and sparkles moved: proof of animation |
| 8 | 20261119215203 | "Server Luck" boost card | lime studded card, pixel clover, "1x -> 2x", "+15 minutes", flat inset price bar "36" (no lip) |
| 9 | 20261119215216 | Gamepasses section | section title with fading divider lines, gamepass cards 1.5x Cash (yellow-to-green), 2x Luck (cyan), 4x Luck, Faster Rolling; right-aligned description; price buttons; scrollbar |
| 10 | 20261119215226 | Gamepasses continued | 4x Luck (pink-to-red), Faster Rolling (yellow-to-orange), 5x Speed (magenta-to-violet), 10x Speed (salmon-to-red) |
| 11 | 20261119215235 | Premium Paint gamepass | lavender card, paint-bucket icon, price 90 |
| 12 | 20261119215246 | Cash section | soft-green cash-pack cards: green "+$138.32k" amount, "30 Min of cash", price |
| 13 | 20261119215255 | Cash continued | +$2.77M / +$6.64M packs, 360 / 720 |
| 14 | 20261119215322 | Saves | steel-blue header, floppy icon, 3 slot cards (glassy blue): Slot 1 (small red trash button, "9 parts", 3D bot preview, small Save/Load buttons), Slot 2/3 **locked** (padlock icon, "Locked", green "Unlock $50k/$150k") |
| 15 | 20261119215417 | Confirm modal over Saves | smaller window with gold header + floppy icon stacked over the parent, **no fullscreen dim**, huge 2-line question, pink-red **No** + green **Yes** |
| 16 | 20261119215518 | Index (collection) | purple header, book icon, "37/75" counter with book glyph, X; **vertical category tabs outside the window** on the left (Weapons selected with white outline, Movement blue, Batteries yellow, Blocks grey); 4-column grid of striped rarity cards (name + "1 in N"), **hovered card scaled 1.12x**, undiscovered black silhouette "???" |
| 17 | 20261119215537 | Index scrolled (PNG truncated at the bottom, recovered) | Secret (black/silver) undiscovered cards "1 in 1,008,572", "Crate exclusive", Prismatic rainbow cards with rainbow per-letter "???" and "1 in 2,954,496" |
| 18 | 20261119215540 | same, complete file | as 17 |
| 19 | 20261119215549 | Index: Legendary + Mythic rows | yellow and pink striped cards, discovered ("Missile Pod", "Heavy Scatter Gun") vs undiscovered |
| 20 | 20261119215932 | Bot Builds (preset loadouts) | purple header, robot icon, 3 tall cards with radial glow and sunburst (blue / red / purple) holding 2D bot art, green **Spawn** buttons |
| 21 | 20261119215952 | Missing Parts | purple header, sub-heading "Parts needed for Devil", 5-column part cards with "x2" count badges top-right, hovered card scaled, grey **Back** + green Robux "1170" footer |
| 22 | 20261119220027 | Build side panel (Parts tab) | orange header, hammer icon, 2 segmented tabs (Parts selected = white outline), 3-column part grid with counts, **hovered "Rubber Wheel" card + stat tooltip** (+30 weight, 155 HP), red **Clear Plot** footer button |
| 23 | 20261119220037 | Build side panel (Weapons tab) | Weapons tab selected (white outline), 4 weapon cards, panel body shows the world through it |
| 24 | 20261119220422 | In-battle HUD | red **RETURN** top-centre, red-outline **AUTO: OFF** chip, name + "WAVE 7" label, speed selector 1x (red) / 2x (green) / 5x, 10x (purple + lime Robux price tags), "Spectate" key tile with key hint "B" |
| 25 | 20261119220505 | "Bot Destroyed" result | gold header + icon cluster, "You reached Wave 35", inset reward panel "+13.86k", purple **Revive** with tilted lime "1 FREE" badge |
| 26 | 20261119220543 | Boss challenge confirm "Dreadguard" | gold header + boss icon, giant 2-line question, **Not yet** (pink-red) / **Yes** (green) |
| 27 | 20261119220632 | Settings | silver header + gear icon, rows: Music Volume and Sound FX sliders (lime bar + "100" value box), Roll Confirmation chip "Legendary+" (yellow), Graphics chip "Auto" (blue) |
| 28 | 20261119220646 | Settings scrolled | "Prismatic+" rainbow chip (hovered), "Auto" (blue), "Motion: Full" (purple) |

---

## 2. Component anatomy

### 2.1 The universal "stud slab" recipe (used by headers, buttons, tabs, chips, list-row buttons)

Every pressable or title bar uses the same 6-layer sandwich (back to front, top to bottom):

1. **Outline**, 4-5 ref px, near-black, on all four sides (corner radius 4-8 px).
2. **Top/side inner highlight ring**, 3-4 px, a tint of the fill: the gradient endpoint mixed 50% with white.
   Checked: blue header bottom `#2590FF` mixed 50% with white gives `#92C7FF`, and the measured value is `#92C6FF`. Orange `#FF801C` gives `#FFBF8D`, measured `#FFBF8D`.
   It runs along the top, left and right sides. Along the bottom it becomes the lower highlight row, 4 px, a tint of the bottom stop.
3. **Fill**, a 2-stop **vertical** linear gradient: top is lighter and shifted toward yellow or cyan, bottom is deeper.
   The hue shifts (lime to green, magenta to violet, cyan to azure, pink-red to red); it is not a plain light-to-dark of one hue.
4. **Fine stud texture** over the fill (see 2.12): rounded-square studs on a 20 px tile, about ±7% luminance.
5. **Diagonal sheen bands**: 2-3 narrow white bands per element, about 10-16 px wide, tilted about 69° from horizontal
   (leaning "/"), white at about 12-18% (+20-30 luminance). They sit over the fill and studs, under the text.
6. **Bottom lip**: a solid dark band of 5-8 px under the lower highlight. It is the fill's bottom colour darkened to about
   50-55% value with saturation pushed up (red `#D6050D` gives `#790307`, exactly x0.565). Then the outline closes it.
7. Content: white text with dark stroke and drop extrusion, icons.

Measured slab stacks (top to bottom, ref px):

| Element | Outline | Top hl | Fill top to bottom | Bottom hl | Lip | Height |
|---|---|---|---|---|---|---|
| Window header, blue (img1) | `#1E1E1E` 5 | `#92F7FF` 4 | `#2FEAFE` to `#2590FF` | `#92C6FF` 4 | `#0048B3` 7 | 104 (outline to outline) |
| Green CTA "Claim" (img1) | `#0F181D` 4 | `#F1F1A7` 4 | `#C7D70D` to `#38D41A` | `#BBE729` 4 | `#277500` 5 | 87 |
| Purple premium "Claim 3x" (img1) | `#0F181D` 4 | `#DD58F1` 4 | `#BD00D6` to `#5F00D6` | `#BC58F1` 4 | `#53218B` 5 | 87 |
| Red close X (img1) | `#0F181D` 4 | `#ECA7D0` 3 | `#D64394` to `#D6050D` (G and B fall linearly, R fixed at D6) | `#EB8083` 3 | `#790307` 4 | 72 x 73 (square) |
| Green price button (img6) | `#0F181D` 5 | `#F5F5C2` 4 | `#D8E143` to `#35DA1B` | `#BCEA23` 4 | `#078A00` 5 | 92 |

### 2.2 Window (modal) frame

Best example: img1 "Welcome Back!" (`references/game3/01_window_welcome_back_best.png`).

- **Size**: 834 x 551 ref px (about 55% of screen height). Header = 104 px = 0.19 of window height.
  Other windows (approximate, read from crops): Saves about 1010 x 630, Index body about 1030 x 640, Build side panel
  about 555 x 740 (tall and narrow), confirm modal (img15) about 775 x 500, Bot Destroyed about 730 x 485.
- **Outer outline**: `#1E1E1E`, 5 px, corner radius **about 4 px** (nearly square; the window is the least rounded element).
- **Header** (a stud slab, 2.1): outline 5, top highlight 4, gradient + fine studs + sheen, bottom highlight 4, **lip 7**, then
  the shared 5 px outline that divides header from body.
- **Header palettes** (fill top to bottom / top hl / bottom hl / lip; the outline is `#1E1E1E` unless noted):

  | Palette | Used in | Fill | Top hl | Bottom hl | Lip |
  |---|---|---|---|---|---|
  | Blue bright | Welcome Back, Free Reward | `#2FEAFE` to `#2590FF` | `#92F7FF` | `#92C6FF` | `#0048B3` |
  | Blue steel | Saves | `#2C90D9` to `#1E8BDB` | `#91C7EE` | `#8FC6ED` | `#004578` |
  | Purple | Index, Bot Builds, Missing Parts | `#B36ED6` to `#8D40B2` | `#DBB5EE` | `#C6A0D9` | `#612B7A` |
  | Purple "Omega" (themed window) | Omega Pack | `#A94ED4` to `#7F25A9` | `#D5A8EB` | `#BF92D4` | `#280E46`; **outline `#6E28AA`** (themed) |
  | Orange | Shop | `#FEE52C` to `#FF801C` | `#FFF68F` | `#FFBF8D` | `#6E4600` |
  | Orange (build) | Build panel | `#FDD650` to `#FF9335` | `#FFEEA6` | `#FFC999` | `#964800` |
  | Gold (dialog) | Are you sure?, Bot Destroyed, Dreadguard | `#DBC82F` to `#DB7421` | `#EEE693` | `#EEB890` | `#6A4300` |
  | Silver | Settings | `#D7D7D7` to `#898989` | `#EDEDED` | `#C4C4C4` | `#4B4B4B` |

  Meaning: blue = info/reward, purple = collection/premium, orange = shop/build, gold = dialog/result, silver = system.
- **Header icon**: a 3D, glossy, heavily outlined icon (star, box, floppy disk, book, gear, hammer, gift, omega) about
  **1.3 x header height** (star: 133 x 107 px vs header 104). It **overhangs** the window: 20 px past the left edge and
  about 5 px above the top. Its centre sits roughly on the header's top-left corner, tilted slightly (about -8° to -15°).
- **Title**: left-aligned and starts right after the icon (about 0.95 x H from the window's left edge), vertically
  centred in the fill. White, heavy geometric sans. Ascender height 41 px = **0.40 H** (TextSize of about 56).
  Stroke `#121212` (or navy `#0F1133` in Welcome/Free Reward/Settings), 4-5 px, plus a 3-4 px down extrusion in the stroke colour.
- **Close X** (see 2.4): right-aligned in the header, inset 11-12 px from the inner right edge, vertically centred on
  the header fill (not on header + lip).
- **Body**: **translucent black, measured alpha 0.44** (solved from two backgrounds: over pink-white
  `#F6E5FA` it gives `#897F8A`, over green `#70D244` it gives `#3E7425`, consistent with black at 44%).
  In Roblox: `BackgroundColor3 = 0,0,0`, `BackgroundTransparency ≈ 0.56`. The world stays visible through every window.
- **Body inner stroke**: 4 px **white at 50%** inside the outline (gives `#C3BFC4` over the light floor, `#9EBA92` over grass).
  This light ring is a signature detail; without it the frame looks flat.
- **Variants**: the Gift sub-panel (img5) uses an **opaque** body `#1C0A30` (deep indigo) with no inner ring. The Omega themed window
  uses body `#1B1227`, with item cards on `#171025` and a purple radial sunburst behind them.
- **Padding** (img1): header bottom to first text 26 px. Text to panel 36 px. Panel to buttons 50 px. Buttons to
  bottom inner edge only 14 px, so the footer buttons sit close to the bottom edge.

### 2.3 Inset panel ("stat box", rows, list containers)

- img1 money box: outline `#1E1E1E` 5 px, inner stroke white at 50%, 3 px (`#A29FA2`), fill = **another black at 50%** over the
  body (`#433F44` over the light floor), corner radius **about 10-12 px** (rounder than the window).
- Settings rows (img27): same recipe, radius about 6 px, rows touch each other with about 4 px between outlines.
- Requirement rows (img3): thinner, outline `#0A0A0A` 2 px + inner stroke `#CECECE` 2 px. **Completed row = neon fill**
  `#FEFF00` to `#16FF00` (vertical), same text style. Not done = dark translucent.
- Item container in Free Reward: outline `#1E1E1E` 4 px + grey stroke `#8F8F8F` 3 px.

### 2.4 Close button (X)

- Square slab, **72 x 73 px**, which is 0.70 of header height. Red palette (see 2.1). Corner radius about 8 px.
- Glyph: white "X" in the title font, stroke `#0F1133` (navy) about 5 px plus extrusion. The glyph is about 55% of the button height.
- A secondary in-body close (img5, "Who do you want to gift to?") is the same red X at about 0.75 scale.

### 2.5 Buttons (CTA, premium, danger, neutral, back)

| Variant | Meaning | Outline | Top hl | Fill top to bottom | Bottom hl | Lip |
|---|---|---|---|---|---|---|
| Green CTA | Claim, Yes, Spawn, Save/Load, Unlock, buy | `#0F181D` (small ones `#093401` dark green) | `#F1F1A7` | `#C7D70D` to `#38D41A` | `#BBE729` | `#277500` (price `#078A00`) |
| Green price | Robux/cash price | `#0F181D` | `#F5F5C2` | `#D8E143` to `#35DA1B` | `#BCEA23` | `#078A00` |
| Purple premium | Claim 3x, Revive, GIFT, 5x/10x | `#0F181D` or hue-tinted `#3B0147` / `#3D0449` | `#DD58F1` | `#BD00D6` to `#5F00D6` | `#BC58F1` | `#53218B` (HUD `#600078`) |
| Red danger / close | X, RETURN, Clear Plot, 1x | `#0F181D` | `#ECA7D0` | `#D64394` to `#D6050D` | `#EB8083` | `#790307` |
| Pink-red cancel | No, Not yet | `#0F181D` | `#E36FDF` | `#D7559D` to `#D62235` | `#E97CBF` | `#790307` |
| Grey back | Back | `#191919` | `#CCDFC5` | `#9A9A9A` to `#444444` | `#AEC1A7` | `#3F3F3F` |
| Flat price bar (Server Luck) | inline price inside a card | `#1E1E1E` | `#FEFF80` 2 | `#DAE705` to `#2FFA09` | thin | **none** (inset look) |

- **Proportions**: CTA 87 px tall (Claim 311 wide), price 92-95 tall (about 2.5:1), RETURN 396 x 85, AUTO 211 x 73,
  HUD speed 92 x 78 (10x is 113 wide), small Save/Load about 72 tall. Corner radius 5-6 px, about 0.06 H.
- **Label**: white, cap height about **0.47 H** ("Claim" 41 px in 87). Stroke 4 px `#121212`/`#0F181D` + 3 px down extrusion.
  The RETURN/AUTO HUD labels use ALL CAPS at about 0.36 H. Dialog and CTA labels use Title Case.
- **Price content**: Robux glyph (white rounded hexagon ring with a square hole, dark stroke) at about 0.55 H, a gap of 0.2 H,
  then digits at 0.45 H cap. The pair is centred.
- **Strikethrough old price** (img2/4): the old price and its Robux glyph are drawn at about 0.8 scale in white/grey at about 60% opacity
  (`#E8E8E8` / `#A3A3A3`), with a **red slash `#FF3737`** that has a dark outline, rotated about -8° across the old number, placed left of the new price.
- **Caption under button** (crate "x1 / x3 / x10"): white with dark stroke, centred, overlapping the bottom outline by about 30%.
- **Hover**: the GIFT button grows from 234 to 261 px wide (**about 1.11x**) and the hovered player row is drawn on top (img4 vs img5).
- **Pressed**: not captured. Proposed: content and fill move down by the lip height and the lip shrinks to 1-2 px (see 5).

### 2.6 Price tag / currency badge (overhanging)

- "45" on Claim 3x (img1), "299/599" on 5x/10x (img24): **lime** Robux glyph + lime digits (`#A4FF00` to `#8CFF00`,
  vertical), dark green-black stroke, about 0.33 of the parent button height. It sits on the **top-right corner**, centred
  on the top outline, with half of it outside the button. No background plate.
- "1 FREE" on Revive (img25): lime text `#B8FF00` to `#73F900`, navy stroke `#1D2D47`, **rotated about -10°**, overlapping the
  top-right corner.

### 2.7 "OP!" hype badge (crate odds)

- Red heavy text "OP!", fill `#F54F51` (top) to `#E12B34` (bottom), stroke `#170607` (about 4 px + extrusion), **rotated about -8°**.
- Placed centred above the **top-right** of the featured (Prismatic) card, about 60% outside the card.
  Badge cap height about 0.17 of the featured card height. Crop: `references/game3/06_badge_OP_x4.png`.

### 2.8 Rarity odds row (crate)

`references/game3/04_crate_odds_row_and_price_buttons.png`, `05_rarity_card_prismatic_OP_badge_x2.png`.

- Five cards **butt together** (no gap; adjacent outlines merge into a 6 px seam).
- Normal card: **148 x 183 px** outer (aspect 0.81). Outline `#0A0A0A` 4-6 px, inner highlight 2 px (fill tint),
  vertical fill gradient. **No lip** (cards do not press).
- Featured last card (Prismatic, rarest): **197 x 238 px = 1.33x**. It overhangs the row 27 px above and 30 px below, has a thicker
  4 px inner highlight, and carries the "OP!" badge.
- Content: the % at the top (white, cap 24 px = 0.13 H, stroke `#191919` 3 px), item render centred and overlapping the % text,
  and the rarity name at the bottom (white, cap about 30 px). "Legendary" drops to a smaller size to fit, which is a TextScaled side effect.
- Card fills:

  | Rarity | Fill top to bottom | Inner hl |
  |---|---|---|
  | Epic | `#D983FF` to `#CC5BFF` | `#ECC1FF` |
  | Legendary | `#FFDF63` to `#FFD532` | `#FFEFB1` |
  | Mythic | `#FF6E89` to `#FF4063` | `#FFB7C4` |
  | Secret | diagonal dark to silver: `#1E1E24` (top-left) to `#CBCDD7` (bottom-right) + hard white diagonal glints | `#8F8F92` / `#E9EAEF` |
  | Prismatic | diagonal pastel rainbow `#FF5C80` to `#FF8D5F` to `#F3CC68` to `#B9EB6F` to `#79EC87` to `#76AFE7` to `#A68DEE` to `#C06BFF` | the local tint |

### 2.9 Index / collection card (rarity background)

`references/game3/08_index_cards_and_side_tabs.png`, `09_index_secret_prismatic_cards.png`.

- **218 x 246 px** (aspect 0.89), grid gap **17 px** both ways, 4 columns. Outline **`#0C0C10` 8 px** (thick), radius 6-7 px.
- Background: **wide diagonal stripes** (two tones, "/" direction, about 60°, bands about 20-40 px) + **coarse stud texture**
  (43 px tile) + a very light top inner highlight (`#DCFEC3` 2 px on green).
- Stripe pairs (light / dark):

  | Rarity | Light | Dark |
  |---|---|---|
  | Common | `#F3F3F9` | `#E7EDF3` |
  | Uncommon | `#C9FFA5` | `#A5FF69` |
  | Rare | `#9FE7FF` | `#69DBFF` |
  | Epic | `#E199FF` | `#D57BFF` |
  | Legendary | `#FFEDA5` | `#FFE163` |
  | Mythic | `#FFA5B7` | `#FF6F87` |
  | Secret | `#8D8D93` / `#B0B2BC` | `#33343D` / `#010101` (black-chrome, strong white glints) |
  | Prismatic | pastel rainbow stripes `#FFB1A5`, `#FFBD99`, `#FFED9F`, green, blue, violet | n/a |

- Content: item render centred and large (about 70% of the card width). Name above the bottom: white, stroke `#0C0C10`, cap about 0.16 H,
  and it shrinks to fit ("Machine Gun" is smaller than "Mini Drill"). The "1 in N" line sits under it, white, cap about 18 px (0.07 H), stroke 3 px.
- **Undiscovered**: the item render becomes a pure black silhouette, the name becomes "???", and the card keeps its rarity background.
  Secret uses grey "???". Prismatic uses **per-letter rainbow** "???" and a rainbow "1 in 2,954,496". "Crate exclusive" replaces the odds line for crate-only items.
- **Hover**: the card scales **1.12x** about its centre (218 to 245 wide), draws above its neighbours, and is clipped by the scroll frame.
- **Count badge** (Missing Parts / Build): "x2", "x21" in the top-right corner, white, stroke `#0C0C10`, cap about 0.08 H, inset 6-8 px.

### 2.10 Shop cards (gamepass, cash, crate, bundle)

- **Gamepass card** (img9-11): 540 x 282 (about 1.9:1), 2 columns with a 42 px horizontal gap and an 18 px vertical gap. Outline `#1E1E1E` 5 px,
  inner highlight 4 px (fill tint), **vertical gradient fill** + coarse studs (43 px tile) + 2 wide soft diagonal sheen bands.
  Radius about 4 px. No lip.
  - Layout: title top-centre-left (white, cap 36 px = 0.13 H). Big 3D icon on the left half, overflowing the card's padding.
    Description right-aligned at the top-right (white, cap about 28 px, 2 lines). Price button bottom-right, about 220 x 95.
  - Palettes (top to bottom): Cash `#F9FE34` to `#33F81D`. Luck `#48F1FF` to `#3092FF`. 4x Luck `#FE45A8` to `#FF0E33`.
    Faster Rolling `#FEEC45` to `#FF910C`. 5x Speed `#EB45FE` to `#872BFF`. 10x Speed `#FD7A7B` to `#D32D3D`.
    Premium Paint `#E6AEFE` to `#9E5AE5`. Every palette shifts hue, light and warm at the top to deep and cool at the bottom.
- **Cash pack card** (img12-13): same frame, softer green `#AFE473` to `#5FB669`, inner highlight `#D2F1AE`. The amount is
  green-gradient text ("+$138.32k": `#9BF440` to `#69E72D`, dark-green stroke `#053701`).
- **Crate card** (img4/6): purple studded panel, outline `#1A0A34` **9 px** (thicker, hue-tinted), inner highlight `#D57EFD` 7 px,
  fill `#D461FC` (top) to `#280E60` (bottom-right). Big crate art bleeds off the left and bottom edges. Animated gradient title.
- **Bundle card** (Omega): dark `#484251` (black over the body), outline `#1E1E1E` 5 + inner highlight `#A5A1A9` 4, purple light rays.
  Item tiles: outline `#0A0A0A` 4 + inner highlight `#868489` 2, dark fill, rarity word under the render (Secret silver gradient, Mythic pink).
  A white "+" glyph with dark stroke sits between tiles.
- **Server Luck card** (img8): lime card, centred "1x -> 2x" in huge white text, top-right "+15 minutes", flat price bar.

### 2.11 Tabs

- **Vertical category tabs** (Index, img16): 264 x 96 slabs, gap 21 px, sitting **outside the window** on its left side.
  Each tab is a full stud slab with a **hue-tinted dark outline**:

  | Tab | Outline | Top hl | Fill | Bottom hl | Lip |
  |---|---|---|---|---|---|
  | Weapons (red, **selected**) | **`#FFFFFF` 5** | `#FFD4D8` | `#F87F8C` to `#D14555` | `#F5C1C7` | `#8C1020` 6 |
  | Movement (blue) | `#00285F` 5 | `#C2F3FF` | `#4FD3F9` to `#3185D8` | `#BAD8F9` | `#004696` 6 |
  | Batteries (yellow) | `#643A00` 5 | `#FFFACA` | `#FAE865` to `#E5A530` | `#FDE4BA` | `#AA6400` 5 |
  | Blocks (grey) | `#37373E` 5 | `#FAFAFB` | `#E7E7ED` to `#A9AAB2` | `#E3E3E5` | `#696973` 6 |

  **Selected = white outline.** Size and colour stay the same. Every tab keeps its own colour identity.
- **Segmented tabs** (Build: Parts / Weapons, img22/23): two slabs side by side, blue and red, 6-10 px gap.
  The selected one gets a white outline. The unselected one keeps a dark outline.

### 2.12 Textures

- **Fine stud tile** (headers, buttons, chips, sliders, tabs): **20 ref px** tile. Each stud is a rounded square about 12-13 px
  (about 60% of the tile) drawn only as a bevel edge: a light line top-left, a dark line bottom-right, each about 2 px.
  Contrast is about ±7% luminance (residual p5/p95 = -14/+11 on a base of about 170). Equivalent to the overlay
  image at about 0.85-0.9 transparency. Tile size is **constant in screen space** and does not scale with the element.
- **Coarse stud tile** (cards, item tiles, crate panel, gamepass cards): about **43 px** tile, stud about 25 px, same bevel look,
  slightly stronger.
- **Sheen bands**: see 2.1-5. Wider and softer bands (40-80 px) on cards.
- **Diagonal stripes** (index cards): 2-tone bands, about 60°.
- **Sunburst / light rays**: radial rays from behind an item (Omega bundle, Free Reward tile, Bot Builds cards). White at about
  15-25% on the card colour.
- **Radial glow** (Bot Builds): the card is dark at the edges and bright in the centre (blue `#003AE3` to `#29DDFE`, red `#3E020D` to `#D52635`,
  purple `#3B046E` to `#C12AAC`), outline `#000000` 4 px.

### 2.13 Text styles

- Font: one **heavy geometric sans** everywhere (Montserrat Black / Gotham Black look: double-storey "a", flat terminals,
  wide round "o", flagged "1"). Not a bubbly rounded font. One weight (Black/ExtraBold) everywhere.
- Fill is **white** by default. Colour fills only carry meaning, and they are always vertical 2-stop gradients:
  - cash/green amount `#9BF440` to `#69E72D`, stroke `#053701` (7 px at 54 px cap, plus 6 px extrusion)
  - "OP WEAPONS!" orange `#FFC400` to `#FF8E00`, stroke `#190D00`
  - rarity words: Epic `#D67CFF` to `#CD60FF`, Mythic `#FF6C88` to `#FF4568`, Secret silver `#EBECF0` to `#B5B6BA`
  - tooltip gain "+30" `#6EFF7D`
  - premium price lime `#A4FF00` to `#8CFF00`
  - **horizontal multi-stop**: "FREE ITEM!" rainbow `#62EB94` to `#4DCBE9` to `#6BA8FE` to `#A47EFD` to `#DA64CA` to `#FF617D` to `#FFA94A` to `#FFC949`;
    "Cosmic Crate" `#965AFF` to `#C162F7` to `#FF8CEF` to `#FFC2F7`/`#E7E2FD` to `#7ECDFF` to `#975BFF` (**animated**);
    "Omega" dark grey to white to dark grey (**animated metallic shimmer**)
- **Stroke**: near-black `#121212` / `#191919` (body), `#0F1133` navy (some titles), or a dark tint of the text colour
  for coloured text (green `#053701`, orange `#190D00`, red `#170607`). Thickness is about **0.11 x cap height** (4 px at 36-41 px cap,
  3 px at 18-24 px cap, 7 px at 54 px cap). Minimum 2 px.
- **Extrusion / drop**: the stroke is extended down by about 0.08-0.1 x cap height (3-4 px at about 40 px cap). Every label looks
  3D-extruded. Measured on "Cash": top stroke 3 px, bottom 7 px; on "Claim": top 4 px, bottom 7 px.
- Casing: Title Case for titles and buttons ("Welcome Back!", "Claim 3x"). ALL CAPS for HUD toggles and hype ("RETURN", "AUTO: OFF",
  "OP WEAPONS!", "FREE ITEM!", "CLAIM"). Sentence case for body/questions. Exclamation marks are common.

### 2.14 Scrollbar

- No track. Thumb is 6 px wide, **white at about 50%**, square ends, about 120-170 px tall, inset 8-10 px from the body's right inner edge
  (img4, img16, img21, img27).

### 2.15 Tooltip (stat preview, img22)

- 199 x 70 px, fill black at about 90%, **white 2 px inner stroke + `#191919` 2 px outer outline**, radius about 6 px.
- Anchored **above the hovered card**, centred, overlapping the card above. Content: icon (weight) + green "+30", icon (heart)
  + white "155". Icons are about 0.55 H and text cap about 0.45 H.

### 2.16 Settings controls

- **Row**: inset panel (2.3), label left (white, cap about 32 px), control right, row height about 110 px.
- **Slider** (Music Volume): bar 73 px tall, outline `#0F0F0F` 4 px, top highlight `#FEFF80` 2 px, fill `#DAE705` to `#2FFA09` +
  fine studs, **no lip** (a flat bar). Value box at the right end: outline `#0F0F0F`, highlight `#D2FF80` 3 px, flat `#A4FF00`,
  white "100" with stroke. The whole bar is the fill at 100.
- **Value chip / cycle button** (Roll Confirmation, Graphics, Motion): a small square-ish slab about 160 x 90 with **hue-tinted outline**
  and lip. Legendary+ yellow: outline `#4C4010`, highlight `#FFEFB2`, fill `#FDE072` to `#F5CE37`, lip `#8C751B`.
  Auto = blue, Full = purple, Prismatic+ = rainbow. The chip shows the rarity colour of its value (it reuses the rarity ladder).
  The label is small (cap about 0.2 H) when long ("Legendary+") and large when short ("Auto").

### 2.17 List-row buttons (gift player picker, img5)

- Full-width blue slab, 2 columns, gap 32 px, row about 110 px tall. Outline `#00285F` 5, highlight `#A3EDFF` 3,
  fill `#4CD5FD` to `#2A9AEB`, lip `#004696` 7. Avatar headshot (about 0.9 H) on the left **overflows the top edge**.
  Username in large white text, centred in the remaining space.

### 2.18 HUD (img24)

- **RETURN**: red slab 396 x 85, top-centre, 19 px from the top. **AUTO: OFF**: red-outlined chip 211 x 73, 20 px right of RETURN,
  outline `#0F181D` + inner `#0F0F0F` band, label in caps.
- Info label under it: avatar thumb + username (white, navy stroke) + "WAVE 7" (white). No panel, just stroked text.
- **Speed selector**: 4 slabs, gap 8 px, centred on the same x as RETURN, at about 73-80% of screen height. 1x red (`#0F181D` outline),
  2x green (outline `#134700`, current speed), 5x/10x purple (outline `#3B0147`) with lime price tags overhanging (2.6).
- **Key tile "Spectate"**: 146 px wide dark tile, outline `#1E1E1E` 6 px, fill black at about 60%, radius about 8 px. Key letter "B" in white top-left,
  3D binoculars icon in the centre, label "Spectate" along the bottom (white, stroke). Centred on the same x again, touching the bottom of the screen.

### 2.19 Popups / confirm dialog

- A confirm dialog is just a **smaller window** (same chrome, gold header, its own icon) placed centred over the parent with the parent
  still visible around it. There is **no fullscreen dim**: outside the dialog the parent's pixels are unchanged (`#77C7FF` in img14 and img15).
  Under the dialog the parent is darkened only by the dialog's own 44% body.
- The question is giant: cap about 60 px, 2 lines, centred, white with stroke. Two buttons sit side by side, equal width
  (about 290 x 80), gap about 30 px. Negative on the left (pink-red), positive on the right (green).

---

## 3. Tokens (proposed, ref px ≈ 1080p px)

### 3.1 Semantic slab colours

| Token | Top | Bottom | Hl top | Hl bottom | Lip | Outline (neutral / tinted) |
|---|---|---|---|---|---|---|
| `success` (claim, yes, buy) | `#C7D70D` | `#38D41A` | `#F1F1A7` | `#BBE729` | `#277500` | `#0F181D` / `#134700` |
| `price` | `#D8E143` | `#35DA1B` | `#F5F5C2` | `#BCEA23` | `#078A00` | `#0F181D` / `#093401` |
| `premium` (Robux, revive, gift) | `#BD00D6` | `#5F00D6` | `#DD58F1` | `#BC58F1` | `#53218B` | `#0F181D` / `#3B0147` |
| `danger` (close, return, clear) | `#D64394` | `#D6050D` | `#ECA7D0` | `#EB8083` | `#790307` | `#0F181D` |
| `cancel` (no, not yet) | `#D7559D` | `#D62235` | `#E36FDF` | `#E97CBF` | `#790307` | `#0F181D` |
| `info` (blue tab, rows, auto) | `#4FD3F9` | `#3185D8` | `#C2F3FF` | `#BAD8F9` | `#004696` | `#00285F` |
| `warning` (yellow tab/chip) | `#FAE865` | `#E5A530` | `#FFFACA` | `#FDE4BA` | `#AA6400` | `#643A00` |
| `neutral` (grey tab) | `#E7E7ED` | `#A9AAB2` | `#FAFAFB` | `#E3E3E5` | `#696973` | `#37373E` |
| `back` (dark grey) | `#9A9A9A` | `#444444` | `#CCDFC5` (measured, slightly green-tinted; neutral `#CCCCCC` recommended) | `#AEC1A7` (rec. `#AEAEAE`) | `#3F3F3F` | `#191919` |
| `tab-red` | `#F87F8C` | `#D14555` | `#FFD4D8` | `#F5C1C7` | `#8C1020` | unselected red tab not captured: derive about `#5A0A14`; selected = `#FFFFFF` |

Rule to derive a new palette: highlight = stop mixed 50% with white. Lip = bottom stop at about 50-55% value with saturation up.
Tinted outline = bottom stop at about 25-35% value.

### 3.2 Header palettes
See the table in 2.2 (blue bright, blue steel, purple, purple omega, orange, build orange, gold, silver).

### 3.3 Rarity ladder

| Rarity | Odds card fill | Index stripe light/dark | Text gradient | Chip |
|---|---|---|---|---|
| Common | n/a | `#F3F3F9` / `#E7EDF3` | white | grey |
| Uncommon | n/a | `#C9FFA5` / `#A5FF69` | n/a | green |
| Rare | n/a | `#9FE7FF` / `#69DBFF` | n/a | blue |
| Epic | `#D983FF` to `#CC5BFF` | `#E199FF` / `#D57BFF` | `#D67CFF` to `#CD60FF` | purple |
| Legendary | `#FFDF63` to `#FFD532` | `#FFEDA5` / `#FFE163` | n/a | `#FDE072` to `#F5CE37` |
| Mythic | `#FF6E89` to `#FF4063` | `#FFA5B7` / `#FF6F87` | `#FF6C88` to `#FF4568` | pink |
| Secret | `#1E1E24` to `#CBCDD7` diagonal + glints | black-chrome stripes | `#EBECF0` to `#B5B6BA` | n/a |
| Prismatic | diagonal pastel rainbow | rainbow stripes | per-letter rainbow | rainbow |

### 3.4 Surfaces

| Token | Value |
|---|---|
| `surface.window` | black, alpha 0.44 (Transparency 0.56) |
| `surface.window.stroke` | white alpha 0.5, 4 px, inside the outline |
| `surface.inset` | black alpha 0.5 stacked on the window + white alpha 0.5 3 px stroke + `#1E1E1E` 5 px outline |
| `surface.opaque` | `#1C0A30` (sub-panel), `#1B1227` (omega) |
| `surface.tooltip` | black alpha 0.9, white 2 px inner + `#191919` 2 px outer |
| `surface.hudTile` | black alpha 0.6, `#1E1E1E` 6 px |
| `scroll.thumb` | white alpha 0.5, 6 px wide, no track |

### 3.5 Sizes

| Token | Value (ref px) |
|---|---|
| outline: window, header, card | 5 |
| outline: button | 4-5 |
| outline: index card | 8 |
| outline: crate panel | 9 |
| inner highlight: large / small | 4 / 2-3 |
| lip: header | 7 |
| lip: button | 5 |
| lip: tab | 6 |
| lip: chip | 6 |
| radius: window | 4 |
| radius: card | 4-7 |
| radius: button | 5-6 |
| radius: close X | 8 |
| radius: inset panel | 10-12 |
| radius: tooltip | 6 |
| header height | 100-105 (0.19 x window height) |
| header icon | 1.3 x header |
| close button | 72 (0.7 x header) |
| button heights: CTA / price / HUD speed / small | 87 / 92 / 78 / 72 |
| spacing scale | 4, 8, 14, 17-21, 26-32, 36, 42, 50 |
| grid gap: index | 17 |
| grid gap: gamepass | 42 h / 18 v |
| odds row gap | 0 |
| slot card gap | 5 |
| text cap: dialog question | 60 |
| text cap: window title | 41 |
| text cap: button | 41 |
| text cap: card title | 36 |
| text cap: setting label | 32 |
| text cap: subtitle | about 26 |
| text cap: odds % | 24 |
| text cap: meta ("1 in N") | 18 |
| text cap: count badge | about 16 |
| text stroke | 0.11 x cap (min 2) |
| text extrusion | 0.09 x cap, down |
| stud tile: fine / coarse | 20 / 43 |
| sheen band | 10-16 px, 69°, white alpha 0.12-0.18 |

### 3.6 Texture and asset list
1. Fine stud tile (rounded-square bevel ring, light top-left / dark bottom-right, transparent elsewhere). Tileable, 20 px.
2. Coarse stud tile (same, 43 px).
3. Sheen band strip (diagonal white bands, transparent between).
4. Diagonal 2-tone stripe mask (index cards).
5. Sunburst rays (radial, white, soft edges).
6. Rainbow gradient for Prismatic (as a UIGradient ColorSequence, diagonal 45°).
7. Glyphs: Robux hexagon (white with dark stroke, plus a lime variant), cash bill, 4-point sparkle (yellow with dark outline / white), "+" joiner.
8. 3D icon set for headers (star, box, floppy, book, gear, hammer, gift, omega, padlock, trash, binoculars).

---

## 4. Layout and placement

- **Windows** are centred, about 55-65% of screen height, sized to content (no fixed size). Side panels (Build) are tall and narrow
  (555 x 740, about 70% of height) and sit to one side so the 3D build stays visible.
- **Tabs outside the window**: the Index category tabs hang on the window's left, outside the frame, top-aligned with the body.
- **Header icon and badges break the frame**: an icon overhangs the top-left. "OP!", "1 FREE" and price tags overhang top-right corners.
  Hovered cards spill over their neighbours. Avatars overflow row tops. Crate art bleeds off panel edges. This overlap is intentional and makes things feel 3D.
- **HUD (img24)**: everything shares the screen centre x. RETURN is top-centre (about 2% from the top), AUTO is to its right. Name + wave label
  sits under RETURN on the left. The speed row is at about 73-80% height. The Spectate key tile touches the bottom edge.
  There is no HUD clutter in the corners in this battle view.
- **Menus over gameplay**: no blur and no fullscreen dim. The window body itself is 44% black, so the world stays readable behind it.
  A stacked confirm dialog does not dim the parent outside its own rect.
- **Scrolling** content is clipped to the body (hovered cards get clipped at the top). The thumb-only scrollbar sits inside the right padding.
- **Mobile**: large hit targets (button minimum about 72 px, tabs 96 px). Text is large (cap 18 px minimum). Corner badges should stay inside the
  safe area. Side tabs need a horizontal layout on narrow screens (inference; not captured).

---

## 5. Motion and sound

Seen or implied in the stills:
- **Animated gradient text**: "Cosmic Crate" (img6 vs img7) and "Omega" (img2 vs img4) show different gradient phases, so a UIGradient
  offset is scrolling. Proposed: loop the offset from -1 to 1 over **2.5-3 s**, linear, with a looping (mirrored) ColorSequence.
  For metallic "Omega", a single highlight sweep every 2.5 s.
- **Sparkles**: the yellow 4-point stars on the crate art moved between img6 and img7. Proposed: twinkle with scale 0.6 to 1.1 and alpha 0 to 1,
  0.8-1.2 s, random phase, plus a slow drift of ±6 px.
- **Hover**: the card scales **1.12x** (index/parts) and buttons about **1.10x** (GIFT), and the element is raised in ZIndex.
  Proposed: 0.12 s Back-Out (overshoot 1.5) on enter, 0.10 s Quad-Out on leave. Neighbours do not move. The tooltip fades and rises 6 px in 0.12 s.
- **Rotated badges** ("OP!", "1 FREE"): proposed pulse, scale 1.0 to 1.08, 0.6 s Sine InOut ping-pong, plus a rotation wobble of ±3°.
- **Sheen bands**: static in the stills. Proposed: an occasional sweep (offset across the element in 0.6 s Quad-InOut every 3-4 s) only on
  primary CTAs and premium buttons, not on every slab.
- **Prismatic rainbow** (odds card, chips, "???"): proposed hue/offset scroll, 4 s loop.
- **Press**: proposed: content and fill shift down by the lip height (5 px) and the lip collapses to 1 px, 0.06 s; release with 0.12 s Back-Out.
- **Window open**: proposed scale 0.85 to 1.0 with Back-Out 0.22 s and alpha 0 to 1. The header icon pops 0.1 s later with a 1.15 overshoot.
  Dialogs stack the same way.
- **Number roll-up** ("$115.71k", "+13.86k"): proposed count-up of 0.8 s, Quad-Out, then a 1.1x scale tick.
- **Sound** (not observable): proposed soft "tick" on hover, chunky plastic "clack" on press, coin/claim chime on claim,
  a rising whoosh on window open, and a low thunk on close.

---

## 6. Nuances and rules (do / don't)

**Do**
1. Build every pressable as the slab sandwich: outline, then a 50%-white highlight ring, then a 2-stop hue-shifted vertical gradient, then studs, then sheen, then a dark saturated lip, then the outline.
2. Shift hue in gradients (lime to green, magenta to violet, cyan to azure, yellow to orange). Never only darken one hue.
3. Put the lip **only** on things you can press (buttons, tabs, chips, headers). Cards, tiles, sliders and price bars are flat (no lip).
4. Keep corners **small** (4-8 px). The look is boxy, like Lego bricks. Inset panels may go to 10-12 px.
5. Use one heavy geometric font in white with a 0.11 x cap near-black stroke **plus a downward extrusion** on every label.
6. Use colour text only for meaning (currency green, rarity, hype orange, premium lime), always as a vertical gradient with a dark tinted stroke.
7. Make window bodies translucent black (about 44%) with a 4 px white-50% inner ring. Stack inset panels as another 50% black.
8. Let icons and badges overhang the frame (header icon 1.3x header height at the top-left; price tags, "OP!" and "FREE" on top-right corners, tilted -8° to -10°).
9. Show selection with a **white outline**, keeping the tab's own colour.
10. Use hue-tinted dark outlines for secondary or colour-coded slabs (tabs, chips, HUD toggles), and neutral `#0F181D`/`#1E1E1E` for windows and main CTAs.
11. Keep the rarity ladder identical everywhere (odds cards, index backgrounds, rarity text, setting chips).
12. Emphasise the rarest option: 1.33x size, overhang the row, a hype badge, and an animated rainbow.
13. Use a constant-size stud tile (20 px fine / 43 px coarse) so textures stay crisp at any element size.
14. Animate gradient text and sparkles slowly. Scale on hover (1.10-1.12) and raise above neighbours.
15. Put the positive action on the right (green) and the negative on the left (pink-red). Use giant question text in dialogs.

**Don't**
1. Don't use pill shapes or large radii. Don't use thin strokes under 4 px on large slabs.
2. Don't use a fullscreen dim or blur behind menus. Rely on the translucent body.
3. Don't put coloured body text without a stroke, or a stroke without the extrusion.
4. Don't let TextScaled shrink sibling labels to different sizes ("Machine Gun" vs "Mini Drill", "Legendary" in the odds row).
   This game does it, and it is its weakest detail. Use fixed text size tokens and truncate or wrap instead.
5. Don't mix outline blacks at random. This game uses `#1E1E1E`, `#0F181D`, `#0A0A0A`, `#0C0C10`, `#000000` and `#191919`.
   The kit should pick **one neutral outline** (`#16181C`-ish) plus derived tinted outlines.
6. Don't ship two near-identical header blues or oranges (Welcome vs Saves, Shop vs dialog gold) unless they carry a meaning. Make headers semantic tokens.
7. Don't stack windows with different chrome scales. In img3 the Free Reward frame uses a grey `#8F8F8F` ring and thinner outline than the others.
8. Don't over-texture. Studs stay at ±7% luminance and sheen at 12-18% white. Text must sit on top of both and stay readable.
9. Don't put scrollbar tracks or arrows. Use the 6 px translucent thumb only.

---

## Reference crops (`references/game3/`)

| File | What |
|---|---|
| 01_window_welcome_back_best.png | best window: blue header, overhanging icon, inset stat panel, CTA + premium buttons |
| 02_window_free_reward_rows.png | requirement rows (done vs not done), rainbow text |
| 03_window_shop_header_omega_crate.png | orange header, GIFT, bundle card, crate card |
| 04_crate_odds_row_and_price_buttons.png | odds row + price buttons + x1/x3/x10 |
| 05_rarity_card_prismatic_OP_badge_x2.png | featured Prismatic card + OP! (2x) |
| 06_badge_OP_x4.png | OP! badge (4x nearest) |
| 07_gamepass_cards.png | 4 gamepass palettes |
| 08_index_cards_and_side_tabs.png | index cards, hover scale, side tabs (selected = white outline) |
| 09_index_secret_prismatic_cards.png | Secret / Prismatic undiscovered cards |
| 10_buttons_claim_green_purple_pricetag.png | Claim / Claim 3x + lime price tag |
| 11_buttons_hud_speed_return_auto.png | RETURN / AUTO: OFF |
| 12_buttons_hud_speed_row_pricetag.png | 1x/2x/5x/10x + price tags |
| 13_modal_confirm_no_yes.png | stacked confirm dialog |
| 14_settings_rows_slider_chips.png | slider, value chips |
| 15_settings_chips_prismatic_auto_full.png | Prismatic+/Auto/Full chips |
| 16_tooltip_stat_chip_x3.png | stat tooltip (3x) |
| 17_badge_1FREE_revive.png | Revive + tilted 1 FREE |
| 18_gift_player_rows.png | player row buttons + hovered GIFT |
| 19_saves_slots_locked.png | slot cards, locked state |
