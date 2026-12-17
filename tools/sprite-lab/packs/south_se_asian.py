"""South and Southeast Asian savoury dishes."""
from kit import *
import math


# --- local helpers ------------------------------------------------------------------
def leaf(p, y0=13, y1=22, x0=0.5, x1=23.5):
    """Banana leaf laid under food."""
    p.ellipse("M", x0, y0, x1, y1, obj="leaf")
    p.ellipse("m", x0 + 1.2, y0 + 0.6, x1 - 1.2, y1 - 1.3, obj=False)
    p.line("l", (x0 + 2, y1 - 2.2), (x1 - 2, y1 - 2.6), w=0.6)


def steel_plate(p, y0=13, y1=22, x0=0.5, x1=23.5):
    p.ellipse("S", x0, y0, x1, y1, obj="steel")
    p.ellipse("s", x0 + 1.2, y0 + 0.7, x1 - 1.2, y1 - 1.3, obj=False)


def katori(p, x0, y0, x1, y1, fill, body="s", band=None):
    """Small side bowl: rim ellipse at the top, body down to y1."""
    g = ("kt", x0, y0)
    h = max(2.4, (x1 - x0) * 0.4)
    p.poly(body, (x0, y0 + h / 2), (x1, y0 + h / 2), (x1 - 1.3, y1), (x0 + 1.3, y1), obj=g)
    p.ellipse(body, x0, y0, x1, y0 + h, obj=g)
    p.ellipse(fill, x0 + 0.7, y0 + 0.5, x1 - 0.7, y0 + h - 0.4, obj=False)
    if band:
        p.rect(band, x0 + 0.6, y1 - 1.6, x1 - 0.6, y1 - 0.9, obj=False)


def chili(p, a, b, ch="b", stem="m", w=1.1):
    p.line(ch, a, b, w=w)
    p.dot(stem, int(a[0]), int(a[1]))


def shrimp(p, cx, cy, r=2.4, ch="r", dark="R", obj=None, a0=160, a1=420):
    """C-shaped curled shrimp with a fan tail."""
    obj = obj or ("sh", cx, cy)
    pts = [(cx + r * math.cos(math.radians(a)), cy + r * math.sin(math.radians(a)))
           for a in range(a0, a1 + 1, 20)]
    p.line(ch, *pts, w=2.1, obj=obj)
    ex, ey = pts[-1]
    p.poly(dark, (ex, ey), (ex + 1.6, ey - 1.4), (ex + 1.8, ey + 1.2), obj=obj)
    for a in (220, 280, 340):
        x, y = cx + r * math.cos(math.radians(a)), cy + r * math.sin(math.radians(a))
        p.dot(dark, int(x), int(y))


def drumstick(p, x, y, w=8, h=5.5, ch="k", hi=None, bone="c", left=False, obj=None):
    """Chicken leg: meaty oval with a bone knob sticking out to one side."""
    obj = obj or ("ds", x, y)
    if left:
        p.line(bone, (x + 1.5, y + h / 2), (x - 2, y + h / 2 - 1.2), w=1.4, obj=obj)
        p.ellipse(bone, x - 3.6, y + h / 2 - 2.6, x - 1, y + h / 2 + 0.2, obj=obj)
    else:
        p.line(bone, (x + w - 1.5, y + h / 2), (x + w + 2, y + h / 2 - 1.2), w=1.4, obj=obj)
        p.ellipse(bone, x + w + 1, y + h / 2 - 2.6, x + w + 3.6, y + h / 2 + 0.2, obj=obj)
    p.ellipse(ch, x, y, x + w, y + h, obj=obj)
    if hi:
        p.ellipse(hi, x + 1.5, y + 0.8, x + w * 0.55, y + 2, obj=False)


def basil(p, x, y, ch="M", w=2.6, h=1.6):
    p.ellipse(ch, x, y, x + w, y + h, obj=False)


def swirl(p, ch, cx, cy, rx=5, ry=2):
    pts = [(cx + rx * (1 - t / 540) * math.cos(math.radians(t)),
            cy + ry * (1 - t / 540) * math.sin(math.radians(t))) for t in range(0, 420, 30)]
    p.line(ch, *pts, w=0.7)


def teardrop(p, ch, cx, cy, length, width, angle, obj=True):
    """Naan-like teardrop: round end at (cx, cy), pointing along angle (degrees)."""
    a = math.radians(angle)
    ux, uy = math.cos(a), math.sin(a)
    vx, vy = -uy, ux
    pts = []
    for t in range(90, 271, 15):
        r = math.radians(t)
        pts.append((cx + ux * math.cos(r) * width / 2 + vx * math.sin(r) * width / 2,
                    cy + uy * math.cos(r) * width / 2 + vy * math.sin(r) * width / 2))
    pts.append((cx + ux * length, cy + uy * length))
    p.poly(ch, *pts, obj=obj)


# --- Southeast Asian ----------------------------------------------------------------
@dish("Banh Mi", "banh mi", "banhmi", "vietnamese sandwich", "vietnamese baguette", "banh mi sandwich")
def banh_mi():
    p = Pen()
    p.ellipse("g", 0.5, 11, 23.5, 17.5, obj="bot")
    p.rrect("r", 2.5, 9, 21.5, 12.8, r=1.2, obj="fill")
    p.line("p", (4, 12), (8, 11.2), (12, 12), (16, 11.2), (20, 11.8), w=0.9)
    p.line("l", (5, 10), (10, 9.8), (15, 10.4), (20, 10), w=0.7)
    for x, y in ((15, 4), (18, 5), (20.5, 7)):
        p.ellipse("l", x, y, x + 3, y + 2.6, obj="herb")
    p.ellipse("m", 19.5, 5.5, 22.5, 8, obj="herb")
    p.ellipse("g", 1.5, 5.5, 21.5, 11.5, obj="top")
    p.ellipse("y", 7, 6.2, 15, 7.6, obj=False)
    for x in (7, 10.5, 14):
        p.line("G", (x, 6.5), (x + 1.8, 9.5), w=0.7)
    # paper sleeve around the left end
    p.poly("c", (0.5, 7.5), (5, 6.5), (6, 18), (1, 18.5), obj="paper")
    p.line("t", (1.5, 15.5), (5.6, 15), w=0.7)
    return p.pixelate()


@dish("Fresh Spring Rolls", "goi cuon", "summer roll", "fresh spring roll", "rice paper roll",
      "salad roll", "vietnamese spring roll", "nem cuon", "popiah")
def goi_cuon():
    p = Pen()
    plate(p, 12, 21.5)
    for i, (x, y) in enumerate(((1.5, 5.5), (3, 10.5))):
        g = f"roll{i}"
        p.rrect("c", x, y, x + 14, y + 6.5, r=3, obj=g)
        p.rect("l", x + 1, y + 4, x + 13, y + 5.2, obj=False)
        for sx in (x + 2, x + 7.5):
            p.pie("r", (sx, y + 1.2, sx + 4.5, y + 6.2), 180, 360, obj=False)
            p.line("R", (sx + 1.5, y + 1.8), (sx + 1.5, y + 3.6), w=0.6)
            p.line("R", (sx + 3, y + 1.8), (sx + 3, y + 3.6), w=0.6)
    katori(p, 15, 8.5, 22.5, 17, "k", body="K")
    dots(p, "t", ((17, 10), (19, 9), (20, 10)))
    p.dot("b", 18, 10)
    return p.pixelate()


@dish("Satay", "satay", "sate", "sate ayam", "sate babi", "satay skewer", "chicken satay", "beef satay")
def satay():
    p = Pen()
    plate(p, 12, 22)
    for i, (y, x0) in enumerate(((6.5, 0.8), (12, 2))):
        p.line("t", (x0, y + 2), (x0 + 21, y - 1), w=0.9)
        for j in range(3):
            cx = x0 + 7.5 + j * 4.6
            cy = y + 2 - (cx - x0) * 3 / 21
            p.rrect("k", cx - 2, cy - 2, cx + 2, cy + 2, r=1)
            p.rect("R", cx - 1.2, cy - 1.4, cx + 0.8, cy - 0.6, obj=False)
            p.dot("K", int(cx + 0.5), int(cy + 0.6))
    katori(p, 15.5, 15, 22.5, 21.5, "P", body="w")
    dots(p, "t", ((17, 16), (19, 16), (20, 17)))
    return p.pixelate()


@dish("Thai Green Curry", "green curry", "thai green curry", "gaeng keow wan", "kaeng khiao wan",
      "gaeng kiew wan", "green curry chicken")
def thai_green_curry():
    p = Pen()
    bowl(p, body="w", band="M")
    p.ellipse("l", 1.2, 9.5, 22.8, 16.5)
    swirl(p, "c", 10, 13, 6, 2.2)
    p.rrect("t", 3.5, 10.5, 7.5, 12.5, r=0.8, obj=False)
    p.rrect("t", 11, 13.5, 15, 15.5, r=0.8, obj=False)
    chili(p, (8.5, 10.5), (11.5, 11.3), w=1.1)
    chili(p, (4, 14.5), (6.5, 15.3), w=1)
    basil(p, 13, 10.3, ch="M", w=3.4, h=1.7)
    p.line("w", (17, 12), (22.5, 4), w=1.5, obj="spoon")
    p.ellipse("w", 14.5, 11, 20.5, 15, obj="spoon")
    p.ellipse("l", 15.5, 11.7, 19.5, 14.1, obj=False)
    return p.pixelate()


@dish("Thai Red Curry", "red curry", "thai red curry", "panang", "panang curry", "penang curry",
      "phanaeng", "gaeng phed", "kaeng phet", "thai curry", "red curry chicken")
def thai_red_curry():
    p = Pen()
    deep_bowl(p, body="w", band="u", top=11.5)
    p.ellipse("R", 2.2, 8.5, 21.8, 14.5)
    swirl(p, "c", 12, 11.4, 6.5, 2)
    p.rrect("t", 4, 9.5, 8, 11.5, r=0.8, obj=False)
    p.rrect("t", 15, 11.5, 19, 13.5, r=0.8, obj=False)
    p.rect("y", 9.5, 12.3, 12.5, 13.3, obj=False)
    p.rect("y", 14, 9.3, 17, 10.3, obj=False)
    basil(p, 5.5, 12, ch="M", w=3.4, h=1.7)
    basil(p, 17.5, 9.8, ch="m", w=3, h=1.5)
    chili(p, (10, 9.5), (12.5, 10.3), ch="b", w=1.1)
    p.ellipse("M", 14.5, 5, 19, 8.5)
    p.ellipse("m", 17.5, 6.5, 21.5, 9.5)
    return p.pixelate()


@dish("Massaman Curry", "massaman", "matsaman", "mussaman", "massaman curry", "yellow curry", "thai yellow curry")
def massaman():
    p = Pen()
    p.ellipse("k", 1.5, 8.5, 22.5, 15.5)
    for box in ((3, 9, 8.5, 13), (13, 8, 18.5, 12)):
        p.rrect("y", *box, r=1)
        p.rect("g", box[0], box[3] - 1, box[2], box[3], obj=False)
    p.rrect("K", 8, 10.5, 13, 14, r=1)
    dots(p, "t", ((10, 9), (19, 12), (5, 13), (12, 14), (20, 10)))
    p.line("K", (15.5, 4), (19, 11), w=1.4, obj="cin")
    p.line("k", (16.2, 4.5), (19.2, 10.5), w=0.5)
    dots(p, "p", ((7, 14), (15, 13)))
    pot(p, rim="p", body="P", top=13)
    return p.pixelate()


@dish("Tom Yum", "tom yum", "tom yam", "tomyum", "tom yum goong", "tom yum kung", "tom kha", "tom kha gai")
def tom_yum():
    p = Pen()
    deep_bowl(p, body="S", band="s", top=11.5)
    p.ellipse("p", 2.2, 8.5, 21.8, 14.5)
    dots(p, "R", ((4, 11), (10, 13), (18, 12), (13, 10)))
    shrimp(p, 7, 7.5, r=2.6)
    shrimp(p, 16, 7, r=2.6)
    p.line("l", (10, 3), (12, 11), w=1.1)
    p.ellipse("c", 3, 10.5, 6.5, 13); p.ellipse("c", 17.5, 10.5, 21, 13)
    chili(p, (11.5, 12.5), (15, 11.5), w=1)
    p.ellipse("M", 19, 8, 22, 10)
    return p.pixelate()


@dish("Laksa", "laksa", "curry laksa", "curry mee", "laksa lemak", "assam laksa", "laksa noodle")
def laksa():
    p = Pen()
    bowl(p, body="K", band="k")
    p.ellipse("p", 1.2, 9.5, 22.8, 16.5)
    for off in (0, 1.6):
        p.line("y", (2.5, 13.8 + off), (7, 12.8 + off), (12, 14 + off), (17, 12.8 + off), (21.5, 13.8 + off), w=1)
    egg_half(p, 11.5, 10.5, rx=3.4, ry=2.5)
    for box in ((3, 9.5, 7, 13), (16, 9.5, 20, 13)):
        p.rrect("g", *box, r=0.8)
        p.dot("y", int(box[0] + 1), int(box[1] + 1))
    p.ellipse("b", 17, 6.5, 21, 10)
    p.dot("R", 19, 8)
    dots(p, "l", ((8, 12), (15, 13), (5, 15), (19, 15)))
    return p.pixelate()


@dish("Nasi Lemak", "nasi lemak", "coconut rice", "nasi uduk")
def nasi_lemak():
    p = Pen()
    leaf(p, 11, 22)
    mound(p, "w", 3, 12.5, 7, 15.5)
    dots(p, "c", ((6, 9), (9, 10), (5, 13), (10, 13)))
    p.ellipse("R", 12, 8.5, 18.5, 13)
    dots(p, "b", ((14, 10), (16, 11)))
    egg_half(p, 18.5, 14.5, rx=3, ry=2.2)
    p.ellipse("l", 2, 15.5, 6.5, 19); p.rect("w", 3, 16.5, 5.5, 17.5, obj=False)
    dots(p, "t", ((8, 17), (10, 18), (12, 17), (9, 19), (13, 19)))
    dots(p, "k", ((11, 19), (14, 18), (7, 18)))
    return p.pixelate()


@dish("Chicken Adobo", "chicken adobo", "filipino adobo", "pork adobo", "adobong manok", "adobong baboy",
      "adobong", "soy vinegar chicken")
def chicken_adobo():
    p = Pen()
    p.ellipse("K", 1.5, 8.5, 22.5, 15.5)
    for i, (x, y, bx, by) in enumerate(((4, 9, 2.5, 3.5), (12, 8.5, 18.5, 2.5))):
        g = f"leg{i}"
        mx, my = x + 3.5, y + 2.5
        p.line("c", (mx, my), (bx, by), w=1.5, obj=g)
        p.ellipse("c", bx - 1.5, by - 1.4, bx + 1.5, by + 1.4, obj=g)
        p.ellipse("k", x, y, x + 7.5, y + 5.5, obj=g)
        p.ellipse("t", x + 1.5, y + 0.8, x + 4, y + 2, obj=False)
    p.pie("m", (8, 11.5, 14, 16), 180, 360)
    p.line("M", (9, 13.7), (13, 13.7), w=0.5)
    dots(p, "c", ((3, 13), (20, 13), (16, 14)))
    pot(p, rim="w", body="u", top=13)
    return p.pixelate()


@dish("Pancit", "pancit", "pansit", "pancit canton", "pancit bihon", "pancit palabok", "pancit malabon",
      "bihon", "bee hoon", "mee hoon", "singapore noodle")
def pancit():
    p = Pen()
    plate(p, 13, 22, rim="b")
    p.ellipse("k", 2, 7, 21.5, 18.5)
    for i, y in enumerate((8.6, 10.2, 11.8, 13.4, 15, 16.6)):
        x0 = 3.5 if i in (0, 5) else 2.8
        x1 = 20 if i in (0, 5) else 20.8
        p.line("y", (x0, y + 0.6), (x0 + 3, y), (x0 + 6, y + 0.7), (x0 + 9, y), (x0 + 12, y + 0.7), (x1, y), w=0.8)
    for ch, a, b in (("p", (6, 9.5), (9, 10.5)), ("l", (12.5, 8.5), (15.5, 9.5)), ("p", (12, 14.5), (15, 14)),
                     ("l", (5, 13.5), (8, 13)), ("r", (9, 12), (11.5, 12.5)), ("w", (15.5, 11.5), (18, 12))):
        p.line(ch, a, b, w=1.3)
    for x in (16.5, 19.5):
        p.ellipse("m", x, 16, x + 3.5, 19.5)
        p.ellipse("y", x + 0.7, 16.6, x + 2.8, 18.8, obj=False)
    return p.pixelate()


@dish("Lumpia", "lumpia", "lumpiang shanghai", "lumpiang", "filipino spring roll", "cha gio", "nem ran",
      "fried spring roll")
def lumpia():
    p = Pen()
    plate(p, 13, 22)
    for i, (x, y) in enumerate(((2, 13), (3, 10), (4, 7), (5.5, 4))):
        g = f"lp{i}"
        p.line("g", (x, y + 3), (x + 13, y), w=2.6, obj=g)
        p.ellipse("g", x - 1.2, y + 1.7, x + 1.3, y + 4.3, obj=g)
        p.ellipse("G", x + 11.8, y - 1.3, x + 14.3, y + 1.3, obj=g)
        p.line("y", (x + 2, y + 2.4), (x + 11, y + 0.3), w=0.6)
    katori(p, 15.5, 12, 22.5, 20, "R", body="w")
    dots(p, "b", ((17, 13), (19, 14), (20, 13)))
    return p.pixelate()


@dish("Beef Rendang", "rendang", "beef rendang", "chicken rendang", "randang")
def beef_rendang():
    p = Pen()
    bowl(p, body="c", band="b", top=13)
    for box in ((2.5, 8.5, 8.5, 13.5), (8, 6.5, 14.5, 12), (14, 8.5, 20.5, 13.5), (5.5, 4.5, 11.5, 9.5), (12, 4, 17.5, 8.5)):
        p.rrect("K", *box, r=1.5)
        p.rect("k", box[0] + 1.2, box[1] + 0.8, box[0] + 3, box[1] + 1.6, obj=False)
    dots(p, "t", ((5, 12), (11, 10), (17, 11), (9, 7), (14, 6)))
    p.line("l", (15.5, 10), (19, 8.5), w=0.9)
    p.line("l", (4, 7.5), (6, 9.5), w=0.9)
    chili(p, (18, 4.5), (20.5, 7.5))
    return p.pixelate()


@dish("Larb", "larb", "laab", "laap", "larb gai", "larb moo", "lettuce wrap", "lettuce cup")
def larb():
    p = Pen()
    plate(p, 13.5, 22)
    p.pie("l", (1, 4, 21, 17), 0, 180, obj="cup")
    for k in range(6):
        p.ellipse("l", 0.6 + k * 3.3, 9, 4.4 + k * 3.3, 12, obj="cup")
    p.pie("m", (3, 11, 19, 16.5), 20, 160, obj=False)
    mound(p, "t", 3.5, 18, 4.5, 11)
    dots(p, "k", ((6, 7), (9, 9), (12, 6), (15, 8), (7, 10), (13, 10), (10, 6), (16, 10)))
    dots(p, "v", ((8, 7), (14, 9)))
    dots(p, "b", ((11, 8), (5, 9)))
    p.ellipse("M", 9, 3.5, 12.5, 5.5, obj="mint")
    p.ellipse("m", 11.5, 4, 14.5, 6, obj="mint")
    lime(p, (16.5, 12.5, 23, 19))
    return p.pixelate()


@dish("Som Tam", "som tam", "som tum", "papaya salad", "green papaya salad", "tam mak hoong", "goi du du")
def som_tam():
    p = Pen()
    p.line("t", (14, 1.5), (18.5, 10), w=2.2, obj="pestle")
    p.ellipse("t", 12.8, 0.8, 16, 3.5, obj="pestle")
    p.ellipse("l", 2.5, 6.5, 21.5, 14)
    for y in (8, 9.5, 11, 12.5):
        p.line("y", (4, y + 0.5), (8, y), (12, y + 0.6), (17, y), (20, y + 0.4), w=0.5)
    for x, y in ((4.5, 9), (13, 8.5)):
        p.pie("b", (x, y, x + 4, y + 4), 180, 360)
        p.dot("r", int(x + 2), int(y + 1))
    p.line("m", (8, 11.5), (12, 10.5), w=1)
    dots(p, "t", ((10, 8), (17, 11), (7, 12)))
    p.rect("k", 2, 12, 22, 13.5, obj="mortar")
    p.poly("k", (2.5, 13.5), (21.5, 13.5), (17, 20), (7, 20), obj="mortar")
    p.rect("K", 3.2, 15, 20.8, 15.8, obj=False)
    p.rect("k", 7, 20, 17, 22, obj="mortar")
    return p.pixelate()


@dish("Bun Cha", "bun cha", "bun thit nuong", "vietnamese grilled pork", "nem nuong")
def bun_cha():
    p = Pen()
    # vermicelli nest and herbs behind the dipping bowl
    p.ellipse("w", 1.5, 3, 12.5, 12)
    for y in (5, 7, 9):
        p.line("c", (3, y), (5.5, y + 1), (8, y), (11, y + 1), w=0.6)
    p.ellipse("l", 13, 4, 19, 9); p.ellipse("m", 17, 5.5, 22.5, 10.5)
    bowl(p, body="w", band="u", top=13.5)
    p.ellipse("g", 1.2, 10, 22.8, 17)
    for box in ((3.5, 10.5, 9.5, 14.5), (10, 11, 16, 15)):
        p.rrect("K", *box, r=1.8)
        p.line("k", (box[0] + 1.5, box[1] + 1.2), (box[2] - 1.5, box[1] + 1.2), w=0.6)
    for x in (16.5, 18.5):
        p.rrect("p", x, 11, x + 1.6, 14, r=0.5)
    p.ellipse("y", 19.5, 12, 22, 14.5)
    dots(p, "b", ((9, 15), (13, 16)))
    return p.pixelate()


@dish("Khao Soi", "khao soi", "khao soy", "kao soi", "chiang mai noodle", "curry noodle soup")
def khao_soi():
    p = Pen()
    bowl(p, body="w", band="p")
    p.ellipse("g", 1.2, 9.5, 22.8, 16.5)
    for off in (0, 1.5):
        p.line("y", (2.5, 14 + off), (7, 13 + off), (12, 14.2 + off), (17, 13 + off), (21.5, 14 + off), w=0.9)
    dots(p, "p", ((3, 12), (20, 12), (14, 12)))
    drumstick(p, 13, 9.5, w=6.5, h=4.2, ch="k", hi="t")
    strands = (((4, 12), (6, 6.5)), ((5.5, 12), (9, 5.5)), ((8, 12), (8.5, 5)), ((10.5, 12), (7, 6)),
               ((12, 11.5), (10, 6.5)), ((3.5, 9), (12, 8.5)), ((4, 10.5), (12.5, 11)))
    for i, (a, b) in enumerate(strands):
        p.line("g" if i % 2 else "y", a, b, w=1.1, obj=f"st{i}")
    dots(p, "v", ((19, 13), (20, 14)))
    lime(p, (16.5, 4, 22.5, 10))
    return p.pixelate()


@dish("Sisig", "sisig", "pork sisig", "sizzling sisig", "sizzling plate", "tofu sisig")
def sisig():
    p = Pen()
    p.ellipse("k", 0.5, 12, 23.5, 21.5, obj="wood")
    p.rect("K", 2, 18, 22, 18.6, obj=False)
    p.ellipse("S", 1.5, 6, 22.5, 18, obj="iron")
    p.ellipse("R", 3, 7, 21, 16, obj=False)
    for box in ((4, 8.5, 7.5, 11), (13.5, 7.5, 17, 10), (16, 11.5, 19.5, 14), (5, 12, 8.5, 14.5), (10, 13, 13.5, 15.5), (8.5, 8, 11.5, 10)):
        p.rrect("t", *box, r=0.6)
    dots(p, "K", ((7, 10), (16, 9), (18, 13), (11, 14)))
    dots(p, "w", ((12, 11), (9, 12), (15, 13), (19, 9)))
    dots(p, "l", ((12, 9), (8, 15), (17, 11), (14, 14)))
    p.ellipse("y", 11.5, 9.5, 14.5, 12)
    p.dot("g", 13, 11)
    p.ellipse("m", 18.5, 3.5, 22.5, 7)
    p.ellipse("y", 19.3, 4.2, 21.7, 6.3, obj=False)
    return p.pixelate()


@dish("Pad Krapow", "pad krapow", "pad kra pao", "pad gaprao", "pad kaprao", "pad ka prao", "kra pao",
      "krapow", "gaprao", "kaprao", "thai basil chicken", "thai basil pork", "basil chicken", "holy basil")
def pad_krapow():
    p = Pen()
    plate(p, 13, 22)
    mound(p, "w", 2, 13, 6, 17.5)
    dots(p, "c", ((4, 9), (8, 8), (6, 13), (10, 12)))
    p.ellipse("k", 11, 10, 22.5, 18.5)
    dots(p, "K", ((13, 12), (16, 15), (19, 12), (20, 16), (14, 16)))
    for x, y in ((12.5, 13.5), (17, 11), (18, 15.5)):
        basil(p, x, y, ch="m")
    chili(p, (15, 16.5), (17.5, 15.5), w=0.9)
    p.ellipse("t", 3.5, 3, 13.5, 9.5)
    p.ellipse("w", 4.3, 3.6, 12.7, 8.7, obj=False)
    p.ellipse("g", 7, 4.6, 10.2, 7.4, obj=False)
    return p.pixelate()


@dish("Sinigang", "sinigang", "sinigang na baboy", "tamarind soup", "sour soup", "canh chua")
def sinigang():
    p = Pen()
    p.ellipse("y", 1.5, 8.5, 22.5, 15.5)
    p.line("c", (4, 13), (8, 12.5), (12, 13.3), w=0.6)
    for box in ((3, 9, 8, 12.5), (15.5, 9.5, 20.5, 13)):
        p.ellipse("w", *box)
        p.ellipse("c", box[0] + 1, box[1] + 1, box[2] - 1, box[3] - 1, obj=False)
    p.pie("b", (9, 8, 14, 14), 180, 360)
    p.rrect("k", 11, 11, 16.5, 14, r=1)
    p.rect("c", 12, 11.6, 15.5, 12.4, obj=False)
    for box in ((2.5, 12, 7.5, 15), (16.5, 12, 21.5, 15), (7, 12.5, 11, 15)):
        p.ellipse("M", *box)
        p.line("m", (box[0] + 1, (box[1] + box[3]) / 2), (box[2] - 1, (box[1] + box[3]) / 2), w=0.5)
    p.line("l", (4, 6.5), (18, 9), w=1.6, obj="sili")
    p.dot("M", 3, 6)
    pot(p, rim="s", body="S", top=13)
    return p.pixelate()


@dish("Mee Goreng", "mee goreng", "mi goreng", "mie goreng", "bakmi goreng", "bami goreng",
      "mee goreng mamak", "indomie")
def mee_goreng():
    p = Pen()
    p.rrect("k", 17, 13, 24, 15, r=0.8, obj="handle")
    p.ellipse("p", 1.5, 6.5, 19.5, 14.5)
    for y in (8, 10, 12):
        p.line("g", (3, y + 0.8), (7, y), (11, y + 0.9), (15, y), (18, y + 0.6), w=1)
    for box in ((4, 7, 7.5, 9.5), (12, 10.5, 15.5, 13)):
        p.rrect("y", *box, r=0.6)
    shrimp(p, 11, 8.3, r=1.6)
    p.line("l", (14, 8), (17.5, 9.5), w=1.1)
    p.line("m", (5, 12), (8, 12.5), w=1.1)
    lime(p, (15, 3.5, 21, 9.5))
    p.pie("S", (0.5, 3.5, 20.5, 22), 0, 180, obj="wok")
    p.line("s", (3.5, 15.5), (6.5, 18), w=0.6)
    return p.pixelate()


# --- South Asian --------------------------------------------------------------------
@dish("Butter Chicken", "butter chicken", "murgh makhani", "makhani", "tikka masala", "chicken tikka masala",
      "chicken tikka", "paneer tikka masala", "paneer butter masala", "paneer makhani")
def butter_chicken():
    p = Pen()
    p.ellipse("p", 2.5, 8.5, 21.5, 15)
    for box in ((4, 9, 8.5, 12.5), (13.5, 9, 18, 12.5), (8.5, 11, 13, 14)):
        p.rrect("R", *box, r=1.2)
        p.dot("B", int(box[0] + 1), int(box[1] + 1))
    swirl(p, "w", 12, 10.8, 5, 1.6)
    dots(p, "l", ((7, 13), (17, 13), (11, 9), (19, 11)))
    for x in (0, 21):
        p.ellipse("G", x, 12, x + 3, 16.5, obj="handi")
        p.ellipse("o", x + 1, 13.2, x + 2, 15.2, obj=False)
    p.rect("g", 2, 13, 22, 14.6, obj="handi")
    p.poly("g", (2.3, 14.6), (21.7, 14.6), (19, 21.5), (5, 21.5), obj="handi")
    p.rect("G", 3.5, 17, 20.5, 18, obj=False)
    return p.pixelate()


@dish("Indian Curry", "chicken curry", "lamb curry", "goat curry", "mutton curry", "beef curry", "rogan josh",
      "korma", "vindaloo", "curry", "jalfrezi", "madras curry", "balti", "bhuna", "karahi", "dopiaza",
      "keema", "kofta curry", "egg curry", "fish curry", "indian curry")
def indian_curry():
    p = Pen()
    p.ellipse("K", 6, 4.5, 23, 11.5)
    for box in ((8, 5.5, 12, 8.5), (14.5, 5, 18.5, 8), (17, 7.5, 21, 10.5)):
        p.rrect("k", *box, r=1)
    swirl(p, "c", 14, 8.5, 4, 1.3)
    dots(p, "l", ((11, 9), (19, 6), (13, 7), (21, 9)))
    p.rect("s", 5.5, 9, 23.5, 10.6, obj="bowl")
    p.poly("s", (5.9, 10.6), (23.1, 10.6), (20.5, 17.5), (8.5, 17.5), obj="bowl")
    p.rect("w", 20, 11.5, 21, 15, obj=False)
    # naan in front
    p.ellipse("y", 0.5, 11, 16, 21.5, obj="naan")
    p.poly("y", (12, 12.5), (17.5, 15), (13, 20), obj="naan")
    p.ellipse("g", 2.5, 12.5, 11, 15.5, obj=False)
    for x, y, w in ((3, 14.5, 1.8), (6.5, 12.5, 1.3), (9, 16, 2), (4.5, 18, 1.4), (12, 14, 1.3), (11, 18.5, 1.6)):
        p.ellipse("k", x, y, x + w, y + 1, obj=False)
    dots(p, "l", ((7, 16), (10, 13)))
    return p.pixelate()


@dish("Biryani", "biryani", "biriyani", "briyani", "dum biryani", "chicken biryani", "pulao", "pilau",
      "pulav", "nasi briyani")
def biryani():
    p = Pen()
    mound(p, "w", 2, 22, 4, 15)
    for i in range(26):
        x, y = 3 + (i * 7) % 18, 6 + (i * 5) % 8
        p.dot("p" if i % 3 == 0 else "y", x, y)
    drumstick(p, 6, 6, w=7, h=4.5, ch="k", hi="t", left=True)
    egg_half(p, 15.5, 8, rx=2.6, ry=2)
    dots(p, "K", ((11, 6), (19, 11), (5, 12), (13, 12)))
    dots(p, "l", ((10, 10), (17, 12), (20, 9)))
    p.rect("P", 1, 13, 23, 14.6, obj="handi")
    p.poly("P", (1.5, 14.6), (22.5, 14.6), (19.5, 21.5), (4.5, 21.5), obj="handi")
    p.rect("p", 3, 16.5, 21, 17.4, obj=False)
    return p.pixelate()


@dish("Dal", "dal", "daal", "dhal", "dal tadka", "tadka dal", "tarka dal", "dal fry", "lentil curry",
      "dal makhani", "masoor dal", "moong dal", "toor dal", "parippu")
def dal_tadka():
    p = Pen()
    p.ellipse("g", 2, 8.5, 22, 15.5)
    p.ellipse("y", 4, 9.5, 16, 13, obj=False)
    for a, b in (((4.5, 10.5), (9, 11.5)), ((13, 9), (17, 10.5))):
        chili(p, a, b, ch="b", stem="K", w=1.6)
    dots(p, "K", ((10, 10), (12, 13), (7, 13), (18, 12), (11, 11), (15, 12)))
    dots(p, "l", ((9, 12), (17, 13), (14, 14), (6, 12), (12, 10)))
    dots(p, "p", ((5, 13), (19, 11), (13, 13)))
    p.rect("s", 1.5, 13, 22.5, 14.6, obj="bowl")
    p.poly("s", (1.9, 14.6), (22.1, 14.6), (19, 21.5), (5, 21.5), obj="bowl")
    p.rect("w", 4.5, 15.5, 5.5, 19, obj=False)
    p.rect("S", 2.5, 16.8, 21.5, 17.5, obj=False)
    return p.pixelate()


@dish("Chana Masala", "chana masala", "channa masala", "chole", "chhole", "chole masala", "chana",
      "chickpea curry", "chickpea masala")
def chana_masala():
    p = Pen()
    bowl(p, body="w", band="b")
    p.ellipse("P", 1.2, 9.5, 22.8, 16.5)
    for x, y in ((3.5, 11.5), (6.5, 9.8), (10, 11.8), (13, 10), (16, 12), (18.5, 10.5), (7, 13.8), (13.5, 14), (4.5, 14.3), (17.5, 14.3), (10, 9.6)):
        p.ellipse("t", x, y, x + 2.6, y + 2.3, obj=False)
        p.dot("y", int(x + 0.6), int(y + 0.4))
    dots(p, "l", ((6, 12), (12, 13), (16, 11), (20, 13)))
    dots(p, "w", ((9, 14), (15, 12)))
    lime(p, (16, 4.5, 22.5, 11), rind="g", flesh="y")
    return p.pixelate()


@dish("Palak Paneer", "palak paneer", "saag paneer", "sag paneer", "saag", "palak", "saag aloo", "spinach curry")
def palak_paneer():
    p = Pen()
    p.ellipse("m", 2.5, 8.5, 21.5, 15.5)
    p.ellipse("M", 5, 12.5, 12, 15, obj=False)
    for x, y in ((4, 9.5), (9.5, 9), (15, 10), (12, 12)):
        p.rect("w", x, y, x + 3.6, y + 3)
        p.rect("y", x, y + 2.2, x + 3.6, y + 3, obj=False)
    swirl(p, "c", 11, 11.2, 4, 1.2)
    p.rect("p", 1.5, 13, 22.5, 14.6, obj="clay")
    p.poly("p", (1.9, 14.6), (22.1, 14.6), (19, 21.5), (5, 21.5), obj="clay")
    p.rect("P", 2.6, 16.8, 21.4, 17.6, obj=False)
    return p.pixelate()


@dish("Samosa", "samosa", "samsa", "samoosa", "singara", "samosa chaat")
def samosa():
    p = Pen()
    plate(p, 13, 22)
    for i, (x, y, w) in enumerate(((1.5, 7, 10), (11, 6.5, 10), (6, 10, 11))):
        g = f"sm{i}"
        p.poly("g", (x, y + 8), (x + w, y + 8), (x + w * 0.5, y), obj=g)
        p.line("G", (x + w * 0.5, y + 1), (x + w * 0.5, y + 7.5), w=0.6)
        p.line("y", (x + w * 0.5 - 1, y + 2.5), (x + 2, y + 7), w=0.6)
        dots(p, "G", ((int(x + 2), int(y + 7)), (int(x + w - 3), int(y + 7))))
    katori(p, 17, 15.5, 22.5, 21.5, "m", body="w")
    p.ellipse("K", 1.5, 17, 6, 21)
    return p.pixelate()


@dish("Naan", "naan", "nan bread", "garlic naan", "butter naan", "peshwari naan", "kulcha", "naan bread")
def naan():
    p = Pen()
    board(p, 13, 21)
    for i, (x, y) in enumerate(((1, 4), (8, 6.5))):
        g = f"nn{i}"
        p.ellipse("y", x, y, x + 12, y + 10, obj=g)
        p.poly("y", (x + 9, y + 1.5), (x + 15, y + 1), (x + 11, y + 8), obj=g)
        p.ellipse("g", x + 2, y + 2, x + 9, y + 5, obj=False)
        for dx, dy, ww in ((2.5, 5, 1.8), (6, 2.5, 1.3), (8, 6.5, 2), (4, 7.5, 1.2), (10, 3.5, 1.4)):
            p.ellipse("k", x + dx, y + dy, x + dx + ww, y + dy + 1, obj=False)
        dots(p, "l", ((int(x + 5), int(y + 5)), (int(x + 9), int(y + 5))))
    return p.pixelate()


@dish("Dosa", "dosa", "masala dosa", "dosai", "thosai", "rava dosa", "mysore masala dosa", "uttapam")
def dosa():
    p = Pen()
    steel_plate(p, 9, 22)
    p.rrect("g", 1, 5, 23, 11, r=3, obj="dosa")
    p.ellipse("y", 0.8, 5, 5, 11, obj="dosa")
    p.ellipse("G", 1.7, 6.1, 4.1, 9.9, obj=False)
    for x in (8, 12, 16, 20):
        p.line("G", (x, 5.8), (x - 1, 10.3), w=0.5)
    p.line("y", (6, 6.1), (21, 6.1), w=0.6)
    p.ellipse("w", 2.5, 13.5, 10, 18.5, obj=False)
    dots(p, "l", ((4, 15), (6, 16), (8, 15)))
    katori(p, 11, 12.5, 21.5, 21.5, "p", body="w", band="u")
    dots(p, "l", ((14, 14), (17, 15)))
    dots(p, "y", ((16, 14), (19, 14)))
    return p.pixelate()


@dish("Idli Sambar", "idli", "idly", "idli sambar", "sambar", "sambhar")
def idli_sambar():
    p = Pen()
    leaf(p, 11, 22)
    for i, (x, y) in enumerate(((1.5, 8), (7.5, 6.5), (4, 12.5))):
        g = f"id{i}"
        p.pie("w", (x, y, x + 8.5, y + 7), 180, 360, obj=g)
        p.rect("c", x, y + 3.5, x + 8.5, y + 4.8, obj=g)
    katori(p, 13.5, 11, 23, 19.5, "p", body="s")
    dots(p, "l", ((16, 12), (19, 13)))
    dots(p, "y", ((18, 12), (21, 13)))
    return p.pixelate()


@dish("Tandoori Chicken", "tandoori", "tandoori chicken", "tandoori murgh", "chicken tandoori")
def tandoori_chicken():
    p = Pen()
    plate(p, 13, 22)
    p.ellipse("l", 2, 11, 21, 17)
    drumstick(p, 2.5, 5.5, w=10, h=6.5, ch="R", hi="r")
    drumstick(p, 9, 10, w=9.5, h=6, ch="R", hi="r", left=False)
    for x, y in ((5, 8), (8, 10), (12, 13), (15, 14)):
        p.line("B", (x, y), (x + 1.5, y - 1), w=0.7)
    lime(p, (15.5, 3.5, 22.5, 10.5), rind="g", flesh="y")
    p.pie("v", (2, 15, 8, 20), 180, 360, obj=False)
    p.pie("r", (3, 16, 7, 19.5), 180, 360, obj=False)
    return p.pixelate()


@dish("Pakora", "pakora", "pakoda", "bhaji", "onion bhaji", "bhajia", "bajji", "onion pakora", "vegetable pakora")
def pakora():
    p = Pen()
    paper_wrap(p, top=12.5)
    for i, (x, y) in enumerate(((3.5, 8.5), (10, 9), (15, 8), (6.5, 4), (12, 3.5))):
        g = f"pk{i}"
        for dx, dy in ((0, 1), (2, 0), (3.5, 1.5), (1, 3), (3, 3.2)):
            p.ellipse("G", x + dx, y + dy, x + dx + 3, y + dy + 2.6, obj=g)
        p.dot("g", int(x + 2), int(y + 1))
        p.dot("g", int(x + 4), int(y + 2))
        p.dot("l", int(x + 1), int(y + 3))
    katori(p, 16, 15, 22.5, 21.5, "l", body="w")
    return p.pixelate()


@dish("Aloo Gobi", "aloo gobi", "aloo gobhi", "gobi aloo", "aloo", "gobi masala", "jeera aloo",
      "bombay potato", "bombay aloo", "aloo matar", "sabzi", "sabji")
def aloo_gobi():
    p = Pen()
    p.ellipse("y", 3, 7.5, 21, 14.5)
    for i, (x, y) in enumerate(((3.5, 4.5), (12, 4))):
        g = f"cf{i}"
        p.rect("c", x + 2.5, y + 4.5, x + 4.5, y + 7, obj=g)
        for dx, dy in ((0, 2), (2.2, 0.5), (4.4, 2), (1.2, 3.5), (3.4, 3.5)):
            p.ellipse("c", x + dx, y + dy, x + dx + 3.2, y + dy + 3, obj=(g, dx))
        p.dot("y", int(x + 2), int(y + 4))
    for box in ((8.5, 9.5, 12, 12.5), (16, 9.5, 19.5, 12.5), (4, 10, 7.5, 13)):
        p.rect("g", *box)
        p.rect("y", box[0], box[1], box[2], box[1] + 1, obj=False)
    dots(p, "l", ((11, 8), (14, 12), (19, 8), (7, 9)))
    for x in (0, 20.5):
        p.ellipse("S", x, 12, x + 3.5, 16, obj="kadai")
        p.ellipse("o", x + 1.2, 13.2, x + 2.3, 14.8, obj=False)
    p.pie("S", (2, 4.5, 22, 22), 0, 180, obj="kadai")
    p.rect("s", 2.5, 13, 21.5, 13.8, obj=False)
    return p.pixelate()


@dish("Thali", "thali", "thaali", "indian platter", "indian set meal")
def thali():
    p = Pen()
    p.ellipse("S", 0.5, 5, 23.5, 22, obj="tray")
    p.ellipse("s", 1.6, 5.8, 22.4, 20.6, obj=False)
    for x, fill in ((2, "y"), (9, "R"), (16, "m")):
        katori(p, x, 5.5, x + 6.5, 11.5, fill, body="w")
    mound(p, "w", 3, 11.5, 11, 18)
    dots(p, "c", ((5, 13), (8, 15)))
    p.ellipse("t", 11.5, 12, 21, 19)
    dots(p, "k", ((13, 14), (17, 15), (15, 17), (19, 16)))
    return p.pixelate()


@dish("Paratha", "paratha", "parantha", "aloo paratha", "lachha paratha", "roti", "chapati", "chapatti",
      "phulka", "parotta", "kerala parotta", "malabar parotta", "roti canai", "roti prata")
def paratha():
    p = Pen()
    plate(p, 13, 22)
    for i, (x, y) in enumerate(((2.5, 9), (1, 5.5))):
        p.ellipse("g", x, y, x + 20, y + 10)
        p.ellipse("y", x + 1.5, y + 0.8, x + 18.5, y + 8.2, obj=False)
    for x, y, w in ((4, 8, 2.5), (9, 6.5, 1.5), (14, 8.5, 2.2), (17.5, 10.5, 1.5), (6, 11.5, 1.8),
                    (11.5, 11, 1.4), (15, 13, 1.6), (8.5, 13.5, 1.2), (12, 8, 1.6), (17, 7.5, 1.4)):
        p.ellipse("G", x, y, x + w, y + 1.1, obj=False)
    dots(p, "k", ((5, 9), (15, 9), (12, 12), (7, 12), (10, 10)))
    dots(p, "l", ((8, 10), (14, 11)))
    p.ellipse("R", 17.5, 16, 22.5, 20)
    dots(p, "p", ((19, 17), (20, 18)))
    return p.pixelate()


@dish("Chole Bhature", "chole bhature", "chole bhatura", "bhature", "bhatura", "chana bhatura",
      "puri", "poori", "chole puri", "puri bhaji")
def chole_bhature():
    p = Pen()
    steel_plate(p, 12, 22)
    p.ellipse("y", 1, 2, 16, 15)
    p.ellipse("c", 4, 3.5, 10, 7, obj=False)
    p.ellipse("g", 3, 11, 14, 14.5, obj=False)
    dots(p, "g", ((12, 5), (13, 9), (6, 10)))
    katori(p, 13, 11, 22.5, 20, "P", body="S")
    dots(p, "t", ((15, 12), (17, 13), (19, 12), (20, 14), (16, 14)))
    p.line("m", (2, 18), (8, 17), w=1.1)
    p.pie("v", (7, 16.5, 11, 20), 180, 360, obj=False)
    return p.pixelate()


@dish("Pav Bhaji", "pav bhaji", "paav bhaji", "pav bhaaji")
def pav_bhaji():
    p = Pen()
    plate(p, 12.5, 22)
    for x in (12, 17):
        p.rrect("g", x, 3, x + 5.5, 10.5, r=1.5, obj="pav")
        p.rect("y", x + 0.8, 3.5, x + 4.7, 5, obj=False)
    p.rect("y", 12, 8.5, 22.5, 10.5, obj="pav")
    p.ellipse("R", 2, 9, 17, 18)
    p.ellipse("p", 4, 10, 12, 13, obj=False)
    p.rrect("y", 7.5, 9, 11.5, 12, r=0.6)
    p.rect("w", 8, 9.5, 9.5, 10.2, obj=False)
    dots(p, "w", ((4, 14), (6, 15), (13, 14), (15, 13)))
    dots(p, "l", ((5, 13), (12, 16), (14, 15)))
    lime(p, (16.5, 12.5, 23, 19), rind="g", flesh="y")
    return p.pixelate()


@dish("Vada Pav", "vada pav", "vada pao", "wada pav", "batata vada", "bombay burger")
def vada_pav():
    p = Pen()
    p.rrect("c", 1, 15, 23, 21.5, r=1, obj="paper")
    p.rrect("y", 3, 13, 17, 18.5, r=2)
    p.ellipse("G", 2, 9, 18, 15)
    dots(p, "g", ((5, 11), (9, 10), (13, 11), (15, 13)))
    p.rect("l", 3.5, 12.5, 16.5, 13.6, obj=False)
    p.rrect("g", 3, 4, 17, 11.5, r=3)
    p.rect("y", 6, 5, 12, 6, obj=False)
    dots(p, "c", ((8, 7), (11, 8), (14, 6)))
    for i, x in enumerate((18.5, 20.5)):
        p.line("m", (x, 17), (x + 1.5, 8), w=1.4, obj=f"gc{i}")
        p.dot("M", int(x + 1), 7)
    return p.pixelate()
