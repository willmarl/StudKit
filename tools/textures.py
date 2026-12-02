"""Generate StudKit's texture PNGs into assets/.

Run:  python -I tools/textures.py      (needs Pillow + numpy)

Every texture is white/black on transparent so it can sit on any fill colour; strength is set in
Roblox with ImageTransparency and colour with ImageColor3. Sizes are 2-4x the on-screen tile so
they stay sharp when UIScale grows them.
"""
import math
import os
import random
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets")
os.makedirs(OUT, exist_ok=True)


def save(img, name):
    path = os.path.join(OUT, name)
    img.save(path, optimize=True)
    print(f"{name:18s} {img.size[0]}x{img.size[1]}")


def rgba(arr):
    return Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8), "RGBA")


def aa(draw_fn, size, ss=4):
    """Draw at ss x supersampling, then downsample (antialiasing)."""
    big = Image.new("RGBA", (size[0] * ss, size[1] * ss), (0, 0, 0, 0))
    draw_fn(ImageDraw.Draw(big), ss)
    return big.resize(size, Image.LANCZOS)


# 1. Toy stud (game 4): square stud ~45% of the tile; dark "L" on its left + bottom edges and a
#    light top-right face. 96 px tile (shown at 24-28 px).
def stud_toy():
    n = 96

    def draw(d, s):
        t = n * s
        stud = int(t * 0.46)
        x0 = (t - stud) // 2
        y0 = (t - stud) // 2
        w = int(t * 0.07)  # L thickness
        # light face: top + right edges
        d.rectangle([x0 + w, y0, x0 + stud, y0 + w], fill=(255, 255, 255, 255))
        d.rectangle([x0 + stud - w, y0, x0 + stud, y0 + stud - w], fill=(255, 255, 255, 255))
        # dark L: left + bottom edges
        d.rectangle([x0, y0, x0 + w, y0 + stud], fill=(0, 0, 0, 255))
        d.rectangle([x0, y0 + stud - w, x0 + stud, y0 + stud], fill=(0, 0, 0, 255))

    save(aa(draw, (n, n)), "stud_toy.png")


# 2. Glass stud (game 3): rounded-square bevel ring ~62% of the tile; light top-left, dark
#    bottom-right, ~2 px lines at 20 px tile. 80 px tile.
def stud_glass():
    n = 80

    def draw(d, s):
        t = n * s
        stud = int(t * 0.62)
        x0 = (t - stud) // 2
        r = int(stud * 0.22)
        w = int(t * 0.085)
        box = [x0, x0, x0 + stud, x0 + stud]
        # dark ring offset down-right, light ring offset up-left
        d.rounded_rectangle([b + w // 2 for b in box], r, outline=(0, 0, 0, 255), width=w)
        d.rounded_rectangle([b - w // 2 for b in box], r, outline=(255, 255, 255, 255), width=w)
        # punch the face back to transparent so only the bevel edges remain
        inner = [box[0] + w // 2, box[1] + w // 2, box[2] - w // 2, box[3] - w // 2]
        d.rounded_rectangle(inner, max(1, r - w // 2), fill=(0, 0, 0, 0))

    save(aa(draw, (n, n)), "stud_glass.png")


# 3. Diagonal 2-tone stripes, tileable, ~63 deg ("/" lean): white bands at alpha 255, gaps 0.
def stripes():
    n = 128
    ss = 4
    t = n * ss
    yy, xx = np.mgrid[0:t, 0:t].astype(np.float64)
    period = t / 2.0  # 2 periods along x per tile -> tileable for direction (2,1)
    phase = ((2 * xx + (t - yy)) % period) / period
    band = (phase < 0.5).astype(np.float64)
    arr = np.zeros((t, t, 4))
    arr[..., 0:3] = 255
    arr[..., 3] = band * 255
    img = rgba(arr).resize((n, n), Image.LANCZOS)
    save(img, "stripes.png")


# 4. Sunburst: 16 soft white rays, alpha fading out toward the rim.
def sunburst():
    n = 512
    ss = 2
    t = n * ss
    yy, xx = np.mgrid[0:t, 0:t].astype(np.float64)
    cx = cy = t / 2
    ang = np.arctan2(yy - cy, xx - cx)
    rad = np.hypot(xx - cx, yy - cy) / (t / 2)
    rays = 16
    wave = 0.5 + 0.5 * np.cos(ang * rays)
    ray = np.clip((wave - 0.42) / 0.16, 0, 1)  # soft-edged rays ~45% duty
    fade = np.clip(1 - rad, 0, 1) ** 0.7
    core = np.clip(1 - rad / 0.18, 0, 1) * 0.6
    a = np.clip(ray * fade + core, 0, 1)
    arr = np.zeros((t, t, 4))
    arr[..., 0:3] = 255
    arr[..., 3] = a * 255
    save(rgba(arr).resize((n, n), Image.LANCZOS), "sunburst.png")


# 5. Sheen bands (Glass static sheen): 3 narrow white bands leaning "/" (69 deg).
def sheen():
    w, h = 512, 256
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    slant = h / math.tan(math.radians(69))
    for x, bw in ((0.18, 22), (0.27, 10), (0.66, 34)):
        x0 = x * w
        d.polygon([(x0, h), (x0 + bw, h), (x0 + bw + slant, 0), (x0 + slant, 0)], fill=(255, 255, 255, 255))
    img = img.filter(ImageFilter.GaussianBlur(1.2))
    save(img, "sheen.png")


# 6. Gloss: soft white highlight on the top half (alpha falls off downward).
def gloss():
    w, h = 256, 128
    yy = np.linspace(0, 1, h)[:, None] * np.ones((1, w))
    a = np.clip(1 - yy / 0.55, 0, 1) ** 1.6
    arr = np.zeros((h, w, 4))
    arr[..., 0:3] = 255
    arr[..., 3] = a * 255
    save(rgba(arr), "gloss.png")


# 7. Sparkle: 4-point star, white with a dark outline (tint with ImageColor3).
def sparkle():
    n = 128

    def star(d, s, scale, fill):
        c = n * s / 2
        r = n * s * 0.47 * scale
        q = r * 0.2
        pts = []
        for i in range(8):
            a = math.pi / 2 * (i // 2) + (math.pi / 4 if i % 2 else 0)
            rr = r if i % 2 == 0 else q
            pts.append((c + rr * math.cos(a - math.pi / 2), c + rr * math.sin(a - math.pi / 2)))
        d.polygon(pts, fill=fill)

    def draw(d, s):
        star(d, s, 1.0, (10, 10, 20, 255))
        star(d, s, 0.80, (255, 255, 255, 255))

    save(aa(draw, (n, n)), "sparkle.png")


# 8. Glow: soft radial white.
def glow():
    n = 256
    yy, xx = np.mgrid[0:n, 0:n].astype(np.float64)
    r = np.hypot(xx - n / 2, yy - n / 2) / (n / 2)
    a = np.clip(1 - r, 0, 1) ** 2
    arr = np.zeros((n, n, 4))
    arr[..., 0:3] = 255
    arr[..., 3] = a * 255
    save(rgba(arr), "glow.png")


# 9. Galaxy nebula: soft cyan / magenta / violet blobs + stars on transparent (game 4 motion).
def galaxy():
    n = 512
    rng = random.Random(7)
    yy, xx = np.mgrid[0:n, 0:n].astype(np.float64)
    col = np.zeros((n, n, 3))
    alpha = np.zeros((n, n))
    palette = [(80, 220, 255), (255, 90, 230), (150, 90, 255), (90, 140, 255), (255, 160, 240)]
    for _ in range(14):
        cx, cy = rng.uniform(0, n), rng.uniform(0, n)
        rad = rng.uniform(70, 170)
        c = palette[rng.randrange(len(palette))]
        # wrap-around distance so the texture tiles
        dx = np.minimum(abs(xx - cx), n - abs(xx - cx))
        dy = np.minimum(abs(yy - cy), n - abs(yy - cy))
        g = np.exp(-(dx**2 + dy**2) / (2 * (rad / 2) ** 2)) * rng.uniform(0.5, 0.9)
        col += g[..., None] * np.array(c)
        alpha += g
    col = col / np.maximum(alpha[..., None], 1e-6)
    alpha = np.clip(alpha, 0, 1) * 0.85
    arr = np.zeros((n, n, 4))
    arr[..., 0:3] = col
    arr[..., 3] = alpha * 255
    img = rgba(arr)
    d = ImageDraw.Draw(img)
    for _ in range(140):
        x, y = rng.uniform(0, n), rng.uniform(0, n)
        r = rng.choice([0.8, 1.0, 1.2, 1.6, 2.2])
        d.ellipse([x - r, y - r, x + r, y + r], fill=(255, 255, 255, 255))
    # The layer is used as ONE rotating image, so fade it out toward a circle: no hard
    # square edges ever show while it turns.
    a = np.asarray(img).astype(np.float64)
    rr = np.hypot(xx - n / 2, yy - n / 2) / (n / 2)
    a[..., 3] *= np.clip((1.0 - rr) / 0.35, 0, 1)
    save(rgba(a), "galaxy.png")


# 10. Star field (tileable): sparse white dots + a few 4-point twinkles.
def stars():
    n = 256
    rng = random.Random(11)

    def draw(d, s):
        for _ in range(60):
            x, y = rng.uniform(0, n * s), rng.uniform(0, n * s)
            r = rng.choice([1, 1.2, 1.6, 2.0]) * s
            d.ellipse([x - r, y - r, x + r, y + r], fill=(255, 255, 255, 255))
        for _ in range(6):
            x, y = rng.uniform(8, n - 8) * s, rng.uniform(8, n - 8) * s
            L, q = 7 * s, 1.2 * s
            d.polygon([(x, y - L), (x + q, y - q), (x + L, y), (x + q, y + q), (x, y + L), (x - q, y + q), (x - L, y), (x - q, y - q)], fill=(255, 255, 255, 255))

    save(aa(draw, (n, n)), "stars.png")


# ---- glyphs (outlined in dark navy like game 4 icon art) ----
NAVY = (13, 16, 50, 255)


def robux():
    n = 128

    def draw(d, s):
        c = n * s / 2

        def hexagon(r, rot=0):
            return [(c + r * math.cos(math.radians(60 * i + 30 + rot)), c + r * math.sin(math.radians(60 * i + 30 + rot))) for i in range(6)]

        R = n * s * 0.46
        d.polygon(hexagon(R), fill=NAVY)
        d.polygon(hexagon(R * 0.8), fill=(255, 255, 255, 255))
        d.polygon(hexagon(R * 0.52), fill=NAVY)
        hole = R * 0.3
        d.rectangle([c - hole + 2 * s, c - hole + 2 * s, c + hole - 2 * s, c + hole - 2 * s], fill=NAVY)
        d.polygon(hexagon(R * 0.40), fill=(0, 0, 0, 0))
        d.rounded_rectangle([c - R * 0.22, c - R * 0.22, c + R * 0.22, c + R * 0.22], R * 0.05, fill=(255, 255, 255, 255))
        d.rectangle([c - R * 0.12, c - R * 0.12, c + R * 0.12, c + R * 0.12], fill=(0, 0, 0, 0))

    # simpler, cleaner build: ring hexagon with a square hole
    def draw2(d, s):
        c = n * s / 2
        R = n * s * 0.47

        def hexagon(r):
            return [(c + r * math.cos(math.radians(60 * i + 30)), c + r * math.sin(math.radians(60 * i + 30))) for i in range(6)]

        d.polygon(hexagon(R), fill=NAVY)
        d.polygon(hexagon(R * 0.80), fill=(255, 255, 255, 255))
        hole = R * 0.36
        d.rectangle([c - hole, c - hole, c + hole, c + hole], fill=NAVY)
        h2 = hole - R * 0.16
        d.rectangle([c - h2, c - h2, c + h2, c + h2], fill=(0, 0, 0, 0))

    save(aa(draw2, (n, n)), "robux.png")


def coin():
    n = 128

    def draw(d, s):
        t = n * s
        m = t * 0.04
        d.ellipse([m, m, t - m, t - m], fill=NAVY)
        w = t * 0.07
        d.ellipse([m + w, m + w, t - m - w, t - m - w], fill=(255, 170, 0, 255))
        w2 = t * 0.15
        d.ellipse([m + w2, m + w2 - t * 0.02, t - m - w2, t - m - w2 - t * 0.02], fill=(255, 214, 40, 255))
        # embossed "$"-less coin: inner ring + shine
        w3 = t * 0.25
        d.ellipse([m + w3, m + w3, t - m - w3, t - m - w3], outline=(240, 150, 0, 255), width=int(t * 0.04))
        d.ellipse([t * 0.28, t * 0.22, t * 0.42, t * 0.34], fill=(255, 250, 200, 255))

    save(aa(draw, (n, n)), "coin.png")


def check():
    n = 128

    def draw(d, s):
        t = n * s
        pts = [(0.19, 0.55), (0.42, 0.78), (0.82, 0.25)]
        P = [(x * t, y * t) for x, y in pts]
        d.line(P, fill=NAVY, width=int(t * 0.26), joint="curve")
        for x, y in P:
            r = t * 0.13
            d.ellipse([x - r, y - r, x + r, y + r], fill=NAVY)
        d.line(P, fill=(90, 240, 60, 255), width=int(t * 0.14), joint="curve")
        for x, y in P:
            r = t * 0.07
            d.ellipse([x - r, y - r, x + r, y + r], fill=(90, 240, 60, 255))

    save(aa(draw, (n, n)), "check.png")


def lock():
    n = 128

    def draw(d, s):
        t = n * s
        # shackle
        d.rounded_rectangle([t * 0.26, t * 0.06, t * 0.74, t * 0.62], t * 0.24, outline=NAVY, width=int(t * 0.16))
        d.rounded_rectangle([t * 0.29, t * 0.09, t * 0.71, t * 0.59], t * 0.21, outline=(255, 255, 255, 255), width=int(t * 0.08))
        # body
        d.rounded_rectangle([t * 0.12, t * 0.40, t * 0.88, t * 0.96], t * 0.1, fill=NAVY)
        d.rounded_rectangle([t * 0.18, t * 0.46, t * 0.82, t * 0.90], t * 0.07, fill=(255, 255, 255, 255))
        d.ellipse([t * 0.43, t * 0.56, t * 0.57, t * 0.70], fill=NAVY)
        d.rectangle([t * 0.47, t * 0.64, t * 0.53, t * 0.80], fill=NAVY)

    save(aa(draw, (n, n)), "lock.png")


def gift():
    n = 128

    def draw(d, s):
        t = n * s
        o = int(t * 0.05)
        # box
        d.rounded_rectangle([t * 0.10, t * 0.40, t * 0.90, t * 0.95], t * 0.06, fill=NAVY)
        d.rounded_rectangle([t * 0.10 + o, t * 0.40 + o, t * 0.90 - o, t * 0.95 - o], t * 0.04, fill=(70, 220, 255, 255))
        d.rounded_rectangle([t * 0.04, t * 0.30, t * 0.96, t * 0.50], t * 0.05, fill=NAVY)
        d.rounded_rectangle([t * 0.04 + o, t * 0.30 + o, t * 0.96 - o, t * 0.50 - o], t * 0.03, fill=(120, 235, 255, 255))
        # ribbon
        d.rectangle([t * 0.42, t * 0.30, t * 0.58, t * 0.95], fill=NAVY)
        d.rectangle([t * 0.42 + o, t * 0.30 + o, t * 0.58 - o, t * 0.95 - o], fill=(255, 70, 140, 255))
        # bow
        for cx in (0.33, 0.67):
            d.ellipse([t * (cx - 0.15), t * 0.08, t * (cx + 0.15), t * 0.34], fill=NAVY)
            d.ellipse([t * (cx - 0.15) + o, t * 0.08 + o, t * (cx + 0.15) - o, t * 0.34 - o], fill=(255, 70, 140, 255))

    save(aa(draw, (n, n)), "gift.png")


def star5():
    n = 128

    def pts(c, R, r):
        out = []
        for i in range(10):
            a = -math.pi / 2 + i * math.pi / 5
            rr = R if i % 2 == 0 else r
            out.append((c[0] + rr * math.cos(a), c[1] + rr * math.sin(a)))
        return out

    def draw(d, s):
        t = n * s
        c = (t / 2, t * 0.53)
        d.polygon(pts(c, t * 0.49, t * 0.22), fill=NAVY)
        d.polygon(pts(c, t * 0.40, t * 0.17), fill=(255, 196, 0, 255))
        d.polygon(pts((c[0], c[1] - t * 0.03), t * 0.26, t * 0.11), fill=(255, 232, 90, 255))

    save(aa(draw, (n, n)), "star.png")


def trophy():
    n = 128

    def draw(d, s):
        t = n * s
        o = t * 0.05
        gold, light = (255, 190, 0, 255), (255, 230, 90, 255)
        # handles
        d.ellipse([t * 0.06, t * 0.14, t * 0.40, t * 0.50], fill=NAVY)
        d.ellipse([t * 0.60, t * 0.14, t * 0.94, t * 0.50], fill=NAVY)
        d.ellipse([t * 0.06 + o * 2, t * 0.14 + o * 2, t * 0.40 - o, t * 0.50 - o * 2], fill=(0, 0, 0, 0))
        d.ellipse([t * 0.60 + o, t * 0.14 + o * 2, t * 0.94 - o * 2, t * 0.50 - o * 2], fill=(0, 0, 0, 0))
        # cup
        d.pieslice([t * 0.20, -t * 0.25, t * 0.80, t * 0.65], 0, 180, fill=NAVY)
        d.pieslice([t * 0.20 + o, -t * 0.25 + o, t * 0.80 - o, t * 0.65 - o], 0, 180, fill=gold)
        d.rectangle([t * 0.20, t * 0.06, t * 0.80, t * 0.22], fill=NAVY)
        d.rectangle([t * 0.20 + o, t * 0.06 + o, t * 0.80 - o, t * 0.22], fill=gold)
        d.ellipse([t * 0.30, t * 0.12, t * 0.42, t * 0.30], fill=light)
        # stem + base
        d.rectangle([t * 0.42, t * 0.62, t * 0.58, t * 0.78], fill=NAVY)
        d.rounded_rectangle([t * 0.24, t * 0.76, t * 0.76, t * 0.96], t * 0.04, fill=NAVY)
        d.rounded_rectangle([t * 0.24 + o, t * 0.76 + o, t * 0.76 - o, t * 0.96 - o], t * 0.03, fill=gold)

    save(aa(draw, (n, n)), "trophy.png")


def plus():
    n = 96

    def draw(d, s):
        t = n * s
        w, W = t * 0.16, t * 0.30
        d.rounded_rectangle([t / 2 - W / 2, t * 0.06, t / 2 + W / 2, t * 0.94], W * 0.3, fill=NAVY)
        d.rounded_rectangle([t * 0.06, t / 2 - W / 2, t * 0.94, t / 2 + W / 2], W * 0.3, fill=NAVY)
        d.rounded_rectangle([t / 2 - w / 2, t * 0.13, t / 2 + w / 2, t * 0.87], w * 0.3, fill=(255, 255, 255, 255))
        d.rounded_rectangle([t * 0.13, t / 2 - w / 2, t * 0.87, t / 2 + w / 2], w * 0.3, fill=(255, 255, 255, 255))

    save(aa(draw, (n, n)), "plus.png")


if __name__ == "__main__":
    for fn in (stud_toy, stud_glass, stripes, sunburst, sheen, gloss, sparkle, glow, galaxy, stars, robux, coin, check, lock, gift, star5, trophy, plus):
        fn()
    sys.exit(0)
