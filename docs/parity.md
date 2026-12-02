# HUD parity: game 4 reference vs StudKit (Toy)

Measured with run-length colour scans (Pillow) along one row or column through each element, on:

- **ref**: the game 4 fullscreen capture (1902 x 1000, raw px); the "@1080" column is raw x 1.08.
- **ours**: a game's HUD built on the kit, in Studio, at a 1920 x 1080 custom device (UI scale 1.0) and the default
  1150 x 761 Studio window (UI scale 0.705, the user's window size). PNG window grabs for 1150, the
  Studio capture for 1080.

"outline" counts the dark band on the left side of the element (top for bars), "bottom" is outline +
lip under the face, "rim" is the pale band just inside the outline. All px are screen px.

## Before (StudKit bf8ce01)

| Element | Metric | ref raw (1000 tall) | ref @1080 | ours @1080 | ours @761 |
|---|---|---|---|---|---|
| Nav tile (Shop) | size | 100 | 108 | 108 | 76 |
| | outline | 3 (2 dark + 1 AA) `#442702` | 3.2 | 2 `#1b004d` | **1** (13 px column only) |
| | rim | 2-3 pale `#fbc752` | 2-3 | 2 | **1** |
| | bottom (outline + lip) | 5 | 5.4 | 4 | 3 |
| | gradient top / mid / bottom | `#fde556` / `#ffba2c` / `#fe8c0d` | | `#b281f7` / `#a12aff` / `#4c11f7` (purple) | same |
| | label | inside the face, baseline 8.5 px above the bottom edge | | straddles the bottom edge, baseline 5.5 px below it | same |
| | label width ("Shop") | 70 (70% of the tile) | 76 | 70 | 49 |
| | label stroke | 3 | 3.2 | 2 | 2 |
| | icon | ~72% of the tile, navy-outlined art, top inside or just poking out | | 86% box, flat white glyph, clipped to the face | same |
| Wins counter | number glyph height | 30 (stroke 4, `#1e1300`) | 32 | 44 (stroke 5) | 31 |
| | icon | ~65 | 70 | 80 | 56 |
| Level bar | height | 60 | 65 | 67 | 47 |
| | outline top / bottom | 4 / 5 | | 2 / 4 | 1-2 / 3 |
| | fill | cyan `#12e4f8`→`#07c9fc` with its own navy outline 3 and pale rim 3 | | blue, own outline 2, rim 2 | 1 / 1 |
| | gap to the button row | 13 | 14 | 10 | 7 |
| Quick-buy (+100K) | height | 62 | 67 | 66 | 46 |
| | outline / bottom | 3 / 5 | | 2 / 4 | 1-2 / 3 |
| | gradient | `#53d9fb` / `#2dc3fb` / `#0384fe` | | `#80d0f5` / `#2bbeff` / `#1684e6` | same |
| Right offers (4x Speed, 2x Wins) | size | 222 x 66 | 240 x 71 | (none) | (none) |
| | outline / rim / bottom | 2-3 / 2-3 pale / 4-5 | | | |
| | price chip | lime Robux icon + lime number over the top-left corner | | | |

**Root cause of the missing outlines.** `Surface` drew the outline as nested Frames inset by the
outline width, and the width came from `crisp()` as a *fractional* design px (2 screen px at UI scale
0.705 = 2.84 design px). `UDim` offsets are whole numbers, so Roblox truncated 2.84 to 2 (and the
`-5.67` size to `-5`): the outline and the rim each rendered as 1.41 px, which pixel-snapped to 1 px on
most sides. Text strokes (`UIStroke.Thickness`, a float) were exact, which is why only the slabs looked
outline-less. `Panel`'s ring and `ProgressBar`'s fill inset had the same truncation. The earlier
"strokes scale with the UI, never under 2 px" change could not help: its 2 px never reached the screen.

## After

| Element | Metric | ref @1080 (ref in a 761 px window: fixed px) | ours @1080 | ours @761 |
|---|---|---|---|---|
| Nav tile (Shop) | outline / rim / bottom | 3.2 / 2-3 / 5.4 (3 / 2-3 / 5) | **3 / 2 / 5** | **3 / 2 / 5** |
| | label | inside, 3 px stroke | inside, baseline ~6% above the bottom edge, **3 px** stroke | **3 px** stroke |
| | label width ("Shop") | 76 (70%) | 74 (69%) | 52 (69%) |
| | icon | ~72%, may poke out of the top | 80% box, may poke 6% out of the top, clipped at the sides and bottom | same |
| Wins counter | number glyph height (stroke) | 32 (4) | 40 incl. stroke (4) | 28 (4) |
| | "+" | on the icon's bottom-right corner | on the icon's bottom-right corner | same |
| Level bar | fill edge top / bottom | 1 black + 3 navy / 3 navy + 2 black | 1 + 3 / 3 + 3 | 1 + 2 / 3 + 3 |
| | gap to the button row | 14 | 14 | 10 |
| Quick-buy (+100K) | outline / bottom | 3 / 5 | 3 / 5 | 3 / 5 |
| | label cap height | 24 (35% of the button) | 25 (TextSize 36) | 18 |
| | icon | behind the label, poking out of the top | the flexed arm behind the label, poking out of the top | same |
| | price | (none) | Robux chip off the bottom-left corner | same |
| Right offers | size | 240 x 71 | 240 x 72 | 169 x 51 |
| | outline / rim / bottom | 2-3 / 2-3 / 4-5 | 3 / 3 / 5 | 3 / 3 / 5 |
| | price chip | lime icon + number over the top-left corner | same | same |
| | icon | behind the label with a white sunburst | same (flexed arm / trophy, slowly turning rays) | same |
| Right squares | size, gap | 106, 20 | 108, 20 | 76, 14 |

Within a pixel of the reference everywhere it was measured, at both sizes. What still differs is
the art (the reference's icons are full-colour cartoon renders with a navy outline; the game's
icon set is a separate job) and the gradients of hues the reference doesn't use (purple tiles).

Checked by `lune run check` (StudKit): `Scale.strokePx` keeps 3 px at UI scale 0.705 and grows
to 4 at 1.33, `Scale.whole` only returns whole design px, and the right column never overlaps
another HUD zone (desktop, laptop, phone, tablet).
