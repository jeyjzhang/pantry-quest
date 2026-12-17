"""Breakfast, bowls/salads/soups, seafood, snacks and drinks.

Drinks are told apart by vessel first (cup and saucer, demitasse, mug, clay cup,
highball, mason jar, takeaway cup, sundae glass, martini V, margarita glass, wine
glass, stein, pitcher, tea glass), then by colour and garnish.
"""
from kit import *
from shapes import S


# --- helpers -------------------------------------------------------------------------
def ring(p, ch, box, w, obj=True):
    """Ellipse outline with a real (transparent) hole."""
    i = p._id(obj)
    b = p._b(box)
    p.d.ellipse(b, outline=p._c(ch), width=int(w * S))
    if i is not None:
        p.di.ellipse(b, outline=i, width=int(w * S))


def bread(p, x0, y0, x1, y1, crust="k", inner="t", obj=None):
    """Slice of sandwich bread: two rounded lobes on top."""
    obj = obj or object()
    w, h = x1 - x0, y1 - y0
    lob, hl = w * 0.58, h * 0.5
    p.ellipse(crust, x0, y0, x0 + lob, y0 + hl, obj=obj)
    p.ellipse(crust, x1 - lob, y0, x1, y0 + hl, obj=obj)
    p.rrect(crust, x0 + 0.2, y0 + hl * 0.5, x1 - 0.2, y1, r=1.2, obj=obj)
    p.ellipse(inner, x0 + 1, y0 + 1, x0 + lob - 0.3, y0 + hl, obj=False)
    p.ellipse(inner, x1 - lob + 0.3, y0 + 1, x1 - 1, y0 + hl, obj=False)
    p.rrect(inner, x0 + 1.1, y0 + hl * 0.5, x1 - 1.1, y1 - 1.1, r=0.8, obj=False)


def bacon(p, x0, x1, y, obj, amp=1.2):
    pts = [(x0 + (x1 - x0) * i / 4, y + (amp if i % 2 else -amp) * 0.8) for i in range(5)]
    p.line("R", *pts, w=2.6, obj=obj)
    p.line("c", *[(x, yy - 0.2) for x, yy in pts], w=0.6)
    p.line("b", *[(x, yy + 0.8) for x, yy in pts], w=0.5)


def ice(p, pts, ch="w", size=2.6):
    for x, y in pts:
        p.rrect(ch, x, y, x + size, y + size, r=0.5, obj=False)


def mint_sprig(p, x, y):
    p.ellipse("m", x, y + 1, x + 3.2, y + 3.5)
    p.ellipse("l", x + 2, y - 0.5, x + 5.2, y + 2)
    p.ellipse("m", x + 3.5, y + 1.5, x + 6.5, y + 4)


def lemon_wheel(p, box, rind="g", flesh="y", spoke="w"):
    x0, y0, x1, y1 = box
    p.ellipse(rind, *box)
    p.ellipse(flesh, x0 + 0.8, y0 + 0.8, x1 - 0.8, y1 - 0.8, obj=False)
    cx, cy = (x0 + x1) / 2, (y0 + y1) / 2
    p.line(spoke, (x0 + 1.2, cy), (x1 - 1.2, cy), w=0.5)
    p.line(spoke, (cx, y0 + 1.2), (cx, y1 - 1.2), w=0.5)


def tall_glass(p, liquid, fill_top=7, x0=6, x1=18, y0=3, y1=21.5, rim="c"):
    glass(p, x0, x1, y0, y1, liquid=liquid, fill_top=fill_top, rim=rim)
    p.rect("w", x0 + 1.2, fill_top + 1.5, x0 + 2, y1 - 3, obj=False)   # glint


def wine_glass(p, liquid, cx=12, top=2, fill=7, glassc="c"):
    p.rect(glassc, cx - 0.6, 13, cx + 0.6, 20, obj="wg")
    p.ellipse(glassc, cx - 5, 19.5, cx + 5, 22.5, obj="wg")
    p.pie(glassc, (cx - 6, top - 6, cx + 6, 14.5), 0, 180, obj="wg")
    p.rect(glassc, cx - 6, top, cx + 6, top + 2.5, obj="wg")
    p.pie(liquid, (cx - 5.2, fill - 6.5, cx + 5.2, 13.7), 0, 180, obj=False)
    p.rect("w", cx - 4.5, top + 1, cx - 3.6, fill + 1, obj=False)


def pitcher_body(p, x0, x1, y0, y1, ch="c", obj="pit"):
    p.rrect(ch, x1 - 2, y0 + 2, x1 + 3.5, y0 + 11, r=2.5, obj=obj)
    p.poly(ch, (x0 - 1.5, y0), (x0 + 2, y0 + 1.5), (x0 + 1, y1), (x1, y1), (x1 - 0.5, y0), obj=obj)


# --- breakfast -------------------------------------------------------------------------
@dish("Pancakes", "pancake", "pancake stack", "buttermilk pancake", "flapjack", "hotcake",
      "blueberry pancake", "fluffy pancake", "souffle pancake")
def pancake_stack():
    p = Pen()
    plate(p, 15.5, 22.5)
    for i, y in enumerate((16.5, 13.8, 11.1, 8.4)):
        p.rrect("t", 2.5, y, 21.5, y + 3.4, r=1.6, obj=f"pc{i}")
        p.rect("k", 3.5, y + 2.4, 20.5, y + 3, obj=False)
    p.ellipse("g", 2.5, 6.2, 21.5, 10.8, obj="pc3")
    p.ellipse("P", 5, 6.8, 19, 10.2, obj=False)
    p.rrect("P", 5.5, 9, 7.2, 14.5, r=0.8, obj=False)
    p.rrect("P", 12, 9, 13.6, 12.6, r=0.8, obj=False)
    p.rrect("P", 17, 9, 18.6, 16.6, r=0.8, obj=False)
    p.rrect("y", 9.5, 5, 14.5, 8.8, r=0.5)
    p.rect("w", 10.4, 5.8, 12, 6.6, obj=False)
    return p.pixelate()


@dish("Waffles", "waffle", "belgian waffle", "liege waffle", "buttermilk waffle",
      "chicken and waffle", "croffle")
def waffles():
    p = Pen()
    plate(p, 14, 22.5)
    p.rrect("g", 3, 3.5, 21, 19.5, r=1.5)
    for v in (6.5, 10.5, 14.5, 18):
        p.line("G", (v - 0.2, 4.3), (v - 0.2, 18.8), w=1)
    for v in (7, 11, 15):
        p.line("G", (3.8, v), (20.2, v), w=1)
    p.rrect("y", 7.2, 7.6, 12, 11.4, r=0.5, obj=False)
    p.rect("w", 7.8, 8, 11.4, 8.8, obj=False)
    p.rect("G", 7.4, 10.6, 12, 11.4, obj=False)
    p.ellipse("b", 16, 2, 20.5, 6.5); p.rect("l", 17.3, 1.4, 19.3, 2.6, obj=False)
    p.ellipse("b", 18.5, 5, 22.5, 9)
    p.ellipse("v", 15, 5.5, 18, 8.5)
    dots(p, "y", ((17, 4), (19, 6), (20, 7)))
    return p.pixelate()


@dish("French Toast", "french toast", "pain perdu", "brioche french toast",
      "eggy bread", "hong kong french toast", "stuffed french toast")
def french_toast():
    p = Pen()
    plate(p, 14, 22.5)
    bread(p, 2.5, 3, 14.5, 16, crust="K", inner="g")
    bread(p, 9, 6.5, 21.5, 19.5, crust="K", inner="g")
    dots(p, "G", ((5, 7), (8, 11), (12, 14), (14, 15), (17, 10)))
    scatter(p, "w", (10, 8, 20, 18), 14, seed=3)
    scatter(p, "w", (3.5, 4, 9, 13), 6, seed=4)
    p.ellipse("b", 12.5, 9, 16, 12.5); p.dot("r", 13, 10)
    p.ellipse("v", 15.5, 10.5, 18.5, 13.5)
    p.ellipse("b", 14, 12.5, 17.5, 16); p.dot("r", 15, 13)
    return p.pixelate()


@dish("Eggs Benedict", "eggs benedict", "egg benedict", "benedict", "eggs florentine",
      "eggs royale")
def eggs_benedict():
    p = Pen()
    plate(p, 14.5, 22.5)
    for i, x in enumerate((1.8, 12.2)):
        p.rrect("t", x, 14, x + 10, 17.5, r=1, obj=f"mf{i}")
        p.rect("k", x + 0.5, 16.3, x + 9.5, 17, obj=False)
        p.rrect("R", x - 0.3, 12.3, x + 10.3, 14.5, r=1, obj=f"hm{i}")
        p.rect("r", x + 0.5, 12.8, x + 9.5, 13.4, obj=False)
        p.pie("w", (x + 0.6, 5, x + 9.4, 19), 180, 360, obj=f"eg{i}")
        p.ellipse("y", x + 1.2, 6, x + 8.8, 10.5, obj=False)
        p.rrect("y", x + 1.4, 8, x + 3, 12.6, r=0.7, obj=False)
        p.rrect("y", x + 6.5, 8, x + 8.2, 11.8, r=0.7, obj=False)
        p.dot("p", x + 4, 7); p.dot("l", x + 6, 7)
    return p.pixelate()


@dish("Omelette", "omelette", "omelet", "denver omelette", "cheese omelette", "western omelette", "frittata")
def omelette():
    p = Pen()
    plate(p, 11, 22)
    p.pie("y", (2.5, 4, 21.5, 27), 180, 360, obj="om")
    p.rect("y", 2.5, 15, 21.5, 16.6, obj="om")
    p.pie("g", (4.5, 6, 19.5, 26), 200, 260, obj=False)
    p.ellipse("g", 13, 7, 17, 9, obj=False)
    p.ellipse("R", 5, 14.5, 9, 17.2, obj=False)
    p.ellipse("l", 9, 15, 12.5, 17.4, obj=False)
    p.ellipse("c", 12.5, 14.5, 16, 17.2, obj=False)
    p.ellipse("R", 16, 15, 19.5, 17.4, obj=False)
    p.line("G", (3, 15), (21, 15), w=0.6)
    dots(p, "m", ((8, 9), (11, 7), (14, 11), (17, 10), (6, 12)))
    return p.pixelate()


@dish("Avocado Toast", "avocado toast", "avo toast", "smashed avocado", "avocado on toast")
def avocado_toast():
    p = Pen()
    plate(p, 14, 22.5)
    bread(p, 3, 2.5, 21, 20.5, crust="k", inner="t")
    p.ellipse("l", 4.6, 5, 12.5, 12, obj=False)
    p.ellipse("l", 10.5, 4.5, 19.6, 12.5, obj=False)
    p.ellipse("l", 4.8, 9, 19.2, 18.6, obj=False)
    scatter(p, "m", (5, 5.5, 19, 18), 22, seed=31)
    scatter(p, "M", (6, 7, 18, 17), 7, seed=32)
    dots(p, "R", ((7, 8), (13, 6), (16, 10), (9, 15), (15, 16), (11, 11), (18, 14)))
    dots(p, "w", ((10, 8), (14, 13), (7, 12)))
    return p.pixelate()


@dish("Full English Breakfast", "full english", "english breakfast", "fry up", "full breakfast",
      "irish breakfast", "scottish breakfast", "big breakfast")
def full_english():
    p = Pen()
    plate(p, 7, 22.5)
    p.rrect("K", 3, 9, 12.5, 12, r=1.5); p.rect("k", 4.5, 9.6, 11, 10.3, obj=False)
    p.rrect("K", 3.5, 12, 13, 15, r=1.5); p.rect("k", 5, 12.6, 11.5, 13.3, obj=False)
    fried_egg(p, 16.5, 11.5, rx=4.5, ry=3)
    p.ellipse("p", 3.5, 15.5, 10.5, 20.5)
    dots(p, "P", ((5, 17), (7, 16), (8, 18), (6, 19), (9, 17)))
    p.ellipse("R", 10.5, 15.5, 15.5, 20); p.ellipse("b", 11.7, 16.4, 14.3, 18.5, obj=False)
    bacon(p, 15, 21.5, 17.5, "bc", amp=1)
    return p.pixelate()


@dish("Oatmeal", "oatmeal", "porridge", "oat porridge", "overnight oat", "rolled oat",
      "steel cut oat", "oatmeal bowl", "bircher muesli")
def oatmeal():
    p = Pen()
    p.line("s", (15, 3), (19.5, 11), w=1.4)
    bowl(p, body="u", band="w", top=13)
    p.ellipse("c", 1.2, 9.5, 22.8, 16.5)
    scatter(p, "t", (3, 10.5, 21, 15.5), 18, seed=7)
    for x, y in ((3, 11), (6.5, 9.8), (10, 9.6)):
        p.ellipse("y", x, y, x + 4, y + 3.2); p.dot("g", int(x + 2), int(y + 1))
    for x, y in ((6, 13), (9, 13.5), (12, 12.5)):
        p.ellipse("v", x, y, x + 2.6, y + 2.6)
    p.line("k", (13, 12), (15, 13.5), (18, 13), (19, 14.5), w=0.7)
    p.ellipse("s", 15.5, 9, 21.5, 12.5)
    return p.pixelate()


@dish("Yogurt Parfait", "parfait", "yogurt parfait", "yoghurt parfait", "granola parfait",
      "granola cup", "yogurt cup")
def yogurt_parfait():
    p = Pen()
    p.poly("c", (5, 5), (19, 5), (17.5, 21.5), (6.5, 21.5), obj="gl")
    bands = (("w", 7, 9.5), ("b", 9.5, 12), ("t", 12, 14.5), ("w", 14.5, 17), ("v", 17, 19.5), ("t", 19.5, 21))
    for ch, a, b in bands:
        p.rect(ch, 6, a, 18, b, obj=False)
    scatter(p, "k", (6, 12, 18, 14.5), 6, seed=2)
    scatter(p, "k", (6.5, 19.5, 17.5, 21), 3, seed=5)
    p.rect("c", 5, 4.5, 19, 5.5, obj=False)
    p.ellipse("w", 5.5, 3.5, 18.5, 8)
    p.ellipse("b", 7, 1.5, 11, 5.5); p.dot("r", 8, 2)
    p.ellipse("v", 11.5, 2.5, 14.5, 5.5)
    p.ellipse("u", 14, 3, 17, 6)
    mint_sprig(p, 9.5, 0.5)
    return p.pixelate()


@dish("Smoothie Bowl", "smoothie bowl", "acai bowl", "acai", "pitaya bowl", "dragon fruit bowl")
def smoothie_bowl():
    p = Pen()
    bowl(p, body="w", band="m", top=13)
    p.ellipse("v", 1.2, 8.5, 22.8, 16.5)
    for x in (3.5, 7, 10.5, 14, 17.5):                  # banana coins row
        p.ellipse("y", x, 8.4, x + 3.4, 11.4)
        p.dot("c", int(x + 1), 9)
    p.rect("t", 3, 11.6, 21, 13.2, obj=False)           # granola row
    scatter(p, "k", (3.5, 11.6, 20.5, 13.2), 6, seed=9)
    for x in (5, 8.3, 11.6, 14.9, 18.2):                # berry row
        p.ellipse("b" if x < 12 else "u", x, 13.2, x + 2.6, 15.6)
    return p.pixelate()


@dish("Bacon and Eggs", "bacon and egg", "bacon egg", "eggs and bacon", "sunny side up", "bacon breakfast")
def bacon_and_eggs():
    p = Pen()
    plate(p, 8, 22.5)
    for i, (cx, cy) in enumerate(((6.5, 10.5), (9.5, 16.5))):
        p.ellipse("w", cx - 5, cy - 3.6, cx + 5, cy + 3.6, obj=f"e{i}")
        p.ellipse("p", cx - 2, cy - 1.9, cx + 2, cy + 1.7, obj=False)
        p.dot("y", int(cx - 1), int(cy - 1))
    for i, x in enumerate((15.5, 19.5)):
        pts = [(x + (1.2 if k % 2 else -1.2) * 0.8, 6.5 + k * 3.3) for k in range(5)]
        p.line("R", *pts, w=2.8, obj=f"b{i}")
        p.line("c", *[(a - 0.3, b) for a, b in pts], w=0.6)
        p.line("b", *[(a + 0.9, b) for a, b in pts], w=0.5)
    return p.pixelate()


@dish("Biscuits and Gravy", "biscuits and gravy", "biscuit and gravy", "sausage gravy",
      "country gravy", "sawmill gravy")
def biscuits_and_gravy():
    p = Pen()
    plate(p, 11, 22.5)
    p.rrect("t", 13, 4, 22, 11.5, r=2.5, obj="b1")        # whole biscuit behind
    p.ellipse("g", 13, 3, 22, 8, obj="b1")
    p.ellipse("G", 15, 4.2, 20, 6.6, obj=False)
    p.rect("y", 14, 8.5, 21, 9.3, obj=False)
    p.rrect("g", 2, 10, 13, 17.5, r=2, obj="b2")          # split biscuit under gravy
    p.rrect("g", 10, 11, 21, 18.5, r=2, obj="b3")
    p.ellipse("c", 2.5, 7.5, 19.5, 16, obj="gr")
    p.ellipse("c", 3, 12, 15, 21, obj="gr")
    p.rrect("c", 15, 13, 17.5, 19.5, r=1.2, obj="gr")
    p.ellipse("w", 5, 9, 14, 12, obj=False)
    dots(p, "K", ((7, 13), (12, 11), (16, 14), (9, 17), (5, 16)))
    dots(p, "S", ((6, 10), (10, 12), (14, 10), (8, 15), (13, 14), (11, 18), (16, 17), (4, 13), (17, 11)))
    return p.pixelate()


@dish("Hash Browns", "hash brown", "hashbrown", "rosti", "potato rosti", "potato pancake",
      "latke", "shredded potato")
def hash_browns():
    p = Pen()
    plate(p, 11, 22.5)
    for i, (x, y) in enumerate(((1.5, 4), (11, 3), (5, 10.5))):
        p.rrect("g", x, y, x + 11.5, y + 7.5, r=3.2, obj=f"hb{i}")
        p.rect("G", x + 1, y + 5.5, x + 10.5, y + 6.3, obj=False)
        for k in range(5):
            xx = x + 1.6 + k * 2
            p.line("G", (xx, y + 1.2 + (k % 2)), (xx + 1.4, y + 2.6 + (k % 2)), w=0.6)
            p.line("y", (xx + 0.6, y + 3.2 + (k % 2)), (xx + 1.8, y + 4.4 + (k % 2)), w=0.6)
    p.ellipse("R", 17, 13.5, 22.5, 18.5); p.dot("b", 19, 15)
    return p.pixelate()


@dish("Breakfast Burrito", "breakfast burrito", "breakfast wrap", "egg burrito",
      "sausage burrito", "chorizo burrito")
def breakfast_burrito():
    p = Pen()
    p.rrect("c", 1.5, 7, 17, 19, r=5, obj="bu")
    p.rect("s", 1.5, 8, 9, 19, obj=False)
    p.line("S", (2.5, 10), (8, 11), w=0.6); p.line("S", (2.5, 15), (8, 14), w=0.6)
    p.line("w", (3, 12.5), (7.5, 12.5), w=0.6)
    dots(p, "t", ((11, 9), (13, 16), (10, 14)))
    p.ellipse("c", 12, 5.5, 22.5, 20.5)
    p.ellipse("y", 13.3, 6.8, 21.2, 19.2, obj=False)
    p.ellipse("R", 14, 8, 17.5, 11.5, obj=False)
    p.ellipse("g", 17.5, 13, 20.5, 16, obj=False)
    p.ellipse("K", 14.5, 14.5, 17, 17, obj=False)
    p.ellipse("m", 18, 8.5, 20.5, 11, obj=False)
    dots(p, "w", ((16, 12), (19, 17)))
    return p.pixelate()


@dish("Eggs on Toast", "egg on toast", "eggs on toast", "egg toast", "egg in a hole", "egg in a basket")
def eggs_on_toast():
    p = Pen()
    plate(p, 14, 22.5)
    bread(p, 3, 2.5, 21, 20.5, crust="k", inner="g")
    p.ellipse("w", 4.5, 7, 19.5, 18)
    p.ellipse("c", 10, 13.5, 16, 17.5, obj=False)
    p.ellipse("p", 9, 9, 14.5, 14)
    p.dot("y", 10, 10)
    dots(p, "S", ((7, 10), (17, 12), (12, 16)))
    return p.pixelate()


# --- bowls, salads, soups ------------------------------------------------------------------
@dish("Green Salad", "green salad", "garden salad", "side salad", "house salad",
      "mixed green", "leafy salad", "tossed salad")
def green_salad():
    p = Pen()
    for i, (x, y, ch) in enumerate(((2, 7.5, "m"), (7, 5, "l"), (12.5, 5.5, "m"), (16.5, 7.5, "l"),
                                    (4.5, 9, "l"), (11, 8.5, "M"))):
        p.ellipse(ch, x, y, x + 6.5, y + 6)
        p.line("M" if ch == "l" else "l", (x + 1.5, y + 3.5), (x + 4.5, y + 2), w=0.5)
    p.ellipse("R", 13.5, 9, 17.5, 13); p.dot("r", 14, 10)
    p.ellipse("R", 6.5, 9.5, 10.5, 13.5); p.dot("r", 7, 10)
    p.pie("c", (16.5, 9, 21.5, 15), 180, 360); p.pie("m", (16.5, 9, 21.5, 15), 180, 210, obj=False)
    p.line("v", (10, 7), (12.5, 6), (14.5, 7.5), w=0.7)
    bowl(p, body="k", band="K", top=13)
    return p.pixelate()


@dish("Poke Bowl", "poke", "poke bowl", "salmon poke", "ahi poke", "tuna poke",
      "chirashi", "sashimi bowl", "salmon bowl")
def poke_bowl():
    p = Pen()
    bowl(p, body="S", band="u", top=13)
    p.ellipse("c", 1.2, 8.5, 22.8, 16.5)
    for x, y in ((2.5, 9.5), (6.5, 8.2), (4.5, 12.2)):
        p.rrect("r", x, y, x + 4.5, y + 4, r=0.5)
        p.line("w", (x + 0.8, y + 3.2), (x + 3.4, y + 0.8), w=0.6)
    for x, y in ((14.5, 8.2), (18, 10), (15, 12)):
        p.rrect("B", x, y, x + 4.2, y + 3.8, r=0.5)
        p.rect("b", x + 0.8, y + 0.6, x + 3, y + 1.4, obj=False)
    for i in range(3):
        p.ellipse("M", 10 + i * 1.4, 9 + i * 0.3, 12.6 + i * 1.4, 14.5)
        p.ellipse("l", 10.5 + i * 1.4, 9.6 + i * 0.3, 12.2 + i * 1.4, 13.8, obj=False)
    dots(p, "w", ((10, 15), (14, 15), (20, 14)))
    return p.pixelate()


@dish("Buddha Bowl", "buddha bowl", "grain bowl", "power bowl", "nourish bowl", "quinoa bowl",
      "harvest bowl", "macro bowl", "bliss bowl")
def buddha_bowl():
    p = Pen()
    bowl(p, body="c", band="m", top=13)
    p.ellipse("t", 1.2, 8.5, 22.8, 16.5)
    scatter(p, "c", (8, 12, 16, 16), 5, seed=11)
    for x, y, ch in ((2, 9.5, "M"), (4.5, 8, "m"), (2.5, 11.5, "m")):      # greens
        p.ellipse(ch, x, y, x + 5, y + 3.5)
    for k in range(4):                                                     # red cabbage
        p.line("v", (9 + k * 1.3, 8.2), (10 + k * 1.3, 11.5), w=0.8)
    for x, y in ((15, 8.4), (18.5, 9.5), (16.5, 11.8)):                    # sweet potato
        p.rrect("p", x, y, x + 3.4, y + 3, r=0.5)
        p.rect("g", x + 0.6, y + 0.5, x + 1.8, y + 1.1, obj=False)
    for x, y in ((4.5, 13.2), (7, 13.8), (6, 11.8)):                       # chickpeas
        p.ellipse("g", x, y, x + 2.5, y + 2.3)
    for i in range(3):                                                     # avocado
        p.ellipse("M", 10 + i * 1.6, 11.5, 13 + i * 1.6, 15.5)
        p.ellipse("l", 10.5 + i * 1.6, 12, 12.6 + i * 1.6, 15, obj=False)
    p.line("w", (8, 10.5), (11, 12), (14, 10.5), (17, 12), w=0.6)
    return p.pixelate()


@dish("Fruit Salad", "fruit salad", "fruit bowl", "fruit cup", "macedonia", "mixed fruit")
def fruit_salad():
    p = Pen()
    p.ellipse("b", 3, 6, 9, 11.5); dots(p, "y", ((5, 8), (7, 9), (6, 10)))
    p.rect("l", 4.5, 5.5, 7.5, 6.5, obj=False)
    p.ellipse("l", 13, 5, 19.5, 11); p.ellipse("c", 15.4, 7.2, 17.1, 8.8, obj=False)
    dots(p, "M", ((14, 7), (16, 6), (18, 7), (14, 9), (16, 10), (18, 9)))
    p.pie("p", (7.5, 7, 14.5, 15), 180, 360); p.pie("g", (8.7, 8.2, 13.3, 13.8), 180, 360, obj=False)
    p.ellipse("y", 17, 9, 21.5, 13); p.dot("c", 18, 10)
    p.ellipse("u", 3.5, 10, 6.5, 13); p.ellipse("v", 6, 11, 9, 14)
    p.rrect("y", 11, 10.5, 14.5, 13.5, r=0.4); p.dot("g", 12, 12)
    p.ellipse("b", 14, 10, 17.5, 13.5)
    bowl(p, body="w", band="R", top=13)
    return p.pixelate()


@dish("Potato Salad", "potato salad", "german potato salad", "kartoffelsalat", "creamy potato salad")
def potato_salad():
    p = Pen()
    bowl(p, body="M", band="m", top=13)
    p.ellipse("c", 1.2, 9, 22.8, 16.5)
    for x, y in ((2.5, 10), (7, 8.5), (11.5, 9.5), (4.5, 12.5), (9.5, 12.2), (14, 12.6)):
        p.rrect("y", x, y, x + 4.6, y + 3.8, r=0.7)
        p.rect("g", x + 0.5, y + 2.8, x + 4.1, y + 3.4, obj=False)
    egg_half(p, 18.5, 11, rx=3, ry=2.2, yolk="g")
    dots(p, "m", ((4, 13), (9, 12), (13, 11), (17, 15), (7, 16), (12, 16), (16, 9)))
    dots(p, "p", ((6, 10), (13, 14), (10, 9), (19, 14)))
    return p.pixelate()


@dish("Coleslaw", "coleslaw", "cole slaw", "slaw", "cabbage slaw", "asian slaw")
def coleslaw():
    p = Pen()
    bowl(p, body="u", band="w", top=13)
    p.ellipse("c", 1.2, 8, 22.8, 16.5)
    p.ellipse("c", 4, 5.5, 20, 12)
    cols = "plvlpvlpvplp"
    for i in range(12):
        x = 3.5 + (i * 5.3) % 16
        y = 7 + (i * 3.7) % 8
        d = 1 if i % 2 else -1
        p.line(cols[i], (x, y), (x + 3, y + 0.9 * d), w=0.8)
    for i in range(10):
        x = 4 + (i * 4.1) % 15
        y = 8 + (i * 2.9) % 7
        p.line("w", (x, y + 0.5), (x + 2.5, y - 0.4), w=0.6)
    return p.pixelate()


@dish("Tomato Soup", "tomato soup", "cream of tomato", "tomato bisque", "roasted tomato soup",
      "grilled cheese and tomato soup")
def tomato_soup():
    p = Pen()
    p.poly("k", (1, 12), (8, 2), (11, 12), obj="gc")
    p.poly("t", (2.5, 11.5), (8, 3.8), (10, 11.5), obj=False)
    p.rect("g", 2.5, 8.5, 10, 9.5, obj=False)
    bowl(p, body="w", band="b", top=13.5)
    p.ellipse("R", 1.2, 10, 22.8, 17)
    p.line("w", (13, 13.5), (11.5, 12.5), (9, 13), (9, 14.8), (12, 15.6), (15.5, 14.5), (16, 12.5), (13.5, 11.2), w=0.7)
    p.ellipse("m", 16, 10.5, 19.5, 13); p.ellipse("l", 18, 10.2, 21, 12.4)
    return p.pixelate()


@dish("Chicken Noodle Soup", "chicken noodle soup", "chicken noodle", "chicken soup",
      "matzo ball soup", "chicken and rice soup")
def chicken_noodle_soup():
    p = Pen()
    p.rrect("s", 15, 3, 17, 11, r=0.8)
    bowl(p, body="w", band="R", top=13)
    p.ellipse("g", 1.2, 9.5, 22.8, 16.5)
    for off in (0, 1.6, 3.2):
        p.line("y", (3, 11.5 + off), (6, 10.5 + off), (10, 12 + off), (14, 10.8 + off), (20, 12 + off), w=0.8)
    for x, y in ((4, 11), (11, 12.5), (17, 13)):
        p.ellipse("p", x, y, x + 3, y + 2.4)
        p.dot("g", x + 1, y + 1)
    for x, y in ((8, 10), (14, 11.5)):
        p.rrect("c", x, y, x + 3, y + 2.3, r=0.5)
    dots(p, "l", ((7, 13), (13, 14), (19, 11), (3, 14)))
    p.ellipse("s", 13.5, 9.5, 19, 12.5)
    return p.pixelate()


@dish("Butternut Squash Soup", "butternut squash soup", "squash soup", "pumpkin soup",
      "butternut soup", "carrot soup", "kabocha soup", "sweet potato soup")
def butternut_squash_soup():
    p = Pen()
    p.rect("M", 16.5, 1, 18, 3, obj="sq")
    p.rrect("t", 14.5, 2.5, 20, 10, r=2.5, obj="sq")
    p.ellipse("t", 12.5, 7, 22.5, 15, obj="sq")
    p.rect("g", 15.5, 3.5, 16.3, 8, obj=False)
    bowl(p, body="K", band="k", top=13.5)
    p.ellipse("p", 1.2, 10, 22.8, 17)
    p.line("c", (7, 13.5), (10, 12), (14, 12.7), (14.5, 14.2), (11, 15), (9.5, 14), w=0.7)
    dots(p, "M", ((5, 12), (6, 15), (17, 14), (18, 12)))
    dots(p, "l", ((4, 13), (16, 15)))
    return p.pixelate()


# --- seafood ---------------------------------------------------------------------------
@dish("Baked Salmon", "baked salmon", "salmon fillet", "roasted salmon", "pan seared salmon",
      "salmon steak", "grilled salmon", "miso salmon", "honey garlic salmon")
def baked_salmon():
    p = Pen()
    plate(p, 11, 22.5)
    for i, y in enumerate((16, 17.5)):
        p.line("l", (3, y + 1), (12, y - 1), w=1.2)
        p.dot("M", 11, y - 2)
    p.poly("r", (3, 9), (7, 5.5), (20, 6.5), (21, 13), (16, 16.5), (4, 15), obj="fi")
    for x in (7, 10.5, 14, 17.5):
        p.line("c", (x, 6.5), (x - 2.5, 15), w=0.85)
    p.line("R", (3.5, 14.5), (16, 16), (20.5, 12.8), w=0.8)
    dots(p, "m", ((9, 9), (13, 8), (16, 11), (6, 11)))
    lemon_wheel(p, (15, 13, 22, 19.5))
    return p.pixelate()


@dish("Shrimp Cocktail", "shrimp cocktail", "prawn cocktail", "cocktail shrimp", "shrimp ceviche")
def shrimp_cocktail():
    p = Pen()
    p.rect("c", 11.3, 14, 12.7, 20, obj="cg")
    p.ellipse("c", 7, 19.3, 17, 22.5, obj="cg")
    p.pie("c", (3, 2, 21, 17), 0, 180, obj="cg")
    p.ellipse("R", 4.5, 7.5, 19.5, 11)
    p.ellipse("l", 5, 9.5, 19, 12.5, obj=False)
    for i, (cx, flip) in enumerate(((6, 1), (12, 1), (18, -1))):
        pts = [(cx - 2.5 * flip, 3), (cx - 3 * flip, 6), (cx - 1 * flip, 9), (cx + 1.5 * flip, 9),
               (cx + 2.5 * flip, 7)]
        p.line("r", *pts, w=2.4, obj=f"sh{i}")
        p.line("p", pts[1], pts[2], w=0.6)
        p.poly("R", (cx - 2.5 * flip, 3.5), (cx - 4.2 * flip, 1), (cx - 0.8 * flip, 1.6), obj=f"sh{i}")
    lime(p, (15, 9, 22, 15), rind="g", flesh="y")
    return p.pixelate()


@dish("Lobster", "lobster", "whole lobster", "boiled lobster", "lobster tail", "lobster thermidor",
      "steamed lobster")
def whole_lobster():
    p = Pen()
    plate(p, 12, 22.5)
    p.line("R", (9.5, 8), (6, 4.5), w=1.3, obj="lob")
    p.line("R", (14.5, 8), (18, 4.5), w=1.3, obj="lob")
    p.ellipse("R", 2, 0.8, 8.5, 6.5, obj="lob"); p.poly("R", (2, 2), (0.6, 0.5), (5, 1.5), obj="lob")
    p.ellipse("R", 15.5, 0.8, 22, 6.5, obj="lob"); p.poly("R", (22, 2), (23.4, 0.5), (19, 1.5), obj="lob")
    p.rrect("R", 8.5, 5, 15.5, 13, r=3, obj="lob")
    for i, y in enumerate((13, 15, 17)):
        p.rrect("R", 9 + i * 0.4, y - 0.5, 15 - i * 0.4, y + 2.2, r=1, obj="lob")
    p.poly("R", (12, 18.5), (8, 22), (16, 22), obj="lob")
    for y in (14.6, 16.6, 18.6):
        p.line("B", (9.5, y), (14.5, y), w=0.5)
    p.rect("r", 10.5, 6.5, 11.5, 10, obj=False)
    dots(p, "r", ((3, 2), (17, 2)))
    dots(p, "o", ((10, 7), (13, 7)))
    for s in (-1, 1):
        for k in range(3):
            p.line("B", (12 + s * 3.5, 9 + k * 1.6), (12 + s * 5.5, 10 + k * 1.6), w=0.6)
    return p.pixelate()


@dish("Seafood Boil", "seafood boil", "crab boil", "crawfish boil", "shrimp boil", "low country boil",
      "cajun seafood", "crawfish", "crayfish", "snow crab", "king crab", "crab leg")
def crab_boil():
    p = Pen()
    p.rrect("t", 0.8, 9.5, 23.2, 21.5, r=1, obj="paper")
    p.rect("k", 1.5, 19.6, 22.5, 20.3, obj=False)
    for s in (-1, 1):                                   # crab legs
        for k in range(3):
            p.line("R", (11 + s * 5, 8 + k * 1.8), (11 + s * 8, 9 + k * 2.2), w=1.1, obj="crab")
    p.line("R", (7.5, 6), (5, 3), w=1.4, obj="crab"); p.line("R", (14.5, 6), (17, 3), w=1.4, obj="crab")
    p.ellipse("R", 2, 0.5, 7, 4.5, obj="crab"); p.ellipse("R", 15, 0.5, 20, 4.5, obj="crab")
    p.ellipse("R", 4.5, 4.5, 17.5, 13, obj="crab")
    p.ellipse("r", 7, 5.5, 13, 8, obj=False)
    dots(p, "B", ((6, 10), (16, 10), (11, 11)))
    p.rect("o", 4.3, 2, 4.9, 3.4, obj=False); p.rect("o", 17.1, 2, 17.7, 3.4, obj=False)
    p.rrect("y", 2, 13.5, 13, 19, r=2.4, obj="corn")
    for x in range(4, 13, 2):
        p.line("g", (x, 14), (x, 18.5), w=0.5)
    p.rect("c", 3, 14.4, 12, 15.1, obj=False)
    p.ellipse("t", 12.5, 12.5, 16.5, 16.5); p.dot("c", 13, 13)
    p.ellipse("K", 13, 16, 17, 20); p.ellipse("k", 14, 17, 16, 19, obj=False)
    lime(p, (16.5, 12.5, 23, 19), rind="g", flesh="y")
    return p.pixelate()


@dish("Oysters", "oysters", "raw oyster", "oyster on the half shell", "grilled oyster",
      "oysters rockefeller", "scallop on the half shell")
def oysters():
    p = Pen()
    plate(p, 7, 22.5, rim="s", inner="c")
    scatter(p, "w", (3, 9, 21, 20), 14, seed=13)
    shells = (((1.8, 9), (9.5, 7.2), (11.5, 12.5), (7.5, 16), (2.2, 14.2)),
              ((12.5, 7.8), (20.5, 7), (22, 12), (17, 15.5), (12.5, 13)),
              ((6, 15), (14, 13.2), (17.5, 17.8), (12, 21.6), (5.5, 20)))
    for i, pts in enumerate(shells):
        p.poly("S", *pts, obj=f"os{i}")
        cx = sum(x for x, _ in pts) / 5; cy = sum(y for _, y in pts) / 5
        inner = [(cx + (x - cx) * 0.72, cy + (y - cy) * 0.68) for x, y in pts]
        p.poly("s", *inner, obj=False)
        meat = [(cx + (x - cx) * 0.5, cy + (y - cy) * 0.46) for x, y in pts]
        p.poly("c", *meat, obj=False)
        p.line("s", (cx - 1.5, cy + 0.3), (cx + 1.5, cy - 0.3), w=0.5)
    lime(p, (8.5, 6.5, 15, 13), rind="g", flesh="y")
    return p.pixelate()


# --- snacks ----------------------------------------------------------------------------
@dish("Popcorn", "popcorn", "pop corn", "kettle corn", "caramel corn", "movie popcorn")
def popcorn():
    p = Pen()
    for i, (x, y) in enumerate(((4, 4), (8, 2), (12.5, 1.5), (16, 3.5), (6, 7), (11, 5.5), (15.5, 7),
                                (3.5, 8), (17.5, 8))):
        ch = "w" if i % 3 else "c"
        p.ellipse(ch, x, y, x + 4.5, y + 4)
        if i % 2:
            p.dot("y", int(x + 2), int(y + 2))
    p.poly("w", (3, 10), (21, 10), (18.5, 22), (5.5, 22), obj="box")
    for i in range(3):
        x = 5 + i * 5
        p.poly("b", (x, 10), (x + 2.5, 10), (x + 2.2 - (i - 1) * 0.6, 22), (x + 0.2 - (i - 1) * 0.6, 22), obj=False)
    p.poly("b", (20, 10), (21, 10), (18.5, 22), (18.2, 22), obj=False)
    return p.pixelate()


@dish("French Fries", "french fry", "fries", "frites", "shoestring fries",
      "steak fries", "seasoned fries", "potato wedge")
def french_fries():
    p = Pen()
    for i, (x, top, tilt) in enumerate(((5, 4, -1.5), (7.5, 2, -0.6), (10, 3.5, 0), (12.5, 1.5, 0.4),
                                        (15, 3, 1), (17, 5, 1.8), (9, 6, -0.3), (14, 6, 0.6))):
        p.line("y", (x, 14), (x + tilt, top), w=1.8, obj=f"fr{i}")
        p.line("g", (x + 0.6, 14), (x + tilt + 0.6, top + 1), w=0.5)
    p.poly("b", (3.5, 10), (8, 12.5), (12, 13), (16, 12.5), (20.5, 10), (18.5, 22), (5.5, 22), obj="box")
    p.rect("B", 5, 19, 19, 20, obj=False)
    return p.pixelate()


@dish("Onion Rings", "onion ring", "beer battered onion ring", "fried onion ring")
def onion_rings():
    p = Pen()
    plate(p, 14, 22.5)
    for i, box in enumerate(((1.5, 7, 11.5, 19), (12.5, 7, 22.5, 19), (6.5, 2, 17.5, 15))):
        ring(p, "g", box, 2.7, obj=f"or{i}")
        x0, y0, x1, y1 = box
        p.line("y", (x0 + 2, y0 + 3), (x0 + 4, y0 + 1.2), w=0.7)
        dots(p, "G", ((int(x1 - 2), int(y0 + 3)), (int(x0 + 1), int((y0 + y1) / 2)),
                      (int((x0 + x1) / 2), int(y1 - 1.5))))
    return p.pixelate()


@dish("Charcuterie Board", "charcuterie", "charcuterie board", "cheese board", "grazing board",
      "antipasto", "meat and cheese", "cheese platter")
def charcuterie_board():
    p = Pen()
    p.rrect("t", 19, 10, 24, 13, r=1.2, obj="board")
    p.rrect("t", 0.6, 5, 21, 21, r=2, obj="board")
    p.rect("k", 1.5, 18.6, 20, 19.3, obj=False)
    for x, y in ((2.5, 6.5), (6, 6), (3.5, 10)):
        p.ellipse("R", x, y, x + 5, y + 5)
        dots(p, "r", ((int(x + 1), int(y + 2)), (int(x + 3), int(y + 1)), (int(x + 2), int(y + 3))))
    p.poly("y", (10, 7), (18.5, 6), (18.5, 11), obj="ch1"); p.dot("g", 16, 8)
    p.poly("g", (10, 11.5), (17, 11.5), (17, 15), obj="ch2")
    for x, y in ((3, 15), (5.5, 14.5), (4, 17), (6.5, 16.5), (8.5, 15.5)):
        p.ellipse("v", x, y, x + 2.8, y + 2.8)
    p.rrect("c", 11, 15.5, 15, 19, r=0.5); p.rrect("c", 14.5, 15, 18.5, 18.5, r=0.5)
    dots(p, "t", ((12, 17), (16, 16)))
    p.ellipse("m", 8.5, 11, 11, 13.5); p.ellipse("m", 18, 13, 20.5, 15.5)
    return p.pixelate()


@dish("Sheet Pan Dinner", "sheet pan", "sheet pan dinner", "tray bake", "traybake", "spaghetti squash",
      "roasted vegetable", "roast vegetable", "roasted veggie", "one pan dinner")
def sheet_pan():
    p = Pen()
    p.rrect("S", 0.5, 6, 23.5, 21, r=1, obj="pan")
    p.rrect("c", 1.7, 7.2, 22.3, 19.6, r=0.6, obj=False)
    p.rect("t", 1.7, 18.6, 22.3, 19.6, obj=False)
    for x, y in ((2.5, 7.5), (11, 12.5), (17.5, 8)):
        p.rect("l", x + 1.8, y + 3, x + 3, y + 5.5)
        p.ellipse("m", x, y, x + 3.4, y + 3.2, obj=f"br{x}")
        p.ellipse("M", x + 2, y + 0.5, x + 5, y + 3.5, obj=f"br{x}")
        p.ellipse("l", x + 1, y + 0.4, x + 2.6, y + 1.6, obj=False)
    for x, y in ((8, 7.8), (14.5, 15), (3, 14)):
        p.rrect("g", x, y, x + 4, y + 3.4, r=0.7)
        p.rect("G", x + 0.6, y + 2.4, x + 3.4, y + 2.9, obj=False)
        p.dot("y", int(x + 1), int(y + 1))
    for a, b in (((8.5, 13), (11.5, 16.5)), ((14.5, 9), (16.5, 12.8)), ((19, 14), (21.5, 17.5))):
        p.line("p", a, b, w=1.6, obj=True)
    p.pie("v", (12, 7, 16.8, 12), 180, 360); p.pie("r", (13, 8, 15.8, 11), 180, 360, obj=False)
    p.pie("v", (6, 15.5, 11, 20.5), 180, 360); p.pie("r", (7, 16.5, 10, 19.5), 180, 360, obj=False)
    return p.pixelate()


# --- drinks ----------------------------------------------------------------------------
@dish("Latte", "latte", "cafe latte", "flat white", "cappuccino", "cortado", "caffe latte",
      "vanilla latte", "oat latte", "dirty chai")
def latte():
    p = Pen()
    p.ellipse("w", 0.8, 16.5, 23.2, 22.5, obj="saucer")
    p.ellipse("c", 4, 17.5, 20, 21, obj=False)
    p.rrect("w", 16.5, 9.5, 22, 15.5, r=2.5, obj="cup")
    p.rrect("c", 18, 11, 20.5, 14, r=1, obj=False)
    p.pie("w", (2.5, 1, 19.5, 21), 0, 180, obj="cup")
    p.rect("w", 2.5, 8, 19.5, 11.2, obj="cup")
    p.ellipse("w", 2.5, 4, 19.5, 12, obj="cup")
    p.ellipse("k", 3.6, 4.9, 18.4, 11.1, obj=False)
    p.ellipse("c", 7.5, 5.6, 11.3, 8.6, obj=False)
    p.ellipse("c", 10.7, 5.6, 14.5, 8.6, obj=False)
    p.poly("c", (7.8, 7.6), (14.2, 7.6), (11, 10.6), obj=False)
    p.rect("k", 10.6, 6, 11.4, 7, obj=False)
    return p.pixelate()


@dish("Espresso", "espresso", "doppio", "ristretto", "espresso shot", "macchiato", "turkish coffee")
def espresso():
    p = Pen()
    p.ellipse("w", 2, 16, 22, 21.5, obj="saucer")
    p.ellipse("c", 5, 17, 19, 20.3, obj=False)
    p.line("s", (14.5, 18.8), (21.5, 17.2), w=1)
    p.ellipse("s", 18.5, 15.8, 22, 18)
    p.rrect("w", 13.5, 10.5, 17.5, 15, r=1.8, obj="cup")
    p.rrect("c", 14.5, 11.6, 16.3, 13.8, r=0.6, obj=False)
    p.rrect("w", 6, 9, 15, 18.5, r=2.5, obj="cup")
    p.rect("w", 6, 9, 15, 12, obj="cup")
    p.ellipse("w", 6, 7.5, 15, 11, obj="cup")
    p.ellipse("K", 6.9, 8.1, 14.1, 10.4, obj=False)
    p.ellipse("k", 8.5, 8.5, 12.5, 10, obj=False)
    p.rect("b", 6, 13, 15, 14, obj=False)
    return p.pixelate()


@dish("Iced Coffee", "iced coffee", "iced latte", "cold brew", "iced americano",
      "vietnamese iced coffee", "ca phe sua da", "dalgona coffee", "frappuccino")
def iced_coffee():
    p = Pen()
    straw(p, 13, 13, 17.5, 0.8, ch="S")
    tall_glass(p, "K", fill_top=5.5)
    p.poly("k", (7, 11), (17, 10), (16.5, 14), (7.3, 15), obj=False)
    p.poly("c", (6.8, 5.5), (17.2, 5.5), (17, 9), (11, 10.5), (6.9, 9.5), obj=False)
    p.line("c", (8, 11.5), (12, 12.5), (15.5, 11.5), w=0.7)
    ice(p, ((7.5, 4.5), (11, 3.8), (14, 5)))
    ice(p, ((8.5, 15.5), (12.5, 14)), ch="t", size=2.4)
    return p.pixelate()


@dish("Bubble Tea", "bubble tea", "boba", "boba tea", "milk tea", "pearl milk tea", "taro milk tea",
      "brown sugar boba", "tapioca pearl")
def bubble_tea():
    p = Pen()
    p.line("b", (12.5, 10), (16, 0.5), w=2.4, obj="straw")
    p.line("B", (13.4, 7.5), (15.2, 2.5), w=0.5)
    p.poly("c", (4.5, 6), (19.5, 6), (17.5, 22), (6.5, 22), obj="cup")
    p.poly("t", (5.2, 8.5), (18.8, 8.5), (17.1, 21.3), (6.9, 21.3), obj=False)
    p.line("c", (6, 11), (9, 10), (13, 11.5), (18, 10.5), w=0.7)
    p.ellipse("w", 4, 3.5, 20, 9, obj="lid")
    p.ellipse("c", 6, 4.5, 18, 7.5, obj=False)
    for x, y in ((7, 19), (10, 19), (13, 19), (15.5, 18.5), (8.5, 16.5), (11.5, 16.5), (14.5, 16)):
        p.rect("K", x, y, x + 2, y + 2, obj=False)
        p.dot("k", x, y)
    p.rect("w", 6.2, 10, 7, 14, obj=False)
    return p.pixelate()


@dish("Matcha Latte", "matcha latte", "iced matcha", "green tea latte", "matcha milk")
def matcha_latte():
    p = Pen()
    tall_glass(p, "w", fill_top=6)
    p.poly("l", (6.8, 6), (17.2, 6), (16.9, 11), (12, 12.5), (7, 11), obj=False)
    p.line("m", (7, 11), (12, 12.5), (17, 11), w=0.8)
    p.line("m", (9, 9.5), (13, 8.5), w=0.6)
    ice(p, ((8, 4.5), (12, 3.5)), ch="c")
    ice(p, ((9, 15), (13, 16.5)), ch="c", size=2.4)
    p.line("l", (8, 14), (11, 15), w=0.6)
    straw(p, 14.5, 9, 17.5, 0.8, ch="m")
    return p.pixelate()


@dish("Chai", "chai", "masala chai", "chai latte", "chai tea", "spiced tea", "karak")
def chai():
    p = Pen()
    p.line("k", (12, 9), (16, 1), w=1.8, obj="cin")
    p.line("K", (12.6, 7.5), (15.6, 1.8), w=0.5)
    mug(p, body="u", liquid="t", x0=3, x1=17, y0=8, y1=21.5)
    p.ellipse("t", 3.8, 7.4, 16.2, 10.4, obj=False)
    p.ellipse("c", 5, 7.8, 9.5, 9.8, obj=False)
    p.rect("w", 4.5, 11, 5.3, 16, obj=False)
    p.rect("S", 3, 15, 17, 16, obj=False)
    for a, b in (((6, 7.6), (10, 10.4)), ((10, 7.6), (6, 10.4)), ((8, 7), (8, 11)), ((5.6, 9), (10.4, 9))):
        p.line("K", a, b, w=0.8)
    p.dot("k", 8, 9)
    dots(p, "k", ((12, 9), (14, 8)))
    return p.pixelate()


@dish("Hot Chocolate", "hot chocolate", "hot cocoa", "drinking chocolate",
      "mexican hot chocolate", "champurrado")
def hot_chocolate():
    p = Pen()
    for x, y, ch in ((5, 3.5, "w"), (9, 2.5, "r"), (12.5, 3.8, "w"), (7, 5.5, "c"), (11, 6, "w")):
        p.rrect(ch, x, y, x + 3.8, y + 3.6, r=0.8)
    mug(p, body="b", liquid="K", x0=3, x1=17, y0=8, y1=21.5, band=None)
    p.ellipse("K", 3.8, 7.4, 16.2, 10.4, obj=False)
    p.rect("B", 3, 15, 17, 16.2, obj=False)
    p.rect("r", 4.5, 10, 5.4, 14, obj=False)
    for x, y, ch in ((5.5, 6, "w"), (10, 5.8, "c"), (13, 6.6, "r")):
        p.rrect(ch, x, y, x + 3.4, y + 3, r=0.8)
    return p.pixelate()


@dish("Fruit Smoothie", "smoothie", "fruit smoothie", "strawberry smoothie", "berry smoothie",
      "strawberry banana smoothie", "protein shake")
def fruit_smoothie():
    p = Pen()
    straw(p, 9, 8, 6, 0.5, ch="w")
    tall_glass(p, "r", fill_top=5)
    p.ellipse("r", 6.2, 3, 17.8, 7.5)
    p.line("R", (8, 12), (11, 11), (16, 12.5), w=0.6)
    p.line("R", (8, 17), (13, 16), w=0.6)
    p.ellipse("b", 14, 0.8, 21, 7.5)
    p.rect("l", 15.5, 0.5, 19.5, 1.8, obj=False)
    dots(p, "y", ((16, 3), (18, 4), (17, 6), (19, 2)))
    p.rect("w", 7.2, 6.5, 8, 15, obj=False)
    return p.pixelate()


@dish("Lemonade", "lemonade", "pink lemonade", "lemon water", "limeade", "honey lemon")
def lemonade():
    p = Pen()
    straw(p, 13, 10, 17, 0.6, ch="u")
    p.rect("s", 6, 3, 18, 6.5, obj="jar")
    p.rect("S", 6, 4.4, 18, 5.2, obj=False)
    p.rrect("c", 5, 6, 19, 22, r=2.5, obj="jar")
    p.rrect("y", 6, 8.5, 18, 21, r=1.8, obj=False)
    ice(p, ((7.5, 8), (13.5, 9)))
    lemon_wheel(p, (6.8, 11.5, 17.2, 20.5))
    p.rect("w", 6.6, 10, 7.4, 18, obj=False)
    lime(p, (14, 1, 22, 9), rind="g", flesh="y")
    return p.pixelate()


@dish("Orange Juice", "orange juice", "fresh orange juice", "oj", "fresh squeezed juice",
      "mimosa", "screwdriver")
def orange_juice():
    p = Pen()
    glass(p, 3, 15, 4, 21.5, liquid="p", fill_top=6.5)
    p.rect("g", 4.4, 6.5, 13.6, 7.4, obj=False)
    p.rect("y", 4.8, 8.5, 5.6, 17, obj=False)
    p.ellipse("P", 11, 12, 22.5, 22, obj="half")
    p.ellipse("p", 12.2, 13, 21.3, 21, obj=False)
    cx, cy = 16.75, 17
    for a, b in (((12.8, cy), (20.7, cy)), ((cx, 13.6), (cx, 20.4)), ((13.6, 14.2), (19.9, 19.8)),
                 ((19.9, 14.2), (13.6, 19.8))):
        p.line("y", a, b, w=0.5)
    p.ellipse("w", cx - 0.8, cy - 0.8, cx + 0.8, cy + 0.8, obj=False)
    return p.pixelate()


@dish("Milkshake", "milkshake", "milk shake", "strawberry milkshake", "chocolate milkshake",
      "vanilla milkshake", "malted milkshake", "freakshake")
def milkshake():
    p = Pen()
    p.line("b", (14, 9), (18, 0.6), w=1.4, obj="straw")
    p.line("w", (14.6, 7.5), (15.4, 5.8), w=1); p.line("w", (16.2, 4.2), (17, 2.4), w=1)
    p.poly("c", (5, 8), (19, 8), (14.5, 18), (9.5, 18), obj="gl")
    p.poly("r", (5.8, 9), (18.2, 9), (14.1, 17.3), (9.9, 17.3), obj=False)
    p.rect("c", 11.2, 17.5, 12.8, 20, obj="gl")
    p.ellipse("c", 7, 19.3, 17, 22.5, obj="gl")
    p.line("w", (7.5, 10), (10, 15.5), w=0.7)
    p.ellipse("w", 4.5, 5, 13, 10)
    p.ellipse("w", 10.5, 5, 19.5, 10)
    p.ellipse("w", 7.5, 2.5, 15.5, 7.5)
    p.line("K", (11, 2.5), (12.5, 0.5), w=0.6)
    p.ellipse("b", 8.5, 1, 12.5, 5); p.dot("r", 9, 2)
    return p.pixelate()


@dish("Martini", "martini", "dirty martini", "vodka martini", "gin martini", "espresso martini",
      "cosmopolitan", "appletini")
def martini():
    p = Pen()
    p.line("t", (8, 1), (15.5, 10), w=0.7)
    p.rect("c", 11.3, 12, 12.7, 20, obj="mg")
    p.ellipse("c", 6.5, 19.3, 17.5, 22.5, obj="mg")
    p.poly("c", (1.5, 4), (22.5, 4), (12.6, 13), (11.4, 13), obj="mg")
    p.poly("u", (3.2, 5.5), (20.8, 5.5), (12, 12), obj=False)
    p.rect("c", 3.2, 5.5, 20.8, 6.3, obj=False)
    p.line("w", (5, 6.8), (9, 9.8), w=0.6)
    p.ellipse("m", 9.5, 4, 14, 8.5)
    p.ellipse("R", 11.6, 5.6, 13.2, 7.2, obj=False)
    return p.pixelate()


@dish("Margarita", "margarita", "frozen margarita", "tommy margarita", "paloma", "daiquiri")
def margarita():
    p = Pen()
    p.rect("c", 11.3, 15, 12.7, 20, obj="gl")
    p.ellipse("c", 6.5, 19.3, 17.5, 22.5, obj="gl")
    p.pie("c", (8, 9, 16, 17), 0, 180, obj="gl")
    p.pie("c", (2, -1, 22, 15), 0, 180, obj="gl")
    p.pie("l", (3, 1, 21, 14), 0, 180, obj=False)
    p.ellipse("l", 3.2, 6.5, 20.8, 7.6, obj=False)
    p.pie("l", (8.8, 9.8, 15.2, 16.2), 0, 180, obj=False)
    p.rect("y", 4, 8, 12, 8.8, obj=False)
    p.rect("w", 2, 5.5, 22, 6.8, obj=False)
    dots(p, "c", ((3, 6), (6, 5), (9, 6), (13, 5), (16, 6), (20, 5)))
    lime(p, (14.5, 0.5, 22.5, 8.5))
    return p.pixelate()


@dish("Mojito", "mojito", "mint julep", "virgin mojito", "gin and tonic", "gin tonic", "highball")
def mojito():
    p = Pen()
    straw(p, 12, 9, 15.5, 0.5, ch="M")
    tall_glass(p, "c", fill_top=6)
    for x, y in ((7, 15), (12, 17), (9.5, 18.5), (14, 14)):
        p.ellipse("m", x, y, x + 3.5, y + 2.4, obj=False)
    for x, y in ((8.5, 11), (13, 10)):
        p.pie("M", (x, y, x + 4, y + 4), 180, 360, obj=False)
        p.pie("l", (x + 0.8, y + 0.8, x + 3.2, y + 3.2), 180, 360, obj=False)
    ice(p, ((7.5, 6.5), (11.5, 7.5), (8.5, 9)), ch="w")
    mint_sprig(p, 6, 1)
    lime(p, (14.5, 1, 21.5, 8))
    return p.pixelate()


@dish("Red Wine", "glass of red wine", "mulled wine", "gluhwein", "glass of wine", "merlot",
      "cabernet", "pinot noir", "wine pairing")
def red_wine():
    p = Pen()
    p.rect("M", 3.8, 1, 6.2, 5, obj="bot")
    p.rrect("M", 1.5, 5, 8.5, 21.5, r=2, obj="bot")
    p.rect("c", 1.5, 11, 8.5, 16, obj=False)
    p.rect("b", 1.5, 12.5, 8.5, 13.5, obj=False)
    p.rect("B", 3.8, 0.5, 6.2, 2, obj=False)
    wine_glass(p, "B", cx=15, top=3, fill=8)
    p.ellipse("b", 10.5, 7.5, 19.5, 9.5, obj=False)
    return p.pixelate()


@dish("Beer", "lager", "pint of beer", "pilsner", "stout", "beer stein", "shandy")
def beer():
    p = Pen()
    ring(p, "c", (13.5, 8, 22.5, 18), 2.2, obj="mug")
    p.rrect("c", 3, 5, 17, 21.5, r=1.5, obj="mug")
    p.rrect("g", 4, 7, 16, 20.5, r=1, obj=False)
    for x in (6.5, 10, 13.5):
        p.rect("y", x, 9, x + 0.9, 19, obj=False)
    dots(p, "w", ((8, 16), (12, 13), (9, 11), (15, 17)))
    p.ellipse("w", 2, 2, 9, 7.5)
    p.ellipse("w", 7, 1, 14, 7)
    p.ellipse("w", 12, 2, 18, 7.5)
    p.rrect("w", 4.5, 5, 6.5, 10.5, r=1)
    p.dot("c", 9, 3); p.dot("c", 14, 4)
    return p.pixelate()


@dish("Sangria", "sangria", "white sangria", "fruit punch", "tinto de verano")
def sangria():
    p = Pen()
    pitcher_body(p, 3, 17, 3, 21.5)
    p.poly("b", (3.3, 7), (16.7, 7), (16.9, 20.5), (4, 20.5), obj=False)
    p.rect("R", 3.4, 7, 16.6, 8, obj=False)
    lemon_wheel(p, (5, 9, 10.5, 14.5), rind="P", flesh="p", spoke="y")
    lemon_wheel(p, (10, 13.5, 15.5, 19), rind="g", flesh="y")
    p.rrect("l", 11.5, 9, 14.5, 12, r=0.6)
    p.rrect("y", 5.5, 15, 8.5, 18, r=0.6)
    p.rect("w", 4.6, 9, 5.4, 18, obj=False)
    return p.pixelate()


@dish("Iced Tea", "iced tea", "sweet tea", "arnold palmer", "peach iced tea", "lemon iced tea",
      "ice tea", "cold brew tea")
def iced_tea():
    p = Pen()
    tall_glass(p, "P", fill_top=6)
    p.poly("p", (6.8, 6), (17.2, 6), (16.8, 10), (7.2, 10), obj=False)
    ice(p, ((7.5, 6.5), (11.5, 7.5), (14, 6), (9, 12)), ch="c")
    p.line("p", (8, 14), (12, 13), (16, 14.5), w=0.6)
    mint_sprig(p, 5, 1)
    lime(p, (13.5, 0.5, 21.5, 8.5), rind="g", flesh="y")
    return p.pixelate()


@dish("Horchata", "horchata", "agua de horchata", "rice milk", "tiger nut milk")
def horchata():
    p = Pen()
    p.line("k", (14, 9), (17.5, 0.5), w=1.7, obj="c1")
    p.line("K", (14.6, 7.5), (17, 1.5), w=0.5)
    p.line("k", (16.5, 9), (21, 2), w=1.7, obj="c2")
    tall_glass(p, "c", fill_top=6, rim="w")
    p.ellipse("t", 6.6, 4.5, 17.4, 8.5, obj=False)
    scatter(p, "k", (7.5, 5, 16.5, 8), 9, seed=21)
    ice(p, ((7.5, 9.5), (11.5, 10.5)), ch="w")
    p.line("t", (8, 15), (12, 14.2), (16, 15), w=0.5)
    return p.pixelate()


@dish("Mango Lassi", "mango lassi", "lassi", "sweet lassi", "salted lassi", "mango smoothie",
      "mango shake")
def mango_lassi():
    p = Pen()
    tall_glass(p, "y", fill_top=5.5, x0=5, x1=17)
    p.ellipse("c", 5.5, 3.5, 16.5, 8)
    p.line("y", (7, 6), (10, 5), (13, 6.2), w=0.6)
    dots(p, "l", ((8, 4), (11, 5), (14, 4)))
    dots(p, "p", ((10, 4), (13, 6)))
    p.rect("g", 6.5, 15, 15.5, 20.5, obj=False)
    p.line("g", (7, 12), (11, 11.4), (15, 12), w=0.5)
    mint_sprig(p, 5.5, 0.5)
    lime(p, (13, 0.5, 22.5, 10), rind="p", flesh="g")
    return p.pixelate()


@dish("Thai Iced Tea", "thai iced tea", "thai tea", "cha yen", "thai milk tea")
def thai_iced_tea():
    p = Pen()
    straw(p, 13, 10, 16.5, 0.6, ch="w")
    tall_glass(p, "p", fill_top=4.5)
    p.poly("c", (6.7, 4.5), (17.3, 4.5), (17.1, 7.5), (12, 9), (6.8, 7.5), obj=False)
    p.line("c", (8, 8.5), (10, 11), (9, 13.5), w=0.9)
    p.line("c", (14, 8.5), (15, 12), w=0.7)
    p.line("y", (12, 9.5), (12.5, 12), w=0.6)
    ice(p, ((8, 15), (12.5, 14), (10, 17.5)), ch="g", size=2.4)
    return p.pixelate()


@dish("Eggnog", "eggnog", "egg nog", "coquito", "rompope", "advocaat")
def eggnog():
    p = Pen()
    p.line("k", (14, 8), (18, 1), w=1.5, obj="cin")
    ring(p, "c", (14.5, 9.5, 21.5, 17), 1.8, obj="cup")
    p.poly("c", (3, 7), (17, 7), (16, 21.5), (4, 21.5), obj="cup")
    p.poly("y", (3.8, 9.5), (16.2, 9.5), (15.3, 20.8), (4.7, 20.8), obj=False)
    p.rect("w", 4.4, 11, 5.2, 18, obj=False)
    p.ellipse("w", 2.5, 4.5, 17.5, 10)
    p.ellipse("w", 6, 2.5, 13, 6.5)
    dots(p, "k", ((6, 6), (9, 4), (12, 7), (15, 6), (8, 8)))
    for a, b in (((2, 2), (6, 4.5)), ((3, 6), (6.5, 4))):
        p.line("m", a, b, w=1.6, obj=True)
    p.ellipse("b", 5.5, 3, 8, 5.5); p.ellipse("b", 7.5, 4.5, 10, 7)
    return p.pixelate()


@dish("Mint Tea", "mint tea", "moroccan mint tea", "peppermint tea", "fresh mint tea",
      "herbal tea", "atay")
def mint_tea():
    p = Pen()
    p.line("s", (11, 16), (14, 11), (16, 9), w=1.5, obj="pot")
    ring(p, "s", (0.4, 10.5, 5, 17.5), 1.3, obj="pot")
    p.ellipse("s", 2, 9.5, 13.5, 21.5, obj="pot")
    p.pie("s", (4, 6, 11.5, 14), 180, 360, obj="pot")
    p.ellipse("s", 6.6, 4, 8.9, 6.5, obj="pot")
    p.rect("S", 3, 15, 12.5, 15.8, obj=False)
    p.ellipse("w", 4, 11.5, 6, 14, obj=False)
    p.poly("c", (14, 11), (22, 11), (21.2, 21.5), (14.8, 21.5), obj="gl")
    p.poly("G", (14.7, 13), (21.3, 13), (20.6, 20.8), (15.4, 20.8), obj=False)
    p.rect("g", 14.6, 16.5, 21.4, 17.4, obj=False)
    dots(p, "b", ((15, 16), (17, 16), (19, 16)))
    for x, y in ((14, 6), (17, 4), (18.5, 7.5), (15, 9)):
        p.ellipse("m" if x % 2 else "l", x, y, x + 3.6, y + 3)
    p.line("M", (17.5, 12), (18, 6), w=0.6)
    return p.pixelate()
