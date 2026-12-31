#!/usr/bin/env python3
"""Compose cedar-green and chalk-brass App Store frames for Compile Errors: The Slant Yard.

Outputs into store/:
    iphone-01..08.png   1320x2868  (iPhone 6.9")
    ipad-01..06.png     2064x2752  (iPad 13")
Raw captures: shots_tall/ (360x780) and shots_wide/ (480x640).
Frame 1 on iPhone is real gameplay with the live brace count and tap count.
"""
import math
import os
import random
from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FONT_DIR = os.path.join(ROOT, "assets", "fonts")
F_BLACK = os.path.join(FONT_DIR, "Lato-Black.ttf")
F_BOLD = os.path.join(FONT_DIR, "Lato-Bold.ttf")
F_MONO = os.path.join(FONT_DIR, "ShareTechMono-Regular.ttf")

BG_TOP = (8, 18, 15)
BG_MID = (20, 37, 30)
BG_BOT = (6, 13, 11)
TEXT = (242, 236, 219)
CHALK = (240, 234, 216)
CHALK_HI = (255, 248, 232)
MINT = (143, 214, 180)
CORAL = (240, 164, 140)
BRASS = (216, 179, 106)
BRASS_DK = (104, 77, 43)
PAPER = (239, 232, 213)
MUTED = (198, 211, 200)
DIM = (163, 182, 168)

SHOTS_IPHONE = [
    ("04_bay_08_mid.png", "90 BAYS  /  SIX FRAMES", "ONE BRACE\nIN EVERY\nSQUARE.", MINT, "REAL GAMEPLAY  /  LIVE BRACE COUNT AND TAPS"),
    ("03_bay_01_fresh.png", "BAY 1  /  FIVE BY FIVE", "READ THE\nJOINTS. SET\nTHE BRACES.", BRASS, "BAY 1  /  EVERY CHALK NUMBER IS A COUNT"),
    ("05_bay_08_solved.png", "NO GUESSING  /  ONE ANSWER", "BAY\nRESTORED.\nTRUE BRACE.", MINT, "CLEAN SOLVE AT PAR  /  EVERY TIME"),
    ("07_bay_61_7x7.png", "FRAME V  /  THE KEEL LINE", "SEVEN BY SEVEN.\nA WIDER\nYARD.", BRASS, "BAY 61  /  SEVEN ROWS AND COLUMNS"),
    ("08_bay_90_final.png", "FRAME VI  /  LAUNCH TIDE", "SEVEN BY SEVEN.\nONE LAST\nBAY.", MINT, "BAY 90  /  BEFORE LAUNCH"),
    ("09_bay_index.png", "SIX FRAMES  /  90 BAYS", "OPEN ANY\nBAY. KEEP\nEVERY RATING.", BRASS, "TRUE BRACE  /  STEADY BRACE  /  STRAINED BRACE"),
    ("10_notes_p1.png", "EIGHT PRESS NOTES", "READ THE YARD.\nFILE THE NOTE.", MINT, "EIGHT ORIGINAL NOTES TO UNLOCK"),
    ("13_daily.png", "A FRESH DAILY BAY", "ONE NEW YARD\nEVERY DAY.", BRASS, "OFFLINE DAILY PUZZLE  /  NO STREAK PRESSURE"),
]
SHOTS_IPAD = [
    ("06_bay_16_6x6.png", "FRAME II  /  THE SAWPIT", "SIX BY SIX.\nREAD THE\nJOINTS.", MINT),
    ("01_title.png", "COMPILE ERRORS  /  VOLUME II", "BRACE THE\nSLIPWAY.", BRASS),
    ("02_coach.png", "FIRST VISIT  /  THE SLIPWAY PRESS", "LEARN IT IN\nONE BAY.", MINT),
    ("12_manual.png", "FIVE RULES  /  ONE PAGE", "READ THE RULES\nIN A MINUTE.", BRASS),
    ("10_notes_p1.png", "EIGHT PRESS NOTES", "READ THE YARD.\nFILE THE NOTE.", MINT),
    ("14_settings.png", "QUIET BY DESIGN", "OFFLINE.\nNO ADS.\nNO ACCOUNTS.", BRASS),
]
FOOTER = "OFFLINE  /  NO ADS  /  NO ACCOUNTS  /  NO IAP"


def font(path, size):
    return ImageFont.truetype(path, size)


def fit_font(path, start, max_width, lines, floor=44):
    size = start
    while size > floor:
        f = font(path, size)
        if max(f.getlength(ln) for ln in lines) <= max_width:
            return f
        size -= 2
    return font(path, floor)


def vertical_gradient(w, h, top, mid, bottom):
    img = Image.new("RGB", (w, h))
    d = ImageDraw.Draw(img)
    for y in range(h):
        t = y / max(1, h - 1)
        if t < 0.52:
            k = t / 0.52
            c = tuple(int(top[i] + (mid[i] - top[i]) * k) for i in range(3))
        else:
            k = (t - 0.52) / 0.48
            c = tuple(int(mid[i] + (bottom[i] - mid[i]) * k) for i in range(3))
        d.line([(0, y), (w, y)], fill=c)
    return img


def add_glow(img, cx, cy, rx, ry, color, strength):
    w, h = img.size
    ov = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(ov)
    d.ellipse([cx - rx, cy - ry, cx + rx, cy + ry], fill=color + (int(255 * strength),))
    ov = ov.filter(ImageFilter.GaussianBlur(max(rx, ry) * 0.42))
    return Image.alpha_composite(img.convert("RGBA"), ov).convert("RGB")


def yard_hatch(img, step, offset_x, color):
    w, h = img.size
    ov = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(ov)
    span = w + h
    for k in range(-h + offset_x, span, step):
        d.line([(k, 0), (k + h, h)], fill=color, width=3)
    return Image.alpha_composite(img.convert("RGBA"), ov).convert("RGB")


def add_sawdust(img, seed, count):
    w, h = img.size
    rng = random.Random(seed)
    ov = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(ov)
    for _ in range(count):
        x = rng.uniform(0, w)
        y = rng.uniform(0, h)
        r = rng.choice([1.4, 1.8, 2.4, 3.0])
        a = rng.randint(30, 110)
        d.ellipse((x - r, y - r, x + r, y + r), fill=(240, 234, 216, a))
    for fx, fy in ((0.07, 0.11), (0.93, 0.08), (0.09, 0.87), (0.91, 0.91), (0.05, 0.47), (0.95, 0.55)):
        x, y = w * fx, h * fy
        d.line((x - 13, y, x + 13, y), fill=(240, 234, 216, 85), width=2)
        d.ellipse((x - 3, y - 3, x + 3, y + 3), fill=(240, 234, 216, 130))
    return Image.alpha_composite(img.convert("RGBA"), ov).convert("RGB")


def add_brace_mark(img, cx, cy, size, color):
    w, h = img.size
    ov = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(ov)
    for frac, width in ((1.02, 5), (0.82, 2)):
        rr = int(size * frac)
        d.ellipse([cx - rr, cy - rr, cx + rr, cy + rr], outline=color[:3] + (80,), width=width)
    r = int(size * 0.72)
    pad = int(size * 0.18)
    d.line((cx - r, cy + r, cx + r - pad, cy - r + pad), fill=color[:3] + (140,), width=max(8, int(size * 0.10)))
    d.line((cx - r + pad, cy - r + pad, cx + r, cy + r - pad), fill=color[:3] + (110,), width=max(8, int(size * 0.10)))
    ov = ov.filter(ImageFilter.GaussianBlur(5))
    return Image.alpha_composite(img.convert("RGBA"), ov).convert("RGB")


def add_arc_ornament(img, cx, cy, radii, color):
    w, h = img.size
    ov = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(ov)
    for rad, width, a0, a1 in radii:
        d.arc([cx - rad, cy - rad, cx + rad, cy + rad], a0, a1, fill=color, width=width)
    return Image.alpha_composite(img.convert("RGBA"), ov).convert("RGB")


def draw_spaced(draw, text, x, y, fnt, fill, spacing):
    for ch in text:
        draw.text((x, y), ch, font=fnt, fill=fill)
        x += draw.textlength(ch, font=fnt) + spacing
    return x


def draw_block_centered(draw, text, cx, y, fnt, fill, line_gap):
    for line in text.split("\n"):
        tw = draw.textlength(line, font=fnt)
        draw.text((cx - tw / 2.0, y), line, font=fnt, fill=fill)
        y += fnt.size + line_gap
    return y


def rounded_mask(size, radius):
    m = Image.new("L", size, (0,))
    ImageDraw.Draw(m).rounded_rectangle([0, 0, size[0] - 1, size[1] - 1], radius=radius, fill=255)
    return m


def compose(raw_path, kicker, head, accent, out_size, layout, detail=""):
    W, H = out_size
    base = vertical_gradient(W, H, BG_TOP, BG_MID, BG_BOT)
    base = yard_hatch(base, layout["hatch_step"], layout["hatch_x"], (143, 214, 180, 14))
    base = add_sawdust(base, 37 + layout["seed"], layout["specks"])
    base = add_glow(base, W * 0.12, H * 0.07, W * 0.46, W * 0.46, (216, 179, 106), 0.13)
    base = add_glow(base, W * 0.92, H * 0.72, W * 0.43, W * 0.42, (62, 130, 106), 0.17)
    mark_cx = int(W * 0.80)
    mark_cy = int(layout["shot_min_y"] + layout["shot_w"] * 0.22)
    base = add_brace_mark(base, mark_cx, mark_cy, int(W * 0.18), (143, 214, 180, 48))
    base = add_arc_ornament(base, mark_cx, mark_cy, [(int(W * 0.29), 5, 200, 340), (int(W * 0.24), 2, 20, 150)], (216, 179, 106, 66))
    draw = ImageDraw.Draw(base)
    x0 = layout["margin"]
    span = W - 2 * x0
    fk = fit_font(F_MONO, layout["kicker"], span - 40, [kicker], floor=22)
    kw = sum(draw.textlength(ch, font=fk) + layout["kicker_sp"] for ch in kicker)
    kx = (W - kw) / 2.0
    draw.rectangle([x0, layout["kicker_y"] - 2, x0 + 112, layout["kicker_y"] + fk.size + 7], fill=accent)
    draw_spaced(draw, kicker, kx, layout["kicker_y"], fk, accent, layout["kicker_sp"])
    fh = fit_font(F_BLACK, layout["head"], span, head.split("\n"))
    end_y = draw_block_centered(draw, head, W / 2.0, layout["head_y"], fh, TEXT, layout["line_gap"])
    ry = end_y + 10
    draw.line([(W / 2.0 - layout["rule"] / 2.0, ry), (W / 2.0 + layout["rule"] / 2.0, ry)], fill=accent, width=layout["rule_h"])
    if detail:
        fd = fit_font(F_MONO, layout["detail"], span - 60, [detail], floor=16)
        dw = sum(draw.textlength(ch, font=fd) + layout["detail_sp"] for ch in detail)
        draw_spaced(draw, detail, (W - dw) / 2.0, ry + 26, fd, MUTED, layout["detail_sp"])

    shot = Image.open(raw_path).convert("RGB")
    sw = layout["shot_w"]
    sh = int(round(sw * shot.size[1] / shot.size[0]))
    shot = shot.resize((sw, sh), Image.LANCZOS)
    sx = (W - sw) // 2
    sy = max(int(ry + layout["rule_h"] + layout["shot_gap"]), layout["shot_min_y"])
    fr = layout["frame"]
    shadow = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    sd = ImageDraw.Draw(shadow)
    sd.rounded_rectangle([sx - fr + 12, sy - fr + 38, sx + sw + fr + 12, sy + sh + fr + 38], radius=layout["radius"] + 22, fill=(0, 0, 0, 235))
    shadow = shadow.filter(ImageFilter.GaussianBlur(44))
    base = Image.alpha_composite(base.convert("RGBA"), shadow).convert("RGB")
    frame = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    fd = ImageDraw.Draw(frame)
    fd.rounded_rectangle([sx - fr, sy - fr, sx + sw + fr, sy + sh + fr], radius=layout["radius"] + 20,
                         fill=(19, 37, 30, 250), outline=BRASS + (255,), width=7)
    fd.rounded_rectangle([sx - fr + 11, sy - fr + 11, sx + sw + fr - 11, sy + sh + fr - 11], radius=layout["radius"] + 10,
                         outline=BRASS_DK + (230,), width=3)
    base = Image.alpha_composite(base.convert("RGBA"), frame).convert("RGB")
    mask = rounded_mask((sw, sh), layout["radius"])
    base.paste(shot, (sx, sy), mask)
    draw = ImageDraw.Draw(base)
    draw.rounded_rectangle([sx - 2, sy - 2, sx + sw + 2, sy + sh + 2], radius=layout["radius"] + 2,
                           outline=CHALK, width=layout["border"])
    draw.rounded_rectangle([sx - 8, sy - 8, sx + sw + 8, sy + sh + 8], radius=layout["radius"] + 8,
                           outline=accent, width=layout["border"])
    for cx, cy, dx, dy in [(sx - fr + 20, sy - fr + 20, 1, 1), (sx + sw + fr - 20, sy - fr + 20, -1, 1),
                           (sx - fr + 20, sy + sh + fr - 20, 1, -1), (sx + sw + fr - 20, sy + sh + fr - 20, -1, -1)]:
        draw.line([(cx, cy), (cx + dx * 34, cy)], fill=BRASS, width=5)
        draw.line([(cx, cy), (cx, cy + dy * 34)], fill=BRASS, width=5)
    fy = H - layout["footer_y"]
    draw.line([(x0, fy - 26), (W - x0, fy - 26)], fill=BRASS_DK, width=3)
    ff = fit_font(F_MONO, layout["footer"], span - 40, [FOOTER], floor=18)
    fw = sum(draw.textlength(ch, font=ff) + layout["footer_sp"] for ch in FOOTER)
    draw_spaced(draw, FOOTER, (W - fw) / 2.0, fy, ff, MUTED, layout["footer_sp"])
    return base


LAYOUT_IPHONE = dict(
    seed=3, specks=110, margin=66, hatch_step=112, hatch_x=96, kicker=35, kicker_y=92, kicker_sp=5,
    head=112, head_y=160, line_gap=0, rule=210, rule_h=11,
    detail=22, detail_sp=3,
    shot_w=850, shot_gap=74, shot_min_y=734, radius=56, border=7, frame=24,
    footer=26, footer_y=78, footer_sp=4,
)
LAYOUT_IPAD = dict(
    seed=9, specks=150, margin=96, hatch_step=134, hatch_x=120, kicker=42, kicker_y=98, kicker_sp=7,
    head=138, head_y=168, line_gap=0, rule=270, rule_h=15,
    detail=24, detail_sp=4,
    shot_w=1320, shot_gap=70, shot_min_y=742, radius=64, border=9, frame=30,
    footer=32, footer_y=78, footer_sp=6,
)


def main():
    tall = os.path.join(ROOT, "shots_tall")
    wide = os.path.join(ROOT, "shots_wide")
    out = os.path.join(ROOT, "store")
    os.makedirs(out, exist_ok=True)
    made = 0
    for i, (name, kicker, head, accent, detail) in enumerate(SHOTS_IPHONE, 1):
        img = compose(os.path.join(tall, name), kicker, head, accent, (1320, 2868), LAYOUT_IPHONE, detail)
        p = os.path.join(out, "iphone-%02d.png" % i)
        img.save(p)
        made += 1
        print("wrote", p, img.size)
    for i, (name, kicker, head, accent) in enumerate(SHOTS_IPAD, 1):
        img = compose(os.path.join(wide, name), kicker, head, accent, (2064, 2752), LAYOUT_IPAD)
        p = os.path.join(out, "ipad-%02d.png" % i)
        img.save(p)
        made += 1
        print("wrote", p, img.size)
    print("frames:", made)


if __name__ == "__main__":
    main()
