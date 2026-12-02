# A menu plan: one game's menus mapped to the patterns

A worked example of `docs/MENUS.md` §2 in use. DigPower is an incremental digging simulator: you dig
rocks for Strength, claim pads for Wins, rebirth, open crates for pets, buy vehicles (excavators) and
spend Ore in a tech tree. Before its menus were rebuilt on StudKit, each one was mapped to a pattern
(M1-M17) with a wireframe, the data it reads and the game-design gaps the pattern exposed. Do the same
for a new game: list its menus, pick a pattern per menu, draw the wireframe, name the data, and write
down what the pattern implies that the game doesn't have yet.

Section numbers below (3.1-3.16) are the ones `docs/MENUS.md` used to cite. The data names
(`Config/Store`, `GetStore`, `EquipPets`, ...) are DigPower's, from its plan and configs. What became of
each menu is in [menus-before-after.md](menus-before-after.md).

Wireframes use words for icons: `[muscle]` is the Strength icon, `[trophy]` wins, `[gem]` Ore, `[shard]` Star Shards.

### 3.1 Rebirth → M1 Compare

```
 ┌─[star] Rebirth ──────────────────────────────────────────[X]─┐  M (850 x 630)
 │            Rebirth resets Strength, not wins!                │  error style
 │         Rebirth 2                       Rebirth 3            │
 │   ┌──────────────────────┐  ▶▶  ┌──────────────────────┐     │
 │   │ [muscle] x3 Strength │ ──▶  │ [muscle] x4 Strength │     │  orange (Strength's colour)
 │   └──────────────────────┘      └──────────────────────┘     │
 │   ┌──────────────────────┐  ▶▶  ┌──────────────────────┐     │  first rebirth only:
 │   │ [lock] Tech Tree     │ ──▶  │ [tree] Tech Tree     │     │  TechTree.UnlockRebirths
 │   └──────────────────────┘      └──────────────────────┘     │
 │  [██████████████ [trophy] 2,100 / 3,420 Wins ░░░░░░░░░]      │  currency bar
 │   [      Rebirth       ]        [ R$ 45  Skip Rebirth ]      │
 │                                       REBIRTH NOW            │
 └──────────────────────────────────────────────────────────────┘
```

- **Data:** `Rebirths`, `Wins`; `Economy.rebirthMult(r)` → `rebirthMult(r + 1)`;
  `Economy.rebirthCost(r)` (550 x 3.5^r: 550, 1,925, 6,738…); the `Rebirth` remote. A rebirth spends
  its cost and keeps the rest of your wins (`Economy.winsAfterRebirth`): it resets Strength, not wins.
- **Drop:** the paragraph, the "Rebirths 1 → 2" row (the column titles say it) and the red "Wins and
  Strength → 0" row (wins are kept now, and the warning line says what resets).
- **Gap: Skip Rebirth.** Decided: Skip Rebirth is a normal rebirth bought with Robux. It resets
  Strength exactly like the free one and only skips the wins cost (so it keeps all your wins). Its
  caption says what it does now ("REBIRTH NOW"), never what it keeps, and the warning line stays true
  for both buttons. A developer product `SkipRebirth` that runs the normal rebirth without the wins
  check is a small change in `Config/Store` (a fixed price, since product prices can't follow the
  rebirth count). Until it exists, the primary button sits alone, centred, at the same width as one
  column.
- **Gap: one stat.** A rebirth improves only Strength per hit, so after the first one the compare has a
  single row; game 4 shows two. Optional: a second per-rebirth perk (for example +1 offline hour every
  few rebirths) would fill the second row. Not required: one row of big pills still reads well.

### 3.2 Shop → M2 Featured + grid

```
 ┌─[robux] Shop ──────────────────────────── [gift 1] [X]─┐  M; chip only with GiftCredits
 │                 Limited Excavator                       │
 │ ┌─────────────────────────────────────────────────────┐ │
 │ │  FOUNDER'S EXCAVATOR (render)  Founder's Excavator  │ │  hero, gold, sunburst
 │ │                                [x24 Strength]       │ │  stat pill
 │ │ 312/500 Remaining · 1 each     [  R$ 499  ]         │ │  Stock_ / StockMax_FounderExcavator
 │ └─────────────────────────────────────────────────────┘ │
 │                  Strength Passes                        │
 │ ┌ x2 Strength┐ ┌ x4 Strength┐ ┌ x8 Strength┐           │  ladder: Owned / buyable / "Needs x4"
 │ │ [muscle]x2 │ │ [muscle]x4 │ │ [muscle]x8 │           │
 │ │[g]  Owned  │ │[g]   R$ 9  │ │[g] Needs x4│           │  gift: GiftStrength2 / 4 / 8
 │ └────────────┘ └────────────┘ └────────────┘           │
 │                   Boosts (15 min)                       │
 │   x2 Strength R$ 25 · x2 Wins R$ 25 · x2 Luck R$ 25     │  timer tag while one runs
 │                      XP Packs                           │
 │   +25K XP R$ 15 · +250K XP R$ 79 · +500K XP R$ 149      │
 │                    Practice Pit                         │
 │   Emerald x9 R$ 65 · Ruby x18 R$ 149 · Void x36 R$ 299 · Prism x100 R$ 799 (BEST! is a choice)
 │                      Passes                             │
 │   x2 Wins pads R$ 72 [g]                                │
```

- **Data:** `GetStore` → `Items` (`Key, Name, Kind, Price, OnSale, Owned, CanBuy, Requires?, Ladder?,
  Tier?, Mult?, Gift?, Stock?, Remaining?, PerPlayer?`), `StrengthPass`, `GiftCredits`; `StorePrompt(key)`;
  `PurchaseCelebrate`; the Workspace stock attributes.
- **Drop:** the paragraph and every "Coming soon" button. An item whose id is still 0 on a live server
  shows a "SOON" tag where its price would be (the server refuses it anyway).
- **Gap: two catalogues.** `Config/Shop` (what today's Shop window and the HUD quick-buy row draw: +100K /
  +1M / +10M Strength packs, 2x Power, 2x Wins, +2 Pet Slots, Auto-dig, VIP, the Starter Pack) and
  `Config/Store` (the real backend: the x2 / x4 / x8 ladder, x2 Wins pads, Practice nodes, XP packs,
  boosts, gifts, the Founder's Excavator) don't match. **Recommend:** the window draws only `GetStore`;
  whatever of `Config/Shop` the game still wants (the Strength packs behind the HUD `+`, +2 Pet Slots,
  the Starter Pack) moves into `Config/Store`, and `Config/Shop` goes.
- The HUD's quick-buy `+` opens M7 (a product list of the Strength packs or boosts) rather than the whole
  shop.

### 3.3 Pets → M3 Inventory

```
 ┌─[pet] Pets ─────────────── [speed x2.1]  [paw 3/3 +]  [X]─┐  M
 │ ┌─────┐┌─────┐┌─────┐┌─────┐┌─────┐   ┌───────────────┐  │
 │ │Golem✓││Drone✓││Armad✓││Gophr││Mole │   │  Drill Drone  │  │  one cell per kind you own,
 │ │x1 art││x2 art││x5 art││x3 art││x7 art│   │ ┌───────────┐ │  │  its count top-left
 │ │ x2  ││ x1.5││x1.25││x1.12││x1.05│   │ │ big card  │ │  │  stat at the bottom
 │ └─────┘└─────┘└─────┘└─────┘└─────┘   │ │  Epic     │ │  │
 │ ┌─────┐┌─────┐┌─────┐┌─────┐          │ └───────────┘ │  │
 │ │Knight││ ??? ││ ??? ││ ??? │          │ [x1.5 swing]  │  │  Pill
 │ │LIMIT.││     ││     ││     │          │ 2 owned, 1 out│  │
 │ └─────┘└─────┘└─────┘└─────┘          │ [Put one out ]│  │  green
 │ [  Equip Best  ] [ Unequip All ]       │ [Bring 1 back]│  │  red; (Recycle later)
 └───────────────────────────────────────────────────────────┘
```

- **Data:** `Helpers` (a count per kind: one cell per kind you own, its count as the `x5` badge),
  `Config/Helpers.List` (name, rarity, `Speed`, `Limited`), `Equipped` (the pets out, in slot order),
  `PetSlots`, `PetsAuto`, `PetMult`; the `EquipPets(list | "best")` remote.
- **Why stacks, not one cell per copy:** game 4 shows every copy because its storage is capped at 50.
  This game keeps counts and has no cap (see the gaps below), so per-copy cells would grow without limit.
  With 9 kinds the grid stays short and the cells can be a little larger.
- **Chips:** the pets' combined multiplier (`PetMult`, swing-speed icon) and the slots (`#Equipped /
  PetSlots`). Undiscovered pets ("???") sort last; the limited Starcrown pets get a LIMITED tag.
- **Actions:** "Put one out" / "Bring one back" in the panel (a new list for `EquipPets`; a kind can have
  several copies out); Equip Best → `EquipPets("best")`,
  darkened with the caption "YOUR BEST ARE OUT" when `PetsAuto`; Unequip All → `EquipPets({})` (check that
  PetService accepts an empty list).
- **Drop:** the paragraph, the "Out" row (the checks and the slots chip replace it), the Crates section
  and "Take me to the crates" (crates have their own window, M5). The empty state's action is "Find
  crates" (`YardController.Go("Crates")`).
- **Gaps, with recommendations:**
  - **A [+] to buy more pet slots: add it.** The data is ready: `Economy.petSlots` already reads a save
    field `HelperSlots`, and the old `Config/Shop` lists "+2 Pet Slots" at R$ 99. Add a pass in
    `Config/Store` that sets `HelperSlots = 5`. Until it exists the `+` opens the Tech Tree on the Crew
    branch (Extra Pet, Pet Party), which also raises the cap.
  - **Inventory capacity ("4/50 [+]"): don't add it now.** The game stores pets as counts of 9 kinds,
    so nothing fills up, and a cap would only punish x10 opens. Revisit if pets ever get per-copy state
    (levels, shinies), and then sell storage with the same chip.
  - **Delete: add it later as "Recycle" for Ore.** Copies beyond what your slots can use do nothing
    today. Recycling them for Ore (more for rarer pets) is a useful Ore sink and gives duplicates a
    value. It needs a server remote (`RecyclePets(index, count)`), and a confirm (M13) for Epic and up.
    Until then the panel has no red button.
  - **Icons:** the kit has no swing-speed or paw glyph; add both to `Assets` (no emoji, STYLE don't 14).

### 3.4 Excavators → M3 Inventory (catalogue) + M9 source tags

```
 ┌─[excavator] Excavators ──────────────── [excavator 4/8]  [X]─┐  M
 │ ┌──────┐┌──────┐┌──────┐┌──────┐   ┌──────────────────────┐   │
 │ │Mini ✓││Compct✓││Standr✓││Heavy●││   │  Heavy Excavator      │   │  ● = driving
 │ │render││render││render││render│   │  ┌────────────────┐   │   │
 │ │ x1   ││ x1.5 ││ x2.2 ││ x3.5 │   │  │    render      │   │   │
 │ └──────┘└──────┘└──────┘└──────┘   │  └────────────────┘   │   │
 │ ┌──────┐┌──────┐┌──────┐┌──────┐   │ [x2.2]──▶[x3.5] /hit  │   │  M1 mini compare vs
 │ │Mining││Quarry││Titan ││Warlrd│   │ [27]  ──▶[30] rocks   │   │  the one you drive
 │ │[t]400││t1,500││t6,000││[t]25K│   │ [x1.1]──▶[x1.2] speed │   │
 │ └──────┘└──────┘└──────┘└──────┘   │                       │   │
 │            Exclusive               │ [   Drive it   ]      │   │  owned: equip
 │ ┌──────┐┌──────┐┌──────┐           │  (unowned: [Go to its │   │  unowned: the Yard pad
 │ │Prism ││Founder│Starcr│           │   pad] + price)       │   │
 │ │Wheel ││Limited│Event │           └──────────────────────┘   │  source tags, pink gradient
 └──────────────────────────────────────────────────────────────┘
```

- **Data:** `Config/Excavators.List` (Name, Cost, Mult, Reach, Bucket → `Rocks.Capacity`, Speed) and
  `.Exclusive` (101 Prism Overlord: the wheel; 102 Founder's: limited; 103 Starcrown Sovereign: the
  event), `OwnedExcavators`, `Excavator` (driving), `Wins`.
- **The cell stat** is one thing for every cell: Strength per hit ("x3.5"). Unowned cells show the price
  (trophy + number) in the bottom-right slot; exclusive cells show their source tag instead (1.16).
- **Gap: no way to drive an owned excavator from the menu.** Excavators are bought and switched on Yard
  pads. **Recommend an `EquipExcavator(tier)` remote for owned tiers** (exclusives most of all: today you
  can win the Prism Overlord and have nowhere to pick it again). Then the panel's primary is "Drive it"
  for owned tiers and "Go to its pad" for the rest. Without it, the window is a catalogue whose only
  action is travel, which is why "Take me to the Yard" ended up as its main button.

### 3.5 Crates → M5 Odds panel; the reveal → M14

```
              ═══ Steel Crate ═══                 [X]
  ┌──────────────────────────────────────────────┐
  │ ┌Mole─┐ ┌Gopher┐ ┌Armadl┐ ┌Drone┐ ┌─Gem Golem─┐ │  OddsRow, real odds with pet luck
  │ │ 35% │ │ 35%  │ │ 20%  │ │ 8%  │ │  2%  OP!  │ │  (Economy.crateOdds, CrateLuckMult)
  │ └─────┘ └──────┘ └──────┘ └─────┘ └───────────┘ │
  │ [█████████░░░░░░  Legendary in 38 opens ]        │  PitySteel / PityAt, PityRaritySteel
  │            [trophy]  400  (gold, huge)           │
  └──────────────────────────────────────────────────┘
        ┌───┐              ┌───┐
        │ E │              │ R │
        └Open x1┘        └Open x10┘                   (Q Auto: later)
```

- **Data:** `Config/Crates` (name, cost, colour), `Economy.crateOdds(ci, CrateLuckMult)`, `Wins`, the pity
  attributes, `OpenCrate(ci, n)`.
- **Drop:** the paragraph-like pity sentence (it becomes the bar).
- **Reveal (M14):** keep today's compact card, minus the "You got:" line (the title says "Steel Crate
  x10"): the pets as cards (the rarest spins, WOW! on Epic and up), then **Again x1 / Again x10** with
  their prices and **OK**.
- **Gap: Auto-open (Q).** Game 4's egg has Auto; it's a genre staple and a classic pass. **Recommend it
  as a later pass** (it needs a server loop with a stop). x3 isn't needed next to x1 and x10.

### 3.6 Tech Tree → full-screen map + M3's detail panel

- **Now:** a title pill "TECH TREE 💎 0", a hint sentence, a legend box ("Drag to move · scroll to zoom"
  plus six branch names), and a detail card on the right with a Locked button.
- **Pattern:** the HexMap is the master; the detail card follows M3's detail panel: name, one big
  effect pill ("+10% scoop size", in the branch colour), the cost as a price button ("[gem] 10 Buy",
  green) or, when short, a bar "[gem] 0/10" above the darkened button (1.7).
- **Header:** the title pill gets chips: Ore (`Ore`, gem icon) and progress ("12/40 hexes").
- **Drop:** the legend box. The branch names become small coloured chips along the bottom; the gesture
  hint is one line that fades after the first drag. Before the first rebirth, the one line is "Rebirth
  to unlock" with a button that opens Rebirth.

### 3.7 Welcome Back → M14 Claim popup

```
 ┌─[gift] Welcome back! ───────────── [clock 2h / 2h max +] [X]─┐  S
 │   ┌─────────────────────────────────────────────────┐        │
 │   │ [muscle]  +51.8K Strength     (huge, cash style) │        │
 │   └─────────────────────────────────────────────────┘        │
 │   ┌─────────────────────────────────────────────────┐        │
 │   │ [gem]     +36 Ore             (huge, ore style)  │        │
 │   └─────────────────────────────────────────────────┘        │
 │   [     Collect     ]         [ R$ 25  Collect x2 ]          │
 └──────────────────────────────────────────────────────────────┘
```

- **Data:** the `WelcomeBack` event (seconds away, strength, ore) and the player's offline cap (the Tech
  Tree's Offline Earnings / Long Nap).
- **The header chip** shows the time away against the cap; its `+` opens the Tech Tree on Long Nap (a
  progression upsell, no Robux). It replaces the sentence "You were away for 2h 0m…".
- **Gap: Collect x2.** No product exists. **Recommend a developer product later** (the genre's standard
  offline doubler). Until then, Collect sits alone, centred.

### 3.8 Daily rewards (planned) → M4 Reward calendar

```
 ┌─[calendar] Daily Rewards ─────────────── [flame 3  best 5]  [X]─┐  Wide (920 x 510)
 │ ┌Day 1───┐ ┌Day 2───┐ ┌Day 3───┐ ┌────Day 7─────┐               │
 │ │  ✓     │ │  ✓     │ │ Claim! │ │  in 4d 3h    │               │
 │ │[trophy]│ │ [gem]  │ │ [wheel]│ │ GOLDEN CRATE │               │
 │ │+25 Wins│ │+25 Ore │ │ 1 Spin │ │  (render)    │               │
 │ └────────┘ └────────┘ └────────┘ │ +3 Spins     │               │  rainbow, tall
 │ ┌Day 4───┐ ┌Day 5───┐ ┌Day 6───┐ │ +500 Wins    │               │
 │ │ in 1d  │ │ in 2d  │ │ in 3d  │ │              │               │
 │ │ STEEL  │ │[trophy]│ │x2 Str. │ │              │               │
 │ │ CRATE  │ │+100 Win│ │+1 Spin │ │              │               │
 │ └────────┘ └────────┘ └────────┘ └──────────────┘               │
 └─────────────────────────────────────────────────────────────────┘
```

- **Data:** `GetDaily` → `Days = { { Day, Lines } }`, `Streak`, `Best`, `CanClaim`, `Day`, `Continues`,
  `NextAt`; `ClaimDaily`; the attributes `DailyStreak`, `DailyDay`, `DailyReady`, `DailyNextAt`.
  Rewards (`LiveOps.Daily.Days`): 1 wins (25 or 2 pads), 2 Ore, 3 a spin, 4 a Steel Crate, 5 wins (100 or
  5 pads), 6 a 10-min x2 Strength boost and a spin, 7 a Golden Crate, 3 spins and wins (500 or 15 pads).
- **Card colours** by reward kind: gold wins, cyan Ore, purple spins, the crate's own colour for crates,
  orange boosts; day 7 rainbow.
- **This game differs from game 4:** it's a streak that resets after a missed UTC day. Future cards count
  down to their day ("in 1d 4h", from `NextAt`); when `Continues` is false, the one line says "Streak
  restarted: Day 1" (error style). Lines come as text ("+400 🏆"): map their kinds to icons client side.

### 3.9 Spin wheel (planned) → M6

- **Segments** (`GetSpinOdds`): Free Rebirth 2%, 400 Wins 24%, 25K XP 20%, 60 Ore 18%, Steel Crate 14%,
  x2 Strength 10 min 12%, x2 Luck 10 min 9.9%, **PRISM OVERLORD 0.1%** (the hero segment, rainbow, under
  the pointer at rest, sparkles). Equal slices, real % labels.
- **CTA** "Spin (`Spins`)"; the countdown to `SpinFreeAt` ("+1 Free Spin in 12:41"); `Spin` returns the
  index to ease to; the result opens M14 with `Lines`.
- **The buy ladder** stays out while `Paid` is false (paid spins are off until PolicyService allows paid
  random items and the odds are shown). Without it, centre the wheel and CTA. Its slot exists for later.

### 3.10 Achievements and titles (planned) → M8

- **Sections** by `Stat`: Digging (Broken 100 / 10K / 1M), Depth (BestZone 5 / 11 / 23, World 2),
  Rebirths (1 / 10 / 50), Crates (10 / 500), Play Time (1 / 10 / 100 h), More (Level 50, 50 spins, a
  7-day streak, 10K Ore). "Currently Using" on top. Row colour per section.
- **Row:** trophy, `Name`, the requirement ("Dig 10,000 rocks"), then the bar (`Value / Goal`) or "Done".
  Right side: the title action (Equip / Unequip! / Locked) when the achievement has a `Title`; under it
  a small reward chip ("+2 spins", greyed with a check once paid, since rewards pay automatically).
  Rows without a title show only the reward chip.
- **Header chip:** "12/19" (`AchievementsDone`). **Data:** `GetAchievements` (`List`, `Titles`,
  `Equipped`), `EquipTitle`.

### 3.11 Mailbox and feedback (planned) → M8-style rows + tabs

```
 ┌─[mail] Mailbox ─────────────── [Inbox | Feedback]  [mail 2]  [X]─┐  M
 │ ┌───────────────────────────────────────────────────────────────┐│
 │ │ [gift] From Sam: x4 Strength gift            [check] Received ││
 │ └───────────────────────────────────────────────────────────────┘│
 │ ┌───────────────────────────────────────────────────────────────┐│
 │ │ [star] Starcrown reward          [+2 spins]  [   Claim   ]    ││
 │ └───────────────────────────────────────────────────────────────┘│
 │                                       [   Claim all   ]          │
 └──────────────────────────────────────────────────────────────────┘
 Feedback tab:   "Tell us what to add!" (1 line) · [ text field, 500 max, counter ]
                 [   Send   ]   [note 2 left today]
```

- **Data:** `GetMailbox` (`Id, Kind, FromName, Text, Rewards?, At, Claimed, Read`; it marks them read),
  `ClaimMail(id)`, `SendFeedback(text)` → `Left`; the HUD badge from `MailUnread`, `MailClaimable`.
- **Row:** an icon by `Kind` (gift, system, event), one line of text (cut, full text in a tooltip), the
  reward chips, then Claim or a check.
- **Gaps:** no "claim all" remote (the client can call `ClaimMail` per row; fine for 50 mails); **StudKit
  has no text field** (needed here, for gifting by name and for codes).

### 3.12 Gift flow (planned) → M2 gift buttons + M10 picker

- **Entry:** the aqua gift button on a shop card (the ladder passes and x2 Wins pads have gift products).
- **Picker:** "Gift x4 Strength!" (the item's name and icon). Rows for the other players in the server
  (headshot, display name, @name). Each row runs `GiftCheck(key, userId)` when the picker opens; a refused
  row darkens its button and shows the `Reason` as its caption ("Has it"). A last row "Someone else?" with a
  username field.
- **Credits:** with `GiftCredits` for this pass, the header shows the chip "[gift] 1 credit" and the row
  button says "Send" with no price (`StorePrompt` answers `Credit = true`).
- **After:** `PurchaseCelebrate` `giftSent` turns the row into "Sent" with a check.
- **Gap:** `GiftCheck` takes a user id; a username needs a server lookup
  (`Players:GetUserIdFromNameAsync`). Add it to `GiftCheck` (accept a name) when the field is built.

### 3.13 Limited item (planned) → M2 hero

- The Founder's Excavator (R$ 499, 500 in stock, 1 per player) is the Shop's hero and can also be a
  right-side HUD offer. Its card: the render, the name, a "x24 Strength" pill, "312/500 Remaining" in pink
  (`Stock_FounderExcavator` / `StockMax_FounderExcavator`, refreshed every minute), "1 per player".
- **States:** on sale; sold out (stamp, darkened, "0/500"); owned ("Owned" + "Drive it" once
  `EquipExcavator` exists). No gift button: there's no gift product, and one per player makes one
  unnecessary.

### 3.14 Leaderboards (planned) → tabs + ranked player rows

```
 ┌─[crown] Leaderboards ──── [Wins | Time | Supporters]  [clock 3m ago]  [X]─┐  M
 │ ┌───────────────────────────────────────────────────────────────────────┐ │
 │ │ (1 gold) (head) DigKing                        [trophy] 12.4M         │ │
 │ │ (2 silver) (head) Sam                          [trophy]  9.1M         │ │
 │ │ (3 bronze) (head) Rocky                        [trophy]  8.7M         │ │
 │ │   4      (head) ...                                                   │ │
 │ └───────────────────────────────────────────────────────────────────────┘ │
 │ ┌ You ─────────── not in the top 50 ──────── [trophy] 396K ────────────┐ │  pinned footer row
 │ └──────────────────────────── top 50 needs 1.2M ───────────────────────┘ │
 └────────────────────────────────────────────────────────────────────────────┘
```

- **Data:** `GetLeaderboards` → `Boards = { { Id, Name, Rows = { { Rank, UserId, Name, Value } } } }`,
  `UpdatedAt`, `Source`; `LeaderboardsUpdated`; the `HideSupporter` setting (a toggle in the Supporters
  tab's footer: "Show me on this board").
- **Gap:** OrderedDataStores can't rank you beyond the top 50, so the pinned row shows your value and
  the 50th row's value ("top 50 needs 1.2M") instead of your rank. When `Source` is "server", the one line
  is "This server only".

### 3.15 Starcrown event window → header chips + hero + odds

```
 ┌─[crest] Starcrown ─────────── [shard 640]  [clock ends 2d 4h]  [X]─┐  M
 │ ┌────────────────────────┐   ┌Knight┐┌ Jet ┐┌Mecha┐┌─Star Golem─┐ │
 │ │ STARCROWN SOVEREIGN    │   │ 58%  ││ 30% ││ 10% ││  2%  OP!   │ │  real odds (EventMath.crateOdds)
 │ │ (render)               │   └──────┘└─────┘└─────┘└────────────┘ │
 │ │ [x22 Strength] LIMITED │   [████░░░ Star Golem in 50 opens ]    │  PityStarcrown / PityAt
 │ │ [████████░░ 640/1K]    │   [ Open x1 [shard] 40 ] [ x10  400 ]  │
 │ └────────────────────────┘                                          │
 │            Dig rocks and claim pads for [shard]                     │  the one line
 └─────────────────────────────────────────────────────────────────────┘
```

- **Data:** `StarShards`, `StarShardsEarned`, `StarShardsGoal` (1,000), `EventMilestoneDone`,
  `PityStarcrown`, `PityRarityStarcrown`, `EventEnds`; `OpenEventCrate(id, n)`; the pets 6-9 in
  `Config/Helpers`.
- **Layout:** the milestone hero on the left (the event's big prize, earned by playing), the crate on
  the right (odds, pity bar, the two open buttons). Today's paragraph and the pity sentence go; the
  milestone card no longer sits at the bottom of a scroll.
- **Between events:** the hero shows the next event ("Starts in 4d") and the crate side is hidden.

### 3.16 Summary of game-design gaps

| Gap | The reference implies | Recommendation |
|---|---|---|
| Skip Rebirth | a premium rebirth that skips the wins requirement (it resets like a normal rebirth; caption "REBIRTH NOW") | **Add** a `SkipRebirth` product that runs the normal rebirth without the wins check |
| Buy pet slots | `[+]` on the slots chip | **Add** a +2 Pet Slots pass (`HelperSlots` is already read) |
| Pet storage cap | "4/50 [+]" | **Not now** (pets are counts of 9 kinds) |
| Delete pets | red Delete in the panel | **Later, as Recycle → Ore** (a sink for useless duplicates) |
| Unequip All | red bulk action | **Add** (an empty `EquipPets` list) |
| Equip an owned excavator from the menu | Equip in the detail panel | **Add** `EquipExcavator(tier)` |
| Auto-open crates | the Q "Auto" tile | **Later, as a pass** |
| Collect x2 offline earnings | g3's "Claim 3x" | **Later, a product** |
| Paid spins | the buy ladder | **Keep off** until PolicyService allows it; the layout keeps the slot |
| One catalogue | one shop | **Merge** `Config/Shop` into `Config/Store`; the window reads `GetStore` |
| Codes | (not in either game) | Optional; needs a remote and the text field |
