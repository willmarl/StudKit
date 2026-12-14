# Thumbnail template (16:9)

What front-page simulator thumbnails share (a study of 31 screenshots of six front-page games,
2026-11): a polished "Roblox render" look, one huge subject, bright stud world, almost no text.
`gen_images.py` fills the `{placeholders}` from a job item and sends the block below.

## Study the niche first
Before writing briefs, run `research.py` for the game's subgenre and hook (README, "Research")
and count what its top games do that its bottom games don't. **Where the niche disagrees with
the rules below, follow the niche** (e.g. Strategy's top games use big headlines; Survival's
show faces more). The general rules were checked against a larger study: Intelfy (NAAG Studio)
compared the most-played and least-played games inside each genre, 7,882 games and 15,673
images, 2026-12 ([findings](https://github.com/Intelfy-Co/virality-skills/blob/main/skills/roblox-thumbnails/reference/what-works.md)).
These are correlations among games that are all already big, so they are defaults, not laws:
- **A posed, lit render, not a screenshot:** 64% of each genre's top 12 vs 46% of the rest;
  raw gameplay screenshots 14% vs 37%.
- **Two or three main subjects:** 59% vs 44%. Busy, competing thumbnails 11% vs 27%. Fewer
  subjects is not less detail: top images carry more edge detail and more colours.
- **Never the genre word:** 20% of bottom-half tycoons write TYCOON on the cover, 1% of the top
  10%; across genres 12.9% vs 2.0%. "NEW" the same way (2.3% vs 0.8%).
- **Bright:** top images have less near-black (14% of the image vs 18.5%); blue skies and cyans
  show up more.
- **A set, not one image:** top games have 4.6 thumbnails on average, the bottom quarter 3.8;
  23% of the bottom quarter have only one. Make at least 5 so the Home Page test has a field.
- **A shocked face does nothing** (3% vs 2%); a readable face is neutral overall.

## Rules behind it
- **Style:** clean 3D cartoon render, soft ambient light, slight glossy plastic, a thick dark
  sticker-like outline round the main subject. Saturation maxed; shadows light; no dark or muddy
  scenes (a photo-meme is the only exception, as a joke).
- **Composition:** one focal subject filling 50-75% of the frame height, low-to-eye-level 3/4 view
  with a slight wide-angle lens so the near part looms. At most 1-3 things that matter.
- **World:** the bright green studded baseplate under a cyan sky with fat white clouds reads as
  "Roblox" at a glance; or one blurred environment.
- **Promise:** "many of X" fanned round the hero; floating "+1"-style numbers round the edges (never
  on the subject); or a before → after split with a curved arrow and an absurd rainbow number.
- **Text:** none, or one 2-3 word feature line ("EARNS OFFLINE") in chunky white letters with a
  thick black outline across the top. Never the title: Roblox prints it beside the thumbnail.
  Never the genre word (TYCOON, SIMULATOR, OBBY) or "NEW".
- **Faces:** big, exaggerated expressions (avatars, even vehicles) read at thumbnail size.
- **What dies small:** thin parts, HUD text, more than 3 subjects, dark scenes, anything under
  ~1/10 of the frame.
- **Honesty:** Roblox wants promo art to represent the real experience. Show your game's real
  subject (use a screenshot or render of it as a `subject` reference).

## Prompt
```prompt
A Roblox game thumbnail, 16:9, opaque art filling the whole frame edge to edge. Polished glossy 3D cartoon "Roblox render" style: soft ambient light, slightly glossy plastic surfaces, a thick dark sticker-like outline around the main subject so it lifts off the background, fully saturated colours, light shadows, nothing dark or muddy. One huge focal subject filling most of the frame height: {subject}. Camera: a low three-quarter view with a slight wide-angle lens, so the nearest part looms toward the viewer. Setting: {scene}. {extras} Keep it uncluttered: at most three things that matter, all big and readable at a small size. {text_rule} No Roblox logo, no game UI or HUD, no watermark, no borders.
```

## Defaults
- `scene`: a bright green studded baseplate ground under a saturated cyan sky with a few fat white cartoon clouds
- `extras`: (empty)
- `text_rule` with `text` set: One line of huge chunky rounded white letters with a thick black outline across the top, reading exactly: "{text}". No other words or letters anywhere, and never the words TYCOON, SIMULATOR, OBBY or NEW.
- `text_rule` without `text`: No words anywhere in the image; numbers only where described above.
