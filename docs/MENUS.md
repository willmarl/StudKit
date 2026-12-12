# StudKit menus: how a menu is composed

`docs/STYLE.md` covers how a surface looks: bevels, colours, text, motion tokens. `docs/BLOCKS.md` has the
ready-made screens (`SettingsMenu`, `HudShell`): use one when it draws the screen you need. This file covers how a
**menu** is put together: which regions it has, where each kind of information goes, how much text it
may carry, and which composition patterns to reuse. It was written from the main reference,
game 4 (all 38 shots in `menus\game4\`), with game 3 (`menus\game3\`) for patterns game 4 lacks.

- **File names.** A six-digit id is the time stamp of a screenshot: `233804` means
  `menus\game4\Pasted image 20261119233804.png`, and `g3/214139` means
  `menus\game3\Pasted image 20261119214139.png`. The `#n` numbers match `docs/teardown/game4.md` §1.
  Three game 4 files are damaged (`234022`, `234239`, `234252`). `234022` and `234252` have complete
  copies (`234025`, `234254`). `234239` (Playtime titles) is described from the teardown.
- **Numbers.** Sizes are given as a share of the **window** (w = window width, h = window height, header
  included), measured by eye from the raw captures (about ±2%). A design px value is at 1080 tall (raw x
  1.08, like the teardown).
- **Crops.** `references/menus/` (git-ignored, never shipped) has full copies of the six shots this file
  leans on most. The older `references/game4/` crops cover the rest.
- These are other games' screens. Use them for analysis only. StudKit builds its own art and layouts.

---

## 0. The short version

A game 4 menu is **a picture with one or two big buttons**, not a page you read. The header tells you
what you have (chips with counts and a `+`), the body shows things (cards, pills, arrows, bars), and the
bottom holds the actions. You never see a sentence of instructions: the shapes explain themselves. An
arrow means "becomes", a check means "equipped", grey means "locked", a bar under a dark button means
"not yet, this far to go".

Three comparisons sum it up (a first draft against game 4; the code is in
`examples/menus-before-after.md`):

| Menu | A first draft | game 4 |
|---|---|---|
| Rebirth | a paragraph, three pink rows ("Strength per hit ×1 → ×2", "Rebirths 0 → 1", "Wins and Strength 0 → 0" in red), a grey bar "0/380 wins (+1× each time)", one muddy disabled button with a tiny "KEEP PETS & LEVELS!" | one red line "Rebirth resets your level!", two column titles "Rebirth 3" / "Rebirth 4", one pair of big coloured pills per stat joined by a big chevron, a gold bar "Level 65/100", then **Rebirth** (green) next to **Skip Rebirth** (rainbow, "KEEP LEVELS!") |
| Shop | a paragraph ("The Robux shop is coming soon…"), a section title, small cards with tiny captions and a "Coming soon" button each | a section title, a **featured hero card** for the limited item (art, name, "1,591/2,500 Remaining", gift + green price), then a 3-wide grid (name on top, big art, gift bottom-left, price bottom-right), with no paragraph anywhere |
| Pets | a paragraph, an "Out" row of three slots, Equip Best mid-scroll, a "Your pets" grid of big cards | **header chips** "paw 3/3 [+]" and "backpack 4/50 [+]"; a dense grid of small cells on the left; a **detail panel** on the right (name, big card, Unequip, red Delete); **Equip Best** and **Unequip All** at the bottom |

---

## 1. Principles

Each principle names the shots it comes from and gives a do and a don't. Most don'ts are real first
drafts, shown with their code and the fix in `examples/menus-before-after.md`.

### 1.1 Show, don't tell: no paragraphs

From: every game 4 shot. The only body sentences in 38 shots are the red warning in `233804` (#9,
"Rebirth resets your level!", 4 words) and the label "Complete:" in `234718` (#35). Everything else is a
name, a number, a section label or a button.
- **Do:** at most **one line of at most 7 words** per menu, and only for a warning (error style, centred)
  or a call to action ("Complete:"). Mechanics are shown by the layout (arrows, checks, bars, locks).
  Anything longer goes in a `Tooltip` or the game's guide.
- **Don't:** open a window with a paragraph, such as two wrapped lines of 26-28 px text at the top of
  Rebirth, Shop or Pets.

### 1.2 Status lives in the header, as chips

From: `233833` (#10 Pets: paw "3/3" [+] and backpack "4/50" [+] between the title and the close button);
g3/215518 (Index: book icon "37/75"); g3/215024 (Shop: a GIFT button in the header).
- **Do:** put the 1-3 numbers that describe the player's state **for this menu** in the header, right
  aligned before the close button: icon + big white number + an optional tiny green `+`. The body holds
  only content.
- **Don't:** put status in the body ("Up to 3 can be out…") or as loose text in the header, such as a
  Pets header in plain text "×2.1 speed 3/3 out".

### 1.3 Limits are visible, with a [+] upsell

From: `233833` (#10: "3/3" equipped and "4/50" stored, each with a `+`); `234359` (#30: the HUD wins
counter has the same green `+` badge); g3/215322 (Saves: locked slots with "Unlock $50k").
- **Do:** wherever there is a cap, show `used/max`. If the cap can be raised (Robux or progression), add
  the `+` right next to the number. Tapping it opens the offer (or the place in the game that raises it).
- **Don't:** hide a cap until the player hits it, so the first the player hears of it is "All 3 slots
  are full" in a red toast after a failed tap.

### 1.4 Numbers are big and carry an icon; words are small or gone

From: `233804` (pills "x2.5 Speed" with the shoe behind the label), `233833` (cells: shoe + "x1.08"),
`234801` (#36: trophy + gold "220", the largest text in the panel), `233434` (Robux icon + "1080").
- **Do:** treat **icon + number** as one unit, at least as large as any label near it. The icon is the
  unit (a shoe means speed), so no word is needed. Use `Format.short` ("1,500" below 10,000, "12.5K" from it).
- **Don't:** write "Strength per hit ×2 → ×3" as a sentence with small numbers, or pack a label like
  "396K/1.13K wins (+1× each time)".

### 1.5 Before → after is a pair of pills with a chevron, under two column titles

From: `233804` (#9). Two columns titled once ("Rebirth 3", "Rebirth 4"). One row per stat. Each value is
its own coloured pill (blue for speed, orange for max level), with the stat's icon behind the text. A big
light chevron sits in the gutter between them.
- **Do:** compare as two aligned columns. Colour each row by its stat, not by the menu. Show only what
  improves. Say what is lost in the one warning line (1.1).
- **Don't:** use one long row with "label  a → b" at its right end (today's `CompareRow`), and don't add a
  red row for what resets ("Wins and Strength 396K → 0").

### 1.6 One primary action, plus at most one premium alternative, side by side at the bottom

From: `233804` (green Rebirth + rainbow Skip Rebirth "KEEP LEVELS!"), `234647` (#34: one Spin CTA, paid
spins beside the wheel), `234718` (#35: one Claim), g3/214139 (Claim + purple "Claim 3x" with a Robux tag
on its corner), g3/220505 (one purple Revive with a tilted "1 FREE").
- **Do:** the free action on the left and the premium alternative on the right, **the same size**, in a
  row at the bottom. The premium's benefit is a caption straddling its bottom edge ("KEEP LEVELS!"). The
  free button gets no caption.
- **Don't:** use one centred button whose caption describes the free action ("KEEP PETS &
  LEVELS!"), or add navigation buttons that compete with the action ("Take me to the Yard", "Take me to
  the crates").

### 1.7 A disabled action shows why, with the bar right above it

From: `233804` (a dark green Rebirth directly under the gold bar "Level 65/100"); `233845` (#11: grey
Locked next to a green bar "6/10").
- **Do:** put the requirement bar directly above the disabled button, as wide as the action row. The
  button keeps its colour, darkened (STYLE 3.6). The bar shows the requirement in its own unit ("Level
  65/100", "2,100/3,420 Wins").
- **Don't:** show a row of grey "Coming soon" buttons. If nothing can be bought, show no
  buy button at all: a "SOON" tag on the card is enough.

### 1.8 Every card in a grid has the same anatomy

From: pet cells `233833` (name top, art, stat bottom), shop cards `233434` / `233601` (name top, art, gift
bottom-left, price bottom-right), odds cells `234801` (name, art, %), day cards `234623` (Day label across
the top edge, timer, art, reward at the bottom), title rows `233845`-`234310` (trophy, title,
requirement, progress or "Owned", button top-right).
- **Do:** define the cell once: a top label, the art, a bottom-left slot, a bottom-right value and a
  top-right badge. Every cell in the grid fills the same slots. Only the state overlay changes (check,
  lock, silhouette, claimed).
- **Don't:** mix sub-lines in one grid ("Driving · +1/hit" next to "+1.5/hit · 23
  rocks"), or put buttons under some cards and not others.

### 1.9 Colour carries meaning, per role

From: headers by menu (gold Shop / Titles, cyan Pets / Daily / Gift / Free Rewards, pink Rebirth, magenta
Trails / Trolls, orange-red Inventory); rows by category (titles: red Deaths, blue Speed, lime Worlds,
purple Rebirths, orange Distance and Wins, grey Boulders, magenta Motorcycles) or by the item itself
(trails); day cards by reward kind (orange wins, blue speed, rainbow the grand prize); pills by stat (blue
speed, orange level); buttons by verb (STYLE 4.1).
- **Do:** keep one mapping per game and reuse it in chips, pills, rows and cards. A stat has one colour
  everywhere (Strength orange in the HUD, the rebirth pill and the shop).
- **Don't:** tint by taste: pink compare rows that mean nothing, or rarity colours on shop cards for items
  that have no rarity.

### 1.10 Collections are master-detail

From: `233833` (#10): the grid takes the left 60%, a grey inset panel takes the right 30%. Tapping a cell
selects it; the actions are in the panel.
- **Do:** a tap **selects**, it never acts. The detail panel shows the selection big, with its actions
  stacked at the panel's bottom (positive first, destructive last).
- **Don't:** make a cell tap act with hidden rules ("tap to put one out, or, when it can't
  go out, bring one back").

### 1.11 The limited or best item gets a hero

From: `233434` (the full-width Phoenix Bike card over the grid, with its stock), `234623` (Day 7: double
height and rainbow), `234647` (the 1% Astral Wing segment at the top of the wheel), g3/215024 (the Omega
Pack and the 1.33x Prismatic odds card).
- **Do:** give **one** item per menu a hero: full width, or double size, with its scarcity in view (stock
  left, a timer, "1%").
- **Don't:** make several heroes, or use rainbow on more than one thing (STYLE 4.1).

### 1.12 Actions sit at the bottom; bulk actions are a bar

From: `233833` (Equip Best and Unequip All under the grid), `233804`, `234718` (Claim bottom-right),
`234647` (Spin under the wheel), g3/215952 (Back + price footer), g3/220027 (Clear Plot footer).
- **Do:** pin footer actions (they never scroll away), give them equal widths and line their outer
  edges up with the column grid above.
- **Don't:** put buttons between sections in a scroll (Equip Best between "Out" and "Your pets";
  "Take me to the crates" at the end of the scroll).

### 1.13 Empty and locked states are designed

From: the counter-example `234445` (#31: game 4's own Inventory is an empty white box, the weakest shot
of the set); `233845` (Locked + the bar to it); g3/215518 (undiscovered "???" silhouettes); g3/215322
(padlock art + "Unlock $50k").
- **Do:** an empty state is an icon, one line and the action that fills it ("No pets yet" + "Find
  crates"). A locked thing shows the way to unlock it (a bar or a price).
- **Don't:** leave a blank body, or write "Locked" with no path.

### 1.14 One window size per class, filled by its content

From: Rebirth, Pets and Shop are all about **850 x 630** (44% x 58% of a 1920 x 1080 screen). Titles
(the long list) is the largest, about 1015 x 770. Inside, the controls are big relative to the window:
action buttons are 11-15% of the window height, pet cells 14% of its width, rebirth pills 31% x 12%.

| Class | Design px (1080) | Screen share | game 4 examples |
|---|---|---|---|
| S | 720 x 620 | 38% x 57% | Free Rewards `234718`, More Speed `234347`, Gift `233418`, Inventory `234445` |
| M | 850 x 630 | 44% x 58% | Rebirth `233804`, Pets `233833`, Shop `233434` |
| L | 1015 x 770 | 53% x 71% | Titles `233845` |
| Wide | 920 x 510 | 48% x 47% | Daily Rewards `234623` |
| Dialog | about 620 x 420, stacked over its parent | | g3/215417 (confirm) |
| Panel | no header, about 45% x 41% of the screen | | egg odds `234801` |

- **Do:** pick a class, then scale the content up until it fills the body.
- **Don't:** open every menu at 55% x 66% with 8%-tall buttons and 22 px body text.

### 1.15 Sections: a centred white label, and the active item pinned first

From: `233845` "Death Milestones", `233601` "Win Packs", `233434` "Exclusive Motorcycles", and
`234136` (#19): a "Currently Using" section at the top of Titles holds the equipped title.
- **Do:** a centred white section label (text `xl`, 51) and space; nothing else. Pin the equipped or
  active item in its own first section.
- **Don't:** use left-aligned gold section labels, or divider lines.

### 1.16 Where to get it beats a button you can't press

From: `233646` / `233701` (#6, #7): trails you can't buy show a source tag in pink gradient text ("Admin
Abuse", "Daily Reward") where the price would be.
- **Do:** an item that can't be bought here says where it comes from ("Wheel prize", "Starcrown event").
- **Don't:** show a disabled buy button for it.

### 1.17 Two prices stack; a discount shows the old one

From: `233712` (#8: orange wins price over purple Robux price, same width), `233646` (red struck-through
"1599" above a purple "180").
- **Do:** put the price cluster at the right end of a row, or bottom-right of a card. Currency above
  Robux. On a card, a bare icon + number (the card is the button); on a hero or a row, a real button.

### 1.18 The title names the object

From: `233418` ("Gift Phoenix Bike!"), `234801` / `234828` / `234838` ("Dog Egg", "Crab Egg", "Cow Egg").
- **Do:** contextual windows take the object's name and art as title and icon ("Gift x4 Strength!",
  "Steel Crate").

### 1.19 Things you meet in the world drop the window frame

From: `234801` (#36) and its two copies: no header bar; the title straddles the panel's top edge; the
close button floats outside the top-right corner; the actions are big key tiles (E Open, R x3 Open, Q
Auto) under the panel, labels straddling their bottom edges. Also `234647` (the wheel has no window at
all) and `234523` (the spectate bar).
- **Do:** use the frameless **panel** for anything opened by a proximity prompt (crates, stations) and
  for full-screen toys (the wheel). Show the keyboard key on the action.

### 1.20 No hotkeys on side menus

From: playtest feedback (a hub's left nav had B / H / P / U key chips and bindings;
`examples/hud-and-settings.md`).
- **Do:** keep the persistent side menu (the left nav grid, a right column of HUD squares) mouse and
  touch only. Hotkeys belong to the open window's own actions (`ActionBar`, `KeyTile`, `Button`
  `keyCode`), where the key chip sits on the thing it presses.
- **Don't:** pass `keybind` or `keyCode` to a `HudButton` in a side menu. No key chip in its corner and
  no key binding behind it. (`keybind` stays for a tool or mode button, such as a bottom toolbar's
  "Build B".)

### 1.21 Two-state settings in a panel: a labelled row, a segmented Off | On, a state chip

From: playtest feedback (a match pad panel had "[-] 2 players [+] [T] PVP [toggle]" in one row;
players couldn't tell if PVP was on and read the + as changing PVP; `examples/hud-and-settings.md`).
- **Scope:** this is for a setting inside a panel or window that is about something else (a host pad
  panel, a station, a match lobby), where the state must read at a glance. Inside the **Settings
  window** a setting is a `SettingsMenu` row with its ON / OFF switch instead (1.23).
- **Do:** give each setting its own row (an `Inset`) with its label on the left and its control on the
  right. A two-state setting (PVP, Auto, Public) is a segmented `Off | On` built from two `Button`s: the
  chosen side is coloured by meaning (On in its role colour, e.g. `danger` red for PVP; Off `dark`
  slate) with `selected` and a check icon, the other side plain `neutral`. Show the state again as a
  `Badge` pill (red "PVP ON" / grey "PVP OFF") beside the status line, where people who can't change it
  look too.
- **Don't:** put a bare `Toggle` in the same row as a stepper's - / +, put two controls in one row
  without a row label, or repeat the state in plain text next to the chip.

### 1.22 Live-ops live in the top-right row, never in the left nav

From: playtest feedback (Daily and Spin had their own buttons in a hub's left menu; they belong top
right, like the reference HUD's corner; `examples/hud-and-settings.md`).
- **Rule:** Live-ops (Daily, Spin, events, free rewards) live in the top-right row as labelled icons
  with a '!' badge, never in the left nav. The left nav is for core menus (shop, inventory, upgrades,
  pets...).
- **Do:** use the `HudShell` block (docs/BLOCKS.md): its `liveOps` slot draws them as bare, labelled
  `IconButton`s (no plate, 84 design px) with a red "!" dot when something waits, left of the square
  icon toggles (`toggles`, 66) and the gear (`gear`, last). On touch every one of them is at least
  the tap floor. No hotkeys on any of them (1.20).
- **Don't:** give Daily or Spin a `HudButton` in the nav grid, or a plate in the corner.

### 1.23 Settings is a SettingsMenu

From: playtest feedback ("make the settings menu more pretty", like the reference game's Settings,
where every setting is a full-width row in its own colour; `examples/hud-and-settings.md`).
- **Rule:** Settings is a SettingsMenu: one coloured row per setting, icon + title + subtitle + switch.
- **Do:** use the `SettingsMenu` block (docs/BLOCKS.md): each row takes `icon`, `title`, a one-line
  `sub`, a `hue` (or the next one of `SettingsMenu.PALETTE`) and a `kind`: `"toggle"` (the default:
  the slide switch, green track "ON" / grey "OFF"), `"choice"` (a segmented control) or `"action"`
  (a button). The same saved setting may also have a HUD shortcut (the music toggle in the top-right
  row): both show the same state.
- **Don't:** build a settings list from bare labels and `Off | On` pairs, or give two rows the same
  colour side by side.

### 1.24 Tiered-upgrade shops are roomy: the next tier is the hero, the ladder is visible

From: playtest feedback ("the menu for buying a bag and a shovel is tight").
- **Rule:** a shop whose items are a ladder of tiers (tools, bags, vehicles) gives the next tier
  a hero and shows the whole ladder.
- **Do:** the next tier as a hero (1.11) with a before -> after compare against the current tier
  (M1) and the one primary buy action under it with its reason when disabled (1.7). The ladder
  sits beside or under it as a row or column of tier cells (owned, next, locked: 1.13), all
  visible without scrolling on a PC window. Use a Window size class with real padding (1.14).
- **Don't:** pack every tier and its stats into one dense list, or squeeze the buy button into a
  card corner.

### Checklist before a menu ships

1. No paragraph. At most one line of at most 7 words.
2. The header has the menu's status as chips (with `+` where a cap can be raised).
3. Every number is big and has an icon.
4. One primary action (plus at most one premium one), at the bottom, aligned with the grid above.
5. Every disabled action has its reason (a bar) right above it.
6. All cards in a grid have one anatomy.
7. The empty state and the locked state are drawn.
8. The window is one of the size classes and the content fills it.
9. Every colour means something that the rest of the game agrees with.
10. On a phone nothing overlaps: on touch, the window and its action row stay clear of the thumbstick
    and jump zones (`Window` does it; anything else near the bottom uses `MenuLayout.clearOfZones`),
    and the detail pills shrink, shorten or drop before they reach the buttons (`DetailPanel` does it).
11. The phone floors hold: every text draws at least 11 screen px and every tap target is at least
    36 screen px (`MenuLayout.minText` / `minTap`). Grids take `MenuLayout.readableColumns`, cards
    `minText`, a counter's "+" is `wholeTap`, header tabs `MenuLayout.headerTabs`, and the title
    keeps its margin beside the chips (`Window` does it). STYLE.md "Mobile rules".
12. The side menu that opens it has no hotkey and no key chip (1.20); the window's actions have the keys.
13. Live-ops (Daily, Spin, events, free rewards) are in the top-right row with a "!", not in the nav
    (1.22: `HudShell` `liveOps`).
14. A Settings window is a `SettingsMenu`: one coloured row per setting, icon + title + subtitle +
    switch (1.23).
15. A tiered-upgrade shop has a hero for the next tier, a compare, and the ladder visible (1.24).
16. If a block (docs/BLOCKS.md) draws this screen, the screen is that block filled with the game's
    data table, not a hand-built copy.

---

## 2. Pattern catalogue

Each pattern lists where it was seen, what it's for, its anatomy (regions as a share of the window), the
component slots, its states, motion and sound (tokens from STYLE §6), and the data the game must provide.
Patterns M1-M12 are from game 4; M13-M17 come from game 3 where game 4 has no equivalent.

### Shared window anatomy (every windowed pattern)

```
 ┌─[icon] Title ──────────────────────── [chip][chip] [X]─┐  header 14-18% of h (93 px)
 │ ┌─────────────────────────────────────────────────────┐ │  body inset 15 px each side (Toy)
 │ │  (one line)                                          │ │  padding 17-18 px (lists 32)
 │ │  CONTENT: grid / pills / rows / hero                 │ │
 │ │                                                      │ │
 │ │  [ footer actions, pinned ]                          │ │  11-15% of h
 │ └─────────────────────────────────────────────────────┘ │
 └─────────────────────────────────────────────────────────┘
```

Header chips sit between the title and the close button, about 16 px apart (`233833`). A chip is an
icon about 0.75 x the header height, a white number at title size (43) and an optional green `+` button
(35 raw → 38 px), so a chip is about 200 x 70 px.

### M1 Compare (before → after)

- **Seen in:** `233804` (#9 Rebirth). **Use for:** rebirth, tier-ups, evolving, any "spend to make X
  better" screen.

```
 ┌─[orb] Rebirth ──────────────────────────────────────[X]─┐  15%
 │           Rebirth resets your level!   (error, 1 line)   │   6%
 │        Rebirth 3                      Rebirth 4          │   6%  column titles
 │   ┌─────────────────┐   ▶▶   ┌─────────────────┐        │
 │   │  x2.5 Speed     │  ──▶   │   x3 Speed      │        │  12%  pill 31% w, chevron gutter 15% w
 │   └─────────────────┘        └─────────────────┘        │   3%  gap
 │   ┌─────────────────┐   ▶▶   ┌─────────────────┐        │
 │   │  Max Lvl. 100   │  ──▶   │  Max Lvl. 125   │        │  12%
 │   └─────────────────┘        └─────────────────┘        │
 │ [██████████████████ Level 65/100 ░░░░░░░░░░░░░░░]      │  10%  bar 82% w
 │   [      Rebirth      ]   [    Skip Rebirth     ]        │  15%  each 38% w, gap 3%
 │                                 KEEP LEVELS!             │       caption straddles the bottom
 └──────────────────────────────────────────────────────────┘
```

- **Grid:** two columns that line up from top to bottom: column titles, pills and action buttons share
  the same outer edges (the action row spans exactly the pill columns plus the gutter). Everything is
  centred on the window's vertical axis.
- **Slots:** `warning`, `before.title`, `after.title`, `rows = { { icon, before, after, variant } }`,
  `requirement = { current, max, label, icon, variant }`, `primary = { text, onActivated }`,
  `premium = { text, price, caption, onActivated }`.
- **States:** ready (primary lit, bar full and flashing once); not ready (primary darkened, bar partial);
  max tier (one centred "MAX" column, no actions); busy (both actions disabled while the server answers).
- **Motion, sound:** window pop + `open`. The "after" column breathes (`ComparePills wave`): a 3% swell
  and a shine run down its pills every 2.6 s, so the eye lands on what you are buying; subtle, and
  static under reduced motion. When ready, the chevrons pulse 1.0 ↔ 1.06 every 1.2 s. On
  success the "after" pills slide into the "before" column (0.25 s Quad Out), the new "after" values pop
  0 → 1.15 → 1 (0.25 s Back Out), the bar drains, `reward` plays and a level-up toast fires.
- **Data:** the current and next tier's stats per row, the requirement (current / max), the premium
  product (key, price, what it keeps).

### M2 Featured + grid shop

- **Seen in:** `233434`, `233601` (#4, #5); g3/215024 for the bundle and crate variants. **Use for:**
  any Robux or currency shop.

```
 ┌─[basket] Exclusive Shop ──────────────── [gift mode] [X]─┐ 16%
 │                 Exclusive Motorcycles                    │  6%  centred section label
 │ ┌──────────────────────────────────────────────────────┐ │
 │ │  ART (45% of the card)            Phoenix Bike (gold) │ │ 31%  hero: 90% w, sunburst
 │ │                                    [gift] [R$ 1080 ] │ │      price button 33% of card w
 │ │ 1,591/2,500 Remaining (pink)                          │ │
 │ └──────────────────────────────────────────────────────┘ │
 │ ┌────────────┐ ┌────────────┐ ┌────────────┐            │
 │ │Police Bike │ │ Lava Bike  │ │Dragon Bike │            │ 38%  card 28% w, gap 2.8% w,
 │ │    ART     │ │    ART     │ │    ART     │            │      about 1 : 1.05
 │ │[g]   R$ 90 │ │[g]  R$ 135 │ │[g]  R$ 360 │            │      gift 25% of card w
 │ └────────────┘ └────────────┘ └────────────┘            │
 │                      Win Packs                           │      (scrolls: next section)
```

- **Card anatomy:** the name centred at the top (text about 30); the art fills about 60% and may overlap
  the name line; a square aqua gift button bottom-left; the price as a bare icon + number bottom-right.
  The card colour comes from the item (teal, red, pink bikes; orange win packs), with a sunburst behind
  the art. The whole card is the buy button; only the hero has a real price button.
- **Hero anatomy:** full width, about 1 : 0.26. Art on the left half, the name right-aligned at the top
  in gold text, the stock bottom-left in pink, then gift + price button bottom-right.
- **Slots:** `sections = { { title, hero?, items = { { name, image, variant, price, onBuy, onGift?, tag,
  state, stock? } } } }`.
- **States:** normal; owned ("Owned" + check instead of the price, the card stays); sold out (hero:
  "SOLD OUT" stamp, art and button darkened, stock "0/2,500" in red); discounted (old price struck,
  STYLE 3.6); needs an earlier tier ("Needs x2" neutral tag instead of the price); best (one tilted
  BEST! tag); soon (a "SOON" tag instead of the price, no button).
- **Motion, sound:** the art idles (a wobble or a turning ModelView; `233434` → `233601` proves the art
  moves while the card stays still); hover 1.06 + `hover`; a grant (`PurchaseCelebrate`) flashes the card,
  pops the check and plays `reward`.
- **Data:** each item's art, colour, Robux or currency price, owned, can-buy, the stock (remaining / max),
  the gift product key.

### M3 Inventory: header chips, cell grid, detail panel, bulk actions

- **Seen in:** `233833` (#10 Pets). **Use for:** pets, excavators, cosmetics, any owned collection.

```
 ┌─[paw] Pets ─────────── [paw 3/3 +]  [bag 4/50 +]  [X]─┐  15%
 │ ┌──────┐┌──────┐┌──────┐┌──────┐   ┌──────────────┐  │
 │ │Chickn✓││Maltse✓││Maltse✓││Maltse│   │   Chicken    │  │  cells 14% w x 19% h, gap 1.4% w
 │ │ art  ││ art  ││ art  ││ art  │   │ ┌──────────┐ │  │  4 columns in the grid area
 │ │ x1.08││ x1.02││ x1.02││ x1.02│   │ │   big    │ │  │  detail panel 30% w, full body h
 │ └──────┘└──────┘└──────┘└──────┘   │ │   card   │ │  │  big card 1.3x a cell
 │                                     │ └──────────┘ │  │
 │   (grid: 60% w, scrolls)            │              │  │
 │                                     │ [ Unequip  ] │  │  panel buttons 90% of panel w
 │ [ Equip Best ] [ Unequip All ]      │ [  Delete  ] │  │  bulk bar 11% h, = grid width
 └──────────────────────────────────────────────────────┘
```

- **Grid:** small white cells (110 raw → 119 px). The name sits on the top edge and shrinks for long
  names; the stat sits at the bottom (stat icon + "x1.08"). Equipped cells get a green check overhanging
  the top-right corner. Duplicates are separate cells in game 4 (its storage is capped); a game that
  stores counts shows one cell per kind with a count badge instead.
- **Detail panel:** grey inset (`surface.inset`), the selection's name as its title, its big card, then
  the actions stacked at the bottom. The bottom of the last action lines up with the bottom of the bulk
  bar.
- **Bulk bar:** two equal buttons under the grid, together exactly the grid's width: the positive bulk
  action (green) on the left, the negative (red) on the right.
- **Slots:** `chips`, `items = { { id, name, image, stat, rarity, checked, count?, tag? } }`,
  `selected`, `onSelect`, `detail = { title, card, stats?, actions }`, `bulk = { actions }`, `empty`.
- **States:**
  - cell: normal / equipped (check) / selected (a thicker coloured outline; white cards can't use the
    white selection outline) / new (a dot badge) / undiscovered (silhouette + "???") / limited (a tag)
  - detail: nothing selected (it shows the best or first item instead of going blank) / equipped (the
    toggle says "Unequip") / not equipped ("Equip") / slots full ("Equip" darkened, the slots chip pulses)
  - grid empty: the empty state (1.13) fills the grid; the detail panel hides
  - capacity full: the chip's number turns to the `warning` text style and its `+` pulses
- **Button colours:** game 4 uses a green "Unequip" in Pets and a red "Unequip!" in Titles. StudKit
  follows STYLE: the toggle is green for Equip and red for Unequip. A destructive action (Delete,
  Recycle) is red too, so it sits last, under a 24 px gap, with a trash icon and a confirm (M13) for rare
  items.
- **Motion, sound:** a select pops the detail card 0.9 → 1 (0.15 s) with `tick`; equip pops the check
  0 → 1.15 → 1 (0.25 s Back Out) with `click`; Equip Best pops the checks staggered 0.03 s; delete shrinks
  the cell to 0 (0.15 s) and the grid reflows.
- **Data:** the items (id, name, art, stat, rarity, equipped, count), slots used / max and whether more
  can be bought, storage used / max (if any), the actions per item.

### M4 Reward calendar (daily)

- **Seen in:** `231210`, `231225`, `234623` (#1, #2, #33). **Use for:** daily rewards, login streaks,
  season passes with few steps.

```
 ┌─[31] Daily Rewards ──────────────────────────────[X]─┐  18%
 │  ┌Day 1──┐  ┌Day 2──┐  ┌Day 3──┐  ┌──Day 7───┐      │      labels straddle the top edge
 │  │Claim! │  │23:59:20│ │1d 23:59│  │5d 23:59:20│     │
 │  │ shoe  │  │trophy │  │ shoe  │  │           │      │  34%  cards 19% w x 34% h, gap 2.4% w
 │  │+1,500 │  │+15 Win│  │+5,000 │  │  BIKE ART │      │
 │  └───────┘  └───────┘  └───────┘  │ (rainbow) │      │       Day 7: 25% w x 72% h
 │  ┌Day 4──┐  ┌Day 5──┐  ┌Day 6──┐  │           │      │
 │  │2d 23:59│ │3d 23:59│ │4d 23:59│  │ Metalline │      │  34%
 │  │+50 Win│  │Purple │  │+10,000│  │   Bike    │      │
 │  └───────┘  └───────┘  └───────┘  └───────────┘      │
 └──────────────────────────────────────────────────────┘
```

- **Card anatomy:** "Day N" straddles the top edge; under it "Claim!" or the countdown; the art (60% of
  the card); the reward on the bottom line. The card colour is the reward kind (orange wins, blue speed);
  day 6 is a diagonal rainbow and day 7, the grand prize, a tall vertical rainbow.
- **No claim button:** the claimable card is the button. StudKit keeps that, and makes the claimable card
  pulse (1.0 ↔ 1.04) so it reads as pressable.
- **States:** claimable; claimed (dark teal, greyed art, big green check, grey reward text); upcoming
  (countdown); missed (streak games: the streak chip says it restarted); grand prize.
- **Motion, sound:** on claim, gold popups stack over the window ("+1.5k Speed!", then "Level Up! (0 >
  13)", `231225`), the card swaps to claimed (the art desaturates over 0.2 s, the check pops), `reward`.
- **Data:** the 7 days (reward lines, art, kind), today's index, which are claimed, when the next unlocks,
  the streak.

### M5 Odds panel with key actions

- **Seen in:** `234801`, `234828`, `234838` (#36-#38). **Use for:** crates, eggs, anything opened at a
  world station.

```
          ═══ Dog Egg ═══                          [X]   title straddles the top edge,
 ┌──────────────────────────────────────────┐            close floats outside
 │  ┌Maltese┐   ┌Papillon┐   ┌Boston T.┐    │
 │  │  art  │   │  art   │   │  art    │    │  cells 113 raw sq, 3 x 2, gap about 45 raw
 │  │  54%  │   │  29%   │   │  12%    │    │
 │  └───────┘   └────────┘   └─────────┘    │
 │  ┌Akita──┐   ┌Golden R┐   ┌GreatDane┐    │
 │  │ 3.4%  │   │ 1.59%  │   │ 0.01%   │    │
 │  └───────┘   └────────┘   └─────────┘    │
 │            [trophy]  220 (gold, huge)     │  cost row
 └──────────────────────────────────────────┘   panel about 45% x 41% of the screen
     ┌───┐          ┌───┐          ┌───┐
     │ E │          │ R │          │ Q │        key tiles 119 px sq, gap 59
     └Open┘       └x3 Open┘       └Auto┘         labels straddle the bottom edge
```

- **Notes:** the odds cells carry no rarity colours in game 4 (the % says it). StudKit's `OddsRow` uses
  rarity colours and features the rarest drop at 1.33x; keep that (STYLE 4.2). One cost is shown; the
  key tiles multiply it.
- **States:** can't afford (the cost number in `error` style, tiles darkened); auto on (the Q tile
  selected, white outline, label "Auto: ON"); opening (tiles disabled).
- **Motion, sound:** the panel pops near the station; the reveal hands over to M14.
- **Data:** each drop's art, name, real odds (after luck), the cost and currency, the counts per action,
  whether auto is allowed.

### M6 Spin wheel with a buy ladder

- **Seen in:** `234647` (#34). **Use for:** the wheel; any big single toy screen.

```
                ▼ pointer                    [X]
           ╱───────────╲                      ┌─────────┐
         ╱  100 WINS 15% ╲  ASTRAL 1%         │ R$ 27   │  Buy 1
        │   1K SPEED 35%   │  100K 10%          ┌─────────┐
        │                  │                    │ R$ 45   │  Buy 3   (pushed right to
        │  ORANGE TRAIL 15%│ 10K 20%            ┌─────────┐          follow the curve)
         ╲               ╱                     │ R$ 72   │  Buy 5
           ╲───────────╱                      ┌─────────┐ BEST!
                                              │ R$ 180  │  Buy 10 (rainbow)
          [    Spin (0)    ]                  └─────────┘
       +1 Free Spin in: 17:25:22 (gold)
```

- **Anatomy:** no window. The wheel is about 57% of the composite's width; segments are equal slices
  labelled with their **real** %; the rarest prize sits under the pointer at rest. The ladder hugs the
  wheel (the middle two buttons sit further right). The CTA (367 x 109 px) is centred under the wheel; the
  free-spin countdown under it; the close floats top-right. Every slice label reads upright: on
  the lower half the name, art and % turn 180 degrees about themselves. Text that floats beside the wheel
  with no button under it (an odds list in the ladder's place) sits on a solid dark card (`Panel`), so it reads
  over a busy world.
- **States:** spins available ("Spin (3)"); none (the CTA darkened, the countdown carries the wait; with
  paid spins the CTA opens the ladder instead); spinning (everything disabled, the wheel eases out to the
  server's index over 4-5 s); result (M14).
- **Data:** the segments (name, art, %, colour), the spin count, the next free spin time, the paid ladder
  (only where it's allowed).

### M7 Product list

- **Seen in:** `234347` (#29 More Speed). **Use for:** the window behind a HUD `+` (quick buy).
- **Anatomy:** 4 full-width product buttons (61% w x 15% h, gap 3% h), a big themed icon behind each
  label, colours climbing in value: orange, green, purple, rainbow last.
- **Don't copy:** game 4 shows no price on these (the Roblox prompt shows it). STYLE requires the price:
  add a Robux tag on each button's corner.

### M8 Milestone list (titles, achievements)

- **Seen in:** `233845`-`234310` (#11-#27), `234136` (#19, "Currently Using").

```
 ┌─[crown] Titles ───────────────────────────────────[X]─┐
 │                  Currently Using                       │  pinned section
 │ ┌────────────────────────────────────────────────────┐ │
 │ │ [trophy] Slowpoke                    [ Unequip! ]  │ │  row 90% w x 29% h (220 px)
 │ │          Reach 10K Speed                           │ │  trophy 15% of the row w
 │ │          Owned                                     │ │  button 25% of the row w, top-right
 │ └────────────────────────────────────────────────────┘ │
 │                 Death Milestones                       │
 │ ┌────────────────────────────────────────────────────┐ │
 │ │ [trophy] Unlucky                     [  Locked  ]  │ │
 │ │          Die 10 Times                              │ │
 │ │          [█████████░░░░░░ 6/10 ]                   │ │  bar 52% of the row w
 │ └────────────────────────────────────────────────────┘ │
```

- **Anatomy:** sections per category; the row colour is the category. Title (45), requirement (38), then
  either "Owned" or the progress bar. Long titles shrink to fit (not under 70%).
- **States:** locked (grey Locked + the bar); owned (green Equip); equipped (red Unequip!, and copied into
  "Currently Using").
- **Data:** per milestone: category, name, requirement text, value, goal, done, the title it unlocks,
  whether it's equipped.

### M9 Catalogue rows (cosmetics with prices and sources)

- **Seen in:** `233646`, `233701`, `233712` (#6-#8 Trails).
- **Anatomy:** rows 91% w x 30% h, the item's own colour (rainbow for the rainbow trail). Big name
  top-left, art centre-left, the stat bottom-left (icon + "x5 Speed"). The right cluster is exactly one
  of: a price stack (currency over Robux, each 221 x 62 raw), a struck old price over a Robux button, an
  Equip button, or a source tag ("Daily Reward", "Admin Abuse").
- **States:** buyable, owned (Equip), equipped, source-only, discounted.

### M10 Player picker (gift)

- **Seen in:** `233418` (#3); g3/215037 for a two-column variant.

```
 ┌─[gift] Gift Phoenix Bike! ────────────────────────[X]─┐
 │ ┌────────────────────────────────────────────────────┐ │
 │ │ (head)  @DeAnnaRaine31410                          │ │  row 89% w x 23% h, gap 2% h
 │ │                                    [   GIFT!   ]   │ │  headshot round, ~70% of row h
 │ └────────────────────────────────────────────────────┘ │  button lime, bottom-right
 │ ┌────────────────────────────────────────────────────┐ │
 │ │ (head)  @DesertFrost175            [   GIFT!   ]   │ │
```

- **States:** can gift; can't (the button darkened, the reason as its caption: "Has it"); sending (busy);
  sent (a check); nobody else here (empty state + a username field).
- **Data:** the players (user id, name), eligibility per player, the item.

### M11 Free reward with tasks

- **Seen in:** `234718` (#35); g3/214800.

```
 ┌─[gift] Free Rewards ──────────────────────────[X]─┐
 │ ┌──────────────┐          Complete:              │
 │ │ FREE REWARD  │   [thumb] Like the Game!   ]     │  tasks: grey, icon overhangs the left
 │ │   (art,      │   [star]  Join the Group!  ]     │
 │ │  sunburst)   │                                  │  hero 39% w x 74% h
 │ │ +1,000 Speed │        [   Claim   ]             │  Claim aligned with the hero's bottom
 │ └──────────────┘                                  │
```

- **States:** task pending (grey; tapping it starts the task); done (green with a check); claimable
  (Claim lit, shine); claimed (the hero in the claimed style).

### M12 Side action panel

- **Seen in:** `234523` (#32 Trolls). A panel docked right (about 25% x 55% of the screen), a header and
  5 stacked full-width buttons, each a different colour. For tool palettes that stay open during play.

### M13 Confirm dialog (game 3)

- **Seen in:** g3/215417 (replace a save), g3/220543 (boss challenge).
- **Anatomy:** a smaller window stacked over its parent (shifted up and left, not centred on the
  screen), its own header ("Are you sure?"); a giant question of 1-2 lines (text about 75); **No**
  (danger, left) and **Yes** (success, right). No dim; the parent stays visible.
- **Use for:** irreversible actions only (delete or recycle a rare item, overwrite). Never before a Robux
  prompt (Roblox confirms those).

### M14 Claim popup (game 3, game 4)

- **Seen in:** g3/214139 (Welcome Back), g3/220505 (Bot Destroyed), the game 4 popups in `231225`.

```
 ┌─[star] Welcome Back! ──────────────────────────[X]─┐
 │      While you were away your bot earned:           │  1 line
 │   ┌────────────────────────────────────────────┐    │
 │   │  [cash]   $115.71k   (huge, cash style)    │    │  inset 70% w, number text ~85
 │   └────────────────────────────────────────────┘    │
 │   [     Claim     ]      [   Claim 3x   ]R$45       │  premium: Robux tag on the corner
 └─────────────────────────────────────────────────────┘
```

- **States:** claimable; claimed (the numbers fly to the HUD counter with a roll-up, `reward`).

### M15 Settings list (game 3) → the SettingsMenu block

- **Seen in:** g3/220632, g3/220646. Rows: a label on the left (45), a control on the right: a slider
  (lime fill + a value box), a cycling chip ("Legendary+" in the rarity colour, "Auto" blue), or a
  toggle.
- **Build it with:** the `SettingsMenu` block (docs/BLOCKS.md, 1.23): a full-width row per setting in
  its own colour, the icon left, a bold title over a one-line subtitle, the ON / OFF switch (or a
  segmented choice, or a button) on the right. It scrolls past 3 rows on a small phone.

### M16 Index (game 3)

- **Seen in:** g3/215518-215549. A header chip "37/75"; vertical category tabs **outside** the window's
  left edge; a 4-column grid of rarity cards with "1 in N"; undiscovered cards as a black silhouette +
  "???"; hover 1.12.

### M17 Slots with unlocks (game 3)

- **Seen in:** g3/215322. Three big slot cards; a locked one shows a padlock, "Locked" and a green
  "Unlock $50k". For buying slots (pet slots, plots, loadouts).

### Patterns neither game shows

Codes, leaderboards, a mailbox and a quest log appear in neither game's menus. Build them from the
patterns above (M8 rows, M10 player rows, M15 rows, header chips) rather than inventing a new look.

---

## 3. Worked example: a whole game's menus

`examples/menu-plan-incremental-sim.md` maps every menu of an incremental simulator (Rebirth, Shop,
Pets, a vehicle catalogue, crates, a tech tree, Welcome Back, daily rewards, the wheel, achievements, a
mailbox, gifting, a limited item, leaderboards, an event window) to the patterns above: a wireframe
per menu, the data it reads, and the game-design gaps each pattern exposed (a premium rebirth, buying
pet slots, equipping from the menu, auto-open...). Plan a new game's menus the same way before
building them.

---

## 4. New StudKit components and props

What the patterns above need, built generically in StudKit first (with gallery pages and checks), then
copied into games. "Extend" means a new prop on an existing component. **All of it is built**; the
sketches below were the plan, and **4.20 lists the final props** wherever they differ.

### 4.1 Window (extend)

```lua
e(Window, {
	title = "Pets", icon = ..., headerVariant = "cyan", size = "M",   -- "S" | "M" | "L" | "Wide" | Vector2
	chips = {                                                         -- header chips (1.2, 1.3)
		{ icon = "paw", text = "3/3", onPlus = buySlots, warn = full },
		{ icon = "speed", text = "x2.1", tooltip = "Pets' swing speed" },
	},
	line = { text = "Rebirth resets your wins & Strength!", style = "error" }, -- the one line (1.1)
	footer = e(ActionBar, {...}),                                     -- pinned, never scrolls (1.12)
	frame = "window",                                                 -- "panel": no header, title straddles
	                                                                  -- the top edge, close floats outside (M5)
	empty = { icon = "paw", text = "No pets yet", action = { text = "Find crates", onActivated = f } },
}, body)
```

`chips` render `HeaderChip`s right-aligned before the close button. The size classes come from
`Theme.layout.window` (S 720 x 620, M 850 x 630, L 1015 x 770, Wide 920 x 510; at most 90% x 84% on
phones). **On touch, windows and their action rows stay clear of the thumbstick and jump zones**:
`Window` places itself with `MenuLayout.windowRect` (under the topbar, on screen, between or above the
resting controls, `Scale.touchZones`), so its footer `ActionBar` never sits under a thumb. A window
that sizes its own content (cell grids) reads `MenuLayout.windowRect(theme.layout, size, useScale())`.
A narrow window drops its last chips before its title shrinks under 70% (with a margin:
`MenuLayout.titleMin`, so a short title never wraps mid-word beside a wide chip). On a phone nothing
overlaps, text stays at least 11 px and taps at least 36 px (STYLE.md "Mobile rules").

### 4.2 HeaderChip / StatChip (new)

```lua
e(StatChip, { icon = "paw", text = "3/3", onPlus = f, plusTag = { price = 99 }, warn = false, size = 70 })
```

An icon (0.75 x height, may overhang), a big white number and an optional small green `+` button
(`IconButton` xs). Used in headers, under hero cards and in the HUD. `warn` switches the number to the
`warning` style and pulses the `+`. On touch the whole chip, padded, is the `+`'s tap target (the `+`
alone is about 17 px in a phone's window header, under the 36 px tap floor).

### 4.3 ComparePills (new, replaces CompareRow for M1; keep CompareRow for dense lists)

```lua
e(ComparePills, {
	before = { title = "Rebirth 2" }, after = { title = "Rebirth 3" },
	rows = {
		{ icon = Art.Muscle, before = "x3 Strength", after = "x4 Strength", variant = "orange" },
		{ icon = "lock", before = "Tech Tree", afterIcon = "tree", after = "Tech Tree", variant = "lime" },
	},
	maxed = false,                    -- one centred "MAX" column
	size = Vector2.new(720, 0),       -- the column grid; exposes its column rects for the action row
})
```

The pill is a flat (lip-less) slab with a big icon behind the label (`Pill`, below). The chevron is a
new primitive (`Chevron`, a big light arrow with a navy outline, game 4 §2.12).

### 4.4 Pill (new primitive-level component)

```lua
e(Pill, { text = "x3 Speed", icon = "speed", variant = "info", size = "md" })   -- flat, no lip, bigIcon behind
```

For stat values in compares, detail panels and hero cards. Not pressable.

### 4.5 ActionBar (new)

```lua
e(ActionBar, {
	actions = {
		{ text = "Equip Best", variant = "success", onActivated = f, disabled = auto, caption = "YOUR BEST ARE OUT" },
		{ text = "Unequip All", variant = "danger", onActivated = g },
	},
	columns = grid.columns,           -- line the buttons up with a column grid above (M1, M3)
	requirement = { current = 2100, max = 3420, icon = "trophy", label = "Wins" },  -- the bar above (1.7)
	premium = { text = "Skip Rebirth", price = 45, caption = "REBIRTH NOW" },         -- right slot (1.6)
})
```

Equal widths, pinned. With `premium`, the free action is on the left and the premium on the right.

### 4.6 MasterDetail (new layout)

```lua
e(MasterDetail, {
	master = e(ScrollGrid, {...}),    -- left, about 60% (or a HexMap)
	detail = e(DetailPanel, {...}),   -- right, about 30%; bottom edges aligned with the footer
	footer = e(ActionBar, {...}),     -- under the master only
	detailWidth = 0.32,
})
```

On a phone (a landscape design canvas of about 1754 x 810) it stays side by side. In portrait the detail
becomes a sheet over the grid's lower half.

### 4.7 DetailPanel (new)

```lua
e(DetailPanel, {
	title = "Drill Drone", card = e(ItemCard, {...}),
	stats = { { icon = "speed", text = "x1.5 swing" } },            -- Pills, or ComparePills rows
	actions = { { text = "Equip", variant = "success" } },           -- stacked at the bottom
	destructive = { text = "Recycle", icon = "trash", confirm = "Recycle 2 Moles for 40 Ore?" },
})
```

The grey inset panel (`surface.inset`). The destructive action sits last, under a gap, and opens
`Confirm` when `confirm` is set.

**It fits itself.** The panel measures its own size (against a 100 px ruler inside the same UIScales,
so a window's open pop never skews it), so it needs no `height`. `MenuLayout.detailFit` then gives
way in steps: the card shrinks first, then the pills shorten (`STAT_HEIGHT` 52 -> `STAT_MIN` 40), then
the **last** pill goes, then the next, so the first pill (put the goal or requirement first) stays
longest. **Pills shrink, shorten or drop before they reach the buttons**: they always end at least
10 px above the action stack (`MenuLayout.detailStack` gives the drawn rects; the check proves it for
every height 220-760 and 0-3 pills). Each label fits by `MenuLayout.pillText`: one line at >= 70%,
else two lines and the pill is `STAT_LINE` (24 px) taller. Keep labels short (about 26 characters).

### 4.8 ItemCell (new; the compact ItemCard)

```lua
e(ItemCell, { name = "Mole", image = Art.pet(1), stat = { icon = "speed", text = "x1.05" },
	checked = true, selected = true, count = nil, tag = "LIMITED", state = "normal", onActivated = select })
```

About 120 x 122, white (Toy) with grey L studs, the name on the top edge (fits, ≥ 70%), the stat at the
bottom, the check overhanging the top-right. `selected` = a thicker outline in the window's header hue.
States as `ItemCard` (undiscovered, locked).

### 4.9 FeaturedCard (new)

```lua
e(FeaturedCard, {
	name = "Founder's Excavator", image = Art.excavator(102), variant = "gold", sunburst = true,
	stats = { { icon = Art.Muscle, text = "x24 Strength" } },
	stock = { remaining = 312, max = 500, note = "1 per player" },     -- pink "312/500 Remaining"
	price = { amount = 499, currency = "robux" }, onBuy = buy, onGift = nil,
	state = "normal",                                                 -- "soldOut" | "owned"
	ownedAction = { text = "Drive it", onActivated = drive },
})
```

### 4.10 ItemCard (extend): the shop layout

`layout = "shop"`: the name at the top, the art centred, `onGift` adds the aqua gift button bottom-left,
`price` becomes bare icon + number bottom-right (not a chip straddling the edge), and the whole card is the
buy button. New states `soon` (a "SOON" tag instead of the price) and `requires` (`requires = "Needs x4"`,
a neutral tag). Also `source = "Wheel prize"` (a pink gradient source tag where the price goes, 1.16).
`sub` on a shop card is one gold line over the art's foot, just above the price row: what a pack
gives ("+2,500 Coins"); a locked card hides it. A `badge` sits under the name line, tilted 12 deg,
and with no `TextSize` it is sized so the tilted tag stays inside the card's width (17% of the
card's height, smaller for a long tag: "BEST VALUE" on a 220-wide card), never under 12.

### 4.11 ListRow (new; M8 / M9 / mail / leaderboards)

```lua
e(ListRow, {
	tone = "blue", icon = "trophy", title = "Rock Muncher", sub = "Dig 10,000 rocks",
	progress = { current = 6860, max = 10000 }, status = nil,          -- or status = "Done"
	action = { text = "Equip", variant = "success" },                  -- top-right
	chips = { { icon = "wheel", text = "+2 spins", done = true } },
	price = { { amount = 1500, currency = "trophy" }, { amount = 27, currency = "robux" } }, -- stacked
	source = "Daily Reward",
})
```

`wrap = true` grows the row to show everything it says: the sub on up to 3 lines (smaller only when
3 aren't enough), the chips wrapped onto as many lines as they need (each chip at its own spot,
never past the row; under the right-hand button(s) they use the whole text width), then the bar
or status. `size.Y` is the least height; the drawn height is
`MenuLayout.listRowFit(size.X, size.Y, props, theme.textSize.lg).height`: give the list item that
height. It lays out at `size.X`, so with a full-width `Size` pass `size` too. Helpers:
`MenuLayout.chipWidth(chip)`, `MenuLayout.chipRows(chips, width)`, `MenuLayout.CHIP`,
`MenuLayout.ROW_FIT`.

### 4.12 PlayerRow (new; M10, leaderboards)

```lua
e(PlayerRow, { userId = id, displayName = "Sam", name = "sam123", rank = 2,
	value = { icon = "trophy", text = "9.1M" },
	action = { text = "GIFT!", variant = "cta", disabled = true, caption = "Has it" } })
```

The headshot comes from `Players:GetUserThumbnailAsync` (headshot, 150 x 150), round, no frame.
`rank` 1-3 draws a gold / silver / bronze medal slab.

### 4.13 DayCard and RewardCalendar (new; M4)

```lua
e(RewardCalendar, { days = { { label = "Day 1", reward = "+25 Wins", image = "trophy", variant = "gold" }, ... },
	today = 3, claimed = { true, true }, nextAt = t, grand = 7, onClaim = claim })
```

Lays out 3 + 1 columns (the grand day spans two rows, rainbow). `DayCard` states `claimable`, `claimed`,
`upcoming` (its own countdown), `grand`.

### 4.14 KeyTile (new; M5)

```lua
e(KeyTile, { letter = "E", label = "Open x1", variant = "info", keyCode = Enum.KeyCode.E, onActivated = f, selected = false })
```

The square key slab (119 px) with the letter at `key` size (75) and the label straddling the bottom edge.
On touch it is the tap target and the letter hides.

### 4.15 SpinWheel and BuyLadder (new; M6)

```lua
e(SpinWheel, { segments = { { name = "PRISM OVERLORD", percent = 0.1, image = art, variant = "rainbow" }, ... },
	target = indexFromServer, duration = 4.5, onDone = showResult, size = 640 })
e(BuyLadder, { items = { { price = 27, caption = "Buy 1" }, ... }, best = 4, curveRadius = 320 })
```

Equal slices with real % labels, upright on every slice (`MenuLayout.uprightTurn`: the lower half's
labels turn 180); the target is always given by the server. The ladder bows around the wheel when
`curveRadius` is set.

### 4.16 Confirm (new; M13)

```lua
e(Confirm, { question = "Recycle 2 Moles for 40 Ore?", yes = "Recycle", no = "Keep", onYes = f, onNo = g,
	parent = windowRef })
```

A dialog window stacked over its parent (up and left), giant question text, No (danger, left) and Yes
(success or danger, right).

### 4.17 ClaimPopup (new; M14)

```lua
e(ClaimPopup, { title = "Welcome back!", icon = "gift",
	rewards = { { icon = Art.Muscle, text = "+51.8K Strength", style = "cash" }, { icon = "gem", text = "+36 Ore", style = "ore" } },
	primary = { text = "Collect" }, premium = { text = "Collect x2", price = 25 }, flyTo = "counter" })
```

The rewards are inset rows with huge numbers. On claim they fly to the HUD counter (`flyTo`) and roll up.

### 4.18 Smaller additions

| Item | Kind | API sketch |
|---|---|---|
| `SectionLabel` | new | `e(SectionLabel, { text = "Strength Passes" })`: centred, white, text `xl`, the standard top gap (1.15) |
| `EmptyState` | new | `e(EmptyState, { icon, text, action })`: used by `Window.empty` and grids (1.13) |
| `Countdown` | new | `e(Countdown, { endsAt = t, prefix = "+1 Free Spin in ", style = "gold", format = "clock" })`: ticks on server time (`workspace:GetServerTimeNow()`), no animation |
| `TextField` | new | `e(TextField, { value, onChange, placeholder, maxLength = 500, multiline = true, counter = true })`: the slab look on an inset, for feedback, gifting by name and codes |
| `Tabs` | extend | `placement = "header"` (a segmented control in the window header, Mailbox / Leaderboards) and `placement = "outside"` (vertical, outside the window's left edge, game 3's Index) |
| `ScrollGrid` | extend | `sections = { { title, items, hero? } }` so section labels and heroes flow in one scroll; `columns` exposes the column rects to an `ActionBar` |
| `ProgressBar` | extend | `icon` (a currency icon at the left of the label) and `unit` text, so "[trophy] 2,100 / 3,420 Wins" is one call |
| `Badge` | extend | `kind = "source"` (pink gradient text, no plate) and `kind = "stamp"` ("SOLD OUT", tilted) |
| `Assets` | extend | glyphs `paw`, `speed` (swing), `trash`, `calendar`, `mail`, `wheel`, `bag`, `clock`, `flame`, `chevron`; navy outlines like the others |
| `Theme.layout.window` | extend | the size classes S / M / L / Wide / Dialog / Panel |

### 4.19 Build order (suggested)

1. `Window` chips + footer + line + size classes, `StatChip`, `ActionBar`, `SectionLabel`, `EmptyState`:
   every menu needs them.
2. `ComparePills` + `Pill` + `Chevron` → Rebirth.
3. `ItemCell`, `MasterDetail`, `DetailPanel` → Pets, Excavators, the Tech Tree's detail.
4. `FeaturedCard`, the shop layout of `ItemCard`, `ScrollGrid` sections → Shop.
5. `KeyTile` + `Window` panel frame → crates. `ClaimPopup` → Welcome Back and the reveal.
6. `RewardCalendar`, `SpinWheel`, `ListRow`, `PlayerRow`, `Countdown`, `TextField`, `Confirm` → the
   live features as they get their UI.

### 4.20 As built (final props)

Everything in 4.1-4.18 exists in `src/StudKit` and is addable with `lune run add <Name>`. The gallery
has a page per component group (**Menus**, **Rows**) and one per pattern (**M1 M2 M3 M4 M5 M6 M14**,
`gallery/src/Pages/M*.luau`): copy those compositions. Renders: `docs/gallery/menus/`. The geometry
lives in `Core/MenuLayout` (pure, tested): window classes and regions, `actionBarHeight`, `compare`,
`gridColumns` / `fitCell`, `calendar`, `ladderOffsets` and the wheel's angles.

Where the API differs from the sketches:

| Component | Final props (differences in bold) |
|---|---|
| `Window` | `size` = `"S" "M" "L" "Wide" "Dialog" "Panel"` or Vector2 (touch: placed by `MenuLayout.windowRect`, at most 90% x 84%, clear of the thumbstick and jump zones; the last chips drop before the title shrinks under 70%); `chips`, `line` (string or `{ text, style, TextSize }`), `footer` + **`footerHeight`** (default `MenuLayout.actionBarHeight(footer.props)`), `empty` (**hides the footer too**), `frame = "panel"`, **`overlay`** (elements against the whole window: outside tabs, key tiles under a panel), `headerContent` after the chips |
| `StatChip` = `HeaderChip` | `icon, text, onPlus, plusTag = { price, currency }, warn, tooltip, tooltipText, style, size` (header chips default to 0.8 of the header face). **Hover never moves a chip**: the tooltip hangs off the chip's hover button, which is offset-sized from the measured row (a scale-sized child of the AutomaticSize chip latches any width the chip once had: the tooltip used to widen it and every chip in the header jumped, for good), and is drawn in the Provider's top layer, over the window body. **On touch (`useScale().touch`) with `onPlus` the whole chip is the `+`**: a `Pressable` offset-sized from the measured row plus 0.15 x / 0.25 x the height round it (a header chip's tap is about 50 px on a phone) |
| `Tooltip` | `title, titleStyle, text, stats, width, visible, Position, AnchorPoint` (relative to the element it is mounted in), **`layer = false`** to draw in place. By default the panel portals into the Provider's **top layer** (`Provider.useLayer()`, ZIndex `Theme.z.layer` = 1000 at the root, over every window in that ScreenGui, Sibling or Global), follows its spot every frame, keeps on screen sideways and hides when its spot is hidden |
| `ComparePills` | **`width`** (not `size`): the grid is `MenuLayout.compare(width, #rows)`; give an `ActionBar` of the same width its **`columns`**. `before/after = { title }`, `rows = { { icon, before, after, variant, afterIcon } }`, **`ready`** (chevrons pulse), **`tierKey`** (after pills pop in), `maxed` + **`maxTitle`**, `TextSize` (40), `pillHeight`, `gap`, **`wave`** (the "after" column, the tier you are upgrading towards, breathes: a 3% swell on each pill's own UIScale runs down the column every 2.6 s, 0.18 s apart, with one shine sweep per pill as it passes; static under reduced motion) |
| `Pill` | `text, icon, iconScale, **iconSide** ("left": the icon on the left edge, overhanging it, the label centred in the rest, like game 4; "behind"), `variant, size ("sm" "md" "lg"), width / Size, TextSize, style, disabled`, **`shine` / `shineTrigger`** (Surface's sweep). ComparePills picks **one** label size that fits every pill |
| `Chevron` (Primitives) | `size` (height), `pulse`, `fill = { top, bottom }`, `outline`. Drawn from frames, every edge outlined (the head's back edge too) with whole-px UIStrokes; don't rotate it (its clips need an unrotated ancestor) |
| `ActionBar` | `actions = { { text, variant, onActivated, disabled, **reason**, caption, icon, bigIcon, price, tag, keyCode } }` (a disabled action's `reason` is its caption), `premium = { text, price = n or { amount, currency }, caption, **variant** ("premium"; "rainbow" for the single best), onActivated, disabled }`, `requirement = { current, max, label, icon, **unit**, variant, format }`, `columns` (in the bar's own x), `gap`, `size`, **`busy`** |
| `MasterDetail` | `master, detail, footer, footerHeight, detailWidth (0.32), gap, **sheet**` (portrait sheet layout) |
| `DetailPanel` | `title, card, **cardHeight**, stats, actions (with `reason`), destructive = { text, icon, onActivated, confirm, **yes, no** }, **buttonHeight**`, `height` (optional: it measures itself), **`minCard`** (the card height it may shrink to before a pill drops, default 72). Pills shorten, then drop from the end, before they reach the buttons; long labels go to two lines (`MenuLayout.pillText`). The card is drawn with `hideName = true` (the title already names it) |
| `ItemCell` | `name, image, stat = { icon, text }, checked, selected, **selectedVariant** (the window's hue), state ("locked" "undiscovered"), count, tag (string or Badge props), **new**, **rarity / variant**, **hideName**, size (120 x 124), onActivated`. Corners: the check on the top-right corner (overhanging 30%, inside a grid gap), the count or the "!" inside the top-left; the name line fits between them, or drops below them (full width) when both are taken or it is too long; the tag sits inside the left edge over the art. A name that would shrink under 85% wraps onto two lines (`MenuLayout.nameFit`) and the art moves down. Size cells with `MenuLayout.fitCell` so a grid has no ragged edge, and take the column count from `MenuLayout.readableColumns` (the phone text floor) |
| `FeaturedCard` | `name, image, variant, sunburst, stats, stock = { remaining, max, note }`, **`endsAt`** (a countdown instead of stock), `price, onBuy, onGift, state ("soldOut" "owned"), ownedAction`, **`badge`**, **`Size`** (UDim2: as wide as a scroll) |
| `ItemCard` shop | `layout = "shop", onGift, price, state = "owned" / **"soldOut"**, soon, requires, source`, **`sub`** (one gold line above the price row), `badge` (sized to stay inside the card) |
| `ItemCard` | **`minText`** (design px, `MenuLayout.minText(scale)`): the name and sub line never draw under it; the sub wraps onto up to three lines (`MenuLayout.wrapText`) and the art moves up |
| `CurrencyCounter` | **`wholeTap`** (with `onPlus`): the whole counter plus **`hitPad`** (16) px round it is one tap target (the "+" alone is about 15 px on a small phone) |
| `ToastStack` | `align = "right"`, `maxWidth` (`fitScale`), **`maxHeight`** (with maxWidth: a taller kind shrinks to the band, `ToastStack.height` / `heightScale`) |
| `ScrollGrid` | `sections = { { title, hero, items, cell } }`, **`empty`**; columns via `MenuLayout.gridColumns(width, cell.X, gap, padding, scrollbar)`, cells that fill a width via `MenuLayout.fitCell` |
| `ListRow` | `tone, icon, title, sub, progress = { current, max, label, variant }, status, **statusStyle**, chips, action (with `reason`), price = { { amount, currency, onActivated, old } }, source, **selected**, **wrap** (grow to show it all: `MenuLayout.listRowFit`), size / Size` |
| `PlayerRow` | `userId, displayName, name, **image** (override: bots, previews), rank, value = { icon, text, style }, action = { text, variant ("cta"), onActivated, disabled, reason / caption }, tone, **you**, size / Size` |
| `DayCard` / `RewardCalendar` | DayCard: `label, reward, image, variant, state ("claimable" "claimed" "upcoming" **"missed"**), grand, unlocksAt, onClaim, size, **now**`. RewardCalendar: `days, today, claimed = { [i] = true }, nextAt` (when day today + 1 unlocks; later days +1 day each), `grand, onClaim(i), **size** (the grid's px), gap, now` |
| `KeyTile` | **`letter`** (React keeps `key` for itself), `label, keyCode, icon` (shown on touch, where the letter hides), `variant, selected, disabled, tag, size (119)` |
| `SpinWheel` / `BuyLadder` | SpinWheel: `segments = { { name, percent, image, variant } }, target`, **`spinKey`** (change it to spin), `duration (4.5), **turns** (5), onDone(i), **rest**, size`; labels read upright on the lower half. BuyLadder: `items = { { price, currency, caption, variant, onActivated, disabled } }, best, curveRadius, **step**, **buttonSize**` |
| `Confirm` | `question, title, icon, headerVariant, yes, no, yesVariant` (**"danger" turns No neutral**), `onYes, onNo, **busy**, visible, Position` |
| `ClaimPopup` | `title, icon, headerVariant, **line**, rewards = { { icon, text, style } }, primary = { text, onActivated }, premium, flyTo` (**GuiObject, Vector2 screen point, or a function returning one**), `onClose` (optional), **`busy`**, visible, width` |
| `Countdown` | `endsAt` (server time), `prefix, suffix, format, doneText, onDone, **now**, style, TextSize` |
| `TextField` | `value, onChange, placeholder, maxLength, multiline, counter, **onSubmit**, **disabled**, TextSize, size / Size` |
| `Tabs` | `placement = "header"` (170 x 60, for `Window.headerContent`; on a narrow window size them with **`MenuLayout.headerTabs(windowW, preset.window, title, closeW, count, gap, minTap)`**: they fit between the title and the close button, at least the tap floor tall) / `"outside"` (vertical, for `Window.overlay`) |
| `ProgressBar` | `icon, unit, **format**`, and **`Size`** (a UDim2 width) + `height` |
| `Badge` | `kind = "source"` / `"stamp"` |
| Icons | no new art: `Core/Icons` aliases `paw bag calendar wheel clock flame speed crown medal` onto the existing set, and `Icon` resolves Icons keys by name (`icon = "paw"`). `chevron` is the drawn `Primitives/Chevron`. `trash`: generated (Flux 2, `tools/icons/prompts.json` seed 8655546901, pick 0) but not yet cut out and uploaded: `process_icons.py` needs Pillow + numpy + scipy, which weren't installed when it was generated. Until then the destructive action is red text only |
| `Button` | **`fitText`**: the label shrinks to the button (>= 70%) when a row decides the width. The label still grows with the hover / press scale (the fitted cap follows `Provider.PressScaleContext`), so the whole button, text included, scales as one |
| `Provider` | **`touchJump = false`** when the game hides Roblox's jump button (windows may then use the bottom-right corner); `useScale()` adds **`zones`** (touch: `Scale.touchZones`, design px) and **`topbarLeft`** (where Roblox's top-left buttons end, design px). **`outerScale`**: a UIScale the host applies outside the Provider (the gallery's fit-to-window); `fit` text constraints are screen px and use it. **`useLayer()`**: the top layer frame (tooltips; anything that must never hide behind a window). **`PressScaleContext`**: the hover / press scale of the Pressable around a component (a binding) |

**Hover and layering rules (every window, every header).** (1) Hover scales with a `UIScale` on the
whole pressable (`Primitives/Pressable`): never resize a layout child, never add or widen a child of an
`AutomaticSize` frame on hover, or its `UIListLayout` neighbours shift (the header chips used to jump),
and never give an `AutomaticSize` frame a scale-sized child (`UDim2.fromScale(1, 1)` hit areas): it
holds on to any width the frame ever had. Size such hit areas in offset from a measured sibling.
(2) Anything that pops up on hover (tooltips) goes in the Provider's top layer (`Components/Tooltip`
does it for you): with `ZIndexBehavior.Sibling` a child of the header can never draw over the window
body, whatever its ZIndex. (3) Fitted text (`StrokedText fit`) inside a pressable follows its scale, so a
button's label grows with it; don't put fitted text in your own hover tweens (scale a UIScale over it).
Check a new window by hovering every header chip and button: nothing may move, every tooltip on top.

