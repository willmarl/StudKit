"""Redraw StudKit's two code-drawn arrows as SVG (and PNG via headless Chrome).

  Chevron     src/StudKit/Primitives/Chevron.luau   (the big light "becomes" arrow)
  CompareRow  src/StudKit/Components/CompareRow.luau (the green two-bar arrow, Toy "success" slab)

Geometry follows the Luau at its design size (Chevron h = 64; CompareRow h = floor(38 * 0.8) = 30)
and is drawn in design px; SCALE only sets the output pixel size. Colours: Chevron's constants;
the success slab from Color.deriveToy(#7FFD4A) (top/mid/bottom/outline/rim), computed with Lune.

Run:  python make_arrows.py   (writes ./out/*.svg and ./out/*.png)
"""
import math
import os
import pathlib
import subprocess

HERE = pathlib.Path(__file__).parent
OUT = HERE / "out"
CHROME = r"C:\Program Files\Google\Chrome\Application\chrome.exe"


def rounded_poly(pts, r):
    """Closed polygon path with every corner rounded by radius r (quadratic corners)."""
    n = len(pts)
    d = []
    for i in range(n):
        p0, p1, p2 = pts[i - 1], pts[i], pts[(i + 1) % n]
        v1 = (p0[0] - p1[0], p0[1] - p1[1])
        v2 = (p2[0] - p1[0], p2[1] - p1[1])
        l1, l2 = math.hypot(*v1), math.hypot(*v2)
        k = min(r, l1 / 2, l2 / 2)
        a = (p1[0] + v1[0] / l1 * k, p1[1] + v1[1] / l1 * k)
        b = (p1[0] + v2[0] / l2 * k, p1[1] + v2[1] / l2 * k)
        d.append(f"{'M' if i == 0 else 'L'}{a[0]:.2f},{a[1]:.2f} Q{p1[0]:.2f},{p1[1]:.2f} {b[0]:.2f},{b[1]:.2f}")
    return " ".join(d) + " Z"


def chevron(h=64, top="#FFFFFF", bottom="#B9E4FF", outline="#0D1032", stroke=4):
    w = math.floor(h * 1.15)
    head = math.floor(h / 2)
    base = w - head
    shaft_h = math.floor(h * 0.46)
    shaft_y = math.floor((h - shaft_h) / 2)
    shaft_w = base + math.floor(h * 0.12)
    shaft_r = math.floor(shaft_h * 0.22)
    # the head: the right half of a diamond (side h/sqrt2, turned 45 deg) centred on x = base
    head_r = math.floor(h * 0.06) * math.sqrt(2)  # a UICorner on the turned square, measured along the edge
    pad = stroke + 2
    vb = f"{-pad} {-pad} {w + 2 * pad} {h + 2 * pad}"
    # the union of shaft + head, drawn twice: outline (stroke 2x, outside half shows) then fill
    clip = f'<clipPath id="headclip"><rect x="{base}" y="{-pad}" width="{h}" height="{h + 2 * pad}"/></clipPath>'
    head_shape = f'<path clip-path="url(#headclip)" d="{diamond(base, h, head_r)}"/>'
    union = (
        f'<rect x="0" y="{shaft_y}" width="{shaft_w}" height="{shaft_h}" rx="{shaft_r}"/>' + head_shape
    )
    back_bar = f'<rect x="{base - stroke}" y="{-stroke / 2}" width="{stroke + 1}" height="{h + stroke}" rx="{stroke / 2}"/>'
    return f"""<svg xmlns="http://www.w3.org/2000/svg" viewBox="{vb}" width="{w + 2 * pad}" height="{h + 2 * pad}">
  <defs>
    <linearGradient id="fill" gradientUnits="userSpaceOnUse" x1="0" y1="0" x2="0" y2="{h}">
      <stop offset="0" stop-color="{top}"/><stop offset="1" stop-color="{bottom}"/>
    </linearGradient>
    {clip}
  </defs>
  <g fill="{outline}" stroke="{outline}" stroke-width="{stroke * 2}" stroke-linejoin="round">{union}</g>
  <g fill="{outline}">{back_bar}</g>
  <g fill="url(#fill)">{union}</g>
</svg>"""


def diamond(cx, h, r):
    return rounded_poly([(cx, 0), (cx + h / 2, h / 2), (cx, h), (cx - h / 2, h / 2)], r)


def compare_arrow(h=30, top="#E8FF5D", mid="#7FFD4A", bottom="#15EF37", outline="#00400A", rim="#9CFF73",
                  outline_px=2, rim_px=2):
    t = max(8, math.floor(h * 0.3))
    barb = math.floor(h * 0.62)
    width = math.floor(h * 1.25)
    tip = width - math.floor(t * 0.35)
    d = barb * 0.3536
    cy = h / 2

    def bar(x, y, length, rot):
        # a flat Toy slab: rounded pill, vertical top/mid/bottom gradient (turns with the bar),
        # outside outline ring, inner rim ring
        rx = math.floor(t / 2)
        x0, y0 = -length / 2, -t / 2
        return (
            f'<g transform="translate({x:.3f},{cy + y:.3f}) rotate({rot})">'
            f'<rect x="{x0:.3f}" y="{y0}" width="{length:.3f}" height="{t}" rx="{rx}" fill="url(#slab)"/>'
            # rim: an inner ring from outline_px to outline_px + rim_px in
            f'<rect x="{x0 + outline_px + rim_px / 2:.3f}" y="{y0 + outline_px + rim_px / 2}" '
            f'width="{length - 2 * outline_px - rim_px:.3f}" height="{t - 2 * outline_px - rim_px}" '
            f'rx="{max(0, rx - outline_px - rim_px / 2)}" fill="none" stroke="{rim}" stroke-width="{rim_px}"/>'
            # outline: the outermost inner ring
            f'<rect x="{x0 + outline_px / 2:.3f}" y="{y0 + outline_px / 2}" width="{length - outline_px:.3f}" '
            f'height="{t - outline_px}" rx="{max(0, rx - outline_px / 2)}" fill="none" stroke="{outline}" '
            f'stroke-width="{outline_px}"/>'
            f"</g>"
        )

    shaft_len = tip - t * 0.4
    body = (
        bar(shaft_len / 2, 0, shaft_len, 0)
        + bar(tip - d, -d, barb, 45)
        + bar(tip - d, d, barb, -45)
    )
    pad = 2
    return f"""<svg xmlns="http://www.w3.org/2000/svg" viewBox="{-pad} {-pad} {width + 2 * pad} {h + 2 * pad}" width="{width + 2 * pad}" height="{h + 2 * pad}">
  <defs>
    <linearGradient id="slab" gradientUnits="objectBoundingBox" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0" stop-color="{top}"/><stop offset="0.5" stop-color="{mid}"/><stop offset="1" stop-color="{bottom}"/>
    </linearGradient>
  </defs>
  {body}
</svg>"""


def png(svg_path, png_path, scale):
    svg = svg_path.read_text()
    import re
    w = float(re.search(r'width="([\d.]+)"', svg.split(">", 1)[0]).group(1))
    h = float(re.search(r'height="([\d.]+)"', svg.split(">", 1)[0]).group(1))
    W, H = math.ceil(w * scale), math.ceil(h * scale)
    html = OUT / f"_{svg_path.stem}.html"
    html.write_text(
        f'<html><body style="margin:0;background:transparent">'
        f'<img src="{svg_path.name}" style="display:block;width:{W}px;height:{H}px"></body></html>'
    )
    subprocess.run(
        [CHROME, "--headless=new", "--disable-gpu", "--hide-scrollbars", "--default-background-color=00000000",
         f"--window-size={W},{H}", f"--screenshot={png_path}", html.resolve().as_uri()],
        check=True, capture_output=True,
    )
    html.unlink()


if __name__ == "__main__":
    OUT.mkdir(exist_ok=True)
    jobs = [("chevron", chevron(), 4), ("compare_arrow", compare_arrow(), 8)]
    for name, svg, scale in jobs:
        p = OUT / f"{name}.svg"
        p.write_text(svg)
        png(p, OUT / f"{name}.png", scale)
        print("wrote", p, OUT / f"{name}.png")


def chevron_masks(h=64, stroke=4, scale=8):
    """White-on-transparent masks of the Chevron for Primitives/Chevron (ImageLabels, no clips):
    chevron_fill = the arrow's shape (the shaft + the rounded diamond's right half, as the old
    frames drew it), chevron_outline = that shape grown by `stroke` with round corners, on the SAME
    canvas (the arrow plus MASK_PAD design px round it), so the two overlay. Returns the fill SVG;
    the outline is grown from the fill's pixels (outline_from_fill)."""
    w = math.floor(h * 1.15)
    head = math.floor(h / 2)
    base = w - head
    shaft_h = math.floor(h * 0.46)
    shaft_y = math.floor((h - shaft_h) / 2)
    shaft_r = math.floor(shaft_h * 0.22)
    head_r = math.floor(h * 0.06) * math.sqrt(2)
    pad = MASK_PAD
    vb = f'viewBox="{-pad} {-pad} {w + 2 * pad} {h + 2 * pad}" width="{w + 2 * pad}" height="{h + 2 * pad}"'
    return (
        f'<svg xmlns="http://www.w3.org/2000/svg" {vb}><defs><clipPath id="c">'
        f'<rect x="{base}" y="{-pad}" width="{h}" height="{h + 2 * pad}"/></clipPath></defs><g fill="#fff">'
        f'<rect x="0" y="{shaft_y}" width="{base + math.floor(h * 0.12)}" height="{shaft_h}" rx="{shaft_r}"/>'
        f'<path clip-path="url(#c)" d="{diamond(base, h, head_r)}"/></g></svg>'
    )


def outline_from_fill(fill_png, out_png, radius_px):
    """The fill mask grown by radius_px (a round brush): the outline layer under the fill."""
    import numpy as np
    from PIL import Image
    from scipy import ndimage
    im = Image.open(fill_png).convert("RGBA")
    a = np.asarray(im)[:, :, 3].astype(np.float64) / 255
    dist = ndimage.distance_transform_edt(a < 0.5)  # px from the shape (0 inside)
    grown = np.clip(radius_px + 0.5 - dist, 0, 1)  # 1 px anti-aliased edge
    alpha = np.maximum(grown, a)
    out = np.zeros(a.shape + (4,), np.uint8)
    out[:, :, :3] = 255
    out[:, :, 3] = (alpha * 255).round().astype(np.uint8)
    Image.fromarray(out, "RGBA").save(out_png)


MASK_PAD = 6  # design px round the Chevron masks (Primitives/Chevron reads the same number)


if __name__ == "__main__":
    fill = OUT / "chevron_fill.svg"
    fill.write_text(chevron_masks())
    png(fill, OUT / "chevron_fill.png", 8)
    outline_from_fill(OUT / "chevron_fill.png", OUT / "chevron_outline.png", 4 * 8)
    print("wrote", OUT / "chevron_fill.png", OUT / "chevron_outline.png")
