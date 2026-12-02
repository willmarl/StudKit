# Teardown template (each teardown agent follows this)

Source screenshots: your own folder of other games' UI screenshots (private reference only, never in the repo).
Crops you make go in `references/` at the repo root (git-ignored, never shipped).

Measure, don't guess: use Python (`python -I`, Pillow) to sample exact hex colours (gradient top/middle/bottom,
outline, lip, text fill, text stroke) and to measure pixel sizes. Normalise sizes to a 1080 px-tall screen
(`value * 1080 / screenshot_height`, or relative to the window's height when the screenshot is cropped) and say which.

## 1. Inventory
One row per screenshot: file, what screen/menu it is, components visible.

## 2. Component anatomy
For every distinct component (window, header, close button, primary/secondary/premium button, HUD button,
item card, rarity card, badge/tag, price chip, progress bar, tabs, toggle, tooltip, toast, counter, timer chip,
scroll bar, list row, compare row, odds row, popup, etc.):
- layers from back to front (shadow, outline, fill gradient, stud/stripe/sunburst texture, gloss/sheen, bottom lip/bevel, inner stroke, content)
- outline width, corner radius, padding, gaps (normalised px)
- gradient stops (hex) and direction; texture opacity and tile size
- text: font look (rounded heavy, e.g. Fredoka One / Gotham Black-like), size, fill hex, stroke hex + thickness, casing
- icon placement (inside, overhanging a corner, size ratio)
- states seen (normal, hover, pressed, disabled, locked, selected, owned) and how they differ
- variants by colour meaning (green = buy/claim, purple/rainbow = premium/Robux, red = close/danger, grey = back...)

## 3. Tokens
A table of proposed design tokens: semantic colours (each with gradient top/bottom, outline, lip), rarity ladder,
outline widths, radii, spacing scale, text sizes, text stroke, shadow, texture assets needed.

## 4. Layout and placement (especially fullscreen shots)
Where HUD elements live (as % of screen), sizes, safe areas, stacking, what stays visible during play, how
menus open over gameplay (dim backdrop? blur?), mobile considerations.

## 5. Motion and sound
What looks animated or implies animation (shine sweeps on bevels, animated galaxy/space backgrounds, rainbow
gradients, pulsing badges, pop-in, hover scale, neighbour nudge, number roll-up, confetti/popups, toasts sliding).
Note: the user says game 4's menus are animated: the bevel shines, the background is a slow galaxy-like animation,
and hovering plays a sound and animates. Propose concrete timings/easings.

## 6. Nuances and rules
The small things that make it look polished (and what makes the weaker games look worse). Write them as
do / don't rules an AI can follow.
