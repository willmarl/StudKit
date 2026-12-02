# Examples: the rules, seen in real games

The docs (`docs/STYLE.md`, `docs/MENUS.md`, `docs/BLOCKS.md`) state each rule in general terms. This
folder shows where a rule came from: a menu from a real game built on StudKit, before and after the
rule was applied, with the code copied in so it reads without access to that game.

The two games:

- **DigPower**: an incremental digging simulator (dig rocks, earn Strength and Wins, rebirth, pets,
  crates, a tech tree). Its first menus were built before `docs/MENUS.md` existed; most of the menu
  "don'ts" are its first drafts.
- **HarvestHex**: a survivors-style roguelite with a lobby hub (match pads, hats, pets, a shop). Its
  playtests gave the side-menu, settings and live-ops rules.

The code is a snapshot: names such as `Economy`, `Store`, `HudIcons` or `State` are those games' own
modules, not StudKit's. Copy the shape, not the calls.

| File | What it shows | Rules |
|---|---|---|
| [menus-before-after.md](menus-before-after.md) | Rebirth, Shop, Pets and an item catalogue: the first draft, what was wrong, the rebuilt window | MENUS 1.1-1.15 |
| [hud-and-settings.md](hud-and-settings.md) | Side-menu hotkeys, a two-state setting in a panel, live-ops in the top-right row, Settings as a `SettingsMenu`, a second close button on a full-screen window | MENUS 1.20-1.23, STYLE don't 9 |
| [menu-plan-incremental-sim.md](menu-plan-incremental-sim.md) | A whole game's menus mapped to the MENUS patterns: wireframes, the data each needs, the game-design gaps the patterns exposed | MENUS §2 |

Images: `img/rebirth-compare.jpg` is the rebuilt Rebirth window in play.
