# thumbgen: Roblox thumbnails and icons

A small do-it-yourself replacement for paid thumbnail generators. Those services send a model
your prompt wrapped in a template, plus your own reference images tagged with a role (checked
on ForgeGUI output: its images come from Google's Gemini models, and each one lists only the
caller's references as inputs). This folder is that template layer, and `gen_images.py` sends it
to any image model on [Atlas Cloud](https://www.atlascloud.ai/models) with one API key.

| File | What it is |
|---|---|
| `research.py` | Niche research: the most- and least-played games' thumbnails (or icons) in a genre, contact sheets, a references list, a checklist to count the differences |
| `prompts/thumbnail.md` | The 16:9 template, its defaults, and the rules behind it (front-page simulator study, checked against a 7,882-game study) |
| `prompts/icon.md` | The 1:1 game icon template |
| `gen_images.py` | Fills a template per job item, uploads references, generates N takes, downloads them, logs every seed, makes a contact sheet |
| `example_job.json` | A job to copy: a hero shot, a before → after, an icon |

## Setup
1. Get an Atlas Cloud API key (dashboard → API keys).
2. Save it as one line in `%USERPROFILE%\.atlascloud\api-key.txt` (or set `ATLASCLOUD_API_KEY`).
   Never commit it.
3. Python 3 (standard library only); ffmpeg on PATH for contact sheets (optional).

## Research (do this before writing the job)
```
python -I tools/thumbgen/research.py --genres                     # genres + subgenres, game counts
python -I tools/thumbgen/research.py art/research --genre Tycoon --q factory --q mine
python -I tools/thumbgen/research.py art/research-icons --genre Tycoon --q factory --kind icon
```
Each `--q` is one search (every word must match a game's genre, subgenre or name); `--genre`
narrows them to an exact subgenre from `--genres`. It writes `top_sheet.png` and
`bottom_sheet.png` (24 most-played vs 12 least-played, change with `--top` / `--bottom`), the
single images, `references.md` (players, visits, like ratio, then a checklist) and `raw.json`.
Fewer than ~10 games found: broaden the search.

Compare the two sheets, fill in the Findings at the bottom of `references.md` with counts
("9 of the top 12 have no text"), and write the job's briefs from them; where the niche
disagrees with `prompts/*.md`, the niche wins. The images are other creators' work: **never put
them in `refs`**, never copy their characters, logos or compositions. Keep the research folder
in the game's repo (`art/research/`) next to the job, so the briefs can be traced back.

The data comes from Intelfy's free public API (a NAAG Studio project): no key, no sign-in,
30 requests a minute (a study uses 5-10), refreshed weekly. It is free with no promise it stays
free; if it goes, the saved studies and the rules in `prompts/` still stand. Only the search
words are sent.

## Use
```
python tools/thumbgen/gen_images.py my_job.json out/ --dry-run   # see the prompts, no cost
python tools/thumbgen/gen_images.py my_job.json out/             # 4 takes per item
python tools/thumbgen/gen_images.py my_job.json out/ hero --attempt 2   # 4 new takes of one item
```
A job item: `name`, `type` (`thumbnail` | `icon`), `subject` (required), optional `scene`,
`extras`, `text` (one short feature line, or none), `view` / `background` (icons), `refs`
(`[{"path": "...", "role": "subject" | "style" | "composition"}]`, relative to the job file),
`count`, `seed`, `model`, `resolution` (`1k` | `2k` | `4k`).

**A `style` reference can leak its layout:** in the first test (2026-11-24, `nb2`, the old hero
thumbnail as `style`) one of two takes copied the reference's composition almost exactly. Make
2-4 takes and pick; say the new composition plainly in `subject`.

**References matter most.** For a real game, give a screenshot or render of your actual vehicle,
character or tool as a `subject` reference and, once you have a thumbnail you like, use it as a
`style` reference for the rest, so the set looks like one family (and honestly shows the game).

## Models
Presets choose text-to-image without references and the edit model with them: `nb2` (Gemini 3.1
Flash Image, fast and cheap, the default), `nb2-lite` (cheapest drafts), `nbpro` (Gemini 3 Pro
Image: best at text and at keeping a reference's design). Any other Atlas Cloud image model works
by its full id. Prices change: check the model's page.

## After generating
Pick from the contact sheet, keep the winner's seed (in `gen_log.jsonl`) so it can be remade,
then crop and scale with ffmpeg (16:9 → 1920x1080 for the game page; icons 512x512) and upload
through Open Cloud.
