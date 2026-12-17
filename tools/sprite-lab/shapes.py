"""Method B: dishes drawn as simple vector shapes, then pixelated to 24x24, palette-locked,
auto-outlined and auto-shaded. Stands in for 'Claude writes SVG -> our renderer pixelates'."""
from PIL import Image, ImageDraw

S = 20          # sub-pixels per sprite pixel
N = 24

PAL = {
    "o": 0x3B2418, "c": 0xFFF6E0, "w": 0xFFFFFF, "p": 0xD9792B, "P": 0xA85A1F,
    "g": 0xE8B84A, "G": 0xB88A2A, "m": 0x6B8E4E, "M": 0x4A6636, "b": 0xA8434F,
    "B": 0x7A2E38, "k": 0x8B5A3C, "K": 0x5E3B26, "t": 0xD9A866, "s": 0x8C8C9A,
    "S": 0x5A5A66, "l": 0x9DBF6A, "y": 0xF5DE7A, "r": 0xEB9A8E, "R": 0xC9615E,
    "v": 0x6E4A7E, "u": 0x7D9CB8,
}
SHADE = {"w": "c", "c": "t", "y": "g", "g": "G", "t": "k", "k": "K", "K": "o", "p": "P",
         "m": "M", "l": "m", "r": "R", "R": "B", "b": "B", "s": "S", "S": "o", "u": "S", "G": "K"}
RGB2CH = {((v >> 16) & 255, (v >> 8) & 255, v & 255): k for k, v in PAL.items()}


class Pen:
    def __init__(self):
        self.img = Image.new("RGBA", (N * S, N * S), (0, 0, 0, 0))
        self.d = ImageDraw.Draw(self.img)
        self.ids = Image.new("I", (N * S, N * S), 0)
        self.di = ImageDraw.Draw(self.ids)
        self.groups = {}

    def _id(self, obj):
        if obj is False:
            return None
        if obj is True:
            obj = object()
        if obj not in self.groups:
            self.groups[obj] = len(self.groups) + 1
        return self.groups[obj]

    def _c(self, ch):
        v = PAL[ch]
        return ((v >> 16) & 255, (v >> 8) & 255, v & 255, 255)

    def _b(self, box):
        return [v * S for v in box]

    def _both(self, fn, obj, *args, **kw):
        getattr(self.d, fn)(*args, fill=self._c(kw.pop("ch")), **kw)
        i = self._id(obj)
        if i is not None:
            getattr(self.di, fn)(*args, fill=i, **kw)

    def ellipse(self, ch, *box, obj=True): self._both("ellipse", obj, self._b(box), ch=ch)
    def rect(self, ch, *box, obj=True): self._both("rectangle", obj, self._b(box), ch=ch)
    def rrect(self, ch, *box, r=1, obj=True): self._both("rounded_rectangle", obj, self._b(box), radius=r * S, ch=ch)
    def poly(self, ch, *pts, obj=True): self._both("polygon", obj, [(x * S, y * S) for x, y in pts], ch=ch)
    def line(self, ch, *pts, w=1, obj=False): self._both("line", obj, [(x * S, y * S) for x, y in pts], width=int(w * S), joint="curve", ch=ch)
    def dot(self, ch, x, y): self.rect(ch, x, y, x + 0.999, y + 0.999, obj=False)
    def pie(self, ch, box, a0, a1, obj=True): self._both("pieslice", obj, self._b(box), a0, a1, ch=ch)

    def pixelate(self):
        """Majority colour per cell, then outline + bottom/right shading."""
        grid = [["."] * N for _ in range(N)]
        idg = [[0] * N for _ in range(N)]
        px, pi = self.img.load(), self.ids.load()
        for gy in range(N):
            for gx in range(N):
                counts, icounts = {}, {}
                for sy in range(2, S, 4):
                    for sx in range(2, S, 4):
                        r, g, b, a = px[gx * S + sx, gy * S + sy]
                        key = RGB2CH.get((r, g, b)) if a else "."
                        counts[key] = counts.get(key, 0) + 1
                        i = pi[gx * S + sx, gy * S + sy]
                        icounts[i] = icounts.get(i, 0) + 1
                grid[gy][gx] = max(counts, key=counts.get)
                idg[gy][gx] = max(icounts, key=icounts.get)
        # inner outlines: an object's edge where it overlaps something behind it
        inner = [row[:] for row in grid]
        for y in range(N):
            for x in range(N):
                a = idg[y][x]
                if grid[y][x] == "." or a == 0:
                    continue
                for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                    nx, ny = x + dx, y + dy
                    if 0 <= nx < N and 0 <= ny < N and grid[ny][nx] != "." and idg[ny][nx] < a:
                        inner[y][x] = "o"
                        break
        grid = inner
        filled = lambda x, y: 0 <= x < N and 0 <= y < N and grid[y][x] not in ".o"
        out = [row[:] for row in grid]
        for y in range(N):
            for x in range(N):
                ch = grid[y][x]
                if ch == "." and any(filled(x + dx, y + dy) for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                    out[y][x] = "o"
                elif ch not in ".o" and (not filled(x, y + 1) or not filled(x + 1, y)) and ch in SHADE:
                    # shade only where the pixel meets the silhouette edge below/right
                    if not filled(x, y + 1):
                        out[y][x] = SHADE[ch]
        return ["".join(r) for r in out]


def bowl(p, body="w", band="u", top=13):
    p.poly(body, (1.2, top), (22.8, top), (19, 21), (5, 21), obj="bowl")
    p.poly(band, (1.9, top + 2.5), (22.1, top + 2.5), (21.6, top + 3.7), (2.4, top + 3.7), obj=False)
    p.rect(body, 7, 21, 17, 22, obj="bowl")


def galbi_jjim():
    p = Pen()
    p.ellipse("k", 2.5, 6, 21.5, 16)
    p.rrect("K", 4, 8, 11, 12.5, r=1.5)
    p.rrect("K", 12, 7, 19.5, 11.5, r=1.5)
    p.rrect("k", 5, 8.3, 10, 10, r=0.8, obj=False)
    p.rrect("k", 13, 7.3, 18.5, 9, r=0.8, obj=False)
    p.rect("c", 7, 2.5, 9, 9, obj="b1"); p.ellipse("c", 6.2, 1.5, 9.8, 4, obj="b1")
    p.rect("c", 14.5, 2, 16.5, 8, obj="b2"); p.ellipse("c", 13.7, 1, 17.3, 3.5, obj="b2")
    p.ellipse("p", 3.5, 11, 7.5, 13.5); p.ellipse("p", 15, 11, 19, 13.5)
    p.ellipse("b", 17.5, 8.5, 20, 11)
    p.ellipse("y", 10.5, 10.5, 13.5, 13)
    p.rect("l", 11, 8, 13, 9, obj=False); p.rect("l", 8, 12, 10, 13, obj=False)
    p.rect("s", 1, 13, 23, 14.6, obj="pot")
    p.poly("S", (1.5, 14.6), (22.5, 14.6), (19.5, 21.5), (4.5, 21.5), obj="pot")
    p.rect("s", 3, 15.5, 4, 18, obj=False)
    return p.pixelate()


def hainan_chicken_rice():
    p = Pen()
    p.ellipse("u", 0.5, 10, 23.5, 18.5, obj="plate")
    p.ellipse("c", 1.8, 10.6, 22.2, 17.4, obj=False)
    p.pie("w", (2, 3.5, 12, 15), 180, 360, obj="rice")
    p.rect("w", 2, 9, 12, 13, obj="rice")
    for x, y in ((4, 6), (7, 5), (9, 8), (5, 10), (10, 11), (3, 9)):
        p.dot("c", x, y)
    for i, x in enumerate((12.5, 15, 17.5, 20)):
        p.rrect("c", x, 6.5 + i * 0.3, x + 2.4, 13, r=0.6)
        p.rect("y", x, 6.5 + i * 0.3, x + 2.4, 8 + i * 0.3, obj=False)
    p.rect("l", 15, 5.5, 16, 6.5, obj=False); p.rect("l", 18, 5.5, 19, 6.5, obj=False)
    p.ellipse("l", 19, 13, 22, 15.5); p.dot("m", 20, 14)
    p.ellipse("R", 2.5, 17.5, 7.5, 21.5); p.dot("b", 4, 19)
    p.ellipse("l", 9, 18.5, 14, 22.5); p.dot("y", 11, 20)
    p.ellipse("K", 16, 18, 20.5, 22)
    return p.pixelate()


def spicy_wonton_chili_oil():
    p = Pen()
    bowl(p)
    p.ellipse("R", 1.2, 9.5, 22.8, 16.5)
    for i, box in enumerate(((9, 6, 16, 12), (3, 7.5, 10, 13.5), (14.5, 8, 21.5, 14))):
        p.ellipse("w", *box, obj=f"w{i}")
        cx = (box[0] + box[2]) / 2
        p.ellipse("c", cx - 1.2, box[1] - 1.2, cx + 1.2, box[1] + 1.2, obj=f"w{i}")
    for x, y in ((3, 14), (12, 13), (20, 12), (8, 14), (17, 15)):
        p.dot("b", x, y)
    for x, y in ((6, 13), (14, 14), (19, 15), (11, 9)):
        p.dot("l", x, y)
    return p.pixelate()


def beef_chow_fun():
    p = Pen()
    p.ellipse("u", 0.5, 14, 23.5, 22, obj="plate")
    p.ellipse("w", 1.8, 14.6, 22.2, 20.8, obj=False)
    p.ellipse("t", 2, 5.5, 22, 18.5)
    for y in (8, 11, 14):
        p.line("g", (3.5, y + 1), (8, y), (13, y + 1.5), (18, y), (21, y + 1), w=1.1)
    for box in ((5, 8.5, 10, 11), (13, 7, 18, 9.5), (8, 12.5, 13, 15), (15, 11.5, 20, 14)):
        p.ellipse("K", *box)
    for a, b in (((11, 7), (12.5, 9)), ((4, 13), (6, 14)), ((17, 15), (19.5, 15.5))):
        p.line("w", a, b, w=0.9)
    for x, y in ((7, 7), (14, 13), (10, 10), (19, 9), (5, 15)):
        p.dot("l", x, y)
    return p.pixelate()


def pork_bone_soup():
    p = Pen()
    p.line("c", (7, 3), (8.5, 12), w=2.2, obj="b1"); p.ellipse("c", 5.5, 1.5, 9, 4.5, obj="b1"); p.dot("r", 7, 2)
    p.line("c", (17.5, 2.5), (16, 12), w=2.2, obj="b2"); p.ellipse("c", 16, 1, 19.5, 4, obj="b2"); p.dot("r", 17, 2)
    p.ellipse("R", 1.5, 8.5, 22.5, 15.5)
    p.line("c", (8.2, 9), (8.6, 12), w=2.2, obj="b1x"); p.line("c", (16.2, 9), (16, 12), w=2.2, obj="b2x")
    p.ellipse("y", 10, 9, 14.5, 12.5)
    p.ellipse("m", 14.5, 11, 20, 14)
    for x, y in ((4, 11), (12, 13), (20, 10), (5, 13)):
        p.dot("b", x, y)
    p.rect("k", 1, 13, 23, 14.5, obj="pot")
    p.poly("K", (1.5, 14.5), (22.5, 14.5), (20, 21.5), (4, 21.5), obj="pot")
    return p.pixelate()


def lazy_bao():
    p = Pen()
    for box in ((2, 4.5, 10.5, 13), (13.5, 4.5, 22, 13)):
        p.ellipse("w", *box)
        cx = (box[0] + box[2]) / 2
        for dx in (-2, 0, 2):
            p.line("c", (cx, box[1] + 1.2), (cx + dx, box[1] + 3), w=0.7)
    p.rect("k", 1, 12, 23, 14, obj="st")
    p.rect("t", 1.5, 14, 22.5, 21, obj="st")
    p.rect("k", 1.5, 16.5, 22.5, 17.4, obj=False)
    p.ellipse("w", 7, 7, 17, 15.5)
    for dx in (-2.2, 0, 2.2):
        p.line("c", (12, 8.2), (12 + dx, 10.5), w=0.7)
    p.dot("l", 12, 7)
    return p.pixelate()


def chicken_udon_soup():
    p = Pen()
    bowl(p, body="K", band="k")
    p.ellipse("g", 1.2, 9.5, 22.8, 16.5)
    for off in (0, 1.6, 3.2):
        p.line("w", (3, 12 + off * 0.6), (7, 10.8 + off), (11, 12.5 + off * 0.5), (15, 11 + off), (20, 13 + off * 0.4), w=1)
    p.ellipse("y", 4, 9.5, 9, 12); p.ellipse("y", 6, 11.5, 10.5, 14)
    p.ellipse("w", 14.5, 9.5, 19, 13); p.ellipse("r", 16, 10.5, 17.5, 12, obj=False)
    for x, y in ((12, 10), (19, 14), (9, 15), (13, 14)):
        p.dot("l", x, y)
    return p.pixelate()


def sticky_rice_shumai():
    p = Pen()
    p.ellipse("u", 0.5, 14.5, 23.5, 22, obj="plate")
    p.ellipse("w", 1.8, 15, 22.2, 21, obj=False)
    for x0 in (2.5, 13):
        g = f"s{x0}"
        p.rrect("y", x0, 9, x0 + 8.5, 17.5, r=2, obj=g)
        for i in range(5):
            p.ellipse("y", x0 - 0.4 + i * 1.9, 6.6, x0 + 1.4 + i * 1.9, 8.4, obj=g)
        p.ellipse("k", x0 + 0.8, 7.5, x0 + 7.7, 11, obj=False)
        p.dot("K", x0 + 2, 8.5); p.dot("t", x0 + 5, 9); p.dot("c", x0 + 3.5, 9.5)
    return p.pixelate()


def beef_flatbread():
    p = Pen()
    p.rrect("g", 0.8, 12.5, 23.2, 17.5, r=2.5, obj="bot")
    p.rect("K", 1.5, 10, 22.5, 13.5)
    for x, y in ((3, 10), (8, 11), (13, 10), (18, 11), (21, 10), (6, 12), (16, 12)):
        p.dot("l", x, y)
    p.dot("p", 10, 11); p.dot("p", 19, 12)
    p.rrect("g", 0.8, 6, 23.2, 11, r=2.5, obj="top")
    for x in (4, 9, 14, 19):
        p.line("G", (x, 7.5), (x + 1.5, 9.5), w=1)
    return p.pixelate()


def shiitake_chicken():
    p = Pen()
    bowl(p)
    p.ellipse("t", 1.5, 7.5, 22.5, 16)
    for box in ((3, 10, 8, 14), (14, 10.5, 19, 14.5), (8, 12, 13, 15.5), (17, 8.5, 21, 11.5)):
        p.ellipse("k", *box)
    for box in ((4, 5.5, 10, 10), (12, 4.5, 18, 9), (8.5, 8.5, 13.5, 12)):
        p.ellipse("K", *box)
        cx, cy = (box[0] + box[2]) / 2, (box[1] + box[3]) / 2
        p.line("c", (cx - 1.2, cy - 0.8), (cx + 1.2, cy + 0.8), w=0.6)
        p.line("c", (cx - 1.2, cy + 0.8), (cx + 1.2, cy - 0.8), w=0.6)
    for x, y in ((6, 14), (15, 15), (20, 13), (11, 8)):
        p.dot("l", x, y)
    return p.pixelate()


SHAPES = {f.__name__: f for f in (
    galbi_jjim, hainan_chicken_rice, spicy_wonton_chili_oil, beef_chow_fun, pork_bone_soup,
    lazy_bao, chicken_udon_soup, sticky_rice_shumai, beef_flatbread, shiitake_chicken)}
