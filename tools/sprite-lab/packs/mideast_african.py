"""Middle Eastern, Turkish, Persian and African savoury dishes."""
from kit import *


# --- local helpers --------------------------------------------------------------
def drumstick(p, x, y, flip=False, meat="P", hi="p", g="drum"):
    """Chicken leg: meaty end at (x, y), bone pointing up-right (or up-left if flip)."""
    d = -1 if flip else 1
    bx, by = x + d * 5.5, y - 5
    p.line("c", (x, y), (bx, by), w=1.4, obj=g + "b")
    p.ellipse("c", bx - 1.4, by - 1.6, bx + 0.6, by + 0.4, obj=g + "b")
    p.ellipse("c", bx - 0.4, by - 1.0, bx + 1.6, by + 1.0, obj=g + "b")
    p.ellipse(meat, x - 3.5, y - 2.5, x + 3.5, y + 3, obj=g)
    p.ellipse(hi, x - 2.3, y - 1.8, x + 0.5, y + 0.2, obj=False)


def pita(p, pts, ch="t", edge="g"):
    p.poly(ch, *pts)


def shallow_dish(p, y0=11, y1=21, rim="u", inner="w"):
    """Wide shallow dip bowl seen from above at an angle."""
    p.ellipse(rim, 0.8, y0, 23.2, y1, obj="dish")
    p.rect(rim, 7, y1 - 1.5, 17, y1 + 1, obj="dish")
    p.ellipse(inner, 2, y0 + 0.8, 22, y1 - 2, obj=False)


def platter(p, y0=13, y1=22, rim="s", inner="c"):
    p.ellipse(rim, 0.5, y0, 23.5, y1, obj="platter")
    p.ellipse(inner, 1.8, y0 + 0.6, 22.2, y1 - 1.2, obj=False)


# --- Middle East ------------------------------------------------------------------
@dish("Hummus", "hummus", "houmous", "hommus", "humus", "hummus bi tahini", "msabbaha")
def hummus():
    p = Pen()
    # pita wedge behind
    p.poly("t", (14, 12), (22.5, 2.5), (23, 11))
    p.line("g", (16, 10.5), (21.5, 4.5), w=0.6)
    shallow_dish(p, 8, 21, rim="u", inner="u")
    p.ellipse("y", 2.2, 9, 21.8, 18.5)
    p.ellipse("t", 5, 10.8, 19, 16.8, obj=False)       # swirl groove
    p.ellipse("y", 6.5, 11.6, 17.5, 16, obj=False)
    p.ellipse("G", 9.2, 12.4, 14.8, 15.2, obj=False)    # olive oil pool
    p.ellipse("g", 10.2, 12.9, 13, 14.4, obj=False)
    dots(p, "R", ((6, 11), (8, 16), (17, 11), (18, 15), (12, 10)))
    for x, y in ((4.5, 13), (15.5, 16.5)):
        p.ellipse("g", x, y, x + 2, y + 1.8)
    p.dot("m", 15, 12); p.dot("l", 9, 16)
    return p.pixelate()


@dish("Baba Ganoush", "baba ganoush", "baba ghanoush", "baba ghanouj", "baba ganouj",
      "mutabal", "moutabal", "smoky eggplant dip", "eggplant dip", "aubergine dip")
def baba_ganoush():
    p = Pen()
    # whole eggplant behind
    p.ellipse("v", 11, 2.5, 23, 10.5, obj="egg")
    p.ellipse("v", 9, 5, 15, 11, obj="egg")
    p.line("c", (17, 4), (20.5, 5), w=0.7)
    p.rect("m", 21, 4.5, 23, 7.5, obj="cap"); p.rect("M", 22.5, 5.3, 23.5, 6.5, obj="cap")
    shallow_dish(p, 9, 21, rim="S", inner="S")
    p.ellipse("t", 2.2, 10, 21.8, 18.5)
    p.ellipse("k", 6, 11.8, 18, 16.6, obj=False)
    p.ellipse("t", 7.5, 12.6, 16.5, 15.8, obj=False)
    p.ellipse("g", 10, 13.2, 14, 15, obj=False)
    dots(p, "b", ((5, 12), (17, 12), (12, 11), (8, 16), (16, 16), (19, 14), (4, 15)))
    dots(p, "l", ((9, 12), (15, 15), (6, 14)))
    return p.pixelate()


@dish("Falafel", "falafel", "felafel", "taameya", "taamiya", "tamiya")
def falafel():
    p = Pen()
    plate(p, 13, 22, rim="m", inner="c")
    for x, y in ((0.8, 6.5), (8, 2.5), (15.2, 6.5)):
        p.ellipse("K", x, y, x + 8, y + 8)
        p.ellipse("k", x + 1.3, y + 1, x + 4.2, y + 3.2, obj=False)
        dots(p, "o", ((int(x + 5), int(y + 3)), (int(x + 3), int(y + 6))))
    # halved ball in front: crust dome over a flat green face
    p.pie("K", (5.5, 8, 18.5, 21), 180, 360, obj="half")
    p.rect("m", 5.5, 14.3, 18.5, 18, obj="half")
    p.rect("l", 6.5, 15, 17.5, 17.2, obj=False)
    p.ellipse("k", 7.5, 9.5, 11, 12, obj=False)
    dots(p, "M", ((9, 16), (13, 15), (16, 16)))
    p.line("w", (1, 19.5), (4, 18.8), w=0.9); p.line("w", (19.5, 19.5), (22.5, 18.8), w=0.9)
    return p.pixelate()


@dish("Shawarma", "shawarma", "shwarma", "shawarma wrap", "doner", "doner kebab",
      "doner wrap", "durum", "kebab wrap", "chicken shawarma")
def shawarma():
    p = Pen()
    # filling peeking out of the top: meat strips, lettuce, tomato
    p.ellipse("l", 4.5, 3, 10.5, 7.5); p.ellipse("m", 14, 3, 19.5, 7.5)
    for x, y, w in ((7, 2, 4), (10.5, 1.5, 4), (13, 2.5, 4)):
        p.rrect("k", x, y, x + w, y + 4.5, r=1)
        p.line("K", (x + 1, y + 1), (x + w - 1, y + 2), w=0.6)
    p.ellipse("b", 15.5, 5, 18.5, 7.5)
    # flatbread wrap
    p.poly("y", (4, 6), (20, 6), (15.5, 22), (8.5, 22), obj="wrap")
    p.poly("g", (4, 6), (9, 6), (11, 22), (8.5, 22), obj=False)
    dots(p, "G", ((14, 9), (11, 11)))
    # paper sleeve
    p.poly("w", (4.8, 12), (19.2, 12), (15.5, 22.5), (8.5, 22.5), obj="sleeve")
    p.poly("c", (4.8, 12), (10, 12), (10.5, 22.5), (8.5, 22.5), obj=False)
    p.rect("b", 5.5, 14, 18.5, 15, obj=False)
    return p.pixelate()


@dish("Shish Kebab", "shish kebab", "shish kabob", "shish kabab", "shashlik", "lamb kebab",
      "lamb skewer", "beef kebab", "chicken kebab", "kabob", "shish tawook", "shish taouk",
      "joojeh kabab", "brochette")
def shish_kebab():
    p = Pen()
    plate(p, 13, 22, rim="u", inner="w")
    p.ellipse("t", 2, 13.5, 22, 20)        # flatbread under
    for k, y in enumerate((7.5, 12.5)):
        p.line("s", (0.8, y + 1.5), (23.2, y - 1.5), w=0.7)
        xs = (3, 7.5, 12, 16.5)
        cols = ("K", "l", "K", "b") if k == 0 else ("K", "c", "K", "p")
        for i, (x, ch) in enumerate(zip(xs, cols)):
            yy = y + 1.2 - (x / 23) * 3
            p.rrect(ch, x, yy - 2, x + 4, yy + 2, r=0.8)
            if ch == "K":
                p.rect("k", x + 0.8, yy - 1.4, x + 2.5, yy - 0.6, obj=False)
    dots(p, "R", ((5, 19), (17, 18)))
    p.dot("l", 11, 19); p.dot("m", 20, 17)
    return p.pixelate()


@dish("Kofta", "kofta", "kofte", "kufta", "kafta", "kafta kebab", "kofta kebab",
      "adana kebab", "adana", "kebab koobideh", "koobideh", "seekh kebab", "cevapi", "cevapcici")
def kofta():
    p = Pen()
    board(p, 12, 21, ch="t", grain="k")
    for i, y in enumerate((5, 10.5)):
        p.line("s", (0.8, y + 3), (19, y + 1.2), w=0.8)
        p.ellipse("s", 19, y - 0.6, 23, y + 3, obj=f"ring{i}")
        p.ellipse("t" if i else "c", 20.2, y + 0.4, 21.8, y + 2, obj=False)
        p.poly("k", (3, y + 1.4), (16, y), (16.6, y + 4.4), (3.6, y + 5.8))
        p.ellipse("k", 1.8, y + 1.4, 5.2, y + 5.8, obj=False)
        p.ellipse("k", 14.5, y, 17.5, y + 4.4, obj=False)
        for gx in (6, 9.5, 13):
            p.line("K", (gx, y + 1.2 - gx * 0.1 + 0.6), (gx + 0.6, y + 4.8 - gx * 0.1), w=0.7)
        p.line("t", (4, y + 2.1), (15, y + 1), w=0.5)
    herb(p, 3, 17); herb(p, 6, 18)
    p.ellipse("v", 12, 16.5, 16, 20); p.ellipse("r", 13, 17.3, 15, 19.2, obj=False)
    p.ellipse("b", 17, 16.5, 20.5, 19.5)
    return p.pixelate()


@dish("Tabbouleh", "tabbouleh", "tabouli", "tabouleh", "taboule", "tabbouli", "bulgur salad",
      "parsley salad", "kisir")
def tabbouleh():
    p = Pen()
    lime(p, (14.5, 3.5, 23, 12), rind="g", flesh="y")
    bowl(p, body="w", band="b", top=13)
    p.ellipse("m", 1.2, 9.5, 22.8, 16.5)
    p.ellipse("l", 3, 9.8, 15, 14.5, obj=False)
    scatter(p, "M", (3, 10, 21, 15.5), 12, seed=3)
    scatter(p, "l", (12, 10, 21, 15.5), 6, seed=4)
    for x, y in ((5, 11), (11, 13), (17, 11.5), (14, 10)):
        p.rect("b", x, y, x + 2, y + 1.6, obj=False)
    dots(p, "y", ((8, 12), (16, 14), (19, 13)))
    return p.pixelate()


@dish("Fattoush", "fattoush", "fattush", "fatoush", "pita salad")
def fattoush():
    p = Pen()
    bowl(p, body="K", band="k", top=13)
    p.ellipse("l", 1.2, 9.5, 22.8, 16.5)
    # big golden pita chips sticking up
    for pts in (((3, 12), (6.5, 4.5), (9.5, 11)), ((11, 11), (15, 3.5), (17, 11.5)),
                ((16, 13), (21.5, 7.5), (21, 13.5))):
        p.poly("g", *pts)
        p.line("G", pts[0], pts[1], w=0.6)
    p.ellipse("b", 7.5, 11, 11.5, 14.5); p.dot("r", 9, 12)
    p.ellipse("m", 12, 12, 16, 15); p.ellipse("c", 13, 12.8, 15, 14.2, obj=False)
    p.ellipse("r", 3, 12.5, 6.5, 15.5); p.dot("w", 4, 14)
    dots(p, "M", ((18, 14), (6, 11), (20, 12)))
    return p.pixelate()


@dish("Shakshuka", "shakshuka", "shakshouka", "chakchouka", "menemen", "eggs in purgatory")
def shakshuka():
    p = Pen()
    p.rrect("S", 17, 11, 24, 13.5, r=1, obj="pan")
    p.ellipse("S", 0.5, 4.5, 20, 21, obj="pan")
    p.ellipse("R", 2, 5.8, 18.5, 18.6, obj=False)
    scatter(p, "b", (3, 7, 18, 18), 8, seed=5)
    for cx, cy, rx in ((5.4, 9, 3.2), (10.8, 12.3, 3.4), (14.6, 16, 2.8)):
        p.ellipse("w", cx - rx, cy - 2.4, cx + rx, cy + 2.4)
        p.ellipse("g", cx - 1.3, cy - 1.2, cx + 1.7, cy + 1.1, obj=False)
        p.dot("y", int(cx - 0.6), int(cy - 1))
    dots(p, "l", ((15, 9), (4, 14), (11, 7), (16, 11), (7, 17), (9, 16)))
    dots(p, "M", ((14, 7), (4, 16), (17, 13)))
    return p.pixelate()


@dish("Kabsa", "kabsa", "kabsah", "machboos", "majboos", "mandi", "mansaf", "maqluba",
      "maqlooba", "arabian rice", "chicken kabsa")
def kabsa():
    p = Pen()
    platter(p, 13, 22, rim="g", inner="G")
    mound(p, "p", 2, 22, 7, 18)
    scatter(p, "g", (4, 10, 20, 17), 10, seed=7)
    scatter(p, "P", (4, 10, 20, 17), 6, seed=8)
    # roast chicken half on top
    p.ellipse("k", 6, 3, 17, 11)
    p.ellipse("t", 8, 4, 12.5, 7, obj=False)
    p.line("c", (16, 6), (20, 2.5), w=1.3, obj="kb")
    p.ellipse("c", 19, 1.2, 21.5, 3.5, obj="kb")
    dots(p, "c", ((4, 14), (19, 13), (7, 16), (15, 16)))   # almonds
    dots(p, "v", ((10, 14), (18, 15), (5, 12)))              # raisins
    p.dot("l", 12, 13)
    return p.pixelate()


@dish("Plov", "plov", "pilaf", "palov", "osh", "uzbek pilaf", "uzbek rice")
def plov():
    p = Pen()
    platter(p, 13, 22, rim="u", inner="w")
    mound(p, "y", 2, 22, 8, 18)
    for i, x in enumerate(range(3, 21, 3)):
        p.line("p", (x, 12 + (i % 2) * 2), (x + 2, 14.5 + (i % 2) * 2), w=0.9)
    dots(p, "G", ((7, 11), (13, 13), (17, 11), (10, 16), (19, 15)))
    p.rrect("K", 3.5, 13, 7.5, 15.5, r=0.7); p.rrect("K", 15, 14.5, 19, 17, r=0.7)
    # whole garlic bulb on top
    p.ellipse("c", 8.5, 3, 15.5, 10, obj="gar")
    p.poly("c", (11, 3.5), (13, 3.5), (12, 0.8), obj="gar")
    p.line("t", (12, 4), (12, 9.5), w=0.6)
    p.line("t", (10, 5), (10.3, 9), w=0.5); p.line("t", (14, 5), (13.7, 9), w=0.5)
    return p.pixelate()


@dish("Dolma", "dolma", "dolmades", "dolmas", "dolmeh", "sarma", "warak enab", "warak dawali",
      "stuffed grape leaves", "stuffed vine leaves", "yaprak sarma")
def dolma():
    p = Pen()
    plate(p, 13, 22, rim="u", inner="w")
    rolls = ((1, 13), (8.5, 13), (16, 13), (4.5, 8.5), (12, 8.5), (8, 4))
    for x, y in rolls:
        p.rrect("M", x, y, x + 7.2, y + 4.4, r=1.4)
        for dx in (1.6, 3.6, 5.6):
            p.line("m", (x + dx, y + 0.6), (x + dx + 0.9, y + 3.8), w=0.75)
        p.rect("l", x + 0.8, y + 0.6, x + 6.4, y + 1.2, obj=False)
    lime(p, (16, 3, 23.2, 10.2), rind="g", flesh="y")
    return p.pixelate()


@dish("Manakish", "manakish", "manaqish", "manakeesh", "manoushe", "manousheh", "zaatar bread",
      "zaatar flatbread", "zaatar pita", "zaatar manakish")
def manakish():
    p = Pen()
    p.ellipse("g", 1, 6, 23, 21)
    p.ellipse("M", 3, 7.6, 21, 19.3, obj=False)
    scatter(p, "m", (4, 8.5, 20, 18.5), 16, seed=11)
    scatter(p, "G", (4, 8.5, 20, 18.5), 6, seed=12)
    scatter(p, "c", (5, 9, 19, 18), 5, seed=13)
    # a cut wedge lifted out
    p.poly("g", (12, 13), (23.5, 7), (21, 2), obj="wedge")
    p.poly("M", (13.5, 12.2), (22, 7.2), (20.5, 3.6), obj=False)
    dots(p, "m", ((18, 7), (20, 5), (16, 10)))
    return p.pixelate()


@dish("Lahmacun", "lahmacun", "lahmajoun", "lahmajun", "lahm bi ajeen", "lahm bi ajin",
      "armenian pizza", "turkish pizza", "sfiha", "sfeeha")
def lahmacun():
    p = Pen()
    board(p, 13, 21, ch="k", grain="K")
    p.ellipse("t", 0.8, 4.5, 21, 18)
    p.ellipse("R", 2.6, 5.8, 19.2, 16.6, obj=False)
    scatter(p, "B", (4, 7, 18, 16), 14, seed=21)
    scatter(p, "b", (4, 7, 18, 16), 6, seed=22)
    for x, y in ((5, 9), (12, 7.5), (9, 13), (15, 12)):
        herb(p, x, y)
    lime(p, (14.5, 9.5, 23.2, 18), rind="g", flesh="y")
    return p.pixelate()


@dish("Kibbeh", "kibbeh", "kibbe", "kubba", "kubbeh", "icli kofte", "kibbeh balls")
def kibbeh():
    p = Pen()
    plate(p, 13, 22, rim="m", inner="c")
    def torpedo(x0, y0, x1, y1, g):
        cy = (y0 + y1) / 2
        p.poly("k", (x0, cy), (x0 + 3, y0), (x1 - 3, y0), (x1, cy), (x1 - 3, y1), (x0 + 3, y1), obj=g)
        p.ellipse("k", x0 + 1.5, y0, x1 - 1.5, y1, obj=g)
        p.line("t", (x0 + 3, y0 + 1.3), (x1 - 4, y0 + 1.3), w=0.8)
    torpedo(0.8, 8, 12.5, 14, "t1")
    torpedo(11.5, 6, 23.2, 12, "t2")
    torpedo(3, 2, 14.5, 8, "t3")
    torpedo(6.5, 12.5, 18, 18.5, "t4")
    lime(p, (1.5, 14, 7.5, 20), rind="g", flesh="y")
    p.ellipse("w", 18.5, 15, 22.5, 18.5); p.dot("y", 20, 16)
    return p.pixelate()


@dish("Ful Medames", "ful medames", "ful mudammas", "foul medames", "ful", "fava bean stew",
      "fava beans", "ful moudammas")
def ful_medames():
    p = Pen()
    bowl(p, body="p", band="P", top=13)
    p.ellipse("K", 1.2, 9.5, 22.8, 16.5)
    beans = ((2.5, 11.5), (6.5, 10), (10.5, 12.5), (14, 10.5), (17.5, 12), (5, 13.5), (12.5, 14.3))
    for x, y in beans:
        p.ellipse("t", x, y, x + 4, y + 2.6)
        p.line("k", (x + 1, y + 1.4), (x + 2.6, y + 1.4), w=0.5)
    p.ellipse("g", 8.5, 10.6, 13, 12.4, obj=False)
    egg_half(p, 18.5, 9.5, rx=3, ry=2.2, yolk="g")
    dots(p, "b", ((9, 15), (16, 15), (4, 12)))
    dots(p, "l", ((7, 13), (13, 10), (20, 14)))
    return p.pixelate()


@dish("Red Lentil Soup", "red lentil soup", "lentil soup", "shorbat adas", "shorba adas",
      "mercimek", "mercimek corbasi", "adas polo", "harira", "masoor dal soup")
def red_lentil_soup():
    p = Pen()
    lime(p, (15, 3.5, 23.5, 12), rind="g", flesh="y")
    bowl(p, body="u", band="w", top=13)
    p.ellipse("p", 1.2, 9.5, 22.8, 16.5)
    p.ellipse("g", 5, 10.5, 13, 14.5, obj=False)
    p.line("R", (5.5, 12.5), (8, 11), (11, 12.5), w=0.8)
    p.line("B", (14, 14), (17.5, 13), w=0.8)
    herb(p, 15, 10.5)
    dots(p, "R", ((19, 12), (4, 14), (12, 15)))
    return p.pixelate()


@dish("Tahdig", "tahdig", "tah dig", "tahdiq", "persian rice", "chelow", "chelo")
def tahdig():
    p = Pen()
    platter(p, 14, 22, rim="b", inner="c")
    # golden crust cake flipped
    p.ellipse("p", 2, 5, 22, 13, obj="cake")
    p.rect("p", 2, 9, 22, 16, obj="cake")
    p.ellipse("p", 2, 12, 22, 19, obj="cake")
    p.ellipse("g", 3, 5.6, 21, 12.4, obj=False)
    p.ellipse("y", 6, 6.6, 15, 10, obj=False)
    scatter(p, "P", (4, 6.5, 20, 12), 8, seed=41)
    # cut wedge showing white rice inside
    p.poly("w", (12, 9), (21.5, 9), (21.5, 17), (12, 17), obj=False)
    p.rect("p", 12, 9, 21.5, 10, obj=False)
    scatter(p, "c", (13, 11, 21, 16.5), 6, seed=42)
    p.rect("o", 12, 9, 12.6, 17, obj=False)
    dots(p, "B", ((5, 16), (8, 17)))
    return p.pixelate()


@dish("Ghormeh Sabzi", "ghormeh sabzi", "ghormeh sabzee", "khoresh sabzi", "gormeh sabzi",
      "herb stew", "persian herb stew")
def ghormeh_sabzi():
    p = Pen()
    bowl(p, body="w", band="v", top=13)
    p.ellipse("M", 1.2, 9.5, 22.8, 16.5)
    scatter(p, "m", (3, 10, 21, 15.5), 10, seed=51)
    for x, y in ((4, 11), (9.5, 12.5), (15, 11.5), (12, 10), (18.5, 13)):
        p.ellipse("b", x, y, x + 3, y + 1.8)
        p.dot("B", int(x + 2), int(y + 1))
    p.rrect("k", 6, 9.5, 10.5, 12.5, r=1); p.rrect("k", 15.5, 9, 20, 12, r=1)
    # dried lime
    p.ellipse("K", 10.5, 6.5, 15, 10.5); p.dot("k", 12, 7)
    return p.pixelate()


@dish("Fesenjan", "fesenjan", "fesenjoon", "fesenjun", "khoresh fesenjan", "pomegranate walnut stew",
      "walnut pomegranate stew", "pomegranate chicken")
def fesenjan():
    p = Pen()
    shallow_dish(p, 10, 21, rim="u", inner="w")
    p.ellipse("K", 2.5, 10.8, 21.5, 18.5)
    for box in ((4, 10, 11, 15), (12, 9.5, 19.5, 14.5)):
        p.ellipse("B", *box)
        p.ellipse("k", box[0] + 1.2, box[1] + 0.8, box[0] + 4, box[1] + 2.4, obj=False)
    scatter(p, "b", (4, 14, 20, 18), 6, seed=61)
    dots(p, "r", ((6, 16), (13, 17), (17, 16), (10, 15), (19, 13), (8, 11)))
    # half pomegranate
    p.ellipse("b", 14.5, 2, 22.5, 10)
    p.ellipse("B", 15.8, 3.2, 21.2, 8.8, obj=False)
    dots(p, "r", ((17, 4), (19, 5), (17, 7), (20, 7), (18, 6)))
    p.dot("l", 9, 17); p.dot("l", 15, 17)
    return p.pixelate()


@dish("Koshari", "koshari", "koshary", "kushari", "kosheri", "koshary egyptian")
def koshari():
    p = Pen()
    bowl(p, body="w", band="u", top=14)
    mound(p, "k", 2, 22, 8, 15)
    scatter(p, "t", (3, 10, 21, 14.5), 8, seed=71)
    # macaroni tubes
    for x, y in ((2.5, 11.5), (17, 11), (7, 13), (13, 13.2)):
        p.rrect("y", x, y, x + 4, y + 2.2, r=0.6)
        p.rect("G", x + 3, y + 0.5, x + 3.6, y + 1.7, obj=False)
    # tomato sauce + crispy onions on top
    p.ellipse("R", 5.5, 5.5, 18.5, 11.5)
    for x, y in ((6.5, 5), (10, 3.5), (13.5, 4.5), (8.5, 7.5), (12, 7)):
        p.line("K", (x, y + 1.8), (x + 1.6, y), (x + 3.2, y + 1.6), w=1)
        p.dot("k", int(x + 1.6), int(y))
    p.ellipse("g", 18, 7.5, 21, 10); p.ellipse("g", 3, 8, 6, 10.5)
    return p.pixelate()


# --- Africa -----------------------------------------------------------------------
@dish("Jollof Rice", "jollof", "jollof rice", "jolof", "benachin", "party jollof",
      "nigerian jollof", "ghana jollof")
def jollof_rice():
    p = Pen()
    plate(p, 13, 22, rim="m", inner="w")
    mound(p, "p", 2, 16, 6, 18)
    scatter(p, "R", (3, 8, 15, 17), 9, seed=81)
    scatter(p, "g", (3, 8, 15, 17), 5, seed=82)
    dots(p, "l", ((6, 11), (11, 13)))
    # fried plantain slices
    for i, (x, y) in enumerate(((14, 8), (17.5, 11), (14.5, 14))):
        p.ellipse("K", x, y, x + 6, y + 3.6, obj=f"pl{i}")
        p.ellipse("g", x + 0.9, y + 0.7, x + 5.1, y + 2.9, obj=False)
        p.dot("y", int(x + 2), int(y + 1))
    return p.pixelate()


@dish("Tagine", "tagine", "tajine", "chicken tagine", "lamb tagine", "kefta tagine",
      "moroccan stew")
def tagine_dish():
    p = Pen()
    tagine(p, base="p", lid="P", top=12)
    p.rect("g", 4, 16.6, 20, 17.4, obj=False)
    for x in (6.5, 10, 13.5, 17):
        p.dot("c", int(x), 17)
    p.line("p", (6, 15), (10.8, 2.5), w=0.8)
    p.line("g", (4.5, 14.5), (18.8, 14.5), w=0.6)
    dots(p, "g", ((9, 10), (12, 8), (15, 10), (10, 13), (14, 13)))
    return p.pixelate()


@dish("Couscous", "couscous", "cous cous", "kuskus", "seksu", "couscous royale",
      "moroccan couscous", "seven vegetable couscous")
def couscous():
    p = Pen()
    platter(p, 13, 22, rim="v", inner="c")
    mound(p, "y", 2, 22, 6, 18)
    scatter(p, "g", (3, 8, 21, 17.5), 18, seed=91)
    scatter(p, "w", (3, 8, 21, 17.5), 6, seed=92)
    # carrot sticks and zucchini standing up from the top
    for a, b in (((9, 9), (7, 2.5)), ((12, 9), (12.5, 2)), ((15, 9), (17, 3))):
        p.line("p", a, b, w=1.6, obj=True)
    p.rrect("m", 5, 8, 9, 11.5, r=1); p.rect("l", 5.8, 8.8, 8.2, 10.8, obj=False)
    p.rrect("m", 15.5, 8.5, 19.5, 12, r=1); p.rect("l", 16.3, 9.3, 18.7, 11.3, obj=False)
    dots(p, "G", ((5, 14), (18, 15), (11, 12), (14, 14)))   # chickpeas
    return p.pixelate()


@dish("Injera with Wats", "injera", "enjera", "beyaynetu", "ethiopian platter", "misir wat",
      "misir wot", "shiro", "shiro wat", "gomen", "tibs")
def injera():
    p = Pen()
    p.ellipse("t", 0.5, 7, 23.5, 21.5, obj="inj")
    p.ellipse("c", 1.8, 7.8, 22.2, 20, obj=False)
    scatter(p, "t", (3, 9, 21, 19), 18, seed=101)
    # Wats as flat colour patches with no outlines: outlined dark dollops read as eyes.
    dollops = (("R", (3, 9.5, 9.5, 13.5)), ("y", (9, 8.5, 15, 12)), ("m", (14.5, 9.5, 21, 13.5)),
               ("p", (3.5, 13.5, 9.5, 17.5)), ("b", (14.5, 13.5, 20.5, 17.5)), ("l", (9, 12, 15, 16)))
    for ch, box in dollops:
        p.ellipse(ch, *box, obj=False)
    # rolled injera in front
    p.rrect("c", 2, 18, 22, 22.5, r=2.2, obj="roll")
    p.line("t", (4, 19.5), (20, 19.5), w=0.6)
    dots(p, "t", ((7, 21), (12, 21), (17, 21)))
    return p.pixelate()


@dish("Bobotie", "bobotie", "babotie", "south african bobotie")
def bobotie():
    p = Pen()
    baking_dish(p, top=10, body="w", band="u", depth=11)
    p.rrect("y", 2, 9.5, 22, 17, r=1.5, obj=False)
    p.rrect("g", 3, 10.3, 21, 16.2, r=1, obj=False)
    scatter(p, "G", (4, 11, 20, 16), 10, seed=111)
    scatter(p, "y", (4, 11, 20, 16), 6, seed=112)
    # bay leaves
    for x, y, d in ((5, 9, 1), (11, 7.5, -1), (16, 9, 1)):
        p.poly("M", (x, y + 3), (x + 2.5, y + 0.5 if d > 0 else y + 0.2), (x + 5, y + 2), (x + 2.5, y + 4.5))
        p.line("m", (x + 0.8, y + 3), (x + 4.2, y + 2), w=0.5)
    return p.pixelate()


@dish("Suya", "suya", "beef suya", "chicken suya", "kilishi", "yaji", "suya skewer")
def suya():
    p = Pen()
    paper_wrap(p, top=13, ch="w", fold="s")
    for i, (x0, y0) in enumerate(((0.8, 10), (3, 14.5))):
        x1, y1 = x0 + 21, y0 - 8.5
        p.line("t", (x0, y0), (x1, y1), w=0.8)
        for j in range(4):
            f = 0.2 + j * 0.19
            cx, cy = x0 + (x1 - x0) * f, y0 + (y1 - y0) * f
            p.poly("B", (cx - 2.2, cy - 2.6), (cx + 2.2, cy - 3.4), (cx + 2.6, cy + 2), (cx - 2, cy + 2.8))
            p.dot("p", int(cx - 1), int(cy - 1)); p.dot("p", int(cx + 1), int(cy + 1))
            p.dot("R", int(cx), int(cy - 2))
    p.ellipse("v", 3, 16.5, 8.5, 21); p.ellipse("r", 4.3, 17.5, 7.2, 20, obj=False)
    p.ellipse("b", 15, 16.5, 20, 20.5); p.ellipse("R", 16.2, 17.5, 18.8, 19.5, obj=False)
    p.dot("p", 11, 19); p.dot("p", 12, 18); p.dot("l", 10, 18)
    return p.pixelate()


@dish("Egusi Soup", "egusi", "egusi soup", "melon seed soup", "efo riro", "ogbono", "ogbono soup",
      "okra soup", "afang soup", "edikang ikong")
def egusi_soup():
    p = Pen()
    p.ellipse("R", 1.5, 8.5, 22.5, 15.5)
    for x, y in ((3, 9.5), (8.5, 8.8), (14, 9.5), (6, 12), (12.5, 12.5), (17.5, 11.5)):
        p.ellipse("y", x, y, x + 3.8, y + 2.4, obj=False)
        p.dot("c", int(x + 1), int(y + 0.5))
    for x, y in ((5.5, 10.5), (15.5, 8.5), (9.5, 13), (18.5, 13)):
        p.ellipse("M", x, y, x + 3.8, y + 1.9, obj=False)
        p.line("m", (x + 0.5, y + 0.9), (x + 3.3, y + 0.9), w=0.5)
    p.rrect("K", 10.5, 9.5, 14, 12, r=0.8)
    pot(p, rim="K", body="K", top=13)
    p.rect("k", 3.5, 15.5, 20.5, 16.3, obj=False)
    return p.pixelate()


@dish("Bunny Chow", "bunny chow", "kota", "durban curry bread", "curry bread bowl")
def bunny_chow():
    p = Pen()
    # hollowed bread loaf seen from the front-top
    p.rrect("k", 2.5, 7, 21.5, 21.5, r=2, obj="loaf")
    p.rect("t", 3.5, 12.5, 20.5, 20.5, obj=False)
    p.rect("k", 3.5, 16, 20.5, 16.7, obj=False)
    p.ellipse("w", 4, 6, 20, 11.5, obj=False)
    # curry in the hollow, spilling
    p.ellipse("p", 5.5, 4.5, 18.5, 10.5, obj="cur")
    p.poly("p", (14, 8), (17, 8), (16.5, 14.5), (15, 14.5), obj="cur")
    p.ellipse("p", 14.6, 13.5, 16.9, 15.5, obj="cur")
    p.rrect("P", 7, 5.5, 10.5, 8.5, r=1, obj=False); p.rrect("P", 12, 6, 15.5, 9, r=1, obj=False)
    p.ellipse("y", 10, 7.5, 12.5, 9.5, obj=False)
    herb(p, 8.5, 4)
    # bread lid leaning
    p.rrect("c", 18, 2, 23, 9, r=1.5)
    p.rect("k", 22, 2.5, 23, 8.5, obj=False)
    return p.pixelate()


@dish("Peri Peri Chicken", "peri peri", "piri piri", "peri peri chicken", "piri piri chicken",
      "nandos", "frango")
def peri_peri_chicken():
    p = Pen()
    board(p, 13, 21, ch="t", grain="k")
    # spatchcocked bird: breast in the middle, legs spread out
    p.ellipse("P", 1, 10, 9, 18, obj="leg1"); p.ellipse("P", 15, 10, 23, 18, obj="leg2")
    p.ellipse("p", 4.5, 4.5, 19.5, 17)
    p.ellipse("g", 7, 6, 12, 9, obj=False)
    p.line("R", (12, 5), (12, 16.5), w=0.7)
    for x, y in ((6, 11), (9, 14), (15, 9), (17, 13), (13, 12)):
        p.rect("B", x, y, x + 1.6, y + 0.8, obj=False)
    # chillies
    p.poly("b", (1, 4), (6, 2.5), (6.5, 4.5), obj="ch1"); p.rect("m", 6, 2.5, 7.5, 4, obj="ch1")
    p.poly("b", (17.5, 21), (23, 19), (23.2, 21), obj="ch2")
    lime(p, (18, 2.5, 23.5, 8), rind="g", flesh="y")
    return p.pixelate()


@dish("Fufu with Soup", "fufu", "foufou", "foofoo", "banku", "eba", "pounded yam", "ugali",
      "nshima", "sadza", "kenkey", "amala")
def fufu():
    p = Pen()
    # small soup bowl behind
    p.ellipse("R", 12, 3.5, 23, 8.5)
    p.ellipse("p", 13.5, 4.3, 21.5, 7.5, obj=False)
    p.dot("M", 15, 5); p.dot("M", 19, 6)
    p.poly("K", (12, 6), (23, 6), (21.5, 12), (13.5, 12), obj="sb")
    plate(p, 12, 22, rim="K", inner="k")
    # big smooth white fufu ball
    p.ellipse("w", 3, 5, 16, 18.5)
    p.ellipse("c", 4, 13, 15.5, 18.3, obj=False)
    p.ellipse("w", 4.5, 13, 14, 16.5, obj=False)
    p.ellipse("w", 13, 11, 19, 17)
    p.ellipse("c", 13.5, 15, 18.5, 16.9, obj=False)
    return p.pixelate()


@dish("Thieboudienne", "thieboudienne", "ceebu jen", "thiebou dieune",
      "thieb", "senegalese fish and rice")
def thieboudienne():
    p = Pen()
    platter(p, 12, 22, rim="S", inner="s")
    mound(p, "P", 2, 22, 9, 19)
    scatter(p, "p", (3, 11, 21, 18), 12, seed=121)
    # whole fish on top
    p.ellipse("s", 3, 5, 17, 11, obj="fish")
    p.poly("s", (16, 8), (21.5, 4.5), (21.5, 11.5), obj="fish")
    p.ellipse("c", 4.5, 8.3, 15, 10.3, obj=False)
    for x in (9, 11.5, 14):
        p.line("S", (x, 6), (x - 0.8, 9), w=0.5)
    p.dot("o", 5, 7)
    # vegetables
    p.poly("p", (2.5, 14), (7, 12.5), (7.5, 14), obj=True)
    p.ellipse("l", 15, 11.5, 21, 15.5); p.line("m", (16, 13.5), (20, 13.5), w=0.5)
    p.rrect("w", 8.5, 12.5, 12.5, 15.5, r=0.8)
    return p.pixelate()


@dish("Chakalaka and Pap", "chakalaka", "pap", "pap and chakalaka", "chakalaka and pap",
      "mieliepap", "pap en vleis", "phutu")
def chakalaka():
    p = Pen()
    plate(p, 12, 22, rim="u", inner="w")
    # stiff white pap mound
    p.ellipse("w", 2, 6, 12, 17)
    p.ellipse("c", 2.6, 13, 11.4, 16.8, obj=False)
    p.ellipse("w", 3, 13, 11, 15.5, obj=False)
    # chunky orange-red relish
    p.ellipse("R", 10, 9, 22.5, 17.5)
    for x, y in ((11.5, 10), (15, 10.5), (18.5, 11), (13, 13), (17, 14)):
        p.ellipse("p", x, y, x + 2.2, y + 1.6, obj=False)
    dots(p, "y", ((14, 12), (19, 13), (12, 15)))
    dots(p, "l", ((16, 12), (20, 15), (13, 11)))
    dots(p, "b", ((18, 16), (11, 13)))
    return p.pixelate()


@dish("Doro Wat", "doro wat", "doro wot", "doro wett", "ethiopian chicken stew", "zigni")
def doro_wat():
    p = Pen()
    p.ellipse("B", 1.5, 8.5, 22.5, 15.5)
    scatter(p, "R", (3, 10, 21, 15), 7, seed=131)
    drumstick(p, 9.5, 10.5, meat="R", hi="b")
    # whole hard-boiled egg (no yolk shown)
    p.ellipse("w", 13, 7.5, 19.5, 13); p.ellipse("c", 13.5, 11, 19, 12.8, obj=False)
    dots(p, "l", ((5, 14), (20, 12), (12, 14)))
    pot(p, rim="K", body="k", top=13)
    p.rect("K", 3.5, 17, 20.5, 17.8, obj=False)
    return p.pixelate()
