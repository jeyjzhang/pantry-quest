"""Latin American pack: Mexican, Central and South American, Caribbean savoury dishes.

Signatures chosen so the tortilla family stays apart:
  tacos      -> two hard shells standing up (U shapes), fillings poking out
  birria     -> red-stained soft tacos lying down + a cup of consomme
  tostadas   -> ONE flat crisp disc seen edge-on, tall layered pile
  sopes      -> several small thick masa cups with a pinched rim
  quesadilla -> grilled triangle wedges with cheese oozing out the edge
  enchiladas -> parallel rolls under red sauce in a baking dish
  burrito    -> foil-wrapped cylinder cut open showing the cross-section
  flautas    -> long thin rolled tubes, crema drizzle
"""
from kit import *


# --- local helpers ----------------------------------------------------------------
def taco_shell(p, x0, y0, x1, y1, ch="g", obj=None, filling=("l", "k", "b")):
    """Standing hard taco: filling pokes above, shell is the bottom half of an ellipse."""
    cy = (y0 + y1) / 2
    w = x1 - x0
    # filling (behind the shell)
    a, b_, c = filling
    p.ellipse(a, x0 + 0.5, cy - 2.6, x0 + w * 0.55, cy + 1, obj=False)
    p.ellipse(b_, x0 + w * 0.3, cy - 2.2, x1 - 0.8, cy + 1, obj=False)
    p.ellipse(a, x1 - w * 0.35, cy - 2.8, x1 - 0.3, cy + 0.5, obj=False)
    p.dot(c, int(x0 + w * 0.3), int(cy - 2))
    p.dot(c, int(x0 + w * 0.7), int(cy - 2.4))
    p.pie(ch, (x0, y0, x1, y1), 0, 180, obj=obj or True)


def stone(p, x0, y0, x1, y1, ch="S"):
    p.ellipse(ch, x0, y0, x1, y1)


def specks(p, ch, pts):
    for x, y in pts:
        p.dot(ch, x, y)


def goblet(p, top=8, rim="c"):
    """Stemmed glass coupe; draw contents after inside y top-2..top+2."""
    p.rect(rim, 10.5, top + 6, 13.5, 19.5, obj="gob")
    p.ellipse(rim, 6, 19, 18, 22.5, obj="gob")
    p.pie(rim, (2, top - 6, 22, top + 8), 0, 180, obj="gob")


def cazuela(p, top=12, body="p", band="P"):
    """Shallow glazed clay dish with two little lug handles."""
    p.rrect(body, 0, top + 2, 3, top + 4, r=0.6, obj="caz")
    p.rrect(body, 21, top + 2, 24, top + 4, r=0.6, obj="caz")
    p.poly(body, (1.5, top), (22.5, top), (20.5, 20.5), (3.5, 20.5), obj="caz")
    p.rect(band, 2, top + 3, 22, top + 3.8, obj=False)


# --- tortilla family --------------------------------------------------------------
@dish("Tacos", "taco", "tacos al pastor", "al pastor", "carnitas", "taco de", "street taco",
      "fish taco", "carne asada taco", "barbacoa", "tinga", "hard shell taco")
def tacos():
    p = Pen()
    board(p, 16, 22)
    for i, (x0, top) in enumerate(((0.8, 8), (10.5, 6))):
        w = 12.5
        cy = top + 4.5                                   # shell rim line
        for k in range(4):                               # bumpy lettuce bulging over the rim
            bx = x0 + 0.3 + k * 3
            p.ellipse("l", bx, top + (k % 2) * 0.8, bx + 4, top + 4.5, obj=False)
        p.ellipse("K" if i else "k", x0 + 1, top + 2.5, x0 + w - 1, cy + 1, obj=False)
        p.rect("b", x0 + 2.5, top + 1.5, x0 + 4.5, top + 3.5, obj=False)
        p.rect("w" if i else "b", x0 + 8, top + 1, x0 + 10, top + 3, obj=False)
        p.dot("y", int(x0 + 6), int(top + 2))
        p.pie("g", (x0, cy - 7.5, x0 + w, cy + 7.5), 0, 180, obj=f"t{i}")
        p.dot("G", int(x0 + 4), int(cy + 3))
        p.dot("G", int(x0 + 8), int(cy + 4))
    return p.pixelate()


@dish("Burrito", "burrito", "burrito bowl", "chimichanga", "burrito de",
      "california burrito", "bean burrito")
def burrito():
    p = Pen()
    plate(p, 14, 22)
    # one long burrito: foil on the right half, cut end facing left
    p.rrect("c", 4, 6, 23, 16.5, r=5, obj="bur")
    p.rect("s", 13, 6, 22, 16.5, obj="foil")
    p.rrect("s", 13, 6, 23.2, 16.5, r=5, obj="foil")
    p.line("w", (15, 8), (21, 8), w=0.8)
    for x in (15.5, 19):
        p.line("S", (x, 10), (x + 1, 15.5), w=0.5)
    p.line("t", (7, 7), (12, 7), w=0.6)
    # open end: a round cross-section
    p.ellipse("c", 1, 6.5, 10.5, 17.5, obj="end")
    p.ellipse("w", 1.8, 7.3, 9.7, 16.7, obj=False)
    p.ellipse("K", 3, 8.5, 6.5, 12.5, obj=False)      # beans
    p.ellipse("b", 5.5, 12, 8.5, 15.5, obj=False)     # salsa
    p.ellipse("l", 2.6, 12.2, 5.4, 15.5, obj=False)   # lettuce
    p.ellipse("k", 6, 8.5, 8.8, 11.5, obj=False)      # meat
    return p.pixelate()


@dish("Quesadilla", "quesadilla", "quesadillas de", "sincronizada", "cheese quesadilla",
      "chicken quesadilla")
def quesadilla():
    p = Pen()
    board(p, 12, 21)
    wedges = (((1.5, 18.5), (11.5, 18.5), (6.5, 7)),
              ((8.5, 6.5), (18.5, 6.5), (13.5, 18)),
              ((15.5, 18.5), (23, 18.5), (19.5, 8)))
    for i, pts in enumerate(wedges):
        p.poly("g", *pts, obj=f"q{i}")
    # cheese oozing from the cut edges
    p.ellipse("y", 9.5, 15.5, 13, 18.5, obj=False)
    p.ellipse("y", 14.5, 9, 17.5, 11.5, obj=False)
    # grill marks
    for a, b in (((4, 15), (8, 12)), ((5, 17.5), (10, 14.5)),
                 ((11, 8), (15, 10.5)), ((12.5, 10.5), (15.5, 12.5)),
                 ((17.5, 16), (21, 13))):
        p.line("G", a, b, w=0.7)
    return p.pixelate()


@dish("Enchiladas", "enchilada", "enchiladas verdes", "enchiladas rojas", "enchilada casserole",
      "enchiladas suizas", "entomatada", "enmolada")
def enchiladas():
    p = Pen()
    baking_dish(p, top=7, body="w", band="u", depth=14)
    p.rrect("R", 1.6, 7.8, 22.4, 17, r=1, obj=False)
    for i, y in enumerate((8.3, 11.3, 14.3)):
        g = f"roll{i}"
        p.rrect("g", 2, y, 22, y + 3.4, r=1.6, obj=g)
        p.rrect("R", 5, y, 19, y + 3.4, r=0.5, obj=False)        # sauce over the middle
        p.ellipse("k", 2.4, y + 0.8, 4, y + 2.6, obj=False)       # filling at the open end
    p.line("w", (4, 10), (7, 12.5), (10, 10), (13, 12.5), (16, 10), (19, 12.5), w=0.8)
    p.line("w", (5, 15.5), (9, 14.5), (13, 16), (18, 14.5), w=0.8)
    specks(p, "l", ((8, 9), (14, 13), (17, 16), (11, 16)))
    return p.pixelate()


@dish("Tamales", "tamal", "tamale", "tamales de", "tamales verdes", "humita", "hallaca",
      "nacatamal", "pasteles en hoja")
def tamales():
    p = Pen()
    plate(p, 15, 22, rim="M", inner="l")
    # two wrapped tamales behind, husk ridges + tied ends
    for i, (x, y) in enumerate(((2, 4), (9, 2))):
        g = f"w{i}"
        p.poly("t", (x, y + 3), (x + 3, y), (x + 13, y), (x + 13.5, y + 3), (x + 13, y + 6), (x + 3, y + 6), obj=g)
        p.line("c", (x + 3, y + 1.8), (x + 11, y + 1.8), w=0.6)
        p.line("k", (x + 3, y + 4.2), (x + 11, y + 4.2), w=0.5)
        p.rect("k", x + 2.2, y, x + 3.2, y + 6, obj=False)       # tie
    # unwrapped one in front: husk opened flat, masa block with filling at the cut end
    p.poly("t", (1, 15), (5, 10), (19, 10), (23, 15), (19, 19.5), (5, 19.5), obj="husk")
    p.line("k", (6, 18.5), (18, 18.5), w=0.5)
    p.rrect("y", 5, 11, 17, 17.5, r=1.2, obj="masa")
    p.rect("g", 5, 15.5, 17, 17.5, obj=False)
    p.rrect("R", 14, 12, 17, 16.5, r=0.6, obj=False)
    p.ellipse("y", 14.5, 11, 17.5, 17.5, obj=False)
    p.ellipse("R", 15, 12.5, 17, 16, obj=False)
    return p.pixelate()


@dish("Nachos", "nacho", "loaded nacho", "nachos supreme", "sheet pan nacho")
def nachos():
    p = Pen()
    plate(p, 15, 22, rim="K", inner="k")
    tris = (((1.5, 18), (8, 18), (3, 9)), ((15.5, 18), (22.5, 18), (20.5, 9)),
            ((4, 15), (13, 16), (8, 6)), ((10, 16), (19, 15), (15, 5.5)),
            ((7, 18.5), (16, 18.5), (12, 10)))
    for i, pts in enumerate(tris):
        p.poly("g", *pts, obj=f"n{i}")
    # melted cheese
    p.line("y", (3, 13), (7, 10), (11, 13), (14, 9), (19, 12), (21, 15), w=1.3)
    p.line("y", (6, 17), (10, 15), (15, 16.5), w=1.1)
    specks(p, "m", ((9, 12), (16, 11), (5, 15)))
    specks(p, "b", ((12, 14), (18, 14), (7, 13)))
    return p.pixelate()


@dish("Guacamole", "guacamole", "guac", "chips and guac", "molcajete", "avocado dip")
def guacamole():
    p = Pen()
    # chips sticking up
    p.poly("g", (5, 9), (9, 9), (6, 1.5), obj="c1")
    p.poly("g", (14, 9), (19, 9.5), (18.5, 2), obj="c2")
    p.poly("g", (9, 9), (13.5, 9), (11, 3.5), obj="c3")
    # molcajete: stone bowl on three legs
    p.rect("S", 4, 19, 7, 22.5, obj="leg1")
    p.rect("S", 17, 19, 20, 22.5, obj="leg2")
    p.rect("S", 10.5, 19.5, 13.5, 22.5, obj="leg3")
    p.ellipse("l", 1.2, 7, 22.8, 13)
    p.pie("S", (1, 2, 23, 21), 0, 180, obj="molc")
    p.rect("S", 1, 10.5, 23, 11.5, obj="molc")
    specks(p, "s", ((5, 14), (11, 17), (17, 14), (8, 12), (19, 12)))
    specks(p, "m", ((5, 9), (12, 10), (17, 8), (8, 11)))
    specks(p, "b", ((10, 9), (15, 10)))
    specks(p, "w", ((7, 10), (19, 10)))
    return p.pixelate()


@dish("Pozole", "pozole", "posole", "pozole rojo", "pozole verde", "pozole blanco", "hominy stew")
def pozole():
    p = Pen()
    bowl(p, body="p", band="P", top=13)
    p.ellipse("R", 1.2, 9.5, 22.8, 16.5)
    for x, y in ((3, 11.5), (7, 13), (11.5, 11.5), (14.5, 13.3), (6.5, 10)):
        p.ellipse("w", x, y, x + 3.4, y + 2.8)
        p.dot("c", int(x + 2), int(y + 1))
    # radish slice and shredded cabbage
    p.ellipse("b", 15.5, 9.5, 20, 12.5); p.ellipse("w", 16.4, 10.2, 19.1, 11.8, obj=False)
    p.line("l", (9.5, 10), (13, 9.3), w=1.1)
    lime(p, (16.5, 5, 23.5, 12))
    return p.pixelate()


@dish("Tortilla Soup", "tortilla soup", "sopa de tortilla", "sopa azteca", "chicken tortilla soup")
def tortilla_soup():
    p = Pen()
    bowl(p, body="K", band="k", top=13)
    p.ellipse("p", 1.2, 9.5, 22.8, 16.5)
    # pile of crispy strips
    for a, b in (((6, 11), (11, 5)), ((9, 11.5), (16, 6)), ((12, 12), (13.5, 4.5)),
                 ((8, 8), (17, 9.5)), ((14, 12), (18, 7))):
        p.line("g", a, b, w=1.4)
    p.rect("l", 3, 11, 6, 13.5)
    p.rect("l", 17.5, 11.5, 20.5, 14)
    p.ellipse("w", 7, 12.5, 12, 15, obj=False)
    specks(p, "c", ((15, 14), (4, 14)))
    return p.pixelate()


@dish("Chilaquiles", "chilaquile", "chilaquiles verdes", "chilaquiles rojos")
def chilaquiles():
    p = Pen()
    skillet(p, top=10)
    p.ellipse("m", 1.7, 10.8, 18.3, 17.5, obj=False)
    tris = (((1, 14), (8, 14.5), (3.5, 6.5)), ((12, 15), (19, 15), (16.5, 7)), ((3, 18.5), (10, 18), (6, 12)),
            ((11, 18.5), (17, 18), (14, 12.5)))
    for i, pts in enumerate(tris):
        p.poly("g", *pts, obj=f"c{i}")
    for a, b in (((2.5, 12), (6, 13)), ((13.5, 13), (17, 13.5)), ((4.5, 16.5), (8, 17)), ((12.5, 16.5), (15.5, 16.5))):
        p.line("m", a, b, w=1)
    fried_egg(p, 10, 11.5, rx=4.5, ry=3)
    p.line("w", (2, 17.5), (6, 15), w=0.8)
    specks(p, "w", ((16, 11), (13, 17)))
    specks(p, "v", ((4, 15), (17, 15)))
    return p.pixelate()


@dish("Huevos Rancheros", "huevos rancheros", "huevo ranchero", "huevos divorciados",
      "huevos motulenos")
def huevos_rancheros():
    p = Pen()
    plate(p, 12, 22)
    p.ellipse("g", 2.5, 8.5, 21.5, 19.5)
    p.ellipse("R", 3.5, 9.3, 20.5, 18.7, obj=False)
    # one big fried egg off-centre (two eggs read as a face)
    p.ellipse("w", 4, 9.5, 15, 17)
    p.ellipse("w", 7, 8.5, 13, 12)
    p.ellipse("g", 7.6, 11, 11, 14)
    p.dot("y", 8, 11)
    # beans and avocado
    p.ellipse("K", 15, 13, 20.5, 17.5)
    specks(p, "k", ((16, 14), (18, 15), (17, 16)))
    p.ellipse("l", 14, 9, 19.5, 12)
    p.rect("m", 14.5, 11, 19, 12, obj=False)
    specks(p, "l", ((5, 17), (13, 17)))
    return p.pixelate()


@dish("Tostadas", "tostada", "tostadas de", "tlayuda", "tostada de tinga", "tostadas de pollo")
def tostadas():
    p = Pen()
    p.ellipse("G", 0.8, 9, 23.2, 21.5)
    p.ellipse("g", 0.8, 8, 23.2, 20.3, obj=False)
    specks(p, "G", ((3, 13), (20, 12), (4, 17), (19, 17), (11, 19)))
    p.ellipse("k", 4.5, 10, 19.5, 18, obj=False)               # beans spread
    for ch, a, b in (("l", (5.5, 12), (10, 11)), ("l", (12, 10.5), (17, 12)), ("l", (7, 16), (12, 15)),
                     ("l", (13, 15), (18, 14.5)), ("m", (9, 13.5), (13, 13))):
        p.line(ch, a, b, w=1.3)
    for x, y in ((7, 13), (14, 12.5), (11, 16)):
        p.rect("b", x, y, x + 2, y + 1.8, obj=False)
    p.line("w", (5.5, 14.5), (8.5, 12.5), (11.5, 14.5), (14.5, 12), (18, 14), w=0.9)
    specks(p, "w", ((10, 11), (16, 16), (8, 17)))
    return p.pixelate()


@dish("Sopes", "sope", "sopecito", "picadita", "gordita", "memela", "huarache")
def sopes():
    p = Pen()
    plate(p, 14, 22, rim="u", inner="w")
    for i, (x, y) in enumerate(((1, 8), (12.5, 8), (6.5, 12))):
        g = f"s{i}"
        p.rect("t", x, y + 2.5, x + 10, y + 7, obj=g)              # thick base
        p.ellipse("t", x, y + 4.5, x + 10, y + 8.5, obj=g)
        p.ellipse("c", x, y, x + 10, y + 5, obj=g)                  # pinched rim
        p.ellipse("K", x + 1.2, y + 0.8, x + 8.8, y + 4.2, obj=False)   # beans
        p.ellipse("l", x + 2, y - 0.5, x + 6, y + 2.5, obj=False)   # lettuce
        p.ellipse("w", x + 5, y + 0.5, x + 8, y + 3, obj=False)     # cheese
        p.dot("b", int(x + 4), int(y + 2))
    return p.pixelate()


@dish("Flautas", "flauta", "taquito", "rolled taco", "tacos dorados", "flautas de pollo")
def flautas():
    p = Pen()
    plate(p, 14, 22.5, rim="b", inner="w")
    for i, (x, y) in enumerate(((5, 5), (3, 9.5), (1, 14))):
        g = f"f{i}"
        p.rrect("g", x, y, x + 19, y + 4.2, r=2, obj=g)
        p.ellipse("G", x, y, x + 4.2, y + 4.2, obj=g)            # open end facing left
        p.ellipse("K", x + 1.1, y + 1.1, x + 3.1, y + 3.1, obj=False)
        p.line("y", (x + 6, y + 1), (x + 17, y + 1), w=0.6)
    p.line("w", (10, 12), (12, 15), (15, 12), (18, 15), (20, 12), w=1)
    specks(p, "l", ((11, 9), (17, 8), (13, 17), (19, 18)))
    specks(p, "b", ((15, 9), (16, 18)))
    return p.pixelate()


@dish("Birria", "birria", "quesabirria", "birria taco", "birria de res", "consome", "birria ramen")
def birria():
    p = Pen()
    # consomme cup behind on the right
    p.rrect("p", 14, 3, 23, 13, r=1.5, obj="cup")
    p.ellipse("R", 14.7, 2.2, 22.3, 5.6, obj=False)
    p.rect("P", 14, 8.5, 23, 9.5, obj=False)
    specks(p, "w", ((16, 3), (20, 4)))
    specks(p, "l", ((18, 3),))
    plate(p, 15, 22.5)
    for i, (x, top) in enumerate(((0.8, 8), (10.5, 10))):
        w = 12.5
        cy = top + 4
        p.ellipse("K", x + 0.8, top, x + w - 0.8, cy + 1, obj=False)
        p.rect("y", x + 1, cy - 1.4, x + w - 1, cy + 0.4, obj=False)
        p.dot("w", int(x + 3), int(top + 1))
        p.dot("l", int(x + 8), int(top + 1))
        p.pie("R", (x, cy - 7, x + w, cy + 7), 0, 180, obj=f"b{i}")
        p.dot("b", int(x + 3), int(cy + 2))
        p.dot("B", int(x + 8), int(cy + 3))
    return p.pixelate()


# --- other Mexican ---------------------------------------------------------------
@dish("Elote", "elote", "esquite", "mexican street corn", "street corn", "corn on the cob",
      "grilled corn", "elote en vaso")
def elote():
    p = Pen()
    p.line("t", (19, 21), (22.5, 23), w=1.8)
    p.line("t", (5, 3), (2, 1), w=1.6)
    p.line("y", (5.5, 4), (19, 19.5), w=7.5)
    p.ellipse("y", 2, 1.5, 9, 8)
    p.ellipse("y", 15.5, 15.5, 22, 22)
    # kernel rows
    for d in (-2, 0, 2):
        p.line("g", (6 + d, 6 - d), (17 + d, 18 - d), w=0.5)
    # mayo + cotija + chili
    p.line("w", (5, 9), (9, 5), (11, 10), (14, 9), (14, 14), (17, 13), w=1)
    specks(p, "R", ((7, 7), (11, 8), (13, 12), (16, 15), (9, 11), (18, 18)))
    specks(p, "c", ((10, 12), (15, 11), (6, 9)))
    lime(p, (15, 2, 23, 10))
    return p.pixelate()


@dish("Fajitas", "fajita", "chicken fajita", "steak fajita", "beef fajita", "shrimp fajita",
      "fajita bowl")
def fajitas():
    p = Pen()
    board(p, 14, 21.5, ch="k", grain="K")
    skillet(p, top=6.5)
    p.ellipse("K", 1.7, 7.3, 18.3, 14, obj=False)
    strips = (("b", (3, 10.5), (9, 8.5)), ("l", (6, 13), (13, 10.5)), ("y", (10, 8.5), (17, 10)),
              ("t", (3.5, 8.5), (7.5, 12.5)), ("b", (12, 13.5), (17, 11.5)), ("t", (11, 11), (15, 8.5)),
              ("w", (8, 9.5), (10.5, 13)))
    for ch, a, b in strips:
        p.line(ch, a, b, w=1.5)
    lime(p, (16, 13, 23.5, 20.5))
    return p.pixelate()


@dish("Carne Asada", "carne asada", "asada", "arrachera", "grilled skirt steak", "skirt steak",
      "flank steak", "milanesa de res")
def carne_asada():
    p = Pen()
    board(p, 11, 21)
    p.poly("k", (1.5, 10), (12, 7), (14, 16), (3, 18.5), obj="steak")
    for i in range(3):
        p.line("K", (2.5 + i * 3.2, 11 - i * 0.7), (4.5 + i * 3.2, 17.5 - i * 0.7), w=0.9)
    for i in range(2):
        p.line("K", (2.5, 12.5 + i * 3), (12.5, 9.5 + i * 3), w=0.9)
    for i, x in enumerate((13, 15.8, 18.6)):
        p.poly("K", (x, 8 + i * 0.4), (x + 2.4, 7.6 + i * 0.4), (x + 3.4, 16.4 - i * 0.2), (x + 1, 16.8 - i * 0.2),
               obj=f"sl{i}")
        p.poly("r", (x + 0.6, 9 + i * 0.4), (x + 2, 8.7 + i * 0.4), (x + 2.8, 15.5), (x + 1.4, 15.8), obj=False)
    herb(p, 5, 6)
    lime(p, (17, 2, 24, 9))
    return p.pixelate()


@dish("Mole", "mole", "mole poblano", "mole negro", "pollo en mole", "chicken mole", "mole sauce",
      "mole rojo")
def mole():
    p = Pen()
    cazuela(p, top=12, body="p", band="P")
    p.ellipse("K", 2, 7, 22, 15)
    # chicken leg poking out of the sauce
    p.line("c", (16, 9), (20.5, 4), w=1.6)
    p.ellipse("c", 19, 2, 22.5, 5.5)
    p.ellipse("K", 9, 6.5, 18, 12)
    p.ellipse("K", 3, 8.5, 10, 13)
    # sesame seeds: the signature
    specks(p, "w", ((5, 10), (8, 9), (11, 8), (14, 9), (16, 11), (12, 11), (7, 12), (18, 13), (4, 13), (10, 13)))
    specks(p, "o", ((6, 11), (13, 10), (15, 13)))
    return p.pixelate()


@dish("Chile Relleno", "chile relleno", "chiles rellenos", "chili relleno", "stuffed poblano",
      "chiles en nogada")
def chile_relleno():
    p = Pen()
    plate(p, 13, 22)
    p.ellipse("R", 2, 11, 22, 20.5, obj=False)
    # battered poblano with stem
    p.ellipse("m", 2.5, 8, 21, 17)
    p.poly("m", (18, 9), (23, 12), (19, 16), obj="pep")
    p.line("M", (2, 11.5), (0.8, 8), w=1.4)
    p.ellipse("M", 1, 9, 4.5, 14)
    # egg batter patches
    p.ellipse("y", 6, 8.5, 13, 12, obj=False)
    p.ellipse("y", 12, 12.5, 18.5, 16, obj=False)
    p.ellipse("g", 15, 9, 19, 11.5, obj=False)
    # cheese oozing
    p.ellipse("w", 18, 14, 22.5, 18)
    specks(p, "l", ((4, 18), (11, 18), (16, 19)))
    return p.pixelate()


@dish("Picadillo", "picadillo", "picadinho", "cuban picadillo")
def picadillo():
    p = Pen()
    deep_bowl(p, body="w", band="b", top=12)
    p.ellipse("k", 2, 8.5, 22, 15.5)
    specks(p, "K", ((4, 12), (6, 10), (8, 13), (10, 11), (13, 13), (15, 10), (18, 12), (20, 13), (11, 14), (16, 14),
                    (7, 11), (17, 13)))
    for x, y in ((4, 9.5), (12.5, 8.5), (8.5, 12)):
        p.rect("y", x, y, x + 3.4, y + 3)
        p.rect("w", x + 0.6, y + 0.5, x + 1.6, y + 1.3, obj=False)
    p.ellipse("m", 16, 10, 20, 13)
    specks(p, "v", ((13, 12), (6, 14), (19, 14), (11, 10)))
    specks(p, "l", ((15, 12), (7, 9), (17, 9)))
    herb(p, 17, 7)
    return p.pixelate()


# --- Central & South America ------------------------------------------------------
@dish("Ceviche", "ceviche", "cebiche", "seviche", "aguachile", "leche de tigre", "tiradito",
      "coctel de camaron")
def ceviche():
    p = Pen()
    rim = "u"
    p.rect(rim, 10.5, 15, 13.5, 19.5, obj="gob")
    p.ellipse(rim, 6, 19, 18, 22.5, obj="gob")
    p.pie(rim, (1.5, 3, 22.5, 17), 0, 180, obj="gob")
    p.ellipse("c", 1.5, 7, 22.5, 12)
    for x, y in ((3.5, 6.5), (8.5, 5), (13.5, 6), (7, 9), (12, 9.5)):
        p.rect("w", x, y, x + 3.5, y + 3)
    for a, b in (((5, 5.5), (8, 4.5)), ((16, 9), (19, 10))):
        p.line("v", a, b, w=0.9)
    specks(p, "l", ((10, 4), (17, 8), (4, 10), (12, 5), (11, 12)))
    specks(p, "p", ((11, 8), (6, 9)))
    lime(p, (15, 0.8, 23.5, 9.3))
    return p.pixelate()


@dish("Empanadas", "empanada", "empanadilla", "pastelito", "saltena", "pastel de feira",
      "beef empanada", "chicken empanada")
def empanadas():
    p = Pen()
    board(p, 14, 21.5)
    for i, (x, y) in enumerate(((1, 5), (11, 4), (5.5, 10))):
        g = f"e{i}"
        p.pie("p" if i == 2 else "g", (x, y, x + 13, y + 14), 180, 360, obj=g)
        # crimped rim (repulgue)
        p.rect("G", x + 0.5, y + 6, x + 12.5, y + 7.5, obj=g)
        for k in range(5):
            p.dot("y", int(x + 1.5 + k * 2.3), int(y + 6))
        p.dot("y", int(x + 4), int(y + 2))
    return p.pixelate()


@dish("Arepas", "arepa", "reina pepiada", "arepa rellena", "arepas de", "arepa con queso")
def arepas():
    p = Pen()
    plate(p, 15, 22, rim="m", inner="c")
    # bottom half
    p.ellipse("t", 3, 13.5, 21, 20)
    p.ellipse("w", 3, 12, 21, 17.5, obj=False)
    # overflowing filling: reina pepiada (avocado chicken salad) + black beans
    p.ellipse("l", 2.5, 8.5, 21.5, 15)
    p.ellipse("K", 3, 11, 8.5, 14.5)
    specks(p, "w", ((10, 10), (13, 12), (16, 10), (18, 12), (11, 13)))
    specks(p, "m", ((12, 11), (17, 11), (9, 12)))
    # top half sitting on, slightly lifted at the back
    p.ellipse("t", 5, 3.5, 22, 10, obj="top")
    p.ellipse("w", 5, 2.5, 22, 8.5, obj="top")
    specks(p, "k", ((8, 4), (13, 3), (17, 5), (11, 6), (19, 7), (6, 17), (12, 18), (17, 17)))
    return p.pixelate()


@dish("Pupusas", "pupusa", "pupusa revuelta", "pupusas de queso", "curtido")
def pupusas():
    p = Pen()
    plate(p, 12, 22)
    # stack of thick griddled discs
    for i, y in enumerate((14, 11, 8)):
        g = f"p{i}"
        p.ellipse("t", 1.5, y + 1, 15.5, y + 6, obj=g)
        p.ellipse("c", 1.5, y, 15.5, y + 4.5, obj=g)
        specks(p, "k", ((4, int(y + 1)), (9, int(y + 2)), (12, int(y + 1))))
    p.line("y", (2.5, 12.5), (6, 13), w=0.9)
    # curtido heap with red salsa
    p.ellipse("l", 13, 9, 23, 16)
    for a, b in (((14, 12), (18, 11)), ((16, 14), (21, 13)), ((18, 10.5), (21, 11.5))):
        p.line("c", a, b, w=0.7)
    specks(p, "p", ((15, 11), (19, 13), (20, 10)))
    p.ellipse("R", 15, 16, 22, 20)
    return p.pixelate()


@dish("Lomo Saltado", "lomo saltado", "saltado", "pollo saltado", "tallarin saltado")
def lomo_saltado():
    p = Pen()
    plate(p, 13, 22)
    mound(p, "w", 1.5, 9.5, 8, 18)
    specks(p, "c", ((3, 11), (6, 10), (4, 14)))
    p.ellipse("k", 8, 9, 22, 18.5)
    # beef strips, tomato wedges, red onion
    for a, b in (((10, 11), (14, 13)), ((15, 10.5), (19, 12)), ((12, 15), (17, 16))):
        p.line("K", a, b, w=1.3)
    p.pie("b", (16, 12, 21, 18), 180, 360)
    p.pie("b", (9, 12, 13.5, 17), 180, 360)
    p.line("v", (13, 12.5), (16, 14), w=0.8)
    # french fries on top
    for a, b in (((9, 7), (15, 11)), ((13, 5), (16, 11)), ((17, 6), (14, 11)), ((19, 8), (16, 12))):
        p.line("y", a, b, w=1.4)
    specks(p, "l", ((11, 14), (20, 15)))
    return p.pixelate()


@dish("Gallo Pinto", "gallo pinto", "arroz con frijoles", "rice and beans", "rice and peas",
      "moros y cristianos", "moros", "casamiento", "arroz congri", "congri", "habichuelas")
def rice_and_beans():
    p = Pen()
    plate(p, 13, 22, rim="p", inner="c")
    mound(p, "w", 2.5, 21.5, 4.5, 18)
    for (x, y) in ((5, 9), (8, 7), (11, 9), (14, 6), (17, 8), (19, 12), (6, 13), (10, 12),
                   (13, 14), (16, 11), (4, 16), (9, 16), (15, 16), (18, 15), (12, 5), (7, 11), (17, 14)):
        p.dot("K", x, y)
    specks(p, "v", ((10, 10), (15, 13), (6, 15)))
    specks(p, "b", ((13, 9), (8, 14)))
    herb(p, 11, 3)
    return p.pixelate()


@dish("Arroz con Pollo", "arroz con pollo", "arroz amarillo", "arroz con gandules",
      "locrio", "yellow rice and chicken")
def arroz_con_pollo():
    p = Pen()
    p.ellipse("S", 0, 11, 4, 15, obj="pan")
    p.ellipse("S", 20, 11, 24, 15, obj="pan")
    p.ellipse("S", 1.5, 7, 22.5, 20, obj="pan")
    p.ellipse("g", 2.8, 7.8, 21.2, 18, obj=False)
    specks(p, "y", ((5, 10), (9, 14), (15, 15), (18, 11), (12, 9), (6, 14)))
    for box in ((4, 9.5, 9.5, 13.5), (14, 9, 19.5, 13)):
        p.ellipse("k", *box)
        p.ellipse("p", box[0] + 1, box[1] + 0.7, box[2] - 2, box[1] + 2.2, obj=False)
    specks(p, "l", ((11, 11), (4, 15), (17, 15), (12, 8), (19, 14), (7, 16), (13, 16), (10, 14)))
    for a, b in (((10.5, 12.5), (13, 11.5)), ((15, 15.5), (17.5, 16.5)), ((5, 16), (7, 15))):
        p.line("b", a, b, w=1)
    return p.pixelate()


@dish("Feijoada", "feijoada", "black bean stew", "frijoles negros", "brazilian black bean")
def feijoada():
    p = Pen()
    p.ellipse("o", 1.5, 8.5, 22.5, 15.5)
    specks(p, "K", ((4, 11), (7, 13), (10, 10), (14, 12), (18, 11), (6, 10), (12, 14), (16, 14), (20, 13)))
    for x, y in ((4, 9), (10.5, 9.5)):
        p.ellipse("b", x, y, x + 4.5, y + 3)
        p.rect("r", x + 1, y + 0.8, x + 3.5, y + 1.6, obj=False)
    p.rrect("k", 6.5, 11.5, 11, 14.5, r=0.8)
    p.rect("c", 6.5, 11.5, 11, 12.4, obj=False)
    pot(p, rim="p", body="P", top=13)
    # orange wheel leaning on the rim
    p.ellipse("p", 14, 4, 23.5, 13.5)
    p.ellipse("g", 15, 5, 22.5, 12.5, obj=False)
    for a, b in (((18.75, 5.5), (18.75, 12)), ((15.5, 8.75), (22, 8.75)), ((16.5, 6.5), (21, 11)), ((21, 6.5), (16.5, 11))):
        p.line("y", a, b, w=0.5)
    return p.pixelate()


@dish("Picanha", "picanha", "churrasco", "rodizio", "churrasco de", "brazilian steak",
      "brazilian bbq")
def churrasco():
    p = Pen()
    board(p, 15, 22)
    # big skewer (espeto)
    p.line("s", (12, 0.5), (12, 21), w=1.2)
    p.rect("k", 10.5, 0.5, 13.5, 3, obj="hilt")
    # C-folded picanha slices with white fat cap
    for i, y in enumerate((4, 9, 14)):
        g = f"m{i}"
        p.ellipse("w", 4, y, 20, y + 5, obj=g)
        p.ellipse("R", 5, y + 0.6, 20, y + 5, obj=g)
        p.ellipse("K", 5.5, y + 1.4, 19, y + 4.6, obj=False)
        p.ellipse("R", 7, y + 2, 17.5, y + 4.2, obj=False)
        p.line("s", (12, y + 0.5), (12, y + 4.5), w=1.2)
    specks(p, "w", ((8, 6), (15, 11), (9, 16)))
    return p.pixelate()


@dish("Pao de Queijo", "pao de queijo", "chipa", "brazilian cheese bread",
      "pandebono", "pan de yuca")
def pao_de_queijo():
    p = Pen()
    basket(p, top=13)
    p.rect("w", 2, 12, 22, 14, obj=False)
    puffs = ((1.5, 8, 8.5, 14.5), (7.5, 7, 14.5, 13.5), (14.5, 8, 21.5, 14.5),
             (4.5, 3.5, 11, 9.5), (11.5, 3.5, 18, 9.5))
    for box in puffs:
        p.ellipse("g", *box)
        p.ellipse("y", box[0] + 1.3, box[1] + 0.8, box[0] + 4, box[1] + 2.8, obj=False)
        p.dot("G", int(box[0] + 4), int(box[1] + 4))
    # one torn open, showing stretchy cheese
    p.ellipse("c", 9, 8.5, 13, 12)
    p.line("w", (10, 10), (12, 11), w=0.8)
    return p.pixelate()


@dish("Coxinha", "coxinha", "coxinhas de frango", "salgadinho", "croqueta de pollo")
def coxinha():
    p = Pen()
    paper_wrap(p, top=15)
    for i, (x, y) in enumerate(((1, 6), (13, 6), (7, 3))):
        g = f"x{i}"
        p.ellipse("p", x, y + 6, x + 10, y + 15, obj=g)
        p.poly("p", (x + 1, y + 9), (x + 9, y + 9), (x + 5.5, y), (x + 4.5, y), obj=g)
        p.ellipse("p", x + 3.8, y - 0.8, x + 6.2, y + 1.5, obj=g)
        p.dot("g", int(x + 3), int(y + 7))
        specks(p, "P", ((int(x + 6), int(y + 10)), (int(x + 3), int(y + 12)), (int(x + 7), int(y + 6))))
    # the front one bitten open: shredded chicken inside
    p.ellipse("c", 9, 11, 15, 16, obj=False)
    specks(p, "y", ((10, 12), (12, 14), (13, 12)))
    specks(p, "g", ((11, 13), (14, 14)))
    return p.pixelate()


# --- Caribbean ---------------------------------------------------------------------
@dish("Ropa Vieja", "ropa vieja", "carne mechada", "pabellon criollo",
      "vaca frita")
def ropa_vieja():
    p = Pen()
    plate(p, 12, 22, rim="g", inner="c")
    mound(p, "w", 1.5, 9.5, 8.5, 18)
    specks(p, "c", ((3, 11), (6, 10), (5, 14)))
    p.ellipse("R", 7.5, 7.5, 22.5, 18.5)
    for i in range(6):
        y = 9.5 + i * 1.5
        x = 9 + (i % 2)
        p.line("k" if i % 2 else "K", (x, y + 1), (x + 5, y), (x + 11, y + 0.8), w=0.8)
    p.line("l", (11, 11), (15, 16), w=1.2)
    p.line("y", (17, 9), (20, 14), w=1.2)
    p.ellipse("m", 13.5, 7.5, 16.5, 10)
    return p.pixelate()


@dish("Cuban Sandwich", "cuban sandwich", "cubano", "medianoche", "sandwich cubano",
      "pan con lechon", "elena ruz")
def cuban_sandwich():
    p = Pen()
    board(p, 14, 21.5, ch="k", grain="K")
    # back half lying flat, pressed
    p.poly("g", (2, 8), (16, 5), (18, 9), (4, 12), obj="back")
    for x in (6, 9.5, 13):
        p.line("G", (x, 7.5), (x + 1.5, 10.5), w=0.7)
    # front half: cut face toward us, diagonal cut
    p.rrect("g", 3, 11, 22, 13.5, r=1, obj="front")
    p.rect("r", 3.5, 13.5, 21.5, 14.8, obj="front")      # ham
    p.rect("y", 3.5, 14.8, 21.5, 15.8, obj="front")      # swiss
    p.rect("k", 3.5, 15.8, 21.5, 16.8, obj="front")      # roast pork
    p.rect("l", 3.5, 16.8, 21.5, 17.6, obj="front")      # pickle
    p.rrect("g", 3, 17.6, 22, 19.5, r=1, obj="front")
    p.line("G", (5, 12), (20, 12), w=0.5)
    # toothpick
    p.line("t", (12, 6), (12, 12), w=0.8)
    p.ellipse("b", 11, 3.5, 13.5, 6)
    return p.pixelate()


@dish("Jerk Chicken", "jerk", "jerk chicken", "jerk pork", "jamaican chicken", "pollo a la brasa",
      "jerk wing")
def jerk_chicken():
    p = Pen()
    # grill grate
    p.rrect("S", 0.8, 13, 23.2, 21, r=1, obj="grill")
    for x in (3, 6.5, 10, 13.5, 17, 20.5):
        p.line("o", (x, 13.5), (x - 1, 20.5), w=0.6)
    # drumsticks, charred
    for i, (x, y, rot) in enumerate(((2, 9, 1), (10, 7, -1))):
        g = f"d{i}"
        p.ellipse("k", x, y, x + 9, y + 7, obj=g)
        bx = x + 8 if rot > 0 else x + 8
        p.line("c", (x + 7, y + 3), (x + 11, y - 2), w=1.4, obj=g)
        p.ellipse("c", x + 10, y - 4, x + 13, y - 1, obj=g)
        p.line("K", (x + 1.5, y + 2), (x + 7, y + 4), w=0.8)
        p.line("o", (x + 2, y + 4.5), (x + 6, y + 5.5), w=0.7)
    p.ellipse("k", 4, 12, 14, 18)
    p.line("K", (6, 14), (12, 16), w=0.8)
    p.line("o", (5, 16), (10, 17), w=0.7)
    # scotch bonnet pepper
    p.ellipse("p", 15.5, 13, 21.5, 19)
    p.line("M", (18.5, 13.5), (19.5, 11.5), w=1)
    p.dot("g", 17, 14)
    specks(p, "l", ((14, 17), (3, 18)))
    return p.pixelate()


@dish("Plantains", "plantain", "tostone", "maduro", "patacone", "platano frito", "fried plantain",
      "platanos maduros", "mangu")
def plantains():
    p = Pen()
    plate(p, 13, 22, rim="M", inner="c")
    # whole plantain behind: yellow with dark tips
    p.line("g", (2, 7), (8, 4.5), (16, 4.5), (22, 7.5), w=3.5)
    p.ellipse("K", 0.8, 5.5, 3.5, 8.5)
    p.ellipse("K", 20.5, 6, 23.2, 9)
    specks(p, "K", ((9, 4), (14, 5)))
    # tostones: flattened craggy discs
    for i, (x, y) in enumerate(((2, 10.5), (8.5, 12), (15, 10.5))):
        g = f"t{i}"
        p.ellipse("G", x, y, x + 7, y + 6, obj=g)
        p.ellipse("g", x + 0.9, y + 0.7, x + 6.1, y + 5.1, obj=False)
        p.dot("y", int(x + 2), int(y + 1))
        p.dot("G", int(x + 4), int(y + 3))
    specks(p, "w", ((5, 17), (12, 18), (18, 17)))
    return p.pixelate()


@dish("Mofongo", "mofongo", "trifongo", "mofongo relleno", "mashed plantain")
def mofongo():
    p = Pen()
    # wide wooden pilon bowl on a foot
    p.rect("K", 8, 19.5, 16, 22.5, obj="pilon")
    p.pie("k", (0.8, 4, 23.2, 22), 0, 180, obj="pilon")
    p.rect("t", 1.5, 13.4, 22.5, 14.3, obj=False)
    p.line("K", (4, 16.5), (20, 16.5), w=0.5)
    # mashed plantain dome, craggy, with chicharron bits
    p.ellipse("g", 4, 5.5, 20, 15)
    p.ellipse("G", 6, 10, 18, 14, obj=False)
    specks(p, "G", ((7, 8), (11, 7), (15, 9), (9, 10), (13, 11)))
    specks(p, "K", ((9, 8), (14, 7), (12, 10), (16, 11)))
    specks(p, "y", ((8, 7), (12, 6), (17, 9)))
    # garlic sauce pooling at the rim + shrimp
    p.ellipse("p", 1.5, 11.5, 6.5, 14)
    p.ellipse("p", 17.5, 11.5, 22.5, 14)
    p.line("r", (2.5, 12.5), (5.5, 12.5), w=0.6)
    p.line("r", (18.5, 12.5), (21.5, 12.5), w=0.6)
    herb(p, 10, 4)
    return p.pixelate()


@dish("Anticuchos", "anticucho", "anticuchos de corazon", "beef heart skewer", "pinchos", "pincho")
def anticuchos():
    p = Pen()
    plate(p, 14, 22, rim="u", inner="w")
    p.ellipse("y", 1.5, 14, 8.5, 19)
    p.dot("g", 4, 16)
    for y in (4.5, 10.5):
        p.line("t", (2, y + 5), (23, y - 1), w=0.8)
        for k, ch in enumerate(("K", "k", "K")):
            cx = 7 + k * 5.2
            cy = y + 5 - (cx - 2) * 6 / 21
            p.rrect(ch, cx - 2.1, cy - 2, cx + 2.1, cy + 2, r=0.8)
            p.line("R", (cx - 1.5, cy - 1), (cx + 1.5, cy - 1), w=0.6)
    specks(p, "l", ((12, 18), (17, 17)))
    return p.pixelate()
