# StudKit textures

`tools/textures.py` (Pillow + numpy) generates these, and they are uploaded to Roblox with the Studio
MCP `upload_image` tool. The ids are recorded in `src/StudKit/Core/Assets.luau`. Textures are white
or black on transparent, so they work on any fill. Set their strength with `ImageTransparency` and
tint them with `ImageColor3`.

| file | Assets key | id | use |
|---|---|---|---|
| stud_toy.png | `studToy` | rbxassetid://100557137512008 | Toy stud tile: square stud, dark L bottom-left, light top-right (tile 24 / body 28) |
| stud_glass.png | `studGlass` | rbxassetid://102585791720333 | Glass stud tile: rounded-square bevel ring (tile 20 / cards 43) |
| stripes.png | `stripes` | rbxassetid://110027195851104 | tileable 2-tone diagonal stripes (63 deg): rarity cards, progress fill |
| sunburst.png | `sunburst` | rbxassetid://135634294132007 | 16 soft rays behind item art |
| sheen.png | `sheen` | rbxassetid://81091114717011 | diagonal sheen bands (Surface draws its sheen with a UIGradient; kept as an asset) |
| gloss.png | `gloss` | rbxassetid://112484705697657 | soft top gloss highlight |
| sparkle.png | `sparkle` | rbxassetid://78369286780807 | 4-point twinkle star, dark outline |
| glow.png | `glow` | rbxassetid://119294090468044 | soft radial glow |
| galaxy.png | `galaxy` | rbxassetid://114171053941290 | nebula + stars for the animated galaxy background |
| stars.png | `stars` | rbxassetid://118886505656801 | tileable star field |
| robux.png | `robuxKit` | rbxassetid://94909574830237 | the kit's placeholder Robux hexagon (white, navy outline) |
| coin.png | `coin` | rbxassetid://101199909062732 | gold coin |
| check.png | `check` | rbxassetid://80218423006307 | green check (owned / claimed) |
| lock.png | `lock` | rbxassetid://74398019377304 | padlock (locked) |
| gift.png | `gift` | rbxassetid://106589792890297 | gift box |
| star.png | `star` | rbxassetid://101417766913161 | gold star |
| trophy.png | `trophy` | rbxassetid://116187254128138 | gold trophy |
| plus.png | `plus` | rbxassetid://115112643548574 | white plus |
| chevron_fill.png | `chevronFill` | rbxassetid://81300701761293 | Primitives/Chevron's shape, white (its UIGradient colours it); `tools/arrows/make_arrows.py` |
| chevron_outline.png | `chevronOutline` | rbxassetid://70685590332223 | the Chevron grown by its 4 px outline, white (tinted navy under the fill) |
| grain.png | `grain` | rbxassetid://114720970249836 | Worn's texture in place of studs: tileable matte wear (mottle, speckle, faint scratches), black and white on transparent; tile 128, transparency ~0.8, `color` tints it (rust) |
| rivet_frame.png | `rivetFrame` | rbxassetid://90326774517356 | a 9-slice trim for `preset.frame`: four domed rivets and an inset groove, transparent centre; 128 px, slice `{ 40, 40, 88, 88 }` |

`robux` is Roblox's official Robux icon, `rbxasset://textures/ui/common/robux@3x.png`: it ships with
the Roblox client (CoreGui draws its prices with it), so no upload is needed and it never goes out of
date. It is white, so `ImageColor3` tints it (lime premium tags). In text, `utf8.char(0xE002)` is the
same icon as a private-use glyph that Roblox's fonts render inline (it falls back from Montserrat too).

`hex` = rbxassetid://1215692026 is not generated here: it is the image behind the free Creator Store
decal 1215692028 ("Hexagon [Gradient]" by ShireStorage), a white rounded flat-top hexagon with a soft
shade. `Components/HexMap` tints it in three layers (outline, rim, gradient fill).

`studFree` = rbxassetid://6348166067 is a known free stud texture. It is kept as a fallback, but it
is a soft, large stud and doesn't match either preset as well as the kit's own tiles.

The glyphs are placeholders a game will usually replace with its own icon art. Game 4 icons have
navy (`#0D1032`) outlines, and the generated glyphs follow that.

## Icon set (`Core/Icons`)

`assets/icons/` holds a full-colour cartoon icon set for any game's HUD, windows and cards: chunky
toy-like shapes, a thick navy outline, cel shading, transparent 512 x 512 PNGs with a 6% margin
(`preview/` has 128 px copies). `contact_sheet.png` shows every icon at 128 and 48 px on dark and
light backgrounds. The ids are in `src/StudKit/Core/Icons.luau` (key -> `rbxassetid://...`); pass
one to any image slot, e.g. `e(Icon, { image = Icons.coin, size = 64 })` or
`e(HudButton, { icon = Icons.shop, ... })`. Unlike the flat glyphs above, these are full colour,
so leave `ImageColor3` white; tinting multiplies, so black still gives the undiscovered silhouette.

How they were made (`tools/icons/`, Python with Pillow + numpy + scipy; the generator uses only
the standard library):

1. `gen_icons.py prompts.json RAWDIR` renders 4 candidates per icon with ComfyUI (Flux 2 Klein 9B,
   the API-format workflow in `workflow_flux2.json`; only the prompt, seed, batch size and file
   prefix change). Every prompt uses the same template (`prompts.json` `template`) so the set stays
   consistent; each icon adds a subject and details. It leases the GPU through a HallPass
   coordinator (acquire, heartbeat, release) and runs one job at a time; its URL comes from the
   `HALLPASS` environment variable or `~/.hallpass/url.txt` on your own machine. The recorded `seed` + `pick` reproduce the
   kept candidate (`RAWDIR/<name>/a1_<pick>.png`).
2. `process_icons.py review RAWDIR sheet.png name ...` puts the 4 candidates side by side with
   their 64 px cut-outs, to pick by eye.
3. `process_icons.py final prompts.json RAWDIR assets/icons --sheet assets/icons/contact_sheet.png`
   cuts out the picks: flood-fills the white background from the border (the thick outline stops
   it), clears enclosed white pockets when `holes` is true (handles, shackles, a key's bow),
   solves the alpha and un-mixes the white in a 3 px edge band (no halo), trims, pads and resizes.
   No stroke is added: the outline is the model's.
4. Upload the PNGs with the Studio MCP `upload_image` (serve the folder with
   `python -m http.server --bind 127.0.0.1 <port>`) and paste the ids into `Core/Icons.luau`.

| key | file | id | art |
|---|---|---|---|
| `shop` | shop.png | 116096123427415 | a chunky shopping basket |
| `rebirth` | rebirth.png | 114109625650185 | two thick curved arrows chasing each other in a circle |
| `pets` | pets.png | 100534714962806 | a big paw print |
| `trophy` | trophy.png | 140424116782953 | a golden trophy cup |
| `coin` | coin.png | 87175307004458 | a single gold coin |
| `gem` | gem.png | 85182684555940 | a faceted gemstone |
| `gift` | gift.png | 71146010409537 | a wrapped gift box |
| `star` | star.png | 119982435389674 | a five-pointed star |
| `lock` | lock.png | 105916781899015 | a closed padlock |
| `unlock` | unlock.png | 71751953948012 | an open padlock |
| `check` | check.png | 95817545041912 | a check mark |
| `daily` | daily.png | 114084757072810 | a daily rewards calendar |
| `spin` | spin.png | 92073728349708 | a prize spin wheel |
| `trails` | trails.png | 115426607961570 | a sparkling magic trail |
| `worlds` | worlds.png | 128622162260612 | a cartoon planet Earth globe |
| `titles` | titles.png | 108870933585724 | a royal crown |
| `inventory` | inventory.png | 96002420309861 | a backpack |
| `settings` | settings.png | 128965139953869 | a gear cog |
| `music` | music.png | 120772211549706 | a music note |
| `sfx` | sfx.png | 71909505813978 | a loudspeaker |
| `plus` | plus.png | 98727418910309 | a plus sign |
| `timer` | timer.png | 111539709116616 | an alarm clock |
| `boost` | boost.png | 78507653595236 | a lightning bolt |
| `potion` | potion.png | 73950217228653 | a potion bottle |
| `chest` | chest.png | 72340199132504 | a treasure chest |
| `mail` | mail.png | 124333278297216 | a mailbox |
| `achievements` | achievements.png | 106034067132725 | a medal |
| `leaderboard` | leaderboard.png | 77778349507047 | a winners podium |
| `friends` | friends.png | 107036496345229 | two friendly round cartoon heads side by side |
| `quests` | quests.png | 81990819379556 | a parchment scroll |
| `codes` | codes.png | 135318169665766 | a ticket |
| `vip` | vip.png | 131716929088316 | a VIP crown with a big gem |
| `x2` | x2.png | 104876036697189 | a multiplier badge that is the bold stylised characters x2 |
| `magnet` | magnet.png | 136718353492342 | a horseshoe magnet |
| `rocket` | rocket.png | 90767961320136 | a rocket |
| `compass` | compass.png | 124232198213673 | a compass |
| `skillTree` | skill_tree.png | 137607400828899 | a skill tree |
| `workshop` | workshop.png | 72532695093994 | a hammer crossed with a wrench |
| `map` | map.png | 86119601053268 | a folded treasure map |
| `heart` | heart.png | 95800394356667 | a heart |
| `fire` | fire.png | 88767107725959 | a flame |
| `snowflake` | snowflake.png | 139564916685870 | a snowflake |
| `egg` | egg.png | 125270639955107 | a pet egg |
| `key` | key.png | 131230161359054 | a key |
| `shield` | shield.png | 127575838032561 | a shield |
