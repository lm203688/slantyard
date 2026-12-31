#!/usr/bin/env python3
"""Build review contact sheets from the 14 captures at each tier and from store frames."""
import os
from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FONT_DIR = os.path.join(ROOT, "assets", "fonts")
F_BOLD = os.path.join(FONT_DIR, "Lato-Bold.ttf")
F_REG = os.path.join(FONT_DIR, "Lato-Regular.ttf")

BG = (16, 26, 23)
TEXT = (242, 236, 219)
MINT = (143, 214, 180)
MUTED = (198, 211, 200)
LINE = (69, 96, 82)

SHOTS = [
    ("01_title.png", "01 / TITLE"),
    ("02_coach.png", "02 / FIRST-RUN COACH"),
    ("03_bay_01_fresh.png", "03 / BAY 1 FRESH"),
    ("04_bay_08_mid.png", "04 / BAY 8 MIDWAY WITH CONFLICT CUE"),
    ("05_bay_08_solved.png", "05 / BAY RESTORED"),
    ("06_bay_16_6x6.png", "06 / FRAME II: BAY 16"),
    ("07_bay_61_7x7.png", "07 / FRAME V: BAY 61"),
    ("08_bay_90_final.png", "08 / BEFORE LAUNCH: BAY 90"),
    ("09_bay_index.png", "09 / BAY INDEX"),
    ("10_notes_p1.png", "10 / PRESS NOTES I"),
    ("11_note_detail.png", "11 / PRESS NOTE FILE"),
    ("12_manual.png", "12 / HOW TO READ"),
    ("13_daily.png", "13 / DAILY BAY 01 JAN"),
    ("14_settings.png", "14 / SETTINGS"),
]


def make_sheet(sub, out_name, cell_w, cell_h, title, subtitle, cols=4, pad=26, cap_h=54, head_h=118, caption_size=20):
    rows = (len(SHOTS) + cols - 1) // cols
    W = pad + cols * (cell_w + pad)
    H = head_h + rows * (cell_h + cap_h + pad) + pad
    sheet = Image.new("RGB", (W, H), BG)
    d = ImageDraw.Draw(sheet)
    fb = ImageFont.truetype(F_BOLD, 34)
    fr = ImageFont.truetype(F_REG, caption_size)
    tw = d.textlength(title, font=fb)
    d.text(((W - tw) / 2, 32), title, font=fb, fill=TEXT)
    sw = d.textlength(subtitle, font=fr)
    d.text(((W - sw) / 2, 78), subtitle, font=fr, fill=MINT)
    for i, (name, cap) in enumerate(SHOTS):
        r, c = divmod(i, cols)
        x = pad + c * (cell_w + pad)
        y = head_h + r * (cell_h + cap_h + pad)
        im = Image.open(os.path.join(ROOT, sub, name)).convert("RGB")
        if im.size != (cell_w, cell_h):
            im = im.resize((cell_w, cell_h), Image.LANCZOS)
        sheet.paste(im, (x, y))
        d.rectangle([x - 1, y - 1, x + cell_w, y + cell_h], outline=LINE)
        cw = d.textlength(cap, font=fr)
        d.text((x + (cell_w - cw) / 2, y + cell_h + 14), cap, font=fr, fill=MUTED)
    out = os.path.join(ROOT, "docs", out_name)
    os.makedirs(os.path.dirname(out), exist_ok=True)
    sheet.save(out)
    print("wrote", out, sheet.size)


def make_store_sheet(prefix, count, out_name, title, thumb_w=330, cols=4):
    items = []
    for i in range(1, count + 1):
        p = os.path.join(ROOT, "store", "%s-%02d.png" % (prefix, i))
        im = Image.open(p).convert("RGB")
        h = int(round(thumb_w * im.size[1] / im.size[0]))
        items.append(im.resize((thumb_w, h), Image.LANCZOS))
    th = items[0].size[1]
    pad = 22
    cap_h = 40
    head_h = 92
    rows = (count + cols - 1) // cols
    W = pad + cols * (thumb_w + pad)
    H = head_h + rows * (th + cap_h + pad) + pad
    sheet = Image.new("RGB", (W, H), BG)
    d = ImageDraw.Draw(sheet)
    fb = ImageFont.truetype(F_BOLD, 28)
    fr = ImageFont.truetype(F_REG, 16)
    tw = d.textlength(title, font=fb)
    d.text(((W - tw) / 2, 26), title, font=fb, fill=TEXT)
    for i, im in enumerate(items):
        r, c = divmod(i, cols)
        x = pad + c * (thumb_w + pad)
        y = head_h + r * (th + cap_h + pad)
        sheet.paste(im, (x, y))
        d.rectangle([x - 1, y - 1, x + thumb_w, y + th], outline=LINE)
        cap = "%s %02d" % (prefix.upper(), i + 1)
        cw = d.textlength(cap, font=fr)
        d.text((x + (thumb_w - cw) / 2, y + th + 10), cap, font=fr, fill=MUTED)
    out = os.path.join(ROOT, "docs", out_name)
    sheet.save(out)
    print("wrote", out, sheet.size)


def main():
    make_sheet("shots", "contact_sheet.png", 360, 640,
               "COMPILE ERRORS: THE SLANT YARD  /  CAPTURE SHEET",
               "14 captures at 360x640  /  Godot 4.8  /  90 bays + 366 daily bays  /  English only")
    make_sheet("shots_tall", "contact_tall.png", 360, 780,
               "THE SLANT YARD  /  TALL CAPTURE SHEET",
               "14 captures at 360x780  /  modern phone proportions")
    make_sheet("shots_wide", "contact_wide.png", 480, 640,
               "THE SLANT YARD  /  WIDE CAPTURE SHEET",
               "14 captures at 480x640  /  tablet proportions")
    make_store_sheet("iphone", 8, "contact_store_iphone.png",
                     "THE SLANT YARD  /  iPHONE 6.9-INCH STORE FRAMES  1320x2868", thumb_w=330, cols=4)
    make_store_sheet("ipad", 6, "contact_store_ipad.png",
                     "THE SLANT YARD  /  iPAD 13-INCH STORE FRAMES  2064x2752", thumb_w=460, cols=3)


if __name__ == "__main__":
    main()
