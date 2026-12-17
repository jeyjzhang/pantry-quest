"""Validate the grids and render the A/B comparison sheet."""
import sys
from PIL import Image, ImageDraw, ImageFont
from grids import GRIDS
from shapes import SHAPES, PAL

LABELS = {
    "galbi_jjim": "Galbi Jjim", "hainan_chicken_rice": "Hainan Chicken Rice",
    "spicy_wonton_chili_oil": "Spicy Wontons in Chili Oil", "beef_chow_fun": "Beef Chow Fun",
    "pork_bone_soup": "Pork Bone Soup", "lazy_bao": "Lazy Bao",
    "chicken_udon_soup": "Chicken Udon Soup", "sticky_rice_shumai": "Sticky Rice Shao Mai",
    "beef_flatbread": "Chinese Beef Flatbread", "shiitake_chicken": "Shiitake Chicken",
}

problems = []
for name, rows in GRIDS.items():
    for i, r in enumerate(rows):
        if len(r) != 24:
            problems.append(f"{name} row {i}: len {len(r)}  {r}")
        bad = set(r) - set(PAL) - {"."}
        if bad:
            problems.append(f"{name} row {i}: unknown {bad}")
    if len(rows) > 24:
        problems.append(f"{name}: {len(rows)} rows")
if problems:
    print("\n".join(problems)); sys.exit(1)

shapes = {k: f() for k, f in SHAPES.items()}
PX, CELL = 8, 24 * 8 + 24
font = ImageFont.truetype("/System/Library/Fonts/SFNSRounded.ttf", 20)
small = ImageFont.truetype("/System/Library/Fonts/SFNSRounded.ttf", 15)
names = list(LABELS)
pairs_per_row = 2
block_w = CELL * 2 + 30
rows_n = (len(names) + 1) // 2
W, H = pairs_per_row * block_w + 30, 70 + rows_n * (CELL + 50)
img = Image.new("RGB", (W, H), (0xF3, 0xE6, 0xC8))
d = ImageDraw.Draw(img)
d.text((30, 20), "A = drawn as a pixel grid          B = drawn as shapes, then pixelated", font=font, fill=(0x3B, 0x24, 0x18))


def draw(rows, ox, oy):
    xs = [x for r in rows for x, ch in enumerate(r) if ch != "."]
    ys = [y for y, r in enumerate(rows) if r.strip(".")]
    w, h = max(xs) - min(xs) + 1, max(ys) - min(ys) + 1
    ox += (24 - w) * PX // 2 - min(xs) * PX + 12
    oy += (24 - h) * PX // 2 - min(ys) * PX + 12
    d.rounded_rectangle([ox + min(xs) * PX - (24 - w) * PX // 2 - 12, oy + min(ys) * PX - (24 - h) * PX // 2 - 12,
                         ox + min(xs) * PX - (24 - w) * PX // 2 - 12 + CELL - 6, oy + min(ys) * PX - (24 - h) * PX // 2 - 12 + CELL - 6],
                        radius=10, fill=(0xFF, 0xF6, 0xE0))
    for y, r in enumerate(rows):
        for x, ch in enumerate(r):
            if ch == ".": continue
            v = PAL[ch]
            d.rectangle([ox + x * PX, oy + y * PX, ox + x * PX + PX - 1, oy + y * PX + PX - 1],
                        fill=((v >> 16) & 255, (v >> 8) & 255, v & 255))


for i, n in enumerate(names):
    bx = 30 + (i % 2) * block_w
    by = 70 + (i // 2) * (CELL + 50)
    d.text((bx, by), LABELS[n], font=font, fill=(0x3B, 0x24, 0x18))
    draw(GRIDS[n], bx, by + 34)
    draw(shapes[n], bx + CELL, by + 34)
    d.text((bx + 6, by + 34 + CELL - 2), "A", font=small, fill=(0x8B, 0x5A, 0x3C))
    d.text((bx + CELL + 6, by + 34 + CELL - 2), "B", font=small, fill=(0x8B, 0x5A, 0x3C))

img.save(sys.argv[1])
print("ok", sys.argv[1])
