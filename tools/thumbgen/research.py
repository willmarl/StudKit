"""Niche research for a game's page art: what the most-played games in its genre put on their
thumbnails (or icons), against the least-played ones, before any brief is written.

usage:
  python research.py --genres                       # list Roblox genres / subgenres and game counts
  python research.py OUTDIR [--genre G] [--q WORDS]... [--kind thumbnail|icon]
                     [--top 24] [--bottom 12] [--no-images]

Each --q is one search: every word must match a game's genre, subgenre or name as a whole word
(singular or plural), e.g. --q "car" --q "destruction". --genre is an exact genre or subgenre
from --genres (it narrows every --q; alone it is one search). Use 2-3 searches for the game's
subgenre and hook; if fewer than ~10 games come back, broaden (a parent genre, a commoner word).

What it writes to OUTDIR:
  top/NN_<game>.png       the most-played games' current first image, best first
  bottom/NN_<game>.png    the least-played games of the same searches (still 1M+ visits), for contrast
  top_sheet.png, bottom_sheet.png   contact sheets in the same order (needs ffmpeg on PATH)
  references.md           each game with its players, visits and like ratio, plus the checklist to
                          count the differences with and a findings section to fill in
  raw.json                the API answers, so the study never depends on the API staying up

Data: Intelfy's free public API (intelfy.co, a NAAG Studio project; docs:
https://github.com/Intelfy-Co/virality-skills/blob/main/API.md). No key, no sign-in, 30 requests
a minute per address; a study uses ~5-10. Only the search words are sent. It is free today with
no promise it stays so: if it goes away, the saved studies and the findings in prompts/*.md
still stand.

The images belong to their creators. Learn patterns from them only: never pass them to
gen_images.py as a reference, never copy their characters, logos or compositions.
Only the standard library is used.
"""
import argparse, json, os, re, shutil, subprocess, sys, time, urllib.error, urllib.parse, urllib.request

API = "https://intelfy.co/api/public"
UA = "thumbgen-research/1.0 (python urllib)"
PAUSE = 2.1  # seconds between API calls: stays under 30 a minute


def get_json(path, params=None):
    url = f"{API}{path}" + ("?" + urllib.parse.urlencode(params) if params else "")
    for attempt in range(4):
        try:
            with urllib.request.urlopen(urllib.request.Request(url, headers={"User-Agent": UA}), timeout=60) as r:
                data = json.load(r)
            time.sleep(PAUSE)
            return data
        except urllib.error.HTTPError as e:
            if e.code == 429 and attempt < 3:
                wait = int(e.headers.get("Retry-After") or 20)
                print(f"  rate limited: waiting {wait} s")
                time.sleep(wait + 1)
                continue
            raise SystemExit(f"API error {e.code} for {path}: {e.read()[:200]!r}")
        except urllib.error.URLError as e:
            raise SystemExit(f"API unreachable ({e.reason}). Use the findings in prompts/*.md instead.")


def list_genres():
    rows = get_json("/roblox/genres")["genres"]
    width = max(len(r["genre"]) for r in rows)
    for r in rows:
        print(f"{r['genre']:<{width}}  {r['subgenre'] or '(no subgenre)':<28} {r['games']:>6} games")
    print("\nPass a subgenre (or a genre) as --genre, exactly as written.")


def search(q, genre, kind, order, limit):
    params = {"kind": kind, "order": order, "limit": max(1, min(limit, 100))}
    if q:
        params["q"] = q
    if genre:
        params["genre"] = genre
    return get_json("/roblox/thumbnails", params)


def slug(name):
    s = re.sub(r"[^A-Za-z0-9]+", "-", name).strip("-")
    return (s or "game")[:40]


def download(url, path):
    url = url.replace("/Webp/", "/Png/")
    try:
        with urllib.request.urlopen(urllib.request.Request(url, headers={"User-Agent": UA}), timeout=60) as r:
            data = r.read()
    except (urllib.error.URLError, OSError) as e:
        print(f"  could not download {os.path.basename(path)}: {e}")
        return False
    with open(path, "wb") as f:
        f.write(data)
    return True


def contact_sheet(files, out, kind):
    if not shutil.which("ffmpeg") or len(files) < 2:
        return False
    cols = 6 if kind == "icon" else 4
    rows = -(-len(files) // cols)
    w = 256 if kind == "icon" else 384
    args = ["ffmpeg", "-v", "error", "-y"]
    for f in files:
        args += ["-i", f]
    pad = cols * rows - len(files)  # fill the last row with blanks so tile gets a full grid
    h = w if kind == "icon" else w * 9 // 16
    # every cell the same size (a few thumbnails are a pixel or two off 16:9, which concat refuses)
    scaled = "".join(f"[{i}:v]scale={w}:{h}:force_original_aspect_ratio=decrease,pad={w}:{h}:(ow-iw)/2:(oh-ih)/2:white,"
                     f"setsar=1,format=rgb24[s{i}];" for i in range(len(files)))
    blanks = "".join(f"color=white:s={w}x{h}:d=1,format=rgb24[b{i}];" for i in range(pad))
    joined = "".join(f"[s{i}]" for i in range(len(files))) + "".join(f"[b{i}]" for i in range(pad))
    graph = f"{scaled}{blanks}{joined}concat=n={len(files) + pad}:v=1:a=0,tile={cols}x{rows}:padding=4:color=white[o]"
    r = subprocess.run(args + ["-filter_complex", graph, "-map", "[o]", "-frames:v", "1", out],
                       check=False, capture_output=True, text=True)
    if r.returncode != 0:
        print(f"  contact sheet failed: {(r.stderr.strip().splitlines() or ['?'])[-1]}")
    return r.returncode == 0


def merged(answers, n, biggest_first):
    """One image per game across every search, ranked by the players seen while it was live."""
    games = {}
    for a in answers:
        for img in a.get("images", []):
            uid = img["game"]["universeId"]
            if uid not in games or img.get("peakPlayers", 0) > games[uid].get("peakPlayers", 0):
                games[uid] = img
    ranked = sorted(games.values(), key=lambda i: i.get("peakPlayers", 0), reverse=biggest_first)
    return ranked[:n]


def fmt(n):
    if n is None:
        return "?"
    for unit, size in (("B", 1e9), ("M", 1e6), ("K", 1e3)):
        if n >= size:
            return f"{n / size:.1f}{unit}".replace(".0", "")
    return str(n)


CHECKLIST = """## Count the differences (top vs bottom)

Look at both sheets and count, for each group (e.g. "9 of 12"):

- a posed, lit 3D render vs a raw gameplay screenshot
- how many main subjects; one clear focal point or several competing ones
- the camera: first person, a low hero angle, a close-up, a wide shot
- text: none, a word or two, a headline; does any write the genre word (TYCOON, SIMULATOR, OBBY)?
- faces and expressions; a villain, monster or boss
- background: plain or busy; brightness; the main colours
- what the main subject is: the character, the vehicle, the payoff moment, a reward

## Findings

(Fill in: the counts above, then which ones the briefs will follow. Where this niche disagrees
with the general rules in tools/thumbgen/prompts/*.md, follow the niche.)
"""


def write_references(out, args, top, bottom, totals):
    lines = [f"# Thumbnail research: {args.genre or ''} {' / '.join(args.q or [])}".rstrip(),
             "",
             f"- Kind: {args.kind}. Searches: "
             + ", ".join(f"`{q or '(genre only)'}` ({t} games)" for q, t in totals)
             + (f", all within genre `{args.genre}`" if args.genre else ""),
             f"- Made {time.strftime('%Y-%m-%d')} from Intelfy's public API (players read weekly; a ballpark).",
             "- The images belong to their creators: learn patterns, never use them as references or copy them.",
             ""]
    for title, group, folder in (("Top (most played first)", top, "top"), ("Bottom (least played first)", bottom, "bottom")):
        lines += [f"## {title}", "", "| # | game | genre | peak players | visits | like ratio | file |", "|---|---|---|---|---|---|---|"]
        for i, img in enumerate(group, 1):
            g = img["game"]
            name = g["name"].replace("|", "/")
            ratio = f"{g['likeRatio']:.0%}" if g.get("likeRatio") is not None else "?"
            lines.append(f"| {i} | [{name}]({g['url']}) | {g.get('genre') or '?'} | {fmt(img.get('peakPlayers'))} | "
                         f"{fmt(g.get('visits'))} | {ratio} | `{folder}/{img.get('_file', '-')}` |")
        lines.append("")
    lines.append(CHECKLIST)
    with open(os.path.join(out, "references.md"), "w", encoding="utf-8") as f:
        f.write("\n".join(lines))


def main():
    p = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    p.add_argument("out", nargs="?")
    p.add_argument("--genres", action="store_true", help="list genres and exit")
    p.add_argument("--genre", default="")
    p.add_argument("--q", action="append", help="one search (repeat for more)")
    p.add_argument("--kind", default="thumbnail", choices=("thumbnail", "icon"))
    p.add_argument("--top", type=int, default=24)
    p.add_argument("--bottom", type=int, default=12)
    p.add_argument("--no-images", action="store_true", help="write references.md and raw.json only")
    args = p.parse_args()

    if args.genres:
        return list_genres()
    if not args.out or not (args.q or args.genre):
        p.error("give OUTDIR and at least one --q or a --genre (or use --genres)")

    os.makedirs(args.out, exist_ok=True)
    searches = args.q or [""]
    raw, tops, bottoms, totals = {"searches": []}, [], [], []
    for q in searches:
        print(f"searching {q or args.genre!r} ...")
        t = search(q, args.genre, args.kind, "desc", args.top)
        b = search(q, args.genre, args.kind, "asc", args.bottom) if args.bottom > 0 else {"images": []}
        tops.append(t)
        bottoms.append(b)
        totals.append((q, t.get("total", 0)))
        raw["searches"].append({"q": q, "genre": args.genre, "kind": args.kind, "top": t, "bottom": b})
    with open(os.path.join(args.out, "raw.json"), "w", encoding="utf-8") as f:
        json.dump(raw, f, indent=1)

    top = merged(tops, args.top, True)
    seen = {i["game"]["universeId"] for i in top}
    bottom = [i for i in merged(bottoms, args.bottom + len(seen), False) if i["game"]["universeId"] not in seen][:args.bottom]
    found = len({i["game"]["universeId"] for a in tops for i in a.get("images", [])})
    if found < 10:
        print(f"only {found} games matched: broaden the search (the subgenre, a parent genre, a commoner word)")

    sheets = []
    if not args.no_images:
        for folder, group in (("top", top), ("bottom", bottom)):
            d = os.path.join(args.out, folder)
            os.makedirs(d, exist_ok=True)
            files = []
            for i, img in enumerate(group, 1):
                name = f"{i:02d}_{slug(img['game']['name'])}.png"
                path = os.path.join(d, name)
                if os.path.isfile(path) or download(img["url"], path):
                    img["_file"] = name
                    files.append(path)
            sheet = os.path.join(args.out, f"{folder}_sheet.png")
            if contact_sheet(files, sheet, args.kind):
                sheets.append(sheet)
    write_references(args.out, args, top, bottom, totals)
    print(f"{len(top)} top and {len(bottom)} bottom games -> {os.path.join(args.out, 'references.md')}")
    for s in sheets:
        print(f"sheet: {s}")
    if not args.no_images and not sheets:
        print("(no contact sheets: ffmpeg is missing or failed, or there were too few images)")


if __name__ == "__main__":
    sys.exit(main())
