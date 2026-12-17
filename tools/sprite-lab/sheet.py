"""Render dishes to a labelled sheet.

    python3 sheet.py out.png            # every dish
    python3 sheet.py out.png italian    # only packs/italian.py
"""
import sys
from PIL import Image, ImageDraw, ImageFont
from shapes import PAL
from catalog import load

items = load(sys.argv[2] if len(sys.argv) > 2 else None)
PX, COLS = 6, 6
CW, CH = 24 * PX + 36, 24 * PX + 60
rows_n = max(1, (len(items) + COLS - 1) // COLS)
img = Image.new("RGB", (COLS * CW + 20, rows_n * CH + 50), (0xF3, 0xE6, 0xC8))
d = ImageDraw.Draw(img)
font = ImageFont.truetype("/System/Library/Fonts/SFNSRounded.ttf", 15)
d.text((20, 16), f"{len(items)} dishes", font=font, fill=(0x3B, 0x24, 0x18))
for i, dish in enumerate(items):
    rows = dish.fn()
    cx, cy = 20 + (i % COLS) * CW, 44 + (i // COLS) * CH
    d.rounded_rectangle([cx, cy, cx + CW - 12, cy + 24 * PX + 20], radius=10, fill=(0xFF, 0xF6, 0xE0))
    for y, r in enumerate(rows):
        for x, ch in enumerate(r):
            if ch == ".":
                continue
            v = PAL[ch]
            ox, oy = cx + 12 + x * PX, cy + 10 + y * PX
            d.rectangle([ox, oy, ox + PX - 1, oy + PX - 1], fill=((v >> 16) & 255, (v >> 8) & 255, v & 255))
    d.text((cx + 4, cy + 24 * PX + 24), dish.label[:22], font=font, fill=(0x3B, 0x24, 0x18))
img.save(sys.argv[1])
print("ok", len(items), "->", sys.argv[1])
