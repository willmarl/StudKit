# Teardown: fullscreen HUD layout, misc nuances, toasts, FX, weaker games (game1 / game2)

Sources (private reference, not in the repo): screenshot folders `fullscreen UI` (8), `misc` (6),
`toast` (3), `special effect` (1), `menus\game1` (4), `menus\game2` (21). All 43 were opened and looked at.
A few game3/game4 menu shots were opened only to compare against (they have their own teardowns).

Crops saved to `references/misc/` (git-ignored):
`hud-left-grid_game3/4/5.png`, `hud-right-offers_game4.png`, `hud-topright-icons_game4.png`,
`hud-top-cta_game3.png`, `hud-bottom-bar-buyrow_game4.png`, `hud-bottom-bar-pricechips_game5.png`,
`hud-bottom-strip_game3.png`, `spectate-bar_game4.png`, `side-panel-trolls_game4.png`, `hex-upgrade-tree_game3.png`,
`spin-buy-stack_game4.png`, `spin-buy-row_game5.png`, `tooltip-friend-bonus_game3.png`, `popup-free-boost-blur.png`,
`toast-band-saved_game3.png`, `toast-error-orange_game1.png`, `top-tabs-selected_game2.png`,
`fx-rainbow-wash_game3.png` (half size), `dont-grey-cards_game1.png`, `dont-locked-overlay_game2.png`,
`dont-crowded-rebirth_game2.png`.

**How the numbers were made.** Pillow scripts (`python -I`) in the scratchpad `teardown-misc\` folder: row/column colour
run scans for outlines, rims and gradients, plus gridded copies of each fullscreen shot for box positions.
- The fullscreen shots are windowed captures of about 1900 x 1000 (aspect about 1.9:1, a bit wider than 16:9).
  **Every px value here is normalised to a 1080 px tall screen** (`v * 1080 / screenshot_height`) unless marked "raw".
  Positions are given as **% of screen width / height**.
- Horizontal % depends on aspect ratio, so prefer the normalised px (height-based) for widths, and % only for anchors.
- Box positions read from the grid are about ±5 raw px. Outline widths, rim widths and colours come from pixel scans and are exact.
- Game ids follow the screenshot timestamps: fullscreen `20261119204530` = game1, `210648` = game2, `214319` and
  `220422` = game3, `231450` and `234523` = game4, `20261120000205` and `000806` = game5.

---

## A. Fullscreen layout (template §4, moved first)

### A.1 Measured HUD maps per game

Normalised size = W x H at 1080 tall. Margins are to the nearest screen edge (normalised px).

**game1 (1912x1008, kart speed sim, least polished HUD)**

| Element | x % | y % | Size (norm) | Notes |
|---|---|---|---|---|
| Level XP bar, top centre | 27.3–72.8 | 1.5–8.2 | 931 x 73 | 3 px black outline, fill `#38B6FF`, empty track `#E2F2FA` with studs, white text with black stroke "Level 84 … 80.79K/658.83K" |
| "Speed: 4,473,001" stat text | 39–62 | 8.7–13.4 | text, cap about 40 | white with black stroke; "Rebirth: 5x" (orange) and "Trail: x2/s" (magenta) satellite texts |
| Trophy counter | 1.5–13.6 | 32.7–41.2 | 249 x 91 | trophy icon 90 + "12K" yellow-orange text |
| Left menu grid 2x2 | 1.8–17.6 | 43.9–71.9 | buttons 148 x 147 | gaps: 28 horizontal, 9 vertical (uneven) |
| Right: custom-speed input | 85.8–99.7 | 25.3–41.7 | 286 x 177 (with label) | pencil icon overhangs the left edge |
| Right: "2x SPEED" offer | 81.3–98.6 | 42.2–57.0 | 354 x 161 (with caption) | caption "ONLY [R$]3" under it |
| Right: "FREE" gift button | 85.9–94.5 | 59.5–75.9 | 175 x 177 | purple square, gift icon |
| Bottom quick-buy row | 25.7–78.9 | 88.2–99.4 | 1089 x 121 | three buttons of growing size (+500K < +1M < +10M); **6 px from the bottom edge** |
| Unframed product billboards | top-right and top-left of the world | — | — | "VERY FAST!", "BEAST TSUNAMI! 22[R$]", "Starter PACK! 27", "OP! DISABLE WAVES! 17" |

**game2 (1907x1001, kart track builder)**

| Element | x % | y % | Size (norm) | Notes |
|---|---|---|---|---|
| Top tab bar (Race / Plot / Shop) | 32.0–68.0 | 0.4–9.2 | tabs 232 x 87; selected tab 257 x 95 | **selected tab is 10% bigger and drops lower**; 4 px from the top edge |
| Left menu grid 2x3 (5 used) | 1.0–12.6 | 33.2–66.9 | buttons 111 x 109 | gap 15; red "!" badge on Shop |
| Bottom-centre mode toolbar | 38.8–61.2 | 81.1–93.1 | 3 buttons of 132 x 129, gap 33 | "1 Build Mode", "2 Delete Mode", "3 Auto Race": keybind number top-left |
| Cash, bottom-left | 0.6–16.0 | 91.2–98.4 | 316 x 78 | "$1,500" green + "Cash Boost +0%" + tiny green "+" |
| Unframed product billboards, right | 88.6–99.9 | 23–67 | — | plain white text "Starter Pack 19R$", "2X Kart Speed 99R$" |
| Mute button, top-right | 97.4–99.6 | 1–5.2 | 45 x 45 circle | copies the Roblox topbar button look |

**game3 (1916x994, tower/bot fighter, polished)**

| Element | x % | y % | Size (norm) | Notes |
|---|---|---|---|---|
| Topbar extra: settings gear circle | ≈11–13.5 | 1–5 | 46 | same dark circle as Roblox topbar buttons |
| Primary CTA "FIGHT" | 39.8–60.3 | 1.8–10.3 | 428 x 91 | green, dead centre |
| Secondary chip "AUTO: OFF" | 61.4–72.3 | 2.9–9.3 | 228 x 68 | red; sits right of the CTA, vertically centred on it |
| Status line "Your bot earns $615.96k/day offline!" | 37.6–62.6 | 12.1–15.1 | text cap about 26 | yellow-green text with dark stroke, no panel |
| Left menu grid 2x2 | 0.9–15.6 | 38.7–67.5 | buttons 149 x 149 | gap 9 horizontal, 15 vertical |
| Roblox player list (CoreGui, open) | 83.2–99.8 | 5.7–22.9 | 346 x 186 for 3 players | grows with the player count |
| Unframed offers, right | 86.9–99.4 | 34.7–74.4 | — | "Omega Pack [R$]249", "X1.5 Cash [R$]45 PERMANENT" |
| Cash counter, bottom-left | 0.8–19.4 | 92.1–99.6 | 388 x 81 | cash icon + big green "$126.9k" + green "+" badge on the icon; 4 px from the bottom |
| "Build" mode button | 46.3–53.8 | 85.5–100 | 156 x 156 | **flush with the bottom edge** (0 px); keybind "B" top-left |
| Friend-bonus widget | 93.4–99.4 | 88.5–99.6 | 125 x 120 | orange blob icon + red "+0%"; tooltip on hover (misc) |
| Mode swap (fullscreen `220422`, crop) | — | — | — | FIGHT turns into red "RETURN" (same 428 x 91 slot); Build turns into "Spectate"; a speed row 1x/2x/5x/10x appears above it (each about 98 x 79, gap 10) with Robux price chips overhanging the top-right of 5x/10x |

**game4 (1902x1000, speed sim, the most polished HUD)**

| Element | x % | y % | Size (norm) | Notes |
|---|---|---|---|---|
| Topbar extra: "Music" pill | 10.9–15.5 | 1–5.3 | 94 x 46 | copies Roblox's dark topbar pill |
| Top-right icon buttons (Daily Rewards 31, Spin!) | 90.0–99.4 | 1.8–9.2 | about 80 tall, no frame | icon + small label under; lives in the topbar row |
| Transient "Level Up! (28 > 29)" | 39.7–60.5 | 10–14.8 | text cap about 45 | orange gradient text with dark stroke, no panel |
| Wins counter | 0.9–10.5 | 28.5–34.5 | 197 x 65 | trophy-with-plus icon + "2.11k" orange gradient text |
| Left menu grid 2x3 | 0.9–12.1 | 37.0–69.4 | **buttons 108 x 108, gap 15 both ways** | Shop, Rebirth, Trails, Pets, Worlds, Titles |
| Right offer column | 87.3–99.4 | 28.0–57.5 | offer buttons 238 x 69, gap about 33 incl. price chip | "Custom Speed MAX" (pencil overhang), "4x Speed" rainbow, "2x Wins" orange |
| Right square pair (Inventory, Troll) | 88.5–99.4 | 60.5–70.0 | about 102 x 102 | **bottom lines up with the left grid bottom (≈69.5%)** |
| Floating gain popups "+560 [shoe]" | middle of the world view | — | text cap about 55 | white with black stroke; several stacked, older ones fading |
| Stat text "Speed: 5.21m" | 43.4–56.7 | 80.0–83.8 | cap about 38 | satellites "x2.8 Multiplier" (purple, top-left of bar) and "x2 Speed" (top-right) |
| Level bar | 31.9–68.1 | 84.7–90.6 | **743 x 64** | spec in §2.6 |
| Quick-buy row | 32.1–67.9 | 92.0–98.2 | 3 buttons of 208 x 67, then a 64 x 67 "+" square, gap 14 | **row width equals bar width**; 19 px from the bottom |
| Unframed offer "STOP BOULDERS!" | 78–87 | 9–25 | — | rock icon + "[R$]18" chip + red stroked text |

**game5 (1913x995, scythe sim; also a tower-defense shot)**

| Element | x % | y % | Size (norm) | Notes |
|---|---|---|---|---|
| Top CTA "Auto Wins" | 41.9–58.2 | 0.2–9.2 | 338 x 98 | red, **2 px from the top edge** |
| Trophy counter with "+" | 0.5–11.0 | 36.0–40.7 | 217 x 51 | green "+" square button after the number |
| Left menu grid 2x2 | 0.8–10.9 | 42.2–62.0 | buttons 100 x 100, gap about 10 | flat fills, black 3 px outline, "!" badge on Trails |
| Right offers | 87.1–98.1 | 37.7–57.3 | 228 x 65 each | "x4 POWER" rainbow, "x2 WINS" yellow; caption "ONLY [R$]9" under each |
| Unframed "Insta Kill 6 seconds" | 92–98 | 59–70 | 125 x 119 | — |
| Stat text "Total Scythes: MAX" | 39.5–60.9 | 78.9–83.4 | cap about 42 | satellites "Trails: x4.50" (green), "Rebirth: x11.00" (magenta) right-aligned above the bar end |
| Level bar | 24.7–75.8 | 83.7–91.0 | **1060 x 78** | black 4 px outline, cyan fill, translucent dark track |
| XP buy row | 24.7–75.8 | 92.0–97.7 | 3 buttons + "+" square, 62 tall | Robux price chips overhang each button's top-left |
| Friend boost, bottom-right | 95.4–98.8 | 93–99.5 | 71 x 71 | — |
| Tower-defense top controls (crop `000205`) | top centre | — | — | segmented row [⏩ Auto Wave][x1][Stop (red, widest)][x2][x3] above a full-width "Wave 19" bar and a "??? at Wave 20" line; the shop window docks under it |

### A.2 Cross-game patterns (what every game agrees on)

1. **Top-left belongs to Roblox.** Roblox logo + menu/chat/voice pill: 44 raw px buttons at x 13–204, y 10–53 (raw
   screen px, not scaled with the screen). Games may *append* their own pills or circles in the same style right after it
   (game3 settings gear, game4 "Music" pill). Copying Roblox's dark pill look (fill about `#191B22`, white glyph,
   44 px tall, fully round) makes these read as system controls.
2. **Left edge, middle band = navigation grid.** Every game has a 2-column grid of square menu buttons hugging the left
   edge: margin 15–22 px (game1: 38), top at 33–44% of height, bottom at 62–72%, centre at about 50–55%.
   Above it sits the main soft-currency counter (game1, game4, game5) at 28–41% of height.
   The grid never starts above about 28%: that keeps clear of the Roblox chat window, which opens under the topbar on the left.
3. **Right edge, middle band = monetisation.** Offers (gamepasses, boosts, starter packs) stack in a column on the right,
   23–75% of height, right margin 2–40 px (polished: 13). Either framed offer buttons (game4/5) or unframed
   "billboard" icons with stroked text (game1/2/3). Captions sit under each ("ONLY [R$]9", "PERMANENT", "Max: 178").
4. **Top centre = the one main mode action or mode switch.** A single big CTA (FIGHT, Auto Wins), a tab bar
   (Race / Plot / Shop) or the level bar. Height 87–98 norm (8–9% of height), top margin 2–20. Centred on x = 50%.
   It sits in the topbar row, which is safe because the Roblox buttons only use the far left (and the far right in some games).
   Under it: a one-line status text, and the transient "Level Up!" or toast area at 10–15% of height.
5. **Bottom centre = progress + quick actions.** Either stat text → progress bar → quick-buy row (game1/4/5), or a mode
   toolbar of big square tool buttons with keybind hints (game2/3). The bar and the row share one width (36% in game4, 51% in game5).
6. **Bottom corners = small persistent widgets:** cash (bottom-left in game2/3) and friend-boost (bottom-right in game3/4/5).
   *These corners collide with the mobile thumbstick and jump button (A.4).*
7. **The world view stays clear in the centre:** nothing is framed between about 18% and 82% of width and 16% and 78% of height,
   except transient popups (+560, Level Up) and in-world billboards.
8. **Edge margins are small:** 13–22 px on the sides. Top and bottom margins in the weaker games drop to 0–6 px, which looks cramped.

### A.3 How menus sit over gameplay (observed)

| Pattern | Seen in | Size | Backdrop | HUD while open |
|---|---|---|---|---|
| Centred window | game2 Daily Rewards (54% w x 68% h, centre y 47%), game1 menus (about 65% of height) | 54–60% of width, 60–70% of height | game2: **background blur only, no dim**; game1: none | game2 **hides the left grid and top tabs**; keeps the cash corner and the topbar |
| Window + side panel | game2 Shop + Gift, Tracks + Mutation, Karts + Chance, Hacker Event + Chance | main window about 50% w, side panel about 18% w; tops staggered (side panel lower) | blur | hidden |
| Fullscreen overlay | game3 hex upgrade tree | whole screen; Close button bottom-centre (about 280 x 75) | **dim to roughly 60–65% black** (grass `#76D748` turns about `#182A1A`) | hidden |
| Floating composite (no window frame) | game4 spin wheel, game5 spin wheel | wheel about 60% of height + buy stack beside it or a buy row under it + X at the top-right | none (world fully visible) | hidden |
| Right-docked side panel, gameplay continues | game4 Trolls (about 23% w x 54% h, 26–80% of height) | — | none | bottom HUD replaced by a spectate bar |
| Bottom bar mode | game4 spectate: [◀ 118][name bar 487 x 117][▶ 118] with a red X (81) and "Spectating:" above | — | none | left grid stays |
| Top-docked panel | game5 tower shop under the wave controls | width about 55% | none | wave controls stay |
| Reward popup | misc "Free Boost!" | about 65% w x 63% h of its crop | **heavy blur** + translucent dark window | tutorial banner pinned above it |
| Roblox purchase prompt | special effect shot | Roblox CoreGui | the game plays a full-screen rainbow wash (§2.20) | — |

### A.4 Mobile facts that shape the layout (not visible in the shots; Roblox defaults)

- The Roblox **dynamic thumbstick** takes touches in roughly the **bottom-left 40% of width x bottom 2/3 of height**
  (GUI buttons on top still win, but they steal thumb area).
- The **jump button** is 120 px on normal and 70 px on small screens. It sits in the bottom-right, roughly 170 px from the right
  edge and 210 px from the bottom (large-screen case).
- Phones in landscape are about 844 x 390 points, so a 108 px button designed at 1080 scales to **39 pt**: below the 44 pt
  touch minimum. The HUD needs a mobile scale boost.
- Notches and rounded corners cut into the left/right edges in landscape: use device safe insets.
- On mobile the topbar is the same 44 px buttons, so the reserved top-left is proportionally much bigger.

### A.5 Proposed StudKit default HUD layout map

Reference canvas 1920 x 1080. All sizes are normalised px multiplied by a `UIScale` of `viewportHeight / 1080`
(clamped: see mobile). Anchor points are given as (x, y) of the element.

```
 y%  0 ┌──────────────┬──────────────────────────────────────────┬───────────────────┐
       │ ROBLOX TOPBAR│  TOP-CENTRE: primary CTA / tabs           │ TOP-RIGHT: icon   │
       │ + own pills  │  (≤ 44% w, 88–96 tall, top 12)            │ buttons (daily,   │
   9   │ (no game UI) │  status line under it (30 tall)           │ spin), no frame   │
  12   ├──────────────┘  ANNOUNCE BAND 11–17%: Level Up!, toasts   └───────────────────┤
  17   │                                                       (player list drops in │
       │                                                        here when open:      │
  28   │ CURRENCY COUNTER(S)                                    keep 6–24% free)     │
  33   │ ┌────┐┌────┐                                     ┌────────────────────────┐ │
       │ │NAV ││NAV │   LEFT NAV GRID                     │ OFFER 1  (price chip)  │ │
       │ └────┘└────┘   2 cols x ≤3 rows                  ├────────────────────────┤ │
       │ ┌────┐┌────┐   108 sq, gap 14                    │ OFFER 2                │ │
       │ └────┘└────┘                                     ├────────────────────────┤ │
       │ ┌────┐┌────┐         (WORLD: keep clear)         │ OFFER 3                │ │
  70   │ └────┘└────┘                                     └────────────────────────┘ │
       │                                                  ┌────┐┌────┐ RIGHT SQUARES │
       │                                                  └────┘└────┘ (bottom = 70%)│
  78   │                    STAT LINE + bar satellites                               │
  84   │ (mobile:     ┌───────────────── PROGRESS BAR ─────────────────┐  (mobile:   │
       │  thumbstick  └────────────────────────────────────────────────┘   jump btn) │
  92   │  zone)       [ QUICK BUY ][ QUICK BUY ][ QUICK BUY ][+]                     │
 100   └─ corner widget (desktop only) ───────────────────── corner widget ──────────┘
```

| Zone | Anchor / position | Size (norm px) | Contents | Rules |
|---|---|---|---|---|
| Topbar reserve | top-left, 0–58 px tall (raw px, not scaled), width up to Roblox's last button | — | nothing of ours except pills styled like Roblox's | Keep Roblox's own topbar inset; an extra pill is 44 raw px, fully round, dark fill |
| Top-centre | anchor (0.5, 0), y = 12 | primary CTA 400 x 88 (or tabs 230 x 86, selected 256 x 96); secondary chip 210 x 64, 16 gap, to the right, vertically centred | one primary action, or 2–4 mode tabs | ≤ 44% of width total; never touch the top edge (≥ 8) |
| Status line | anchor (0.5, 0), y = 110 | text 26–30 | one sentence, stroked text, no panel | ≤ 1 line |
| Announce band | centred at y = 13% | text 44–60 cap | Level Up, rebirth done, errors (toast §2.16) | ≤ 2 stacked; auto-dismiss |
| Top-right icons | anchor (1, 0), x = −16, y = 12 | 76–84 icon + 14 label | daily reward, spin, events | Unframed icons; max 3; leave 6–24% of height on the right edge free for the player list |
| Currency counters | anchor (0, 0), x = 18, y = 30% | icon 64–70 + TextSize 48, row 66 tall; stack gap 6 | main soft currency (and second currency) | Optional green "+" square (40) after the number opens the currency shop |
| Left nav grid | anchor (0, 0.5), x = 18, centre y = 53% | **button 108 x 108, gap 14**, 2 cols, ≤ 3 rows (height 352) | menus: Shop, Rebirth, Pets, Trails, Index, Saves… | Large variant: 2x2 of 148. ≥ 7 menus: add a "More" button, never a 4th row |
| Right offer column | anchor (1, 0.5), x = −16, centre y = 43% | offer buttons 236 x 68, vertical step 100 (room for price chip and caption) | 2–3 timed or premium offers | ≤ 3 framed offers; caption under each; icon overflows the left edge |
| Right squares | anchor (1, 0), x = −16, bottom at 70% | 2 x 102 squares, gap 14 | Inventory, social or troll | Bottom lines up with the left grid bottom |
| Bottom-centre stack | anchor (0.5, 1), y = −18 | stat text 38 cap; bar 740 x 64 (36% w; mobile ≤ 46%); buy row 740 x 66 (3 x 206 + 66 "+", gap 14); 10 gap between parts | progress bar + quick buy, or a tool row (130 squares, gap 30) | Bar width == row width; ≥ 16 from the bottom; satellites ride on the bar's top corners |
| Bottom corners | anchor (0, 1) / (1, 1), inset 16 | ≤ 120 x 120 | cash (left), friend boost (right) | Desktop only; on touch move them (A.6) |
| World centre | 18–82% w x 16–78% h | — | only transient popups | Never put framed HUD here |

**Z-order (back to front):** world billboards → HUD (nav, offers, bars) → transient popups (+N, level up) →
backdrop (blur/dim) → menu windows → toasts and tooltips → full-screen FX (rainbow wash, confetti) → Roblox CoreGui.

**When a menu opens:** hide the nav grid, offers, top tabs and the bottom stack (fade 0.12 s). Keep: topbar, currency
counters (the menu may spend them) and the toast band. Gameplay-continuing panels (side or bottom docked) keep the nav grid.

**Backdrop presets:** `blur` (Roblox BlurEffect size about 16–24, no dim) for standard windows; `dim` (black at 0.55–0.65
opacity) for fullscreen overlays like skill trees; `none` for floating composites (spin wheels) and docked panels.

**Window sizing:** centred window 50–60% of width x 60–70% of height, centre y = 48% (slightly above the middle); side panel
16–24% of width, top aligned 2–6% below the main window's top; docked panel ≤ 25% of width.

### A.6 Mobile adjustments (proposed)

- **Scale floor:** HUD scale = `max(viewportH/1080, 52/108)`, so a nav button is never smaller than **52 pt** on a phone (about
  13% of a 390 pt tall screen). Large CTAs get a floor of 56 pt height.
- **Grid:** on phones show 2 x 2 (4 most used) + a "More" button; nav grid moves up to centre y = 45% so the lower half of the
  left side stays free for the thumbstick. Keep x inset ≥ device safe inset + 8.
- **Bottom corners empty on touch:** cash counter moves into the left counter stack; friend-boost moves to the top-right icon row.
- **Bottom-centre stack:** max 46% of width, bottom inset 12 + safe inset; the quick-buy row may drop to 2 buttons + "+".
  It must not reach into the jump-button box (right 170 x bottom 210) or the left 40% thumb area below 60% height.
- **Right offer column:** max 2 offers on phones; bottom-anchored right squares move above the jump button (bottom ≥ 62%).
- **Top-centre:** CTA shrinks to 300 x 72; tabs to 170 x 64; must stay clear of the topbar pills (start x ≥ 30% on phones).
- **Windows:** centred windows become 88–92% of width x 80–86% of height on phones; side panels turn into a tab inside
  the window; the close button keeps 48 pt minimum.
- **Tooltips** become tap-to-toggle (hover does not exist); toasts stay but shrink text to 0.85x.

### A.7 Layout don'ts (from the weaker shots)

- Don't pin HUD to the screen edge: game3 Build (0 px), game5 Auto Wins (2 px), game2 tabs (4 px), game1 buy row (6 px) read as
  cut off. Use ≥ 12 top/bottom, ≥ 16 sides.
- Don't make one row of different-height buttons (game1 +500K/+1M/+10M tops at 889/895/900 raw): grow importance with colour,
  icon or badge, not height, or keep a shared baseline.
- Don't use uneven grid gaps (game1: 28 horizontal vs 9 vertical). One gap token both ways.
- Don't scatter unframed billboard offers with mixed text colours all over the world view (game1 has 4 different text treatments
  in the top third). Max 2 unframed offers, in the right column.
- Don't put the main currency in a bottom corner on touch builds.
- Don't let the right column run into the player list area (6–24% height, right edge) or the top-right icons.

---

## 1. Inventory

### fullscreen UI (8)
| File | Game | What it is | Components visible |
|---|---|---|---|
| 20261119204530 | game1 | Driving HUD on track | Roblox topbar, top level bar, speed stat + satellites, trophy counter, 2x2 nav grid (Go-Karts, Rebirth, Trails, Invite), right custom-speed input, 2x SPEED offer with caption, FREE gift button, bottom size-ladder buy row, world billboards |
| 20261119210648 | game2 | Plot overview | top tab bar (Plot selected), 2x3 nav grid with "!" badge, mode toolbar with keybind numbers, cash + Cash Boost + "+", unframed R$ offers, mute circle, floating world labels |
| 20261119214319 | game3 | Plot hub | topbar gear, FIGHT CTA + AUTO: OFF chip, status line, 2x2 nav grid, Roblox player list, unframed offers, big cash counter with +, Build button (keybind B), friend-bonus corner, world "Your plot" labels, "E Challenge!" proximity prompt |
| 20261119220422 | game3 (crop, 858x992) | Fight mode | RETURN (red, same slot as FIGHT), AUTO chip, player name + WAVE 7, speed row 1x/2x/5x/10x with Robux chips, Spectate button (binoculars, keybind B) |
| 20261119231450 | game4 | Main hub | topbar Music pill, Daily Rewards + Spin icons, Level Up! transient, wins counter, 2x3 nav grid, +560 gain popup, custom speed MAX, 4x Speed rainbow, 2x Wins, Inventory/Troll squares, speed stat + bar + quick-buy row + "+", unframed STOP BOULDERS offer |
| 20261119234523 | game4 (crop, 1486x845) | Spectate + troll panel | stacked +560 popups (fading), right Trolls side panel (Fling/Freeze/Jumpscare/Kill/Slow), spectate bar (◀ name ▶), red X square |
| 20261120000205 | game5 (crop, 745x680) | Tower defense shop | wave speed segmented control, Wave 19 bar, "??? at Wave 20", shop window "Restocking in 02:30" with Restock + X, item rows (CD chip, DMG chip, Buy / Sold Out / Robux buttons) |
| 20261120000806 | game5 | Scythe hub | Auto Wins CTA, trophy counter + "+", 2x2 nav grid with "!", x4 POWER / x2 WINS offers with ONLY captions, Insta Kill, stat text + satellites, level bar, XP buy row with overhanging Robux chips, friend boost |

### misc (6)
| File | Game | What it is | Components |
|---|---|---|---|
| 20261119205539 | game1 | Offer button "Teleport Back!" | two-tone magenta button, hex icon inside left, caption "Only 9 [R$]!" in green under it |
| 20261119215451 | game3 | Friend-bonus tooltip | dark tooltip with white inner ring, red title, white body; the corner widget under it |
| 20261119215625 | game3 | Upgrade skill tree (fullscreen overlay) | hex nodes (yellow Energy, green Luck, red Damage, blue Durability, orange Start), locked "?" nodes, price labels, error banner "Unlock the previous upgrade first.", "???" hover tooltip, Close button, dimmed world |
| 20261119234647 | game4 | Spin wheel | lava-ring wheel with gem pointer, 6 segments with % and radial labels, buy stack (Buy 1 / 3 / 5 / 10 with Robux), BEST! tag, Spin (0) CTA, free-spin timer, X close |
| 20261120000917 | game5 | Spin wheel | flat black-ring wheel, pointer gem, X square, buy row [18 / +1 Spins][Spin (0)][36 / +3 Spins] with "BEST DEAL" label |
| 20261121091414 | unknown (kart game) | "Free Boost!" reward popup | tutorial banner "TUTORIAL / BUY A NEW CAR!", gift icon overhang, translucent dark window over a blurred world, sunburst behind the reward, yellow gradient description, CLAIM button, red X |

### toast (3) and special effect (1)
| File | Game | What it is |
|---|---|---|
| toast 20261119205357 | game1 | Error toast: "You don't have enough levels to rebirth", orange text on a translucent dark band |
| toast 20261119205441 | game1 | Level-up toast: green "Level Up! (69)" + white "NEW KARTSPEED: 146 -> 148", with confetti, warm screen tint and blur |
| toast 20261119215428 | game3 | Info toast: "💾 Saved to Slot 1!", white text with blue stroke on a band that fades at both ends |
| special effect 20261119214633 | game3 | Full-screen rainbow colour wash while the Roblox "Buy item" prompt is fading |

### menus\game1 (4)
| File | What | Components |
|---|---|---|
| 20261119204618 | Free Reward | purple header + gift icon, dark-red X, white stud body, blue "Rewards" panel with item tile, blue steps panel (keywords coloured), green Verify |
| 20261119204657 | Go-Karts | red header with kart overhang, dark grey item cards, stat row with icon, OWNED + Equipped, Robux price button, trophy price + Buy, thin scrollbar |
| 20261119205310 | Trails | purple header, same cards, item title tinted with the item's colour, icon overflowing the card |
| 20261119205339 | Rebirth | yellow header, green rewards panel (4 tiles), ⚠ warning line, "Need: Level 100", Rebirth / OR / Skip Rebirth [R$]36 + "LOSE NOTHING!" |

### menus\game2 (21)
| File | What | Components |
|---|---|---|
| 20261119210426 | Daily Rewards (fullscreen) | cyan-blue header + basket icon + red X, 3 + 3 day cards + tall rainbow Day 7 card, Claimed / Claim! / Locked labels, blurred world, HUD hidden |
| 20261119211233 | Shop (top) + Gift panel | red header, "Exclusives!" purple banner, Premium Hacker Crate card (odds tiles 50/30/15/4/1%, LIMITED, strikethrough prices, 4 Robux buttons), gift + info buttons, Gift side panel with avatar |
| 20261119211319 | Crate card, info mode | card faded with "85% of best track…" tiles (info toggled) |
| 20261119211339 | Exclusive Space Crate card | rainbow card background, odds tiles, LIMITED, strikethrough |
| 20261119211349 | Starter Pack card | rainbow card, 3 item tiles with "!" badges, "90% OFF", strikethrough 149R$, Robux 18 button |
| 20261119211402 | Gamepasses section | rainbow section header banner, 2X Cash (green) and 2X Kart Speed (blue) cards with description + price chip |
| 20261119211412 | Gamepasses cont. | VIP (orange), Jetpack (red), Expand Plot (orange), 2x Track Limit (magenta) |
| 20261119211425 | Cash Packs | green header banner, 4 cash cards in a masonry grid, BEST OFFER / HUGE DISCOUNT rainbow words, strikethrough R$ |
| 20261119211528 | Rebirth | blue header, red warning lines, unlock tiles, "You Need :" progress bar, requirement tiles x/y (green met / red not), Rebirth (blue) + [R$]90 (green) with "You keep all money" |
| 20261119211800 | Top tab bar | Race / Plot (selected, bigger) / Shop |
| 20261119211828 | Left nav grid | Shop (with "!"), Rebirth, Karts, Saves, Event |
| 20261119211957 | Saves | orange header, save rows: ACTIVE (green) / NOT ACTIVE (red), Load buttons |
| 20261119212009 | Saves (scrolled) | locked rows: dark overlay + "Upgrade 2 required", dimmed Load |
| 20261119212024 | Inventory | magenta header, kart rows with "Common" rarity text, stat icons, Equip / Equipped (dark) |
| 20261119212311 | Codes | teal card, "Insert Code Here" field, Redeem |
| 20261119212502 | Sell | green header, rows with count "x3", Sell 1 (green) / Sell All (orange) with price above |
| 20261119212547 | Tracks + Mutation | magenta header, stock rows with R$ (magenta) / $ (green) buttons, out-of-stock greyed $200, restock timer + Restock [R$]18; Mutation side panel with odds and rainbow "Mutation Luck" |
| 20261119212709 | Karts Shop + Chance | crate rows with $2K / R$9 / View, Chance side panel (kart + %) |
| 20261119212720 | Chance panel (scrolled) | odds list |
| 20261119212741 | Booster Shop | blue header, booster rows (R$ / $), locked row with "Upgrade 2 required" overlay, restock timer |
| 20261119212912 | Hacker Event + Chance | green window, event currency counter in the header, Refresh timer + button, quest rows with progress bars, crate column with three buttons each, Chance panel |

---

## 2. Component anatomy

Colours are exact samples. Sizes are normalised to 1080 tall unless marked "raw" (crops of unknown scale).

### 2.1 HUD nav button (square, icon + label). Three measured styles

| | game4 (best) | game3 (bold) | game5 (flat) | game2 | game1 |
|---|---|---|---|---|---|
| Size | 108 sq | 149 sq | 100 sq | 111 sq | 148 sq |
| Gap | 15 / 15 | 9 h / 15 v | about 10 | 15 | 28 h / 9 v |
| Outline | 2–3 px, **dark tint of the fill** (yellow `#472A04`, red `#400202`, purple, blue) | 5 px `#1E1E1E` | 3 px `#000000` | 2 px `#000000` | 3 px `#000000` |
| Radius | about 10 | about 4 (nearly square) | 0–2 | about 10 | about 14 |
| Inner rim | none visible; 1 px lighter line top | **4 px lighter tint** (yellow `#FEE495`, green `#82EB80`) | none | none | none |
| Fill | vertical gradient, light top → deep bottom (Shop `#FDD546` → `#FE9911`) | near-flat (`#FCC82B`, `#04D600`) + **diagonal gloss stripes** (2–3 white bands at about 15% opacity, 60° slant) | flat `#7AEA1D`-type, studs visible | gradient, strong studs | gradient |
| Stud texture | very faint (≤ 4% luminance) | faint | faint | strong | strong |
| Icon | fills top 70%, extends to the outline, overlaps the label | about 80% of the button, overlaps the label | about 75% | about 75% | about 70% |
| Label | white, heavy rounded (Fredoka One / Gotham Black look), TextSize about 26, stroke 2–3 px dark (`#0F1133` navy-black) | TextSize about 30, navy stroke `#050533` 3 px | white, black stroke | white, black stroke | white, black stroke |
| Label placement | bottom-centre, 4–6 px above the bottom outline, sits **on top of** the icon | same | same | same | same |

Colour assignment (consistent across games): Shop = yellow-orange or red-pink; Rebirth = red-pink; Trails = purple;
Pets = cyan-blue; Worlds = green; Titles = magenta; Index = purple; Saves = blue; Upgrades = green; Event = green;
Inventory = orange; Troll = purple. **Neighbouring buttons never share a hue.**

Notification badge: red circle (game2, about 28 on a 111 button, white "!" with dark stroke, thin white ring) or red square
with black outline (game5, 35 on a 100 button), centre on the button's top-right corner, overhanging by about 40% of its size.

### 2.2 Currency counter
Icon (64–90) left + big number (cap 34–60, TextSize 44–72) + optional "+" square (36–42, green `#7DFB10`-type with dark
outline) after the number or as a badge on the icon (game3: "+" sits on the icon's bottom-right).
Number fill: orange-yellow vertical gradient (game4: yellow top → orange bottom), dark brown/black stroke 3 px.
No background panel. game1 alone puts a faint dark gradient strip behind it (reads cheaper).

### 2.3 Top-centre CTA and secondary chip (game3, game5)
- CTA 428 x 91 (game3) / 338 x 98 (game5). game3: green gradient `#C6F03B` → `#6FC71A`-type with dark-green outline and 3 px light
  rim; text "FIGHT" white heavy, cap about 50, black stroke 3–4. game5: red `#F02060`-type fill, black 4 px outline, text white with
  black stroke.
- Secondary chip "AUTO: OFF" 228 x 68, red, same style, text cap about 32. State lives in the text ("ON"/"OFF"); ON is green.
- Mode swap: the same slot changes label and colour (FIGHT green → RETURN red). The layout never moves.

### 2.4 Top tab bar (game2)
3 tabs, 232 x 87, gap 10, colours green / orange / magenta, 2 px dark outline, studs. **Selected = 257 x 95 (+10%) and its top
edge stays put while it grows downward.** No other selected styling. StudKit should add: unselected tabs at 85% saturation or
behind a 25% darken, plus a 4 px light underline or lip on the selected tab.

### 2.5 Mode toolbar button (game2, game3)
Square 130–156, keybind hint top-left (white digit or letter, TextSize about 32, black stroke, inside the button 6 px from the corners).
Label 1–2 lines centred bottom ("Build Mode"). game3 "Build" uses a dark charcoal fill (`#2A2A30`-type) with a 5 px near-black
outline, so the colourful icon pops: **neutral tool buttons, coloured menu buttons.**

### 2.6 HUD progress bar
- game4: outer 1 px `#000000` + 3 px navy `#011831` outline (about 4 total), inner 3 px light rim `#97E7FE`, fill vertical
  gradient `#22EBFD` → `#15AFF1`, empty track light grey `#EAF3EA`/`#D7D7D7` with faint studs. **The fill segment has its own
  outline and rim** (rounded end, navy line at the fill edge). Text inside: left "Level 29", right "968/1.82k", white,
  cap about 34, black stroke 3. Size 743 x 64, radius about 10.
- game5: 4 px black outline, fill `#00DDFF` → `#0089FF`, **track = translucent dark (world darkened about 45%)**, size 1060 x 78,
  radius 0–2, text left/right.
- game1: 3 px black, fill flat `#38B6FF`, track `#E2F2FA` with studs, size 931 x 73.
- Satellites: small stroked texts on the bar's top-left and top-right ("x2.8 Multiplier" purple, "x2 Speed" purple)
  or stacked right-aligned at the bar's right end (game5: "Trails: x4.50" green, "Rebirth: x11.00" magenta).

### 2.7 Quick-buy button (bottom row) with price chip
- game4: 208 x 67, radius about 10, outline 3 px dark tint (blue `#031447`, purple `#2E003F`), 3 px light inner rim (`#54D9FC`,
  `#F159FC`), fill blue `#29BEFA`, purple `#CF29F9`, orange-yellow. **Icon (shoe) centred and overflowing the top edge by about 30%,
  drawn behind the text.** Text "+100K" white cap about 34, black stroke.
- game5: 62 tall, 4 px black outline, 6 px lighter rim, flat fill; **Robux price chip overhangs the top-left corner**: green
  Robux hex icon (about 26) + number (cap about 18), green fill text with dark stroke, no chip background.
- The "+" square at the end of the row: green `#8AFB2A` with 3 px dark-green `#0A3D00` outline + `#ABEB9B` rim; white "+" with
  black stroke; opens the full shop tab.

### 2.8 Right-column offer button (game4/game5)
238 x 69 (game4), 228 x 65 (game5). Icon centred **behind** the text at about 60% opacity, with a sunburst glow behind it
(4x Speed). Fill per meaning: rainbow horizontal gradient (red → orange → yellow → green → blue → violet) for the top
offer; orange for 2x Wins; cyan for an input. Price chip (green Robux hex + number) overhangs the top-left by 50%. game5 instead
puts a caption under it: "ONLY [R$]9" white with black stroke, right-aligned to the button. Input variant ("Custom Speed MAX"):
label above (white, cap about 22), pencil icon overhanging the left edge by 40% of its width, helper text under "MAX: 132".

### 2.9 Unframed product billboard (HUD-attached, game1/2/3)
Icon 120–200 + title (stroked, often coloured: red "STOP BOULDERS!", white "Starter PACK!") + price row (green Robux hex
+ green number, cap about 40) + optional tag ("PERMANENT" orange-yellow gradient, "OP!" red). Floats on the right edge.
Polished version (game3/4): one title colour per offer, price always with the Robux icon. Weak version (game2): plain white
text "19R$".

### 2.10 Roblox-style topbar pill (game3 gear, game4 Music)
Height 44 raw px, fully rounded, dark translucent fill (≈ `#191B22` at about 85%), white glyph 20 px, optional white label
(TextSize 14). Gap 8 from Roblox's last pill. Never stud-textured: it must look like Roblox chrome, not game UI.

### 2.11 Friend-boost corner widget + tooltip (game3)
Corner widget: blob icon (about 110) with "+0%" red text (`#FF3030`-type, white then black stroke, about 50 cap) overlapping the
bottom of the icon. Hover tooltip (misc `215451`, raw):
- layers: 2 px `#191919` outer line → **3 px white `#FFFFFF` ring** → fill near-black (`#0D1C08` sampled over grass, i.e. black at
  about 90–92% opacity) → content.
- radius about 10, padding about 14 h / 10 v, size 273 x 90 raw.
- text: title "Friend Bonus +0%" red `#FF4A4A`-type; body "+10% fight cash per friend here. Click to invite!" white, 2 lines, centred,
  heavy rounded font, TextSize about 20 raw, no stroke.
- placement: above the widget, right edge flush with it, about 10 px gap; no arrow.

### 2.12 Hex skill-tree node (game3 upgrades, fullscreen overlay)
- Pointy-top hexagon about 120 w x 140 h (on a screen about 994 tall, so about 130 x 150 norm), centres spaced about 137 horizontally,
  rows offset half a hex (honeycomb).
- layers: dark tinted outline (`#24250C` on yellow, about 4 px) → flat fill (Energy `#F1C830` → `#E9C12F`, Damage `#EB5C49`,
  Luck `#52CB52`, Durability `#6797DE`, Start `#F4BA37`) → **bottom 1/5 band darker** (`#A28724`, `#A44238`) + right side
  slightly darker = a 3D lip → white-outlined icon in the middle.
- label: white heavy text with `#14181E` stroke **straddling the hex's top edge** ("Energy II", "Damage III").
- price: under the icon, inside the bottom: cash icon + green number `#55E03A`-type ("90k", "110k", "12k").
- states: owned/available = coloured; next-buyable = coloured with a price; **locked/unknown = near-black hex `#14181E` with a big white
  "?"**; hovering a locked one shows a tiny tooltip "???" (`#181C23` fill, 2 px `#101319` border, white text, radius 2, about 60 x 40 raw)
  offset right-down of the cursor.
- error feedback "Unlock the previous upgrade first.": red `#FF5C5C` text, 3 px dark-red `#46080C` stroke, green up-arrow icon on the
  left, on a **horizontal dark band** (black about 40%, fading at the ends) placed at 23% of height, over the tree.
- Close: wide pink-to-red button (`#D64394` top → `#D91B27` bottom, 5 px `#0F181D` outline, 4 px light rim `#DEC1C3`), about 280 x 75,
  bottom-centre, its lower part going off-screen.

### 2.13 Spin wheel composite (game4 / game5)
- game4 wheel: about 62% of the crop height; thick decorative ring (lava rocks), red gem pointer at 12 o'clock overlapping the
  ring, 6 segments with flat fills (purple, orange, rainbow, light blue, blue, yellow), black 4 px dividers, a centre hub, radial
  labels (white heavy, black stroke), % labels near the hub (white, black stroke), an item icon per segment.
- game5 wheel: plain 8 px black ring, pastel segment fills, the same structure; a 4-direction cut shows the labels rotate with the segment.
- **Buy stack (game4):** 4 buttons about 272 x 80 raw, outline 3 px navy `#001C3E`, light rim 3 px `#77DDFF`, gradient
  `#76DCFE` → `#079BEE` (blue), then yellow, purple, and a rainbow one for x10. Content: Robux icon + price (white, cap 38 raw).
  **Caption "Buy 1 / Buy 3 / Buy 5 / Buy 10" straddles each button's bottom edge** (orange-yellow, dark stroke).
  **The two middle buttons are shifted 20 px right: the stack follows the wheel's curve.**
  "BEST!" tag: green stroked text rotated about −15°, overhanging the top-right of the best value.
- Spin CTA: green `#DEFB24` → `#59FB0A`, 4 px dark-green `#003E04` outline, light rim `#B9FF75`, "Spin (0)" white with black stroke;
  free-spin timer under it "+1 Free Spin in: 17:25:22" in yellow-orange stroked text.
- X close: 82 raw square, outline 3 px `#450000`, rim `#F68B99`, fill pink-red `#FB6196` → `#FD2848`, white X with a dark stroke;
  sits outside the wheel's top-right.
- game5 buy row: [cyan 18 / "+1 Spins"] [purple "Spin (0)"] [orange 36 / "+3 Spins"] with "BEST DEAL" above the best;
  black 4–5 px outline, **6 px inner rim** (`#B3EDFF` on cyan `#00C2FF`; `#DBB3FF` on purple `#C600FF`).

### 2.14 Reward popup "Free Boost!" (misc `091414`)
- Backdrop: strong blur of the world (no dim).
- Window: translucent dark fill (samples `#39394D` → `#524E52`, i.e. about `#1E1E2A` at about 70% over the blur), 2–3 px `#211E24`
  outline, radius about 10. Size about 670 x 485 raw.
- Tutorial pill banner on top, overlapping the window's top edge: yellow `#FDC51F` → orange `#FD9C0B` gradient, 3 px black outline,
  fully round ends, visible studs with lighter tops (`#F8CF5B`), small label "TUTORIAL" (white with orange stroke) + big "BUY A NEW CAR!"
  (white with black stroke).
- Gift icon (about 110 raw) overhanging the top-left corner, slightly rotated.
- Title "Free Boost!" white heavy, cap about 50 raw, 3 px black stroke, centred at the window top; red X square top-right (`#FF0000` →
  `#9F0000`, 3–4 px black outline, radius about 8, white X with black stroke).
- Subtitle "A gift, just for you!" white heavy, cap about 22.
- Reward icon (potion) with a **sunburst** (about 16 gold rays, about 45% opacity, radius about 1.6x the icon) behind it.
- Description "x2 Power for 10 minutes!" in **vertical yellow → orange gradient text** with a dark stroke.
- CLAIM: green `#5FDC24` → `#4BAD1B`, 3 px **dark-green `#145A14` outline** (tinted, not black), visible studs, white "CLAIM" with a black
  stroke, about 55% of the window width.

### 2.15 Side panel list (game4 Trolls)
Panel about 436 x 537 raw (23% w x 54% h). Header: purple gradient bar with the icon (devil face) at the left, title white heavy;
body white with faint studs, 3 px dark outline, radius about 12. Buttons full width minus 40 padding: 318 x 70 raw, vertical step 87,
colours orange (Fling), blue (Freeze), purple (Jumpscare), red (Kill), light grey (Slow), each dark-outlined + rim + gradient, white
text with black stroke.

### 2.16 Toasts (three styles)
| | Error (game1) | Level up (game1) | Info (game3) |
|---|---|---|---|
| Position | centred, about 21–28% of height | about 13–20% of height, under the stat text | centred band |
| Band | black at about **35%** opacity, about 80 tall, about 63%+ of screen width, hard edges | no band | black at about **65%** opacity, about 44 tall, **ends fade to 0 over the outer 25% each side** |
| Text | orange `#FFA200`, TextSize about 60, black stroke 3 px, sentence case | line 1 green `#39E50C`-type, stroke dark green `#002500` 3 px; line 2 white, dark stroke 4 px, UPPERCASE | white, TextSize about 28, **blue stroke `#005A87`** 3 px; emoji or icon before the text |
| Extras | — | confetti squares everywhere, **warm orange screen tint** (grey road turns `#9B4D33`), slight blur | — |

### 2.17 Floating gain popup "+560" (game4)
White heavy text, cap about 55, black stroke 4 px, with the currency/stat icon (shoe) to the right at about 1.2x the cap height.
Several stack up and to the left of each other; older ones are translucent ("+560" ghost at about 50%): rise and fade.

### 2.18 Spectate bar (game4)
Bottom-centre: ◀ (118 sq) | name bar (487 x 117, blue, "mournme (@zaza_galaxy)" white text) | ▶ (118 sq), gap 22; label
"Spectating:" above the name bar (white, black stroke); red X square (81) above the label, centred. All blue gradient with dark
navy outline + light rim (same button recipe as everything else).

### 2.19 Speed / wave segmented controls
- game3 fight speed: 1x red, 2x green, 5x and 10x purple (premium) with a Robux chip overhanging the top-right ("[R$]299", "[R$]599").
  About 98 x 79 each, gap 10, each with its own dark outline, labels "1×" white with stroke.
- game5 wave: [⏩ Auto Wave][x1][Stop][x2][x3]: the active one is red and much wider ("Stop"), the others cyan; the caption "Auto Wave"
  under the icon button.

### 2.20 Full-screen rainbow wash (special effect, game3)
While the Roblox "Buy item" prompt is fading, the whole screen (HUD included) is tinted by a large soft multi-colour gradient:
centre violet/indigo (`#6454A4`, `#291443`), left edge yellow-green (`#635F0F`, `#609A15`), top-centre blue-teal (`#1E3448`),
top-right red (`#862E28`), right yellow (`#7C8A22`), bottom-middle blue (`#1E3981`). Everything is about 45–55% darker than normal (game3
Shop button `#84AFC7` turns `#527D4B`). It looks like a full-screen gradient image (or a ColorCorrection tint) at about 50% opacity,
used as a purchase celebration or "premium moment" flash.

### 2.21 Teleport offer button (misc, game1)
Two-tone body: top half lighter magenta `#E75AD7`, bottom half pink `#FF63BF` → `#ED3D89` (a hard split, not a gradient = glossy),
3 px near-black outline `#07000E`, radius about 10; round hex icon inside on the left (about 0.8x height); text "Teleport Back!" white,
black stroke; caption "Only 9 [R$]!" green with dark stroke, centred under it, overlapping the outline by about 10%.

### 2.22 Tower-defense shop row (game5 crop)
Card: blue checkered fill, dark outline; left preview tile (blue) with chips at the top ("⏱ CD: 0.42s" dark-blue chip) and bottom
("🔥 DMG: 18.00K" dark chip); name (white heavy, black stroke, large), price green `$1.25M`, "Stock: 1"; buttons bottom-right:
Buy (green) + Robux price (purple). Sold-out state: grey "Sold Out" button, Robux price still active. Header: target icon overhanging
left, "Restocking in 02:30" white heavy, Restock (green) + X (red) in the header.

### 2.23 Weaker-game windows (for contrast)
- **game1 window:** header gradient red `#FE0105` → `#AC0104` (or purple, yellow), **5 px black outline**, header icon overhanging left;
  body `#EEEEEE` light grey with studs, 5 px black outline; cards **`#646464` dark grey**, 3 px black outline, preview tile `#5E5E5E`;
  close = red square with a **dark-red X glyph (`#D23344` on `#AA0222`)**: no white, reads as disabled.
- **game2 window:** header vertical gradient teal `#23E9DD` → blue `#1F7BEA`, 3 px black outline, high-contrast studs; body light
  blue `#B8DEFF` with **dark studs (`#8BA8C1`, about 25% contrast)**; cards with a navy `#003753` 3 px outline and their own textures;
  close = red square with a plain white "X" letter.

---

## 3. Tokens (proposed, from these shots)

### 3.1 Layout tokens (normalised to 1080 tall, multiplied by UIScale)
| Token | Value | Source |
|---|---|---|
| `edge.side` | 18 | game3/4/5: 15–20 |
| `edge.top` | 12 (never < 8) | weaker games at 0–4 look cut off |
| `edge.bottom` | 18 | game4: 19 |
| `hud.nav.size` | 108 (large 148, compact 96) | game4 108; game3 149; game5 100 |
| `hud.nav.gap` | 14 | game4 15 |
| `hud.nav.cols` / `maxRows` | 2 / 3 | all |
| `hud.nav.centerY` | 0.53 (mobile 0.45) | 50–55% |
| `hud.counter.height` | 66; icon 66; TextSize 48 | game4 |
| `hud.counter.topY` | 0.30 | 28.5–36% |
| `hud.offer.size` | 236 x 68, step 100 | game4/5 |
| `hud.offer.centerY` | 0.43 | 28–57% band |
| `hud.cta.size` | 400 x 88; secondary 210 x 64 | game3/5 |
| `hud.tab.size` | 230 x 86; selected scale 1.1 | game2 |
| `hud.bar.size` | 740 x 64 (36% width); wide variant 1060 x 78 | game4/5 |
| `hud.buyRow.height` | 66; gap 14; "+" square = height | game4 |
| `hud.tool.size` | 130; gap 30 | game2/3 |
| `hud.corner.max` | 120 | game3 friend widget |
| `hud.topIcon.size` | 80 icon + 14 label | game4 |
| `announce.y` | 0.13 | Level Up 10–15% |
| `window.center` | 52–60% w x 62–70% h, centre y 0.48 | game2 |
| `panel.side.width` | 0.18–0.24 w | game2/4 |
| `touch.min` | 52 pt nav, 48 pt close | Roblox mobile |

### 3.2 Colour tokens (measured)
| Token | Top / main | Bottom | Outline | Rim |
|---|---|---|---|---|
| `blue` (buy, info) | `#76DCFE` | `#079BEE` | `#001C3E` 3 px | `#77DDFF` 3 px |
| `blue.bar` fill | `#22EBFD` | `#15AFF1` | `#011831` 3 px + 1 px black | `#97E7FE` 3 px |
| `green` (claim, spin, buy) | `#DEFB24` (lime) / `#5FDC24` | `#59FB0A` / `#4BAD1B` | `#003E04` / `#145A14` 3–4 px | `#B9FF75` |
| `yellow` (shop, tutorial) | `#FDD546` / `#FDC51F` | `#FE9911` / `#FD9C0B` | `#472A04` 2–3 px (or black on banners) | `#FEE495` |
| `red` (close, danger) | `#FB6196` / `#FF0000` | `#FD2848` / `#9F0000` | `#450000` 3 px | `#F68B99` |
| `red.pink` (wide close) | `#D64394` | `#D91B27` | `#0F181D` 5 px | `#DEC1C3` 4 px |
| `purple` (premium) | `#F159FC` rim / `#CF29F9` | `#C600FF` | `#2E003F` 3 px | `#DBB3FF` (flat style) |
| `cyan` (flat style) | `#00C2FF` | — | black 4–5 px | `#B3EDFF` 6 px |
| `magenta` offer | `#E75AD7` upper | `#FF63BF` → `#ED3D89` lower | `#07000E` 3 px | — |
| `rainbow` | red `#BC0B00` → orange `#FA8F00` → lime `#B4D800` → green `#00FE7C` → blue `#068CF3` → violet `#2900FB` → magenta `#D800D4` → red `#E7002E` (horizontal) | | dark (`#1E0000`) 4 px | — |
| `tooltip` | fill black @ 0.9 | — | `#191919` 2 px | white 3 px |
| `toast.band.info` | black @ 0.65, 25% end fades | | | |
| `toast.band.error` | black @ 0.35 | | | |
| `glass.window` | `#1E1E2A` @ 0.7 over blur | | `#211E24` 2–3 px | |
| `locked` | `#14181E` | | | white "?" |
| `track.light` | `#EAF3EA` / `#D7D7D7` | | | |
| text: error | `#FF5C5C` fill, `#46080C` stroke 3 px; orange `#FFA200` + black for big errors | | | |
| text: info | white, stroke `#005A87` (blue tint) 3 px | | | |
| text: success | `#39E50C`, stroke `#002500` | | | |
| text: price | green `#55E03A`-type with dark-green stroke, Robux hex icon in the same green | | | |
| text stroke default | `#0F1133` / `#050533` navy-black (game3) or a dark tint of the parent (game4), 2–3 px HUD, 3–4 px titles | | | |

### 3.3 Hex node fills (skill tree)
Energy `#F1C830` (lip `#A28724`), Damage `#EB5C49` (lip `#A44238`), Luck `#52CB52`, Durability `#6797DE`, Start `#F4BA37`,
Locked `#14181E`. Node outline = about 30% value of the fill, 4 px.

### 3.4 Text sizes (normalised TextSize ≈ cap / 0.7)
HUD nav label 26 · counter 48 · offer label 34 · bar text 34 · CTA 60–70 · tabs 54 · status line 30 · announce 60
· toast info 28 · toast big 60 · floating gain 72 · tooltip body 22 · caption under offers 24.

### 3.5 Textures and FX assets needed
- Stud tile (subtle): ≤ 4–5% luminance contrast on HUD buttons and bars; tile about 1/4 of the button height (game4 about 25 px on 108).
- Diagonal gloss stripes overlay (game3 bold style).
- Sunburst rays (16 rays, soft, gold).
- Rainbow horizontal gradient (above) and a soft full-screen multi-colour wash.
- Confetti square particles (6–10 colours, 6–12 px).
- Robux hex icon in green and white versions; cash, trophy, gift, pencil, lightning, shoe stat icons.

---

## 4. Layout and placement
See **section A** (moved to the top as requested).

---

## 5. Motion and sound

Observed or implied by these shots, with proposed timings:

| Thing | Evidence | Proposal |
|---|---|---|
| Floating gain "+N [icon]" | game4: stacked +560 with ghosted older copies | spawn at a random offset ±80 px around the centre-left; scale 0.6 → 1.15 → 1.0 (0.18 s, Back out); rise 70 px over 0.9 s (Quad out); fade out over the last 0.35 s; newer ones on top; max 6 alive |
| Level Up announce | game4 "Level Up! (28 > 29)", game1 toast | text pops (0.6 → 1.1 → 1.0, 0.25 s, Back out), holds 1.6 s, rises 20 px + fades 0.3 s; game1 adds a **warm screen tint** (ColorCorrection TintColor orange about 30%, 0.15 s in, 0.6 s out), **confetti burst** (40 squares, 1.2 s) and a short blur (size 8, 0.3 s) |
| Error toast | game1 orange band | band fades in 0.1 s; text shakes horizontally ±6 px twice (0.2 s); holds 1.8 s; fades 0.25 s; error "bonk" sound |
| Info toast | game3 band with faded ends | slides down 12 px + fades in 0.15 s (Quad out), holds 1.5 s, fades 0.3 s; soft chime |
| Rainbow purchase wash | special effect shot | on purchase success: wash fades in 0.12 s to 50%, hue-rotates slowly (one cycle per 3 s), fades out over 0.8 s; pair with a sparkle "ka-ching" sound |
| Selected tab | game2 Plot 10% bigger | tween scale 1.0 → 1.1 in 0.12 s (Back out) on select; others back to 1.0 |
| Spin buy stack on an arc | game4 middle buttons offset 20 px | static layout; hover: scale 1.06 + nudge 6 px right (0.1 s), click sound |
| Hover on HUD buttons | implied | scale 1.0 → 1.06 (0.08 s, Quad out) and icon rotates ±4° wobble once; press 0.94; hover tick sound; neighbours do not move (HUD) |
| "!" badge | game2/5 | gentle pulse scale 1.0 ↔ 1.12 every 1.2 s (Sine in-out) |
| Offer buttons (rainbow) | game4 4x Speed | rainbow gradient offset scrolls slowly (one loop per 4 s); sunburst behind the icon rotates 10°/s |
| Spin wheel | misc | spin 4–6 s, Quint out, pointer gem ticks (rotates −12° and springs back) on each segment boundary with a tick sound |
| Sunburst behind a reward | Free Boost popup | rotate 15°/s, opacity pulse 0.35 ↔ 0.5 |
| Menu open/close | game2 hides HUD | HUD groups fade and slide 20 px toward their edge (0.12 s); window pops 0.85 → 1.0 (0.2 s, Back out); blur 0 → 20 in 0.15 s |
| Skill-tree error banner | game3 | appears instantly, holds 1.5 s, fades 0.3 s; the clicked hex shakes ±5 px |

---

## 6. Nuances and rules

### 6.1 Polish rules from the fullscreen and misc shots (DO)
1. **One button recipe everywhere:** dark tinted outline (2–3 px HUD, 3–5 px windows) → vertical gradient fill → 2–4 px lighter
   inner rim → faint studs → icon → stroked white text. Everything from HUD squares to wheel buy buttons uses it (game4).
2. **Tint outlines and strokes from the fill** (dark brown on yellow, navy on blue, dark green on green) or use one navy-black
   (`#0F1133`). Pure `#000000` on everything (game1/5) looks flat.
3. **Things overhang their containers:** icons above button tops, pencil off the left edge, price chips on top-left corners,
   labels straddling hex tops, "BEST!" tags on corners, captions straddling bottom edges, header icons over window edges. Every
   polished widget has one overhang.
4. **Price is always icon + number** in the price-green, never typed "R$" (game2 "19R$" looks cheap).
5. **Captions under offers** ("ONLY [R$]9", "PERMANENT", "Max: 132", "+1 Spins", "Buy 3") carry the value message; the button stays short.
6. **Show value with a tag, not a size change:** BEST!, BEST DEAL, OP!, LIMITED, strikethrough old price.
7. **Align columns:** bar width = buy row width; right-squares bottom = left-grid bottom; equal gaps both ways.
8. **Mode changes reuse slots:** FIGHT ↔ RETURN, Build ↔ Spectate: same size and place, new colour and label.
9. **Keybind hints** on tool buttons (top-left digit or letter): cheap and very readable.
10. **Unknown or locked = black with "?"**; a hover on it gives "???". Mystery reads better than a greyed copy.
11. **Errors say what to do** ("Unlock the previous upgrade first.") in red with a dark stroke on a dark band, near the action.
12. **Toast bands are translucent black with faded ends**; the text stroke can be a coloured tint (blue on info).
13. **Celebrate:** level-up = tint + confetti + popup text; purchase = rainbow wash. Short, full-screen, then gone.
14. **Tooltips: dark fill + white inner ring + coloured title + white body.** High contrast over any world.
15. **Roblox-chrome look-alikes** for system toggles (music, settings) next to the Roblox pill.
16. **Arc layouts next to round things** (buy stack follows the wheel curve).
17. **Gradient text** (yellow → orange) for reward descriptions and counters; plain white for actions.
18. **Rainbow fill only for the single best or premium thing** on screen.

### 6.2 game1: does well
- Category colour per menu header (red karts, purple trails, yellow rebirth, purple reward): you know where you are.
- Header icon overhangs the header's left edge.
- Coloured keywords inside instructions ("**Like** The Game!", "**Favorite**", "**Group**").
- "OR" between the free and the paid choice, with a value caption under the paid one ("LOSE NOTHING!").
- Item titles tinted with the item's own colour (Blue Trail, Green Trail); icons overflow the card's left edge.
- OWNED shown as green text + an "Equipped" state button.

### 6.3 game1: don'ts (why it looks worse than game3/game4)
1. Don't use **mid-grey cards (`#646464`) inside a light window**: muddy, no hierarchy. Use a tinted card (light tint of the
   window colour, or a rarity colour) with a dark tinted outline.
2. Don't draw the **close X in dark red on red**: it reads as disabled. Close = white X with a dark stroke on a red gradient.
3. Don't put **5 px pure-black outlines on every layer** (header, body, card, tile): heavy and flat. Outline the window and
   buttons; cards get 2–3 px tinted outlines.
4. Don't use the **same strong stud texture on header, body, cards and buttons**: the texture is a seasoning, not the meal.
5. Don't leave buttons without an inner rim or highlight: they look like flat stickers.
6. Don't mix fonts (rounded display + Montserrat body); use one rounded heavy family at 2–3 weights.
7. Don't use emoji (⚠) as UI icons inside text.
8. Don't use the default thin grey scrollbar; style it (6–8 px, rounded, tinted thumb, inset 6 px).
9. Don't place HUD flush to the edges or grow buttons in a row to show value (§A.7).

### 6.4 game2: does well
- **Window + attached side panel** (Chance / Gift / Mutation) for odds and context without a second window.
- **Odds tiles** inside crate cards (icon + % at the bottom) with an info toggle that switches them to text.
- **LIMITED** red label, **strikethrough** old price, "90% OFF", rainbow "BEST OFFER" / "HUGE DISCOUNT" words.
- **Gamepass cards colour-coded per pass**, big icon left, description right, price chip bottom-right.
- **Masonry cash-pack grid** (bigger card = bigger pack).
- **Daily rewards:** a 3 + 3 grid + one tall rainbow Day 7 card; states Claimed / Claim! / Locked; future reward hidden as "???".
- **Requirement tiles with counters coloured by state** (green "8/5" met, red "1/3" not).
- **Restock timer + paid restock** button pinned at the bottom of stock lists.
- **Saves:** ACTIVE green / NOT ACTIVE red; locked slots say exactly which upgrade unlocks them.
- **Selected top tab is bigger**; "!" badges on nav buttons; keybind digits on the toolbar.
- Hides the HUD when a window opens; blurs the world.

### 6.5 game2: don'ts
1. Don't use **high-contrast studs on large light surfaces** (body `#B8DEFF` with `#8BA8C1` studs): noisy, fights the content. Keep
   ≤ 5% contrast on window bodies and ≤ 10% on headers and buttons.
2. Don't **type "R$"** or mix price formats in one list ($2K / R$9 / [icon]18). One price chip component: currency icon + number.
3. Don't make **flat dark-grey label boxes** for states ("Claimed", "Locked" on `#555`): use a state chip with an icon (✓, 🔒) and the
   button recipe at low saturation.
4. Don't put a locked overlay **text over the original text** ("Upgrade 2 required" on top of "Earn 100% more money"): blur or hide
   the content, show a lock icon + one line.
5. Don't use **white-to-grey gradient cards** (Saves, Inventory, Sell): they look like default frames. Use tinted cards.
6. Don't use **rainbow backgrounds behind white text** without a heavy stroke; keep rainbow to small fills (buttons, tags) or under a
   30% dark overlay.
7. Don't stack **three warning lines in three colours and sizes** (Rebirth): one warning line + an icon.
8. Don't draw strikethrough prices as a red slash overlapping the next element; keep them small, above the real price, inside the card.
9. Don't use the **same magenta header for every side panel** regardless of the parent's colour; side panels inherit the parent's hue
   or use a neutral dark header.
10. Don't clip lists hard at the window bottom; fade the last 24 px or pad so the last card is never half-cut, and style the scrollbar.
11. Don't leave inconsistent header layouts (Booster Shop title centred, others left; Hacker Event currency in the header): title
    always left after the icon, utilities right before the X.
12. Don't mix button heights in one card row (Karts Shop: $2K / R$9 / View with different widths and outlines).
13. Don't use placeholder text in mid-grey on a dark field ("Insert Code Here"): use a light field, dark text, 60% placeholder.

### 6.6 Quick checklist for an AI building a StudKit HUD
- [ ] Nav grid left, 2 cols, 108 squares, gap 14, inset 18, centre y 53%, ≤ 3 rows, counter above it at 30%.
- [ ] Offers right, ≤ 3, 236 x 68, price chip overhang top-left, caption under it, rainbow only on the top one.
- [ ] One top-centre CTA or tab bar, y 12, ≤ 44% width; status line under it; announce band at 13%.
- [ ] Bottom stack: stat → bar → buy row, equal widths, ≥ 18 from the bottom.
- [ ] Top-left untouched except Roblox-style pills; 6–24% of height on the right edge left for the player list.
- [ ] Touch: scale floor 52 pt, bottom corners empty, nothing in the thumbstick or jump zones, ≤ 2 offers, 2x2 + More.
- [ ] Windows hide the HUD (keep counters), blur 16–24 by default, dim 0.6 only for fullscreen overlays.
- [ ] Every widget: tinted outline, gradient, inner rim, faint studs, stroked white text, one overhanging element.
