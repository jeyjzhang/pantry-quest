#!/usr/bin/env python3
"""
Renders the original Pantry Quest app icon (a pixel-art simmering pot on
parchment) to a 1024x1024 opaque PNG using only the standard library.

    python3 tools/render_app_icon.py
"""
import os
import struct
import zlib

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "PantryQuest", "Resources", "Assets.xcassets", "AppIcon.appiconset", "AppIcon.png")

PALETTE = {
    ".": None,
    "o": (0x3B, 0x24, 0x18),
    "c": (0xFF, 0xF6, 0xE0),
    "s": (0x8C, 0x8C, 0x9A),
    "b": (0xA8, 0x43, 0x4F),
    "B": (0x7A, 0x2E, 0x38),
}

# Same grid as SpriteLibrary.potSteamA, kept in sync by hand.
POT = [
    "...c....c....c..",
    "....c....c....c.",
    "...c....c....c..",
    "................",
    ".......oo.......",
    "....oooooooo....",
    "...osssssssso...",
    "..oooooooooooo..",
    "ooobbbbbbbbbbooo",
    "o.obcbbbbbbbbo.o",
    "ooobbbbbbbbbbooo",
    "..obbbbbbbbbbo..",
    "..oBbbbbbbbbBo..",
    "..oBBBBBBBBBBo..",
    "...oooooooooo...",
    "................",
]

SIZE = 1024
BACKGROUND = (0xF4, 0xE4, 0xC1)
BORDER = (0xE8, 0xB8, 0x4A)
FLECK = (0xE6, 0xD2, 0xA8)


def main():
    pixel = 48
    sprite_w = len(POT[0]) * pixel
    sprite_h = len(POT) * pixel
    origin_x = (SIZE - sprite_w) // 2
    origin_y = (SIZE - sprite_h) // 2 + pixel // 2

    rows = []
    for y in range(SIZE):
        row = bytearray([0])  # filter type: none
        for x in range(SIZE):
            color = BACKGROUND
            if ((x // 32) * 7 + (y // 32) * 13) % 23 == 0:
                color = FLECK
            border = 40
            if x < border or y < border or x >= SIZE - border or y >= SIZE - border:
                color = BORDER
            sx = (x - origin_x) // pixel
            sy = (y - origin_y) // pixel
            if 0 <= sx < len(POT[0]) and 0 <= sy < len(POT) and x >= origin_x and y >= origin_y:
                key = POT[sy][sx]
                if PALETTE.get(key):
                    color = PALETTE[key]
            row.extend(color)
        rows.append(bytes(row))

    raw = b"".join(rows)

    def chunk(tag, data):
        return struct.pack(">I", len(data)) + tag + data + struct.pack(">I", zlib.crc32(tag + data) & 0xFFFFFFFF)

    png = b"\x89PNG\r\n\x1a\n"
    png += chunk(b"IHDR", struct.pack(">IIBBBBB", SIZE, SIZE, 8, 2, 0, 0, 0))
    png += chunk(b"IDAT", zlib.compress(raw, 9))
    png += chunk(b"IEND", b"")

    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    with open(OUT, "wb") as fh:
        fh.write(png)
    print(f"Wrote {OUT}")


if __name__ == "__main__":
    main()
