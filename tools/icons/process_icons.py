"""Turn generated icon candidates into clean transparent PNGs (Pillow + numpy + scipy).

usage (Python 3.11+):
  python -E -P process_icons.py review RAWDIR SHEET.png name[:attempt] ...
      candidate sheet: per icon the 4 raw candidates + their cut-outs at 64 px on dark and light
  python -E -P process_icons.py final PROMPTS.json RAWDIR OUTDIR [--sheet CONTACT.png]
      for each icon with a "pick" ("a1_2" = attempt 1, batch index 2) writes
      OUTDIR/<snake_name>.png (512 x 512) and OUTDIR/preview/<snake_name>.png (128 x 128),
      plus a contact sheet on dark and light backgrounds.

Why -E -P and not -I: -I is -E -P -s, and -s also hides the user site-packages, which is where a
plain `pip install --user pillow numpy scipy` puts them, so under -I the imports fail. -E (ignore
PYTHON* variables) and -P (don't put the script's or the current folder on sys.path) keep what -I
guards against here: a stray .py in the current folder can't shadow an import. Its only inputs
are PNGs and a prompts file you made, read as data.

Background removal: the background colour is the median of the border; pixels close to it are
flood-filled from the image border (the thick dark outline stops the fill). Icons with "holes": true
also clear enclosed pure-background pockets (a key's bow, a padlock shackle). Inside a 3 px band
around the edge the alpha is solved from the pixel, the background colour and the nearest solid
colour inside the outline, and the colour is un-mixed from the background, so there is no white
halo. No stroke is added: the outline is the one the model drew. Then trim, pad to a square with a
6% margin and resize (premultiplied) to 512 px.
"""
import json, os, re, sys
import numpy as np
from PIL import Image, ImageDraw, ImageFont
from scipy import ndimage

T_FLOOD = 48      # max channel difference from the background that the flood fill passes through
T_HOLE = 10       # enclosed pockets must be this close to the background colour ...
HOLE_MIN = 600    # ... and at least this many pixels (1024 px source)
SPECK_MIN = 150   # drop opaque islands smaller than this (stray dots)
BAND = 3          # anti-aliasing band, px either side of the edge
MARGIN = 0.06     # transparent margin on each side of the final square
SIZE, PREVIEW = 512, 128


def snake(name):
    return re.sub(r"(?<=[a-z0-9])([A-Z])", r"_\1", name).lower()


def cutout(img, holes=False):
    rgb = np.asarray(img.convert("RGB")).astype(np.float32)
    h, w, _ = rgb.shape
    border = np.concatenate([rgb[:4].reshape(-1, 3), rgb[-4:].reshape(-1, 3),
                             rgb[:, :4].reshape(-1, 3), rgb[:, -4:].reshape(-1, 3)])
    bgc = np.median(border, axis=0)
    dist = np.abs(rgb - bgc).max(axis=2)

    near = dist <= T_FLOOD
    lab, n = ndimage.label(near)
    edge_labels = np.unique(np.concatenate([lab[0], lab[-1], lab[:, 0], lab[:, -1]]))
    bg = np.isin(lab, edge_labels[edge_labels > 0])
    if holes:
        pocket = dist <= T_HOLE
        plab, pn = ndimage.label(pocket & ~bg)
        if pn:
            sizes = ndimage.sum(np.ones_like(dist), plab, index=np.arange(1, pn + 1))
            keep = np.arange(1, pn + 1)[sizes >= HOLE_MIN]
            grow = np.isin(plab, keep)
            # let the pocket take its own soft rim (up to T_FLOOD) like the outer background
            grow = ndimage.binary_dilation(grow, iterations=2) & near | grow
            bg |= grow
    subject = ~bg
    # drop specks
    slab, sn = ndimage.label(subject)
    if sn > 1:
        sizes = ndimage.sum(np.ones_like(dist), slab, index=np.arange(1, sn + 1))
        small = np.arange(1, sn + 1)[sizes < SPECK_MIN]
        subject &= ~np.isin(slab, small)
        bg = ~subject

    d_out = ndimage.distance_transform_edt(bg)
    d_in = ndimage.distance_transform_edt(subject)
    band = (bg & (d_out <= BAND)) | (subject & (d_in <= BAND))
    core = subject & (d_in > BAND)
    if not core.any():
        core = subject
    # nearest solid colour inside the outline, for every pixel
    _, idx = ndimage.distance_transform_edt(~core, return_indices=True)
    fg = rgb[idx[0], idx[1]]

    alpha = subject.astype(np.float32)
    fb = fg - bgc
    pb = rgb - bgc
    denom = (fb * fb).sum(axis=2)
    solved = np.clip((pb * fb).sum(axis=2) / np.maximum(denom, 1.0), 0.0, 1.0)
    ok = band & (denom >= 60.0 ** 2)
    alpha[ok] = solved[ok]
    # band pixels next to a light fill (no outline there): keep the hard cut
    color = rgb.copy()
    a3 = np.maximum(alpha, 1e-3)[..., None]
    unmixed = np.clip((rgb - (1.0 - alpha[..., None]) * bgc) / a3, 0, 255)
    strong = band & (alpha >= 0.5)
    weak = band & (alpha < 0.5)
    color[strong] = unmixed[strong]
    color[weak] = fg[weak]
    alpha[alpha < 0.02] = 0.0
    out = np.dstack([color, alpha * 255.0]).round().clip(0, 255).astype(np.uint8)
    return Image.fromarray(out, "RGBA")


def square(rgba, size=SIZE, margin=MARGIN):
    a = np.asarray(rgba)[..., 3]
    ys, xs = np.nonzero(a > 4)
    box = (xs.min(), ys.min(), xs.max() + 1, ys.max() + 1)
    crop = rgba.crop(box)
    side = int(round(max(crop.size) / (1 - 2 * margin)))
    canvas = Image.new("RGBA", (side, side), (0, 0, 0, 0))
    canvas.paste(crop, ((side - crop.size[0]) // 2, (side - crop.size[1]) // 2))
    return resize(canvas, size)


def resize(rgba, size):
    return rgba.convert("RGBa").resize((size, size), Image.LANCZOS).convert("RGBA")


def font(px):
    try:
        return ImageFont.load_default(size=px)
    except TypeError:
        return ImageFont.load_default()


DARK, LIGHT = (32, 35, 52), (236, 238, 242)


def on(bgcol, rgba):
    base = Image.new("RGBA", rgba.size, bgcol + (255,))
    base.alpha_composite(rgba)
    return base.convert("RGB")


def review(rawdir, sheet, items):
    cell, small = 256, 64
    rows = []
    f = font(18)
    for item in items:
        name, _, att = item.partition(":")
        att = att or "1"
        row = Image.new("RGB", (4 * cell + 2 * small + 24, cell + 24), (255, 255, 255))
        dr = ImageDraw.Draw(row)
        dr.text((6, 2), f"{name}  a{att}", fill=(200, 0, 0), font=f)
        for k in range(4):
            p = os.path.join(rawdir, name, f"a{att}_{k}.png")
            if not os.path.exists(p):
                continue
            im = Image.open(p)
            row.paste(im.convert("RGB").resize((cell, cell), Image.LANCZOS), (k * cell, 24))
            dr.text((k * cell + 6, 26), str(k), fill=(0, 0, 0), font=f)
            ic = square(cutout(im, holes=True), small)
            x, y = 4 * cell + 8 + (k % 2) * small, 24 + (k // 2) * small
            row.paste(on(DARK, ic), (x, y))
            row.paste(on(LIGHT, ic), (x, y + 2 * small))
        rows.append(row)
    out = Image.new("RGB", (rows[0].size[0], sum(r.size[1] for r in rows)), (255, 255, 255))
    y = 0
    for r in rows:
        out.paste(r, (0, y)); y += r.size[1]
    out.save(sheet)


def contact(icons, path, cols=8):
    cell, lab = 176, 22
    n = len(icons)
    rows_n = (n + cols - 1) // cols
    panel_h = rows_n * (cell + lab)
    sheet = Image.new("RGB", (cols * cell, 2 * panel_h), DARK)
    ImageDraw.Draw(sheet).rectangle([0, panel_h, cols * cell, 2 * panel_h], fill=LIGHT)
    f = font(14)
    for half, (bgcol, txt) in enumerate(((DARK, (230, 230, 230)), (LIGHT, (30, 30, 40)))):
        dr = ImageDraw.Draw(sheet)
        for i, (name, img) in enumerate(icons):
            cx, cy = (i % cols) * cell, half * panel_h + (i // cols) * (cell + lab)
            big = resize(img, 128)
            tiny = resize(img, 48)
            tile = Image.new("RGBA", (cell, cell), bgcol + (255,))
            tile.alpha_composite(big, (4, 8))
            tile.alpha_composite(tiny, (cell - 50, cell - 52))
            sheet.paste(tile.convert("RGB"), (cx, cy))
            dr.text((cx + 6, cy + cell), name, fill=txt, font=f)
    sheet.save(path)


def final(prompts, rawdir, outdir, sheet=None):
    spec = json.load(open(prompts, encoding="utf-8"))
    os.makedirs(os.path.join(outdir, "preview"), exist_ok=True)
    done = []
    for ic in spec["icons"]:
        pick = ic.get("pick")
        if pick is None:
            continue
        if isinstance(pick, int):
            pick = f"a1_{pick}"
        src = os.path.join(rawdir, ic["name"], f"{pick}.png")
        img = square(cutout(Image.open(src), holes=ic.get("holes", False)))
        fn = snake(ic["name"]) + ".png"
        img.save(os.path.join(outdir, fn), optimize=True)
        resize(img, PREVIEW).save(os.path.join(outdir, "preview", fn), optimize=True)
        done.append((ic["name"], img))
        print("ok", ic["name"], "<-", src)
    if sheet:
        contact(done, sheet)
        print("contact sheet", sheet)


if __name__ == "__main__":
    cmd, *rest = sys.argv[1:]
    if cmd == "review":
        review(rest[0], rest[1], rest[2:])
    elif cmd == "final":
        sheet = None
        if "--sheet" in rest:
            i = rest.index("--sheet"); sheet = rest[i + 1]; rest = rest[:i] + rest[i + 2:]
        final(rest[0], rest[1], rest[2], sheet)
    else:
        sys.exit(__doc__)
