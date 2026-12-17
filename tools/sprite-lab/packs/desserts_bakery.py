"""Desserts, pastries and breads from every cuisine."""
from kit import *


# --- helpers -------------------------------------------------------------------------
A0, B0, C0 = (1.5, 13.5), (9.5, 7), (22.5, 9.5)


def wedge(p, layers, top, rim=None, A=A0, B=B0, C=C0, obj="cake"):
    """Cake/pie slice: triangle top face A-B-C, front cut face below A-C showing layers.
    layers: [(colour, thickness), ...] from top to bottom."""
    h = sum(t for _, t in layers)
    p.poly(top, A, B, C, obj=obj)
    p.poly(layers[0][0], A, C, (C[0], C[1] + h), (A[0], A[1] + h), obj=obj)
    y = 0
    for ch, t in layers:
        p.poly(ch, (A[0], A[1] + y), (C[0], C[1] + y), (C[0], C[1] + y + t), (A[0], A[1] + y + t), obj=False)
        y += t
    if rim:  # frosting/crust on the outer end, seen edge-on
        p.poly(rim, (C[0] - 1.6, C[1] - 0.6), (C[0], C[1] - 0.2), (C[0], C[1] + h), (C[0] - 1.6, C[1] + h + 0.2), obj=False)
    return h


def small_plate(p, y0=16.5, y1=23, rim="u", inner="w"):
    p.ellipse(rim, 0.5, y0, 23.5, y1, obj="plate")
    p.ellipse(inner, 1.8, y0 + 0.6, 22.2, y1 - 1.2, obj=False)


def strawberry(p, x, y, s=3.2, ch="b", obj=True):
    p.poly(ch, (x, y), (x + s, y), (x + s / 2, y + s * 1.15), obj=obj)
    p.ellipse(ch, x, y - s * 0.35, x + s, y + s * 0.55, obj=obj)
    p.rect("l", x + s * 0.25, y - s * 0.55, x + s * 0.75, y - s * 0.15, obj=False)
    p.dot("y", int(x + s / 2), int(y + s * 0.35))


def dollop(p, x, y, w=4.5, ch="w", obj=True):
    p.ellipse(ch, x, y, x + w, y + w * 0.6, obj=obj)
    p.ellipse(ch, x + w * 0.25, y - w * 0.35, x + w * 0.75, y + w * 0.2, obj=obj)


def cherry(p, x, y, r=1.5, stem=True):
    if stem:
        p.line("M", (x + r, y), (x + r + 1.5, y - 2.5), w=0.6)
    p.ellipse("b", x, y - 0.2, x + 2 * r, y + 2 * r - 0.2)
    p.dot("r", int(x + 0.5), int(y + 0.4))


def liner(p, x0, x1, top, bottom=21.5, ch="u", pleat="S", inset=1.5):
    p.poly(ch, (x0, top), (x1, top), (x1 - inset, bottom), (x0 + inset, bottom), obj="liner")
    n = 5
    for i in range(1, n):
        xt = x0 + (x1 - x0) * i / n
        xb = x0 + inset + (x1 - x0 - 2 * inset) * i / n
        p.line(pleat, (xt, top + 0.6), (xb, bottom - 0.4), w=0.6)


def ramekin(p, top=12, ch="w", band="u", x0=2, x1=22, h=7):
    p.rect(ch, x0, top + 1.5, x1, top + h, obj="ram")
    for i in range(int(x0) + 1, int(x1), 2):
        p.line("c", (i + 0.5, top + 2.5), (i + 0.5, top + h - 0.5), w=0.5)
    if band:
        p.rect(band, x0, top + h - 1.5, x1, top + h - 0.6, obj=False)


def tall_glass_cup(p, x0=5, x1=19, y0=5, y1=17, foot=True, ch="c"):
    """Sundae/parfait glass: bowl from y0..y1, then a stem and foot."""
    p.poly(ch, (x0, y0), (x1, y0), (x1 - 2.5, y1), (x0 + 2.5, y1), obj="glass")
    if foot:
        p.rect(ch, 10.8, y1, 13.2, 21, obj="glass")
        p.ellipse(ch, 6.5, 20, 17.5, 23, obj="glass")


# --- cakes ---------------------------------------------------------------------------
@dish("Chocolate Cake", "chocolate cake", "chocolate layer cake", "devils food cake", "devils food",
      "chocolate fudge cake", "black forest cake", "black forest gateau", "chocolate torte")
def chocolate_cake():
    p = Pen()
    small_plate(p, 15, 23)
    wedge(p, [("K", 2.2), ("c", 1), ("K", 2), ("c", 1), ("K", 2)], "K", rim="o")
    p.poly("k", (3.5, 13.2), (9.6, 8.3), (20, 10), obj=False)  # glossy top
    p.line("K", (4, 13.3), (20.5, 10.1), w=0.8)
    cherry(p, 9.5, 7.5, 1.7)
    dollop(p, 13, 7.6, 4, ch="c", obj="cream")
    return p.pixelate()


@dish("Birthday Cake", "birthday cake", "celebration cake", "layer cake", "funfetti cake", "sprinkle cake",
      "confetti cake", "vanilla cake", "buttercream cake")
def birthday_cake():
    p = Pen()
    p.ellipse("w", 0.8, 16.5, 23.2, 21.5, obj="stand")
    p.ellipse("u", 1.5, 18.5, 22.5, 21.2, obj=False)
    p.rect("w", 10.5, 20, 13.5, 22.5, obj="stand")
    p.rect("r", 3, 9.5, 21, 18.5, obj="cake")
    p.ellipse("r", 3, 15.5, 21, 20.5, obj="cake")
    p.ellipse("w", 3, 6.5, 21, 12.5, obj="cake")
    for x, d in ((4, 2.5), (6.5, 4), (9, 2), (11.5, 3.5), (14, 2.2), (16.5, 4), (19, 2.5)):
        p.rrect("w", x, 10, x + 1.6, 10.5 + d, r=0.8, obj=False)
    dots(p, "b", ((6, 16), (12, 17), (17, 15)))
    dots(p, "u", ((9, 15), (15, 17), (19, 17)))
    dots(p, "g", ((5, 14), (13, 14)))
    for x, ch in ((7, "u"), (11.5, "b"), (16, "l")):
        p.rect(ch, x, 4, x + 1.2, 9, obj=False)
        p.ellipse("g", x - 0.3, 1.2, x + 1.5, 3.8, obj=False)
    return p.pixelate()


@dish("Cheesecake", "cheesecake", "cheese cake", "new york cheesecake", "basque cheesecake",
      "japanese cheesecake", "burnt basque cheesecake", "strawberry cheesecake", "no bake cheesecake")
def cheesecake():
    p = Pen()
    small_plate(p, 15, 23)
    wedge(p, [("c", 6), ("k", 2)], "c", rim="y")
    p.poly("b", (3.5, 13.2), (9.6, 8.1), (21, 9.9), obj=False)
    for x, d in ((5, 2), (9, 3), (13, 1.8), (17, 2.6)):
        p.rrect("b", x, 12.6 - (x - 1.5) * 0.11, x + 1.4, 12.6 - (x - 1.5) * 0.11 + d, r=0.7, obj=False)
    strawberry(p, 11, 6, 3.4)
    return p.pixelate()


@dish("Carrot Cake", "carrot cake", "hummingbird cake", "spice cake", "cream cheese frosting")
def carrot_cake():
    p = Pen()
    small_plate(p, 15, 23)
    wedge(p, [("w", 1.5), ("p", 2), ("w", 1), ("p", 2), ("w", 1)], "w", rim="w")
    scatter(p, "P", (5, 15, 20, 18), 6, seed=3)
    p.poly("p", (10, 10.5), (15.5, 7.5), (16.5, 9), obj="carrot")
    p.poly("l", (15.2, 7.6), (18, 5), (16.8, 8.3), obj="carrot")
    p.dot("k", 6, 12); p.dot("k", 19, 10); p.dot("k", 9, 9)
    return p.pixelate()


@dish("Red Velvet Cake", "red velvet", "red velvet cake", "red velvet cupcake")
def red_velvet_cake():
    p = Pen()
    small_plate(p, 15, 23, rim="S", inner="s")
    wedge(p, [("w", 1.2), ("b", 2.2), ("w", 1.2), ("b", 2.2), ("w", 0.6)], "w", rim="w")
    scatter(p, "b", (5, 9, 18, 12), 7, seed=5)
    dollop(p, 11, 7.2, 4.4, ch="w", obj="cream")
    p.ellipse("b", 12, 4.6, 14.6, 7, obj="crumb")
    return p.pixelate()


@dish("Strawberry Shortcake", "strawberry shortcake", "shortcake", "japanese strawberry cake",
      "strawberry cream cake", "victoria sponge", "victoria sandwich", "strawberry cake")
def strawberry_shortcake():
    p = Pen()
    small_plate(p, 15, 23)
    wedge(p, [("w", 1.4), ("y", 2), ("w", 1.6), ("y", 2), ("w", 0.6)], "w", rim="w")
    for x in (4.5, 10, 15.5):
        y = 13.5 + 1.4 + 0.2 - (x - 1.5) * 0.11
        p.ellipse("b", x, y, x + 2.6, y + 1.8, obj=False)
        p.dot("r", int(x + 1), int(y))
    strawberry(p, 6.5, 8, 3.6, obj="s1")
    strawberry(p, 13, 6.4, 3.6, obj="s2")
    return p.pixelate()


@dish("Tiramisu", "tiramisu", "tiramisu cake", "coffee mascarpone")
def tiramisu():
    p = Pen()
    small_plate(p, 15, 23, rim="k", inner="c")
    p.poly("K", (3, 8.5), (16, 8.5), (21, 6), (8, 6), obj="t")
    p.rect("c", 3, 8.5, 16, 19, obj="t")
    p.poly("c", (16, 8.5), (21, 6), (21, 16.5), (16, 19), obj="t")
    for y in (10.3, 14.5):
        p.rect("k", 3, y, 16, y + 2, obj=False)
        p.poly("k", (16, y), (21, y - 2.5), (21, y - 0.5), (16, y + 2), obj=False)
    p.rect("K", 3, 8.5, 16, 9.4, obj=False)
    scatter(p, "o", (6, 6.5, 18, 8.4), 5, seed=7)
    p.rect("y", 3, 18.2, 16, 19, obj=False)
    return p.pixelate()


@dish("Tres Leches", "tres leches", "tres leches cake", "three milk cake", "milk cake", "pastel de tres leches", "poke cake")
def tres_leches():
    p = Pen()
    p.ellipse("u", 0.5, 13, 23.5, 22.5, obj="plate")
    p.ellipse("c", 2, 14, 22, 21, obj=False)
    p.ellipse("w", 3.5, 15, 20.5, 20.5, obj=False)
    p.rect("y", 5, 9.5, 18, 18, obj="cake")
    p.poly("y", (18, 9.5), (21, 7.5), (21, 15.5), (18, 18), obj="cake")
    p.rrect("w", 4.5, 6, 18.5, 11, r=1.5, obj="cream")
    p.poly("w", (18.5, 6.5), (21.5, 4.5), (21.5, 9), (18.5, 11), obj="cream")
    p.poly("w", (5, 6.5), (8, 4.5), (21.5, 4.5), (18.5, 6.5), obj="cream")
    p.rect("g", 5, 14, 18, 15, obj=False)
    scatter(p, "k", (6, 5, 20, 9), 6, seed=11)
    cherry(p, 11.5, 2.5, 1.6)
    return p.pixelate()


@dish("Cupcake", "cupcake", "fairy cake", "vanilla cupcake", "chocolate cupcake")
def cupcake():
    p = Pen()
    liner(p, 5, 19, 13, 21.5, ch="u", pleat="S")
    p.ellipse("r", 3.5, 9.5, 20.5, 15, obj="frost")
    p.ellipse("r", 5.5, 6, 18.5, 11.5, obj="frost")
    p.ellipse("r", 8, 3.5, 16, 8, obj="frost")
    p.line("R", (5, 12.5), (12, 13.5), (19, 12.3), w=0.6)
    p.line("R", (7, 9), (12, 9.9), (17, 8.8), w=0.6)
    dots(p, "u", ((7, 11), (15, 10), (11, 7)))
    dots(p, "y", ((10, 12), (17, 12), (13, 6)))
    cherry(p, 11, 1.4, 1.5, stem=False)
    return p.pixelate()


@dish("Brownies", "brownie", "fudge brownie", "fudgy brownie", "blondie", "chocolate brownie")
def brownies():
    p = Pen()
    p.rrect("w", 1, 15, 23, 21.5, r=0.5, obj="paper")
    for i, (x, y) in enumerate(((2.5, 12.5), (12, 13), (7, 6.5))):
        g = f"b{i}"
        p.poly("k", (x, y), (x + 8, y), (x + 9.5, y - 1.8), (x + 1.5, y - 1.8), obj=g)
        p.rect("K", x, y, x + 8, y + 4.5, obj=g)
        p.poly("K", (x + 8, y), (x + 9.5, y - 1.8), (x + 9.5, y + 2.7), (x + 8, y + 4.5), obj=g)
        p.line("t", (x + 2, y - 0.8), (x + 4, y - 1.2), w=0.6)
        p.dot("o", int(x + 3), int(y + 2)); p.dot("o", int(x + 6), int(y + 3))
    return p.pixelate()


@dish("Chocolate Chip Cookies", "chocolate chip cookie", "choc chip cookie", "cookie", "sugar cookie",
      "snickerdoodle", "oatmeal cookie", "peanut butter cookie", "biscuit cookie")
def chocolate_chip_cookies():
    p = Pen()
    for i, box in enumerate(((1, 9, 13, 20), (11, 10, 23, 21), (6, 3, 18, 14))):
        p.ellipse("t", *box)
        x0, y0 = box[0], box[1]
        p.ellipse("g", x0 + 1.5, y0 + 1, x0 + 7, y0 + 4, obj=False)
        for dx, dy in ((3, 3), (7.5, 2.5), (5, 6.5), (8.5, 7), (2.5, 7.5)):
            p.rect("K", x0 + dx, y0 + dy, x0 + dx + 1.4, y0 + dy + 1.2, obj=False)
    return p.pixelate()


@dish("Macarons", "macaron", "french macaron", "macaroon")
def macarons():
    p = Pen()
    plate(p, 15.5, 23)
    for i, (y, ch, fill) in enumerate(((13, "l", "c"), (8, "r", "w"), (3, "y", "v"))):
        x0, x1 = 5.5, 18.5
        g = f"m{i}"
        p.ellipse(ch, x0, y, x1, y + 3.4, obj=g)
        p.rect(fill, x0 + 1, y + 2.6, x1 - 1, y + 3.6, obj=g)
        p.ellipse(ch, x0, y + 3.2, x1, y + 6, obj=g)
        p.line("c" if ch != "y" else "w", (x0 + 2.5, y + 1), (x0 + 6, y + 0.7), w=0.6)
    return p.pixelate()


# --- pies ----------------------------------------------------------------------------
def pie_tin(p, top=12, y1=21.5):
    p.poly("s", (1, top + 1), (23, top + 1), (21, y1), (3, y1), obj="tin")
    p.rect("S", 1.5, top + 4, 22.5, top + 4.8, obj=False)


@dish("Apple Pie", "apple pie", "dutch apple pie", "apple turnover", "apple tart", "tarte tatin",
      "apple strudel", "strudel")
def apple_pie():
    p = Pen()
    p.ellipse("s", 0.5, 12, 23.5, 21.5, obj="tin")
    p.ellipse("t", 1, 5, 23, 17, obj="pie")
    for x in range(2, 23, 2):
        p.ellipse("k", x - 0.9, 4.6 + abs(12 - x) * 0.12, x + 0.9, 6.8 + abs(12 - x) * 0.12, obj=False)
    p.ellipse("g", 3.5, 6.5, 20.5, 15.5, obj=False)
    p.ellipse("y", 5.5, 7, 13, 10.5, obj=False)
    for a, b in (((8, 12.5), (10.5, 9.8)), ((13.5, 12.5), (16, 9.8)), ((5, 12.5), (7, 10.5)), ((17, 12.5), (19, 10.5))):
        p.line("K", a, b, w=0.9)
    dots(p, "y", ((10, 13), (14, 13)))
    return p.pixelate()


@dish("Cherry Pie", "cherry pie", "cherry tart", "lattice pie", "berry pie", "blueberry pie",
      "mixed berry pie", "raspberry pie", "rhubarb pie", "strawberry rhubarb pie")
def cherry_pie():
    p = Pen()
    p.ellipse("s", 0.5, 12, 23.5, 21.5, obj="tin")
    p.ellipse("t", 1, 6, 23, 17, obj="pie")
    p.ellipse("b", 3.2, 7.6, 20.8, 15.4, obj=False)
    dots(p, "R", ((5, 11), (9, 9), (14, 13), (18, 10), (11, 12)))
    for x in (6, 10.5, 15):
        p.line("t", (x, 7.7), (x + 2.5, 15.3), w=1.4)
    for y in (9.5, 12.8):
        p.line("t", (3.5, y), (20.5, y), w=1.3)
    for x in range(2, 23, 2):
        p.ellipse("g", x - 0.9, 5.6 + abs(12 - x) * 0.12, x + 0.9, 7.6 + abs(12 - x) * 0.12, obj=False)
    return p.pixelate()


@dish("Pumpkin Pie", "pumpkin pie", "sweet potato pie", "pumpkin tart", "custard pie", "pumpkin cheesecake")
def pumpkin_pie():
    p = Pen()
    p.ellipse("s", 0.5, 12, 23.5, 21.5, obj="tin")
    p.ellipse("k", 1, 6, 23, 17, obj="pie")
    for x in range(2, 23, 2):
        p.ellipse("t", x - 1, 5.6 + abs(12 - x) * 0.12, x + 1, 7.8 + abs(12 - x) * 0.12, obj=False)
    p.ellipse("p", 3.2, 8, 20.8, 15.4, obj=False)
    p.ellipse("P", 3.5, 12.5, 20.5, 15.4, obj=False)
    p.ellipse("p", 3.5, 8, 20.5, 14.2, obj=False)
    dollop(p, 9.5, 8.5, 5.5, ch="w", obj="cream")
    return p.pixelate()


@dish("Lemon Meringue Pie", "lemon meringue", "lemon meringue pie", "meringue pie", "lemon pie",
      "lemon tart", "tarte au citron", "lemon bar", "lemon square")
def lemon_meringue_pie():
    p = Pen()
    small_plate(p, 16, 23, rim="u", inner="w")
    A, B, C = (1.5, 15.5), (9.5, 10), (22.5, 12)
    # meringue mound
    p.poly("w", (A[0] + 0.5, A[1]), (C[0], C[1]), (19, 4), (13, 1.5), (7, 5), obj="cake")
    wedge(p, [("y", 3.4), ("t", 1.6)], "y", rim="t", A=A, B=B, C=C)
    p.ellipse("w", 5, 4.5, 13, 13, obj=False)
    p.ellipse("w", 11, 1.5, 20, 11, obj=False)
    p.poly("w", (A[0] + 0.3, A[1] + 0.1), (C[0], C[1] + 0.1), (21, 9), (3, 12), obj=False)
    for pt in ((8, 5), (14, 2), (18, 5), (11, 8), (6, 9)):
        p.dot("t", *pt)
    p.dot("k", 14, 3); p.dot("c", 9, 11); p.dot("c", 16, 9)
    return p.pixelate()


@dish("Key Lime Pie", "key lime pie", "key lime", "lime pie", "lime tart", "grasshopper pie")
def key_lime_pie():
    p = Pen()
    small_plate(p, 15, 23, rim="k", inner="c")
    wedge(p, [("l", 4.5), ("k", 2.2)], "l", rim="k")
    scatter(p, "t", (5, 18.2, 20, 19.5), 4, seed=4)
    dollop(p, 9, 7.4, 4.4, ch="w", obj="cream")
    # lime wheel standing on top
    p.ellipse("m", 13.5, 3.5, 19.5, 9.5, obj="lime")
    p.ellipse("l", 14.3, 4.3, 18.7, 8.7, obj=False)
    p.line("c", (16.5, 4.5), (16.5, 8.5), w=0.5)
    p.line("c", (14.5, 6.5), (18.5, 6.5), w=0.5)
    return p.pixelate()


# --- spoon desserts ------------------------------------------------------------------
@dish("Panna Cotta", "panna cotta", "pannacotta", "vanilla panna cotta", "blancmange", "coconut panna cotta")
def panna_cotta():
    p = Pen()
    plate(p, 14, 23, rim="u", inner="w")
    p.ellipse("b", 3, 16.5, 21, 21, obj=False)
    p.poly("c", (5.5, 19), (18.5, 19), (16.5, 7), (7.5, 7), obj="pc")
    p.ellipse("c", 5.5, 17, 18.5, 20.5, obj="pc")
    p.ellipse("c", 7.5, 5.5, 16.5, 8.5, obj="pc")
    p.line("w", (8.5, 9), (7.4, 17), w=0.9)
    p.ellipse("b", 7.5, 4.8, 16.5, 8.2, obj=False)
    for x, d in ((8.5, 3), (11, 5.5), (14.5, 2.5)):
        p.rrect("b", x, 7, x + 1.4, 7 + d, r=0.7, obj=False)
    p.ellipse("l", 12, 2.5, 15.5, 5, obj="mint")
    p.line("m", (12.5, 3.7), (15, 3.8), w=0.5)
    return p.pixelate()


@dish("Flan", "flan", "creme caramel", "leche flan", "caramel custard", "purin", "custard pudding",
      "flan de leche", "quesillo")
def flan():
    p = Pen()
    plate(p, 13.5, 23, rim="w", inner="c")
    p.ellipse("G", 2.5, 16.5, 21.5, 21.5, obj=False)
    p.poly("y", (3.5, 18.5), (20.5, 18.5), (17.5, 7.5), (6.5, 7.5), obj="fl")
    p.ellipse("y", 3.5, 16.5, 20.5, 20.5, obj="fl")
    p.ellipse("K", 6.5, 5.5, 17.5, 9.5, obj="fl")
    p.poly("k", (6.3, 8), (17.7, 8), (18.3, 10.5), (5.7, 10.5), obj=False)
    for x, d in ((6, 3), (9, 1.5), (12, 4), (15.5, 2)):
        p.rrect("k", x, 10, x + 1.6, 10.5 + d, r=0.8, obj=False)
    p.line("c", (8, 13), (6.5, 17), w=0.8)
    p.ellipse("k", 8, 6, 12, 7.5, obj=False)
    return p.pixelate()


@dish("Creme Brulee", "creme brulee", "creme brule", "burnt cream", "crema catalana")
def creme_brulee():
    p = Pen()
    p.ellipse("w", 1, 8, 23, 17, obj="ram")
    p.rect("w", 1, 12.5, 23, 18, obj="ram")
    p.ellipse("w", 1, 15, 23, 22, obj="ram")
    for x in range(3, 22, 2):
        p.line("c", (x, 14.5 + abs(12 - x) * 0.05), (x, 20 - abs(12 - x) * 0.12), w=0.6)
    p.ellipse("g", 2.6, 9.2, 21.4, 15.8, obj=False)
    p.ellipse("G", 5, 10.5, 12, 13.5, obj=False)
    p.ellipse("G", 13, 12, 19, 15, obj=False)
    p.poly("y", (10, 9.6), (13, 12), (11, 13.5), (14, 15.6), (12, 15.6), (9.5, 13.6), (11.5, 12), (8.5, 10), obj=False)
    p.line("s", (14, 1), (19.5, 11), w=1.3)
    p.ellipse("s", 17.5, 9.5, 22, 13.5, obj="spoon")
    return p.pixelate()


@dish("Chocolate Mousse", "chocolate mousse", "chocolate pot", "pots de creme", "pot de creme",
      "chocolate pudding", "mousse au chocolat")
def chocolate_mousse():
    p = Pen()
    p.pie("c", (2, 0, 22, 22), 0, 180, obj="glass")
    p.rect("c", 2, 9, 22, 11.5, obj="glass")
    p.ellipse("c", 7, 20, 17, 23, obj="glass")
    p.pie("K", (2.8, 1, 21.2, 21.2), 0, 180, obj=False)
    p.rect("K", 2.8, 10.5, 21.2, 11.5, obj=False)
    p.line("k", (4, 14), (12, 15.5), (20, 14), w=0.9)
    p.line("w", (5, 13), (7, 17.5), w=0.6)
    p.ellipse("K", 2, 6.5, 22, 12.5, obj="glass")
    p.line("k", (5, 9.5), (9, 8.2), (13, 9.6), w=0.8)
    dollop(p, 8.5, 3.5, 7, ch="w", obj="cream")
    p.ellipse("l", 15, 4.5, 19.5, 7, obj="mint")
    p.line("m", (15.5, 5.8), (19, 5.7), w=0.5)
    return p.pixelate()


@dish("Rice Pudding", "rice pudding", "arroz con leche", "kheer", "payasam", "sutlac", "rizogalo",
      "riz au lait", "rice kheer")
def rice_pudding():
    p = Pen()
    p.line("k", (15, 2), (21.5, 10.5), w=1.6)
    p.line("K", (15.8, 2.2), (22, 10.2), w=0.5)
    bowl(p, body="v", band="c", top=13)
    p.ellipse("c", 1.2, 9.5, 22.8, 16.5)
    dots(p, "w", ((4, 12), (6, 11), (8, 13), (10, 11), (12, 14), (14, 12), (17, 11), (19, 13), (15, 15), (6, 14), (9, 15)))
    p.ellipse("k", 9.5, 10.5, 14.5, 13, obj=False)
    dots(p, "K", ((11, 11), (13, 12)))
    dots(p, "v", ((5, 13), (18, 14)))
    return p.pixelate()


@dish("Trifle", "trifle", "english trifle", "eton mess", "zuppa inglese")
def trifle():
    p = Pen()
    p.ellipse("c", 6, 20.5, 18, 23, obj="glass")
    p.rect("c", 10.5, 18, 13.5, 21.5, obj="glass")
    p.rrect("c", 2.5, 4, 21.5, 19.5, r=3, obj="glass")
    for ch, y0, y1 in (("y", 15.5, 18.5), ("b", 13, 15.5), ("c", 10.5, 13), ("y", 8.5, 10.5), ("b", 7, 8.5)):
        p.rect(ch, 3.3, y0, 20.7, y1, obj=False)
    p.rrect("y", 3.3, 15.5, 20.7, 18.8, r=2.2, obj=False)
    dots(p, "B", ((5, 14), (9, 13), (13, 14), (17, 13), (19, 14)))
    p.ellipse("w", 3.3, 3.5, 20.7, 8, obj=False)
    p.ellipse("w", 6, 1.5, 18, 5.5, obj="cream")
    strawberry(p, 6.5, 2.5, 3, obj="s1")
    p.ellipse("v", 12.5, 1.5, 15, 3.8, obj="bb")
    p.ellipse("b", 15.2, 2.5, 17.8, 4.8, obj="rb")
    return p.pixelate()


# --- frozen --------------------------------------------------------------------------
@dish("Ice Cream Sundae", "sundae", "ice cream sundae", "hot fudge sundae", "ice cream", "gelato",
      "sorbet", "frozen yogurt", "affogato", "semifreddo")
def ice_cream_sundae():
    p = Pen()
    tall_glass_cup(p, 3.5, 20.5, 11, 17.5)
    p.poly("y", (4.3, 12), (19.7, 12), (17.5, 16.8), (6.5, 16.8), obj=False)
    p.ellipse("r", 3, 7.5, 12.5, 14)
    p.ellipse("c", 11.5, 7.5, 21, 14)
    p.ellipse("K", 7, 3.5, 17, 10)
    for x, d in ((8, 3), (11, 2), (14, 3.5)):
        p.rrect("o", x, 8, x + 1.3, 8 + d, r=0.6, obj=False)
    dots(p, "u", ((5, 9), (19, 10)))
    dots(p, "y", ((9, 10), (15, 9)))
    cherry(p, 10.5, 1.2, 1.5)
    return p.pixelate()


@dish("Ice Cream Cone", "ice cream cone", "waffle cone", "sugar cone", "soft serve")
def ice_cream_cone():
    p = Pen()
    p.poly("t", (5.5, 11), (18.5, 11), (12, 23), obj="cone")
    for i in range(4):
        p.line("k", (6 + i * 3.4, 11.5), (11 + i * 1.4, 21), w=0.5)
        p.line("k", (18 - i * 3.4, 11.5), (13 - i * 1.4, 21), w=0.5)
    p.ellipse("l", 5, 7, 19, 13.5, obj="s1")
    p.rect("l", 5, 10.5, 19, 12.2, obj="s1")
    for x in (5.5, 9, 13, 16.5):
        p.ellipse("l", x, 11, x + 2.6, 13.6, obj="s1")
    p.ellipse("r", 6, 1.5, 18, 9.5, obj="s2")
    for x in (6.5, 10, 14):
        p.ellipse("r", x, 7, x + 3, 10, obj="s2")
    p.line("w", (8.5, 4), (10.5, 2.8), w=0.8)
    dots(p, "M", ((8, 10), (13, 11), (16, 10)))
    return p.pixelate()


@dish("Popsicle", "popsicle", "ice pop", "ice lolly", "paleta", "freezer pop", "creamsicle", "fudgesicle")
def popsicle():
    p = Pen()
    p.rrect("t", 10.5, 15, 13.5, 23, r=1.3)
    p.rrect("r", 6, 1, 18, 17, r=5.5, obj="pop")
    p.rect("w", 6, 7, 18, 10, obj=False)
    p.rrect("b", 6, 10, 18, 17, r=1.5, obj=False)
    p.rect("b", 6, 10, 18, 13, obj=False)
    p.line("c", (8.5, 3.5), (8, 6), w=0.9)
    p.line("r", (8, 11.5), (8, 15), w=0.8)
    return p.pixelate()


@dish("Banana Split", "banana split", "banana boat")
def banana_split():
    p = Pen()
    p.poly("w", (0.5, 14), (23.5, 14), (20.5, 21), (3.5, 21), obj="boat")
    p.ellipse("u", 2, 19.5, 22, 22.5, obj="boat")
    p.line("y", (1, 13), (6, 15.5), (17, 15.5), (23, 12.5), w=2.2)
    p.line("g", (1.5, 14), (6, 16.4), (17, 16.4), (22.5, 13.5), w=0.6)
    for i, (x, ch) in enumerate(((2, "r"), (8, "c"), (14, "K"))):
        p.ellipse(ch, x, 7, x + 8, 14.5)
    dollop(p, 3.5, 5.6, 4.5, obj="c1"); dollop(p, 15.5, 5.6, 4.5, obj="c3")
    dollop(p, 9.5, 5.2, 4.5, obj="c2")
    cherry(p, 10.5, 2.5, 1.5)
    p.line("K", (4, 10.5), (6, 11.5), w=0.6)
    dots(p, "b", ((10, 12), (18, 11)))
    return p.pixelate()


@dish("Halo Halo", "halo halo", "halohalo", "ube ice cream", "ube")
def halo_halo():
    p = Pen()
    p.poly("c", (4, 9), (20, 9), (18, 22), (6, 22), obj="glass")
    p.poly("v", (4.8, 17), (19.2, 17), (17.8, 21.3), (6.2, 21.3), obj=False)
    p.poly("w", (4.7, 11), (19.3, 11), (19, 17), (5, 17), obj=False)
    for x, y, ch in ((6, 14, "b"), (10, 15, "l"), (14, 13.5, "g"), (17, 15, "b"), (8, 12, "y"), (12, 17.5, "B"), (16, 18.5, "y")):
        p.rect(ch, x, y, x + 1.6, y + 1.4, obj=False)
    p.ellipse("w", 3.5, 6, 20.5, 12, obj="ice")
    p.rrect("y", 4.5, 5, 11, 8.5, r=0.8, obj="flan")
    p.rect("G", 4.5, 5, 11, 6, obj=False)
    p.ellipse("v", 10, 1.5, 18.5, 8.5, obj="ube")
    p.line("u", (12, 3), (14.5, 2.5), w=0.6)
    p.line("t", (16, 7), (21, 0.5), w=1.2)
    return p.pixelate()


@dish("Bingsu", "bingsu", "patbingsu", "bingsoo", "shaved ice", "kakigori", "snow ice", "ais kacang",
      "mango bingsu")
def bingsu():
    p = Pen()
    p.ellipse("w", 2, 3, 22, 20, obj="ice")
    p.rect("w", 2, 11, 22, 17, obj="ice")
    dots(p, "c", ((5, 10), (8, 7), (17, 8), (19, 12), (4, 14), (11, 5)))
    p.ellipse("B", 6, 3, 15, 9, obj="bean")
    dots(p, "b", ((8, 5), (11, 4), (12, 7)))
    for x, y, ch in ((14, 7, "c"), (16.5, 9.5, "w"), (5, 9, "c")):
        p.rrect(ch, x, y, x + 3, y + 2.6, r=0.4)
    p.dot("l", 18, 5); p.dot("y", 3, 12); p.dot("l", 7, 12)
    p.poly("S", (1, 15), (23, 15), (20, 21.5), (4, 21.5), obj="bowl")
    p.rect("s", 1.5, 16, 22.5, 16.8, obj=False)
    return p.pixelate()


# --- pastries ------------------------------------------------------------------------
@dish("Donut", "donut", "doughnut", "glazed donut", "sprinkle donut", "malasada", "paczki", "sufganiyah",
      "jam doughnut", "beignet", "boston cream")
def donut():
    p = Pen()
    p.ellipse("t", 1, 4, 23, 21, obj="d")
    p.ellipse("k", 1, 13, 23, 21, obj=False)
    p.ellipse("t", 1, 4, 23, 19, obj=False)
    p.poly("r", (2, 10), (3, 7), (7, 4.6), (12, 4), (17, 4.6), (21, 7), (22, 10), (21.5, 13.5), (19, 14), (17, 16.5),
           (14, 15.5), (11, 17), (8, 15), (5, 15.5), (3, 13), obj=False)
    p.ellipse("t", 8, 9, 16, 14, obj=False)
    p.ellipse("c", 8.8, 9.4, 15.2, 13.6, obj=False)
    p.ellipse("k", 8.8, 9.4, 15.2, 12.2, obj=False)
    for pt, ch in (((5, 9), "u"), ((8, 6), "y"), ((13, 6), "w"), ((17, 7), "l"), ((19, 11), "u"),
                   ((5, 12), "w"), ((16, 13), "y"), ((10, 15), "l"), ((20, 9), "y")):
        p.dot(ch, *pt)
    p.line("w", (6, 6), (8.5, 5), w=0.7)
    return p.pixelate()


@dish("Cinnamon Roll", "cinnamon roll", "cinnamon bun", "kanelbulle", "sticky bun", "morning bun",
      "cinnamon swirl", "babka", "chelsea bun")
def cinnamon_roll():
    p = Pen()
    import math
    plate(p, 15, 23)
    p.ellipse("G", 2, 9, 22, 21, obj="r")
    p.ellipse("g", 2, 3.5, 22, 17.5, obj="r")
    pts = []
    for i in range(48):
        a = i * 0.3
        r = 0.6 + a * 0.62
        pts.append((12 + r * math.cos(a) * 1.15, 10.5 + r * math.sin(a) * 0.72))
    p.line("k", *pts, w=1.3)
    for x in (4, 9, 15, 20):
        p.line("k", (x, 17 - abs(12 - x) * 0.25), (x + 0.5, 19.5 - abs(12 - x) * 0.2), w=0.8)
    p.line("w", (5, 6.5), (8, 9.5), w=1.1)
    p.line("w", (15, 5.5), (19, 8.5), w=1.1)
    p.line("w", (13, 14), (17, 12.5), w=1.1)
    return p.pixelate()


@dish("Croissant", "croissant", "pain au chocolat", "chocolate croissant", "almond croissant", "crescent roll",
      "kifli", "rugelach")
def croissant():
    p = Pen()
    plate(p, 15.5, 23, rim="k", inner="c")
    segs = ((0.8, 10, 6.5, 18.5), (3.5, 5.5, 10.5, 17.5), (8, 3, 16, 17), (13.5, 5.5, 20.5, 17.5), (17.5, 10, 23.2, 18.5))
    order = (0, 4, 1, 3, 2)
    for i in order:
        x0, y0, x1, y1 = segs[i]
        ch = "g" if i == 2 else ("g" if i in (1, 3) else "G")
        p.ellipse(ch, x0, y0, x1, y1, obj=f"c{i}")
        p.line("y", (x0 + 1.5, y0 + 1.5), ((x0 + x1) / 2, y0 + 0.8), w=0.7)
    p.ellipse("G", 9, 12.5, 15, 15.4, obj=False)
    return p.pixelate()


@dish("Muffin", "muffin", "blueberry muffin", "banana muffin", "bran muffin", "chocolate chip muffin")
def muffin():
    p = Pen()
    liner(p, 5, 19, 13, 22, ch="w", pleat="c")
    p.ellipse("t", 2, 3.5, 22, 15.5, obj="top")
    p.ellipse("g", 3.5, 4.5, 15, 11, obj=False)
    for x, y in ((6, 7), (11, 5), (16, 8), (9, 11), (14, 11.5), (18.5, 11), (4.5, 11)):
        p.rect("v", x, y, x + 1.6, y + 1.5, obj=False)
        p.dot("u", x, y)
    dots(p, "y", ((8, 6), (13, 8), (19, 7)))
    return p.pixelate()


@dish("Scone", "scone", "cream tea", "clotted cream", "buttermilk biscuit", "shortbread")
def scone():
    p = Pen()
    plate(p, 14, 23)
    p.poly("t", (1.5, 19), (8, 6), (13, 19), obj="s1")
    p.poly("g", (8, 6), (13, 19), (14, 17), (9.5, 6), obj="s1")
    p.ellipse("g", 3.5, 15, 8, 17, obj=False)
    dots(p, "K", ((6, 13), (9, 15), (8, 10), (5, 17), (10, 18)))
    p.ellipse("t", 12, 8, 22, 13, obj="s2")
    p.rect("t", 12, 10.5, 22, 15, obj="s2")
    p.rect("c", 12, 13, 22, 15, obj=False)
    p.ellipse("t", 12, 13.5, 22, 18.5, obj="s2b")
    p.ellipse("w", 12.5, 7, 21.5, 12, obj="cream")
    p.ellipse("b", 14.5, 6, 19.5, 9, obj="jam")
    p.dot("r", 16, 6)
    return p.pixelate()


@dish("Eclair", "eclair", "chocolate eclair", "long john", "cream eclair")
def eclair():
    p = Pen()
    plate(p, 13, 22, rim="S", inner="w")
    p.rrect("g", 1.5, 7, 22.5, 16, r=4.3, obj="e")
    p.rrect("y", 1.5, 11.5, 22.5, 13.3, r=0.8, obj=False)
    p.rrect("K", 2, 6.5, 22, 11.8, r=2.6, obj=False)
    p.line("k", (5, 8), (11, 7.6), w=0.8)
    p.line("G", (6, 14.5), (19, 14.5), w=0.5)
    return p.pixelate()


@dish("Cream Puff", "cream puff", "profiterole", "choux", "choux bun", "choux pastry", "croquembouche",
      "shu cream", "puff pastry")
def cream_puff():
    p = Pen()
    plate(p, 15, 23, rim="u", inner="w")
    for i, (x, y) in enumerate(((1.5, 9.5), (12.5, 9.5), (7, 2.5))):
        g = f"p{i}"
        p.ellipse("t", x, y, x + 10, y + 10, obj=g)
        p.ellipse("g", x + 1.5, y + 1, x + 6.5, y + 4.5, obj=False)
        if i < 2:
            p.line("w", (x + 0.8, y + 6.3), (x + 9.2, y + 6.3), w=1.1)
    p.pie("K", (7.5, 2.5, 16.5, 9.5), 180, 360, obj=False)
    p.rect("K", 7.6, 5.8, 16.4, 6.8, obj=False)
    for x, d in ((9, 2.5), (12, 4), (14.5, 2)):
        p.rrect("K", x, 6, x + 1.3, 6 + d, r=0.6, obj=False)
    p.line("k", (10, 4.2), (12.5, 3.6), w=0.6)
    scatter(p, "w", (3, 11, 21, 14), 4, seed=5)
    return p.pixelate()


@dish("Cannoli", "cannoli", "cannolo", "cannoli siciliani", "cream horn")
def cannoli():
    p = Pen()
    p.ellipse("S", 2, 18, 22, 23, obj=False)
    p.line("t", (5.5, 16.5), (18, 5.5), w=7)
    p.line("k", (7.5, 17.5), (19.5, 7.5), w=0.7)
    p.line("g", (5, 13.5), (15, 4.5), w=0.8)
    for i in range(4):
        x, y = 8.5 + i * 2.6, 13 - i * 2.3
        p.line("k", (x - 1, y - 1.6), (x + 1.2, y + 1.4), w=0.5)
    p.ellipse("w", 1, 13, 8.5, 21, obj="e1")
    p.ellipse("w", 15.5, 1, 23, 9, obj="e2")
    dots(p, "K", ((3, 16), (5, 19), (18, 4), (20, 7)))
    dots(p, "l", ((4, 15), (6, 17), (2, 18), (19, 3), (17, 6), (21, 5)))
    scatter(p, "w", (9, 7, 16, 12), 3, seed=2)
    return p.pixelate()


@dish("Baklava", "baklava", "baklawa", "pistachio pastry", "kataifi", "kunafa", "knafeh")
def baklava():
    p = Pen()
    plate(p, 14.5, 23, rim="u", inner="w")
    pieces = ((2, 13.5), (12, 13.5), (7, 8))
    for i, (x, y) in enumerate(pieces):
        g = f"b{i}"
        p.poly("g", (x, y), (x + 5, y - 4.5), (x + 10, y), (x + 5, y + 2.5), obj=g)
        p.poly("t", (x, y), (x + 5, y + 2.5), (x + 5, y + 6.5), (x, y + 4), obj=g)
        p.poly("k", (x + 5, y + 2.5), (x + 10, y), (x + 10, y + 4), (x + 5, y + 6.5), obj=g)
        for k in (1.3, 2.6):
            p.line("y", (x, y + k), (x + 5, y + 2.5 + k), w=0.5)
            p.line("G", (x + 5, y + 2.5 + k), (x + 10, y + k), w=0.5)
        p.ellipse("l", x + 3.2, y - 1.5, x + 6.8, y + 0.8, obj=False)
        p.dot("m", int(x + 5), int(y - 0.6))
    return p.pixelate()


@dish("Churros", "churro", "churros con chocolate", "porras", "youtiao")
def churros():
    p = Pen()
    p.ellipse("K", 13.5, 13, 23, 18, obj="cup")
    p.rect("w", 13.5, 15.5, 23, 21, obj="cup")
    p.ellipse("w", 13.5, 18.5, 23, 22.5, obj="cup")
    p.ellipse("K", 14.5, 13.6, 22, 16.6, obj=False)
    for i, (x0, y0, x1, y1) in enumerate(((3, 2.5, 8, 18), (6, 1, 13.5, 16.5), (9.5, 3.5, 18.5, 13.5))):
        p.line("g", (x0, y1), (x1, y0), w=2.6)
        p.line("G", (x0 + 0.6, y1), (x1 + 0.5, y0 + 0.4), w=0.5)
    scatter(p, "w", (4, 3, 17, 12), 7, seed=8)
    p.poly("w", (1, 12), (14, 12), (11, 22), (4, 22), obj="paper")
    p.rect("b", 1.5, 14, 13.5, 15.4, obj=False)
    p.rect("b", 2.5, 18, 12, 19.4, obj=False)
    return p.pixelate()


@dish("Mochi", "mochi", "daifuku", "ichigo daifuku", "mochi ice cream", "tangyuan", "glutinous rice ball",
      "onde onde", "botan mochi")
def mochi():
    p = Pen()
    board(p, 15, 22, ch="k", grain="K")
    for box, ch, sh in (((1, 7, 10, 17), "w", "c"), ((14, 7, 23, 17), "l", "m"), ((7, 3, 17, 14.5), "r", "R")):
        p.ellipse(ch, *box)
        x0, y0, x1, y1 = box
        p.ellipse(sh, x0 + 1, y1 - 3, x1 - 1, y1 - 0.5, obj=False)
        p.ellipse(ch, x0 + 0.5, y0 + 0.5, x1 - 0.5, y1 - 1.6, obj=False)
        p.line("w" if ch != "w" else "c", (x0 + 2.2, y0 + 2.8), (x0 + 4, y0 + 1.6), w=0.8)
    dots(p, "c", ((4, 18), (10, 18), (18, 18)))
    return p.pixelate()


@dish("Egg Tart", "egg tart", "dan tat", "daan taat", "pastel de nata", "pasteis de nata", "portuguese tart",
      "custard tart", "egg custard tart")
def egg_tart():
    p = Pen()
    plate(p, 12, 23, rim="S", inner="s")
    for i, (x, y) in enumerate(((0.8, 9.5), (12.2, 9.5), (6.5, 3))):
        g = f"t{i}"
        w = 11
        p.poly("t", (x, y + 4), (x + w, y + 4), (x + w - 1.3, y + 9), (x + 1.3, y + 9), obj=g)
        for k in range(5):
            p.line("k", (x + 1.4 + k * 2.05, y + 5.5), (x + 2.2 + k * 1.75, y + 8.5), w=0.5)
        p.ellipse("t", x, y, x + w, y + 7, obj=g)
        p.ellipse("y", x + 0.9, y + 0.8, x + w - 0.9, y + 6.2, obj=False)
        p.ellipse("p", x + 5.5, y + 1.8, x + 8, y + 3.6, obj=False)
        p.dot("G", int(x + 3), int(y + 4))
        p.line("w", (x + 2.5, y + 2.2), (x + 4.5, y + 1.6), w=0.6)
    return p.pixelate()


@dish("Mooncake", "mooncake", "moon cake", "yue bing", "lotus paste", "mid autumn")
def mooncake():
    p = Pen()
    plate(p, 15, 23, rim="b", inner="c")
    # whole cake: side band + embossed top
    p.ellipse("G", 1, 6, 17, 19, obj="m1")
    for k in range(10):
        import math
        a = math.radians(k * 36)
        cx, cy = 9 + 7.2 * math.cos(a), 10.5 + 5 * math.sin(a)
        p.ellipse("g", cx - 1.6, cy - 1.4, cx + 1.6, cy + 1.4, obj="m1")
    p.ellipse("g", 2, 5, 16, 16, obj=False)
    p.ellipse("G", 4.5, 6.8, 13.5, 14.2, obj=False)
    p.ellipse("g", 5.5, 7.6, 12.5, 13.4, obj=False)
    p.rect("G", 8.4, 8.4, 9.6, 12.6, obj=False)
    p.rect("G", 6.8, 10, 11.2, 11, obj=False)
    # cut wedge in front showing the salted yolk
    p.poly("g", (11, 13), (22.5, 11), (22.5, 21), (11, 21.5), obj="w")
    p.poly("k", (11.8, 13.8), (21.8, 12), (21.8, 20.5), (11.8, 20.8), obj=False)
    p.ellipse("p", 14, 14, 19.5, 19, obj=False)
    p.ellipse("y", 15, 14.8, 17, 16.3, obj=False)
    return p.pixelate()


@dish("Mango Sticky Rice", "mango sticky rice", "khao niao mamuang", "sweet sticky rice",
      "coconut sticky rice")
def mango_sticky_rice():
    p = Pen()
    p.ellipse("M", 0.5, 12, 23.5, 22, obj="leaf")
    p.ellipse("m", 2, 12.8, 22, 20.5, obj=False)
    p.line("M", (2, 16.5), (22, 16.5), w=0.5)
    mound(p, "w", 1.5, 11, 8, 18)
    dots(p, "c", ((3, 13), (6, 11), (8, 14), (4, 16), (9, 16)))
    p.ellipse("c", 3, 7.5, 9.5, 10.5, obj=False)
    dots(p, "K", ((5, 9), (7, 8)))
    for i in range(4):
        x = 10 + i * 3
        p.rrect("g", x, 9 - i * 0.6, x + 4, 18.5 - i * 0.4, r=2)
        p.rect("y", x + 0.8, 9.8 - i * 0.6, x + 2, 16.5 - i * 0.4, obj=False)
    return p.pixelate()


@dish("Gulab Jamun", "gulab jamun", "gulab jaman", "rasgulla", "kala jamun", "lokma", "loukoumades")
def gulab_jamun():
    p = Pen()
    bowl(p, body="w", band="b", top=13)
    p.ellipse("g", 1.2, 9.5, 22.8, 16.5)
    for box in ((2.5, 7.5, 9.5, 14), (14.5, 7.5, 21.5, 14), (8.5, 4.5, 15.5, 11), (8.5, 10, 15.5, 15.5)):
        p.ellipse("P", *box)
        x0, y0, x1, y1 = box
        p.pie("p", (x0 + 0.8, y0 + 0.6, x1 - 0.8, y1 - 1), 190, 280, obj=False)
    dots(p, "l", ((5, 15), (18, 15)))
    dots(p, "y", ((3, 13), (21, 13)))
    return p.pixelate()


@dish("Pavlova", "pavlova", "meringue", "meringue nest", "pavlova wreath")
def pavlova():
    p = Pen()
    plate(p, 15, 23, rim="u", inner="c")
    p.poly("w", (2, 19), (22, 19), (20.5, 9), (3.5, 9), obj="m")
    p.ellipse("w", 2, 16, 22, 21, obj="m")
    for x in range(3, 21, 3):
        p.line("c", (x + 0.5, 10.5), (x, 19), w=0.6)
    p.ellipse("w", 3, 6, 21, 11.5, obj="cream")
    p.ellipse("c", 4, 9.5, 20, 11.6, obj=False)
    p.ellipse("l", 4, 4.5, 9.5, 9, obj="kiwi")
    p.ellipse("y", 5.5, 5.8, 8, 7.8, obj=False)
    dots(p, "o", ((6, 6),))
    strawberry(p, 12, 3.4, 3.4, obj="st")
    p.ellipse("v", 9, 6.5, 11.8, 9.2, obj="bb1")
    p.ellipse("v", 16, 5.5, 18.8, 8.2, obj="bb2")
    p.ellipse("b", 17.5, 7.5, 20.3, 10.2, obj="rb")
    return p.pixelate()


@dish("Fruit Tart", "fruit tart", "fruit flan", "tartlet", "custard tart with fruit", "strawberry tart",
      "berry tart")
def fruit_tart():
    p = Pen()
    p.ellipse("t", 1, 7, 23, 21, obj="crust")
    for x in range(2, 23, 2):
        p.line("k", (x, 15.5 + abs(12 - x) * 0.02), (x, 20.2 - abs(12 - x) * 0.18), w=0.5)
    p.ellipse("t", 1, 5, 23, 17, obj=False)
    p.ellipse("y", 2.5, 6, 21.5, 16, obj=False)
    p.ellipse("l", 3.5, 8, 9.5, 12.5); p.ellipse("y", 5.3, 9.3, 7.7, 11.2, obj=False)
    p.ellipse("l", 14.5, 8, 20.5, 12.5); p.ellipse("y", 16.3, 9.3, 18.7, 11.2, obj=False)
    for x, y in ((9, 6.5), (12, 6.5), (9.5, 12), (12.5, 12)):
        p.ellipse("b", x, y, x + 3.2, y + 3.2)
        p.dot("r", int(x + 1), int(y + 1))
    for x, y in ((5, 13), (17, 13), (11, 9.5)):
        p.ellipse("v", x, y, x + 2.4, y + 2.4)
    return p.pixelate()


@dish("Crepes", "crepe", "crepes suzette", "nutella crepe", "sweet crepe", "blintz", "palacinke", "crespelle")
def crepes():
    p = Pen()
    plate(p, 12, 22, rim="u", inner="w")
    p.poly("y", (1.5, 17), (12, 6), (13, 17.5), obj="c1")
    p.poly("g", (12, 6), (13, 17.5), (14.5, 16), obj="c1")
    p.poly("y", (10, 18), (21, 7.5), (22.5, 17), obj="c2")
    p.line("g", (11.5, 17.6), (21.5, 8.5), w=0.6)
    for a, b in (((3, 15), (11, 10)), ((13, 16), (20, 11))):
        p.line("K", a, b, w=1)
    for x, y in ((5, 15.5), (15, 16.5)):
        p.ellipse("b", x, y, x + 3.5, y + 3)
        p.ellipse("r", x + 0.8, y + 0.7, x + 2.7, y + 2.3, obj=False)
    scatter(p, "w", (4, 9, 20, 15), 8, seed=9)
    return p.pixelate()


@dish("Bread Pudding", "bread pudding", "bread and butter pudding", "capirotada", "sticky toffee pudding",
      "toffee pudding", "budin de pan")
def bread_pudding():
    p = Pen()
    baking_dish(p, top=11, body="w", band="u", depth=10)
    p.rrect("g", 2, 8, 22, 15.5, r=1.5, obj="fill")
    for x, y, ch in ((2.5, 6.5, "t"), (8, 6, "g"), (14, 6.5, "t"), (5, 10, "g"), (11, 9.5, "t"), (16.5, 10, "g")):
        p.poly(ch, (x, y + 1.2), (x + 4, y), (x + 5.5, y + 2.5), (x + 1.5, y + 4))
        p.line("k", (x + 1.5, y + 4), (x + 5.5, y + 2.5), w=0.6)
    p.line("k", (3, 12), (8, 10), (12, 13), (17, 9), (21, 12), w=0.9)
    dots(p, "B", ((7, 9), (13, 12), (19, 8), (10, 6)))
    p.rect("w", 0.8, 15.5, 23.2, 21, obj="front")
    p.rect("u", 1.5, 17.5, 22.5, 18.5, obj=False)
    return p.pixelate()


@dish("Fruit Cobbler", "cobbler", "fruit cobbler", "peach cobbler", "crumble", "apple crumble", "fruit crumble",
      "apple crisp", "berry crumble", "rhubarb crumble", "blackberry cobbler")
def fruit_cobbler():
    p = Pen()
    p.ellipse("p", 0.5, 7, 23.5, 18, obj="dish")
    p.ellipse("v", 2, 8, 22, 16, obj=False)
    dots(p, "b", ((4, 12), (19, 11), (12, 14), (8, 9)))
    for x, y in ((3, 10), (7, 12), (11, 9.5), (15, 12), (17, 9)):
        p.ellipse("t", x, y, x + 4.5, y + 3)
        p.dot("g", int(x + 1), int(y + 1))
    p.rect("p", 0.5, 12.5, 23.5, 19, obj="front")
    p.ellipse("p", 0.5, 15, 23.5, 22.5, obj="front")
    p.rect("P", 0.5, 17, 23.5, 18, obj=False)
    p.ellipse("c", 7, 3, 16, 10)
    p.ellipse("w", 7.5, 3, 15.5, 8.5, obj=False)
    p.ellipse("c", 6.5, 7.5, 9.5, 10)
    p.line("l", (14, 3), (16.5, 2), w=1)
    return p.pixelate()


@dish("Smores", "smore", "smores bar", "smores dip", "toasted marshmallow")
def smores():
    p = Pen()
    p.poly("t", (2, 16), (20, 16), (22.5, 13), (4.5, 13), obj="c1")
    p.rect("t", 2, 16, 20, 19.5, obj="c1")
    p.poly("k", (20, 16), (22.5, 13), (22.5, 16.5), (20, 19.5), obj="c1")
    dots(p, "k", ((6, 14), (11, 14), (16, 14)))
    p.rect("K", 3, 11, 20, 13.5, obj="choc")
    p.line("o", (8.5, 11.2), (8.5, 13.2), w=0.5); p.line("o", (14, 11.2), (14, 13.2), w=0.5)
    p.rrect("w", 3, 6.5, 21, 11.5, r=2.4, obj="mallow")
    p.rrect("g", 3, 6.5, 21, 8.3, r=1.5, obj=False)
    p.rect("G", 5, 7, 8, 7.8, obj=False)
    p.rrect("w", 6, 10, 9, 13, r=1.4, obj=False)
    p.poly("t", (1.5, 6.5), (19.5, 6.5), (22, 3.5), (4, 3.5), obj="c2")
    p.rect("t", 1.5, 6.5, 19.5, 8.5, obj="c2")
    p.poly("k", (19.5, 6.5), (22, 3.5), (22, 5.5), (19.5, 8.5), obj="c2")
    dots(p, "k", ((6, 5), (11, 5), (16, 5)))
    return p.pixelate()


@dish("Dango", "dango", "hanami dango", "mitarashi dango", "tang hu lu", "tanghulu", "kushi dango")
def dango():
    p = Pen()
    p.line("t", (3, 22), (20, 1), w=1.1)
    for i, (ch, sh) in enumerate((("l", "m"), ("w", "c"), ("r", "R"))):
        cx, cy = 7.2 + i * 4.6, 16.8 - i * 5.6
        p.ellipse(ch, cx - 3.6, cy - 3.6, cx + 3.6, cy + 3.6)
        p.pie(sh, (cx - 3, cy - 3, cx + 3, cy + 3), 20, 110, obj=False)
        p.line("w" if ch != "w" else "c", (cx - 1.8, cy - 1.2), (cx - 0.5, cy - 2.4), w=0.8)
    return p.pixelate()


# --- breads --------------------------------------------------------------------------
@dish("Banana Bread", "banana bread", "banana loaf", "zucchini bread", "pumpkin bread", "loaf cake",
      "pound cake", "lemon drizzle", "quick bread", "date loaf")
def banana_bread():
    p = Pen()
    board(p, 15, 22)
    p.rrect("k", 1.5, 6, 15, 17.5, r=1.5, obj="loaf")
    p.rrect("K", 1.5, 4.5, 15, 9, r=2, obj="loaf")
    p.line("t", (3.5, 7), (13, 7), w=1)
    p.ellipse("y", 5, 3.5, 11, 6.5, obj="ban")
    p.line("g", (5.5, 5.8), (10.5, 5.8), w=0.5)
    for i, x in enumerate((15.5, 18.5)):
        p.rrect("k", x, 8 + i * 0.6, x + 4.5, 19, r=1)
        p.rrect("t", x + 0.7, 9 + i * 0.6, x + 3.8, 18.3, r=0.6, obj=False)
        dots(p, "K", ((int(x + 1), 12), (int(x + 2), 15), (int(x + 3), 13)))
    return p.pixelate()


@dish("Sourdough Loaf", "sourdough", "sourdough bread", "boule", "country loaf", "artisan bread", "rye bread",
      "no knead bread", "whole wheat bread", "crusty bread", "bread loaf", "dutch oven bread")
def sourdough_loaf():
    p = Pen()
    board(p, 15, 22)
    p.ellipse("k", 1.5, 4, 22.5, 19, obj="loaf")
    p.ellipse("t", 3, 4.8, 21, 15, obj=False)
    p.line("c", (6, 12.5), (10, 8.5), (15, 7), (19, 8), w=1.6)
    p.line("K", (6.5, 13.4), (10.4, 9.6), (15, 8.2), (19, 9), w=0.6)
    scatter(p, "w", (4, 5.5, 20, 13), 9, seed=21)
    p.ellipse("K", 2, 15, 22, 19, obj=False)
    return p.pixelate()


@dish("Baguette", "baguette", "french bread", "garlic bread", "ficelle", "banh mi bread")
def baguette():
    p = Pen()
    p.line("g", (3.5, 20), (20.5, 3.5), w=6.2)
    p.ellipse("g", 0.8, 15.5, 7.5, 22.5, obj=False)
    for i in range(4):
        cx, cy = 6.5 + i * 3.6, 16.5 - i * 3.6
        p.line("y", (cx - 1.6, cy - 0.8), (cx + 1.2, cy + 1.8), w=1.1)
        p.line("G", (cx - 2, cy - 0.4), (cx - 1.2, cy - 1.3), w=0.6)
    p.line("G", (5.5, 21.5), (21.5, 5.5), w=0.7)
    return p.pixelate()


@dish("Bagel", "bagel", "everything bagel", "bagel and lox", "lox bagel", "bialy", "simit", "sesame bagel")
def bagel():
    p = Pen()
    plate(p, 13.5, 23, rim="k", inner="c")
    p.ellipse("G", 1.5, 6, 22.5, 20, obj="b")
    p.ellipse("g", 2, 5.5, 22, 17.5, obj=False)
    p.ellipse("G", 9, 10, 15, 13.5, obj=False)
    p.ellipse("c", 9.8, 10.6, 14.2, 13, obj=False)
    p.ellipse("k", 9.8, 10.6, 14.2, 11.7, obj=False)
    dots(p, "w", ((5, 9), (8, 7), (12, 7), (16, 7), (19, 10), (4, 13), (7, 15), (17, 15), (20, 13), (11, 16), (14, 16)))
    dots(p, "o", ((6, 11), (10, 8), (15, 9), (18, 12), (9, 14)))
    p.line("y", (5, 8), (7.5, 6.8), w=0.7)
    return p.pixelate()


@dish("Soft Pretzel", "pretzel", "soft pretzel", "brezel", "bretzel", "pretzel bite")
def soft_pretzel():
    p = Pen()
    w = 2.8
    p.line("P", (12, 4), (8, 4.5), (4, 7.5), (3, 12), (5, 16.5), (9, 18), (12, 15), (15, 18), (19, 16.5),
           (21, 12), (20, 7.5), (16, 4.5), (12, 4), w=w, obj="pz")
    p.line("P", (9, 18), (13.5, 11), (14, 8), w=w, obj="pz")
    p.line("P", (15, 18), (10.5, 11), (10, 8), w=w, obj="pz2")
    p.line("p", (5, 9), (6.5, 6.2), (10, 5.3), w=0.8)
    p.line("p", (14, 5.3), (17.5, 6.2), (19, 9), w=0.8)
    dots(p, "w", ((4, 12), (7, 17), (19, 14), (16, 6), (8, 6), (12, 13), (20, 10), (11, 9)))
    return p.pixelate()
