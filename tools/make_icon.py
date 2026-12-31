"""Render the 1024x1024 opaque icon for Compile Errors: The Slant Yard."""
from PIL import Image, ImageDraw, ImageFilter
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "assets" / "icon.png"
FONT_BLACK = ROOT / "assets" / "fonts" / "Lato-Black.ttf"

BG_TOP = (8, 18, 15)
BG_MID = (19, 37, 30)
BG_BOT = (6, 14, 12)
PANEL = (22, 39, 32)
PANEL_HI = (29, 52, 42)
LINE = (69, 96, 82)
CHALK = (240, 234, 216)
CHALK_HI = (255, 248, 232)
MINT = (143, 214, 180)
BRASS = (216, 179, 106)
BRASS_DK = (104, 77, 43)
CELL_A = (18, 37, 30)
CELL_B = (22, 46, 37)
CELL_SET = (27, 55, 44)


def gradient(size, top, mid, bottom):
    w, h = size
    img = Image.new("RGB", (w, h))
    d = ImageDraw.Draw(img)
    for y in range(h):
        t = y / max(1, h - 1)
        if t < 0.5:
            k = t / 0.5
            c = tuple(int(top[i] + (mid[i] - top[i]) * k) for i in range(3))
        else:
            k = (t - 0.5) / 0.5
            c = tuple(int(mid[i] + (bottom[i] - mid[i]) * k) for i in range(3))
        d.line([(0, y), (w, y)], fill=c)
    return img


def draw_brace(d, x0, y0, x1, y1, slash, color, shadow):
    if slash:
        p0 = (x0, y1)
        p1 = (x1, y0)
    else:
        p0 = (x0, y0)
        p1 = (x1, y1)
    d.line((p0[0] + 5, p0[1] + 10, p1[0] + 5, p1[1] + 10), fill=shadow, width=28)
    d.line((p0[0], p0[1], p1[0], p1[1]), fill=color, width=23)
    r = 11
    for px, py in (p0, p1):
        d.ellipse((px - r, py - r, px + r, py + r), fill=color)


def main():
    s = 1024
    base = gradient((s, s), BG_TOP, BG_MID, BG_BOT).convert("RGBA")

    # Soft sea-glass and brass light behind the timber panel.
    glow = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    gd.ellipse((60, 70, 950, 960), fill=(143, 214, 180, 26))
    gd.ellipse((180, 170, 900, 890), fill=(216, 179, 106, 22))
    glow = glow.filter(ImageFilter.GaussianBlur(90))
    base.alpha_composite(glow)

    # Faint diagonal yard hatching at the margins.
    hatch = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    hd = ImageDraw.Draw(hatch)
    for k in range(-s, s * 2, 74):
        hd.line((k, 0, k + s, s), fill=(143, 214, 180, 18), width=3)
    mask = Image.new("L", (s, s), 255)
    md = ImageDraw.Draw(mask)
    md.rounded_rectangle((70, 70, s - 70, s - 70), radius=170, fill=0)
    hatch.putalpha(Image.composite(hatch.getchannel("A"), Image.new("L", (s, s), 0), mask))
    base.alpha_composite(hatch)
    d = ImageDraw.Draw(base)

    # Cedar-green plaque with a brass rim and a thin mint inlay.
    d.rounded_rectangle((70, 70, s - 70, s - 70), radius=170, fill=PANEL + (255,), outline=BRASS + (255,), width=20)
    d.rounded_rectangle((105, 105, s - 105, s - 105), radius=140, outline=BRASS_DK + (255,), width=7)
    d.rounded_rectangle((124, 124, s - 124, s - 124), radius=124, outline=MINT + (130,), width=5)

    # 4 x 4 braced frame, bold enough to read at 60 px.
    n = 4
    cell = 172
    gx = (s - n * cell) // 2
    gy = (s - n * cell) // 2 - 8
    for r in range(n):
        for c in range(n):
            x = gx + c * cell
            y = gy + r * cell
            fill = CELL_A if (r + c) % 2 == 0 else CELL_B
            if r in (1, 2) and c in (1, 2):
                fill = CELL_SET
            d.rectangle((x, y, x + cell, y + cell), fill=fill + (255,))
    # Joint grid lines.
    for k in range(n + 1):
        x = gx + k * cell
        y = gy + k * cell
        w = 7 if k in (0, n) else 4
        col = BRASS_DK + (255,) if k in (0, n) else LINE + (220,)
        d.line((x, gy, x, gy + n * cell), fill=col, width=w)
        d.line((gx, y, gx + n * cell, y), fill=col, width=w)

    # A woven checker of chalk slashes and mint backslashes.
    shadow = (5, 12, 10, 255)
    for r in range(n):
        for c in range(n):
            x = gx + c * cell
            y = gy + r * cell
            slash = (r + c) % 2 == 0
            color = CHALK + (255,) if slash else MINT + (255,)
            draw_brace(d, x + 27, y + 27, x + cell - 27, y + cell - 27, slash, color, shadow)

    # Brass knot markers on the interior joints.
    for r in range(1, n):
        for c in range(1, n):
            cx = gx + c * cell
            cy = gy + r * cell
            rad = 26
            d.ellipse((cx - rad, cy - rad, cx + rad, cy + rad), fill=(17, 34, 28, 255), outline=BRASS + (255,), width=6)
            d.ellipse((cx - 8, cy - 8, cx + 8, cy + 8), fill=CHALK_HI + (255,))

    # Small brass pull bar echoing the game's title plate.
    d.rounded_rectangle((392, 894, 632, 910), radius=8, fill=BRASS + (255,))
    d.rounded_rectangle((440, 882, 584, 892), radius=5, fill=MINT + (210,))

    img = base.convert("RGB")
    OUT.parent.mkdir(parents=True, exist_ok=True)
    img.save(OUT, "PNG", optimize=True)
    print("WROTE", OUT, OUT.stat().st_size)


if __name__ == "__main__":
    main()
