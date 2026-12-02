# Menus before and after (an incremental simulator)

DigPower's first menus each broke several of the principles in `docs/MENUS.md` §1. Its main reference
(game 4 in the teardowns) did the same jobs with pictures and big buttons. This page keeps the first
drafts, says what was wrong with each, and shows the rebuilt window.

## The three comparisons

| Menu | First draft | The reference (game 4) |
|---|---|---|
| Rebirth | a paragraph, three pink rows ("Strength per hit ×1 → ×2", "Rebirths 0 → 1", "Wins and Strength 0 → 0" in red), a grey bar "0/380 wins (+1× each time)", one muddy disabled button with a tiny "KEEP PETS & LEVELS!" | one red line "Rebirth resets your level!", two column titles "Rebirth 3" / "Rebirth 4", one pair of big coloured pills per stat joined by a big chevron, a gold bar "Level 65/100", then **Rebirth** (green) next to **Skip Rebirth** (rainbow, "KEEP LEVELS!") |
| Shop | a paragraph ("The Robux shop is coming soon…"), a section title, small cards with tiny captions and a "Coming soon" button each | a section title, a **featured hero card** for the limited item (art, name, "1,591/2,500 Remaining", gift + green price), then a 3-wide grid (name on top, big art, gift bottom-left, price bottom-right), with no paragraph anywhere |
| Pets | a paragraph, an "Out" row of three slots, Equip Best mid-scroll, a "Your pets" grid of big cards | **header chips** "paw 3/3 [+]" and "backpack 4/50 [+]"; a dense grid of small cells on the left; a **detail panel** on the right (name, big card, Unequip, red Delete); **Equip Best** and **Unequip All** at the bottom |

## The draft's helpers: a paragraph and a left-aligned gold label

Every draft window opened with `para(...)` and split its scroll with `section(...)`:

```lua
-- A wrapping line of body text (white, the kit's stroke), full width.
local function para(text: string, width: number, order: number, size: number?)
	return e(Kit.StrokedText, { Text = text, TextSize = size or 28, wrap = true,
		AutomaticSize = Enum.AutomaticSize.Y, Size = UDim2.fromOffset(width, 0), LayoutOrder = order })
end

-- A stroked section label
local function section(text: string, width: number, order: number)
	return e(Kit.StrokedText, { Text = text, TextSize = 40, style = "safety",
		TextXAlignment = Enum.TextXAlignment.Left, Size = UDim2.fromOffset(width, 48), LayoutOrder = order })
end
```

- **Wrong:** two wrapped lines of 26-28 px text at the top of Rebirth, Shop, Pets, the crate and the event
  window (MENUS 1.1). Left-aligned gold section labels (1.15).
- **Right:** no paragraph; at most one line of at most 7 words, through `Window`'s `line` prop. Section
  labels are `SectionLabel` (centred, white).

All of these windows were also opened at 55% x 66% of the screen with 8%-tall buttons and 22 px body
text, so the content floated in a big frame (1.14). The rebuilt ones take a size class (`size = "M"`)
and scale the content up to fill it.

## Rebirth

### First draft

```lua
items = {
	para("Resets your Strength, wins and the dig site. You keep your excavators, pets, level, arms and the Tech Tree.", rowSize.X, 1, 26),
	e(Kit.CompareRow, { label = "Strength per hit", icon = HudIcons.get("strength"),
		before = "×" .. Format.short(Economy.rebirthMult(rebirths)),
		after = "×" .. Format.short(Economy.rebirthMult(rebirths + 1)), tone = "pink", ... }),
	e(Kit.CompareRow, { label = "Rebirths", before = tostring(rebirths), after = tostring(rebirths + 1), tone = "pink", ... }),
	e(Kit.CompareRow, { label = "Wins and Strength", before = Format.short(wins), after = "0",
		afterStyle = "error", arrowVariant = "danger", tone = "pink", ... }),
	e(Kit.ProgressBar, { current = math.min(wins, cost), max = cost,
		label = `{Format.short(wins)}/{Format.short(cost)} wins  (+{Rebirth.MultPerRebirth}× each time)`, ... }),
	e(Kit.Button, { text = "Rebirth", variant = "cta", size = "lg", width = 360,
		disabled = not affordable, caption = { text = "KEEP PETS & LEVELS!" }, onActivated = go }),
}
```

What was wrong:
- A paragraph explains the mechanic (1.1).
- Each stat is one long row with small numbers at its right end; a red row shows what resets (1.4, 1.5).
- All rows are pink for no reason: colour should mean the stat (1.9).
- The bar label packs a sentence into it ("396K/1.13K wins (+1× each time)") (1.4).
- One centred button whose caption describes the free action ("KEEP PETS & LEVELS!") (1.6).

### Rebuilt

```lua
local bar = {
	columns = grid.columns,                         -- the buttons line up with the pill columns
	requirement = { current = math.min(wins, cost), max = cost,
		icon = HudIcons.get("trophy"), unit = "Wins", variant = "currency", format = Format.short },
	actions = { { text = "Rebirth", variant = "success", disabled = not ready, onActivated = go } },
	premium = { text = "Skip Rebirth", price = skip.Price, caption = "REBIRTH NOW", variant = "rainbow",
		onActivated = function() Common.prompt("SkipRebirth") end },
}
return Common.Frame(props, {
	title = "Rebirth", icon = HudIcons.get("rebirth"), headerVariant = "pink", size = size,
	line = Rebirth.Line,                            -- "Rebirth resets Strength and Level, not wins!"
	footer = e(K.ActionBar, bar),
}, {
	Compare = e(K.ComparePills, {
		width = width,
		before = { title = if rebirths == 0 then "Now" else `Rebirth {rebirths}` },
		after = { title = `Rebirth {rebirths + 1}` },
		rows = rows,                                -- one coloured pill pair per stat that improves
		ready = ready and not busy, tierKey = rebirths, wave = true,
	}),
})
```

![The rebuilt Rebirth window](img/rebirth-compare.jpg)

One warning line, column titles, a pill pair per stat (each in its own colour), the requirement bar
directly above the actions, and the free and premium actions side by side at the same size (1.5-1.7).

## Shop

### First draft

```lua
local function shopCard(p)
	return e("Frame", { ... }, {
		Card = e(Kit.ItemCard, { name = p.name, sub = p.sub, image = p.image, rarity = p.rarity, ... }),
		Buy = e(Kit.Button, { text = "Coming soon", variant = "premium", size = "sm", disabled = true, ... }),
	})
end
...
items = {
	para("The Robux shop is coming soon! Nothing is for sale yet: these are the packs and passes it will have.", w - 40, 1, 28),
	section("Strength packs", w - 40, 2),
	row(packs, Vector2.new(w - 40, 316), 3),
	section("Game passes", w - 40, 4),
	row(passes, Vector2.new(w - 40, 316), 5, 14),
},
```

What was wrong:
- A row of grey "Coming soon" buttons (1.7). If nothing can be bought, show no buy button: a "SOON" tag
  on the card is enough.
- Cards wore rarity colours for items that have no rarity (1.9).
- No hero for the limited item (1.11).

The rebuilt Shop is M2 (Featured + grid): a centred section label, one `FeaturedCard` for the limited
item, then shop-layout `ItemCard`s whose whole card is the buy button, with `soon = true` where an item
isn't on sale yet.

## Pets

### First draft

```lua
items = {
	para(`Pets follow you and speed up your arms. Up to {slots} can be out: tap a pet to put it out, tap one that's out to bring it back.`, w - 40, 1, 26),
	section("Out", w - 40, 2),
	row(slotTiles, ...),
	e(Kit.Button, { text = "Equip Best", variant = "cta", disabled = auto or owned == 0,
		caption = if auto and owned > 0 then { text = "YOUR BEST ARE OUT" } else nil, ... }),
	section("Your pets", w - 40, 5),
	row(pets, ...),          -- tap a pet: put one out, or, when it can't go out, bring one back
	section("Crates", w - 40, 7),
	row(crates, ...),
	e(Kit.Button, { text = "Take me to the crates", variant = "success", ... }),
},
-- and the header: plain text
Slots = e(Kit.StrokedText, { Text = `{out}/{slots} out`, TextSize = 30, ... }),
```

What was wrong:
- Status in the body ("Up to 3 can be out…") and as loose header text ("×2.1 speed 3/3 out") (1.2).
- The cap was hidden until you hit it: "All 3 slots are full" only appeared in a red toast after a
  failed tap (1.3).
- A cell tap acted, with hidden rules ("tap to put one out, or, when it can't go out, bring one back")
  (1.10).
- Buttons between sections in the scroll (Equip Best between "Out" and "Your pets"; "Take me to the
  crates" at the end) (1.12), and a navigation button competing with the action (1.6).

### Rebuilt

```lua
return Common.Frame(props, {
	title = "Inventory", headerVariant = "cyan", size = size,
	line = if storageFull then "Pet storage full!" else nil,
	chips = {
		{ icon = HudIcons.get("paw"), text = `{#out}/{slots}`, warn = full, tooltip = "Pets out",
			onPlus = buySlots, plusTag = { price = slotsItem.Price } },
		{ icon = HudIcons.get("bag"), text = `{total}/{capacity}`, warn = storageFull, tooltip = "Pet storage",
			onPlus = buyStorage },
	},
}, {
	Layout = e(K.MasterDetail, {
		master = e(K.ScrollGrid, { items = cells, cell = cell,   -- select-only ItemCells
			empty = { icon = HudIcons.get("pets"), text = "No pets yet",
				action = { text = "Find crates", onActivated = goToCrates } } }),
		detail = e(K.DetailPanel, {
			title = helper.Name,
			card = e(K.ItemCell, { name = helper.Name, image = art, rarity = helper.Rarity,
				stat = { icon = HudIcons.get("speed"), text = "x1.5" }, checked = sel.out }),
			actions = actions,                                   -- Equip / Unequip this copy
			destructive = { text = "Delete", confirm = "Delete your Epic Drill Drone?", yes = "Delete" },
		}),
		footer = e(K.ActionBar, { actions = {
			{ text = "Equip Best", variant = "success", disabled = bestOut, reason = "BEST ARE OUT" },
			{ text = "Unequip All", variant = "danger", disabled = #out == 0, reason = "NONE OUT" },
		} }),
	}),
})
```

The status is in the header as chips with a `+` (1.2, 1.3); a tap selects and the detail panel holds
the actions (1.10); the bulk actions are a pinned footer (1.12); the empty state has its own action
(1.13).

## An item catalogue: one anatomy per grid

The draft's vehicle catalogue mixed sub-lines in one grid and had one big travel button as its only
action:

```lua
sub = if state == "equipped" then `Driving · +{Format.short(info.Mult)}/hit` else `+{Format.short(info.Mult)}/hit{scoop}`,
...
Go = e(Kit.Button, { text = "Take me to the Yard", variant = "success", width = 420, onActivated = goYard }),
```

"Driving · +1/hit" sat next to "+1.5/hit · 23 rocks" (1.8). The rebuilt catalogue shows one stat per
cell (Strength per hit), the price or a source tag in the bottom-right slot (1.16), and a detail panel
whose action is "Equip" for owned items.
