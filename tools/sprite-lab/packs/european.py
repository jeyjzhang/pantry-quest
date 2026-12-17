"""European dishes: Italian, French, Spanish, Greek, German, Eastern European, British, Nordic.

Each dish has one signature detail noted in its docstring.
"""
from kit import *


# --- local helpers --------------------------------------------------------------
def crimp(p, ch, a, b, n):
    """n single-pixel crimp marks evenly spaced from a to b."""
    for i in range(n):
        f = i / max(1, n - 1)
        p.dot(ch, a[0] + (b[0] - a[0]) * f, a[1] + (b[1] - a[1]) * f)


def leaf(p, x, y, w=4, h=2.4, ch="l", vein="m", obj=True):
    p.ellipse(ch, x, y, x + w, y + h, obj=obj)
    p.line(vein, (x + 0.8, y + h / 2), (x + w - 0.8, y + h / 2), w=0.5)


def fries(p, x0, y0, n, ch="g", h=7, step=1.6, tilt=0.6, seed=3):
    rnd = random.Random(seed)
    for i in range(n):
        x = x0 + i * step
        top = y0 + rnd.uniform(-1.2, 1.2)
        p.line(ch, (x, top), (x + (i - n / 2) * tilt * 0.4, top + h), w=1.1)
        p.dot("y", x, top)


def mussel(p, x, y, ang=0):
    """Long dark shell with a long orange meat strip (kept elongated so it never reads as an eye)."""
    if ang == 0:
        p.ellipse("S", x, y, x + 6.5, y + 3.4)
        p.ellipse("p", x + 1.1, y + 0.9, x + 5.4, y + 2.5, obj=False)
    else:
        p.ellipse("S", x, y, x + 3.4, y + 6.5)
        p.ellipse("p", x + 0.9, y + 1.1, x + 2.5, y + 5.4, obj=False)


def shrimp(p, x, y, flip=False, bg="g"):
    """Curled pink shrimp, about 7x6: a pink disc with its middle filled in the background colour
    (bg, no outline) so it reads as a fat C, plus a red tail fan at the open end."""
    s = -1 if flip else 1
    g = f"sh{x}{y}"
    p.ellipse("r", x, y, x + 6.5, y + 6, obj=g)
    p.ellipse(bg, x + 2.1, y + 1.9, x + 4.4, y + 4.1, obj=False)
    tx = x + (6.2 if not flip else 0.3)
    p.poly(bg, (x + 3.25, y + 3), (tx + s * 0.5, y + 1.6), (tx + s * 0.5, y + 4.4), obj=False)
    p.poly("R", (tx - s * 1.2, y + 3), (tx + s * 1.3, y + 1.2), (tx + s * 1.3, y + 4.8), obj=g)
    p.line("R", (x + 1.5, y + 1.2), (x + 2.6, y + 2.2), w=0.5)
    p.line("R", (x + 1.2, y + 4.5), (x + 2.4, y + 3.8), w=0.5)


# =============================== ITALIAN =========================================
@dish("Pizza", "pizza", "margherita", "pepperoni pizza", "neapolitan pizza", "flatbread pizza",
      "pizza margherita", "pizza pie", "pan pizza", "sheet pan pizza", "homemade pizza")
def pizza():
    """Signature: round pie with a slice missing, pepperoni discs."""
    p = Pen()
    board(p, 12, 21.5)
    box = (1, 3, 23, 19)
    p.pie("k", box, 70, 380, obj="pz")
    p.pie("b", (2.3, 4.2, 21.7, 17.8), 70, 380, obj=False)
    p.pie("y", (3, 4.8, 21, 17.2), 70, 380, obj=False)
    for x, y in ((5, 7), (11, 5.6), (6.5, 11.5), (12.5, 10), (9, 14)):
        p.ellipse("b", x, y, x + 3.4, y + 2.6, obj=False)
        p.dot("B", x + 2, y + 1.5)
    leaf(p, 15, 6, 3.6, 2, obj=False)
    leaf(p, 3.5, 9.5, 3, 1.8, obj=False)
    return p.pixelate()


@dish("Spaghetti", "spaghetti", "bolognese", "marinara", "arrabbiata", "pomodoro", "ragu",
      "spaghetti bolognese", "spag bol", "pasta pomodoro", "penne arrabbiata", "tomato pasta",
      "puttanesca", "amatriciana", "napolitana", "linguine", "bucatini")
def spaghetti_tomato():
    """Signature: yellow noodle nest, red sauce crown, fork twirl."""
    p = Pen()
    plate(p, 13, 22)
    p.ellipse("y", 2.5, 7, 21.5, 19)
    for y, x0 in ((10, 3.5), (12.5, 3), (15, 4), (17, 6)):
        p.line("g", (x0, y), (x0 + 4, y - 1.2), (x0 + 9, y + 0.6), (x0 + 14, y - 0.8), w=0.6)
    p.ellipse("b", 6.5, 6, 17, 12.5)
    dots(p, "R", ((9, 8), (13, 9), (11, 10)))
    dots(p, "B", ((8, 10), (14, 8)))
    leaf(p, 10, 4.5, 4, 2.2)
    p.line("s", (21.5, 1.5), (18, 9), w=1)
    p.ellipse("y", 16, 8, 21, 11.5)
    p.line("g", (16.8, 9.8), (20.2, 9.8), w=0.5)
    return p.pixelate()


@dish("Spaghetti and Meatballs", "spaghetti and meatball", "spaghetti meatball", "meatball pasta",
      "italian meatball", "meatball marinara", "polpette", "meatballs in tomato sauce")
def spaghetti_meatballs():
    """Signature: three big meatballs on noodles in a dark pasta bowl."""
    p = Pen()
    bowl(p, body="S", band="s", top=13)
    p.ellipse("y", 1.2, 9, 22.8, 16.5)
    for y in (11.5, 13.5):
        p.line("g", (3, y + 0.8), (8, y - 0.4), (13, y + 0.8), (19, y - 0.4), w=0.6)
    p.ellipse("b", 4, 8.5, 20, 14)
    for x, y in ((3.5, 5.5), (13.5, 5.5), (8.5, 8)):
        p.ellipse("K", x, y, x + 6.5, y + 6)
        p.rect("k", x + 1.2, y + 1, x + 4.5, y + 1.9, obj=False)
        p.dot("b", x + 3.5, y + 4)
    dots(p, "w", ((3, 13), (21, 12), (12, 14)))
    dots(p, "l", ((12, 7), (6, 12), (18, 12)))
    return p.pixelate()


@dish("Creamy Pasta", "carbonara", "alfredo", "cacio e pepe", "fettuccine alfredo",
      "spaghetti carbonara", "chicken alfredo", "creamy pasta", "cream sauce pasta",
      "pasta carbonara", "garlic parmesan pasta", "fettuccine", "tagliatelle", "pappardelle")
def creamy_pasta():
    """Signature: a twirled nest of cream-coated ribbons, golden yolk on top, cracked black pepper."""
    p = Pen()
    bowl(p, body="K", band="k", top=13)
    p.ellipse("c", 1.2, 9, 22.8, 16.5)
    p.ellipse("y", 3.5, 6, 20.5, 15.5, obj="nest")
    for y in (8.5, 11, 13.5):
        p.line("c", (4.5, y + 0.8), (8.5, y - 0.6), (12, y + 0.8), (16, y - 0.6), (19.5, y + 0.5), w=0.9)
    p.ellipse("g", 9, 6.5, 14.5, 10.5, obj=False)
    p.ellipse("y", 10, 7, 12, 8.5, obj=False)
    for x, y in ((4.5, 10), (16.5, 9.5), (14, 13), (7, 13)):
        p.rect("R", x, y, x + 1.8, y + 1.2, obj=False)
    dots(p, "K", ((6, 9), (16, 12), (11, 13), (18, 8), (8, 11), (13, 11)))
    return p.pixelate()


@dish("Pesto Pasta", "pesto", "pesto pasta", "basil pesto", "pesto genovese", "trofie",
      "pesto linguine", "pesto gnocchi")
def pesto_pasta():
    """Signature: a twirled nest of bright green noodles, a flat basil leaf and pine nuts."""
    p = Pen()
    plate(p, 13, 22, rim="m")
    p.ellipse("l", 3, 6.5, 21, 18.5)
    for y, x0 in ((9, 4.5), (11.5, 3.5), (14, 4), (16.5, 6.5)):
        p.line("m", (x0, y), (x0 + 4, y - 1.4), (x0 + 8.5, y + 0.6), (x0 + 12.5, y - 1), w=0.7)
    p.ellipse("m", 13, 4.5, 21.5, 9, obj="basil")
    p.line("M", (14, 6.8), (20.5, 6.8), w=0.6)
    dots(p, "c", ((6, 12), (10, 10), (14, 13), (8, 15), (17, 12)))
    dots(p, "w", ((12, 11), (7, 9), (16, 15)))
    return p.pixelate()


@dish("Lasagna", "lasagna", "lasagne", "lasagna bolognese", "vegetable lasagna", "spinach lasagna",
      "lasagna roll", "pasta bake", "pastitsio")
def lasagna():
    """Signature: a thick slice seen from the side showing pasta/sauce/cheese stripes."""
    p = Pen()
    plate(p, 15, 22.5)
    p.poly("g", (3.5, 8), (16.5, 8), (21, 4), (8, 4), obj="las")
    p.poly("y", (16.5, 8), (21, 4), (21, 15.5), (16.5, 19.5), obj="las")
    p.rect("y", 3.5, 8, 16.5, 19.5, obj="las")
    for y, ch in ((9.6, "b"), (11.4, "w"), (13.2, "b"), (15, "c"), (16.8, "b")):
        p.rect(ch, 3.5, y, 16.5, y + 1.1, obj=False)
        p.poly(ch, (16.5, y), (21, y - 4), (21, y - 2.9), (16.5, y + 1.1), obj=False)
    dots(p, "b", ((9, 5), (14, 6), (17, 5), (6, 7)))
    dots(p, "G", ((11, 6), (16, 7), (19, 5)))
    leaf(p, 10, 4, 3.4, 2, obj=False)
    return p.pixelate()


@dish("Ravioli", "ravioli", "raviolo", "tortellini", "agnolotti", "cheese ravioli",
      "spinach ricotta ravioli", "butternut squash ravioli", "mushroom ravioli", "tortelloni")
def ravioli():
    """Signature: square pasta pillows with fork-crimped edges."""
    p = Pen()
    plate(p, 13, 22)
    p.ellipse("b", 2.5, 10, 21.5, 19.5)
    for i, (x, y) in enumerate(((2, 5.5), (12.5, 5), (7, 11.5))):
        p.rrect("g", x, y, x + 9, y + 8, r=0.8)
        p.rrect("y", x + 1.6, y + 1.6, x + 7.4, y + 6.4, r=2, obj=False)
        p.ellipse("c", x + 3, y + 2.4, x + 5.6, y + 4.2, obj=False)
        for k in range(5):
            p.dot("G", x + 0.8 + k * 1.8, y + 0.3)
            p.dot("G", x + 0.8 + k * 1.8, y + 7)
        for k in range(3):
            p.dot("G", x + 0.2, y + 2 + k * 1.8)
            p.dot("G", x + 8, y + 2 + k * 1.8)
    leaf(p, 17, 14, 4.5, 2.4, ch="m", vein="M")
    dots(p, "w", ((12, 11), (5, 16)))
    return p.pixelate()


@dish("Gnocchi", "gnocchi", "potato gnocchi", "brown butter gnocchi", "sage butter gnocchi",
      "gnocchi sorrentina", "sheet pan gnocchi", "ricotta gnocchi")
def gnocchi():
    """Signature: four big ridged potato pillows on red sauce with a basil leaf."""
    p = Pen()
    bowl(p, body="w", band="b", top=13)
    p.ellipse("b", 1.2, 9, 22.8, 16.5)
    for x, y in ((3, 8.8), (11.5, 8.8), (6.8, 12), (15, 12)):
        p.rrect("c", x, y, x + 6.5, y + 4, r=1.8)
        for dx in (1.8, 3.25, 4.7):
            p.line("t", (x + dx, y + 0.8), (x + dx, y + 3.2), w=0.6)
    leaf(p, 17, 6, 5, 2.8)
    dots(p, "w", ((4, 14), (20, 11)))
    return p.pixelate()


@dish("Risotto", "risotto", "mushroom risotto", "risotto milanese", "arborio", "parmesan risotto",
      "pea risotto", "asparagus risotto", "lemon risotto", "seafood risotto", "orzotto")
def risotto():
    """Signature: creamy rice dotted with two big mushroom-slice silhouettes."""
    p = Pen()
    bowl(p, body="S", band="s", top=13)
    p.ellipse("c", 1.2, 9, 22.8, 16.5)
    scatter(p, "y", (3, 10, 21, 16), 18, seed=4)
    scatter(p, "w", (3, 10, 21, 16), 8, seed=6)
    for i, (x, y) in enumerate(((3, 7), (14, 6.5))):
        g = f"mush{i}"
        p.pie("k", (x, y, x + 6.5, y + 6.5), 180, 360, obj=g)
        p.rrect("t", x + 2, y + 3, x + 4.5, y + 7, r=0.8, obj=g)
    dots(p, "l", ((10, 11), (12, 14), (17, 14), (6, 14), (20, 12), (9, 13)))
    return p.pixelate()


@dish("Minestrone", "minestrone", "minestrone soup", "ribollita", "pasta e fagioli",
      "pasta fagioli", "italian vegetable soup", "tuscan bean soup")
def minestrone():
    """Signature: tomato broth with chunky colourful vegetable cubes, beans and pasta, spoon."""
    p = Pen()
    deep_bowl(p, body="c", band="R", top=11)
    p.ellipse("R", 2, 8, 22, 14.5)
    for ch, (x, y) in (("p", (4, 9)), ("l", (9, 8.5)), ("y", (14, 9)), ("p", (11, 11.3)),
                       ("l", (5.5, 11.5)), ("B", (16.5, 11)), ("c", (8, 10.5))):
        p.rect(ch, x, y, x + 2.6, y + 2.2)
    p.line("s", (21.5, 2), (17, 9), w=1)
    p.ellipse("s", 15, 7.5, 19.5, 11)
    return p.pixelate()


@dish("Caprese Salad", "caprese", "caprese salad", "insalata caprese", "tomato mozzarella",
      "tomato and mozzarella", "mozzarella salad", "burrata", "burrata salad")
def caprese():
    """Signature: alternating red tomato and white mozzarella slices with basil."""
    p = Pen()
    plate(p, 9, 21, rim="m")
    for i, x in enumerate((2, 5.5, 9, 12.5, 16)):
        y = 8.5 - (i % 2) * 0.5
        ch = "b" if i % 2 == 0 else "w"
        p.ellipse(ch, x, y, x + 6, y + 9.5)
        if ch == "b":
            p.dot("r", x + 2, y + 3); p.dot("r", x + 3, y + 6); p.dot("R", x + 4, y + 4)
    for x, y in ((6, 6), (13, 6), (9.5, 15.5), (17, 15.5)):
        leaf(p, x, y, 3.6, 2.2)
    dots(p, "K", ((4, 18), (11, 19), (19, 18)))
    return p.pixelate()


@dish("Bruschetta", "bruschetta", "crostini", "tomato bruschetta", "pan con tomate",
      "pa amb tomaquet", "tomato toast", "bruschette")
def bruschetta():
    """Signature: toasted slices topped with chunky diced tomato and basil."""
    p = Pen()
    board(p, 14, 21.5)
    for i, x in enumerate((1, 8.5, 16)):
        y = 9 - (i % 2) * 1.5
        p.rrect("k", x, y, x + 7, y + 8, r=2)
        p.rrect("g", x + 0.6, y + 0.5, x + 6.4, y + 6, r=1.6, obj=False)
        p.ellipse("b", x + 0.8, y - 1.2, x + 6.2, y + 4.5, obj=False)
        dots(p, "R", ((x + 1.5, y + 1), (x + 4, y + 2.5), (x + 3, y - 0.3)))
        dots(p, "r", ((x + 2.5, y + 0.5), (x + 4.5, y + 0.4), (x + 2, y + 3)))
        dots(p, "l", ((x + 3, y + 1.8), (x + 5, y + 1.5)))
    return p.pixelate()


@dish("Chicken Parmesan", "chicken parmesan", "chicken parmigiana", "chicken parm", "parmigiana",
      "eggplant parmesan", "eggplant parmigiana", "veal parmesan", "chicken parmo", "parmo")
def chicken_parm():
    """Signature: a golden breaded cutlet under red sauce and blistered melted cheese, spaghetti side."""
    p = Pen()
    plate(p, 12, 22)
    p.ellipse("y", 1.5, 9, 10, 17)
    for y in (11, 13.5):
        p.line("g", (2.5, y), (5, y - 1), (8.5, y), w=0.6)
    p.ellipse("b", 3, 8.5, 7.5, 11.5)
    p.poly("g", (7, 9), (11, 5.5), (18, 5), (22.5, 8.5), (22, 15), (17, 18.5), (10, 18), (7, 14.5), obj="cut")
    scatter(p, "G", (8, 6, 22, 17), 9, seed=31)
    p.poly("b", (9, 9), (13, 6.5), (20, 7), (21, 12), (16, 15.5), (11, 14), obj=False)
    p.poly("c", (10, 11), (13.5, 8.5), (16, 10), (15, 13), (11.5, 13.5), obj=False)
    p.poly("c", (15.5, 8), (19.5, 8.5), (20.5, 12), (17.5, 13), obj=False)
    dots(p, "g", ((12, 11), (18, 10), (14, 12)))
    dots(p, "G", ((19, 11),))
    leaf(p, 13.5, 3.5, 4, 2.4)
    return p.pixelate()


@dish("Calzone", "calzone", "calzoni", "panzerotti", "panzerotto", "stromboli")
def calzone():
    """Signature: a big golden half-moon, crimped rolled edge, cut end oozing sauce and cheese."""
    p = Pen()
    import math
    plate(p, 14, 22, rim="b")
    p.pie("G", (1, 3, 23, 27), 180, 360, obj="cz")
    p.pie("g", (2.8, 4.8, 21.2, 25.2), 180, 360, obj=False)
    for k in range(11):
        a = math.pi + (k + 0.5) * math.pi / 11
        p.dot("K", 11.6 + 10.2 * math.cos(a), 14.6 + 11.2 * math.sin(a))
    p.rect("G", 1, 14.5, 23, 16, obj="cz")
    # cut end on the right: sauce and cheese cross-section
    p.pie("b", (13, 8, 23, 22), 270, 360, obj=False)
    p.pie("w", (15, 10.5, 21, 19.5), 270, 360, obj=False)
    p.rect("y", 20, 15.5, 21.5, 19, obj=False)
    p.line("K", (6, 9), (7.5, 11), w=0.7)
    p.line("K", (10, 8), (11.5, 10), w=0.7)
    dots(p, "y", ((5, 12), (9, 6), (13, 12)))
    return p.pixelate()


@dish("Focaccia", "focaccia", "focaccia bread", "rosemary focaccia", "focaccia barese",
      "schiacciata", "sheet pan focaccia")
def focaccia():
    """Signature: a thick golden slab with a grid of dimples, rosemary and cherry tomatoes."""
    p = Pen()
    p.rrect("g", 1, 6, 23, 19, r=2, obj="fc")
    p.rect("G", 1.6, 16, 22.4, 18.5, obj="fc")
    p.rect("k", 1.6, 17.2, 22.4, 17.8, obj=False)
    for j, y in enumerate((8, 11, 14)):
        for i in range(6):
            p.dot("G", 3 + i * 3.4 + (j % 2) * 1.6, y)
    for x, y in ((5, 9), (14, 8.5), (9, 12.5), (17, 12)):
        p.line("M", (x, y + 1.8), (x + 2.6, y), w=0.8)
    for x, y in ((9.5, 7.5), (18, 8), (3.5, 12), (13, 12.5)):
        p.ellipse("b", x, y, x + 3, y + 2.6, obj=False)
        p.dot("r", x + 0.6, y + 0.5)
    return p.pixelate()


# =============================== SPANISH =========================================
@dish("Paella", "paella", "paella valenciana", "seafood paella", "paella de marisco",
      "arroz negro", "arroz con mariscos", "chicken and chorizo paella", "arroz a banda")
def paella():
    """Signature: wide two-handled pan of saffron rice with shrimp, mussels and a lemon wedge."""
    p = Pen()
    p.rrect("S", 0, 11, 3.5, 13.5, r=0.6, obj="pan")
    p.rrect("S", 20.5, 11, 24, 13.5, r=0.6, obj="pan")
    p.ellipse("S", 1.5, 6, 22.5, 20, obj="pan")
    p.ellipse("g", 2.7, 6.8, 21.3, 18.6, obj=False)
    scatter(p, "y", (4, 8, 20, 17), 10, seed=7)
    dots(p, "l", ((6, 13), (12, 16), (10, 8), (13, 13), (4, 12)))
    dots(p, "b", ((11, 11), (9, 15)))
    mussel(p, 3.5, 13.5)
    shrimp(p, 4, 7.5)
    shrimp(p, 12, 6.8, flip=True)
    lime(p, (14.5, 11.5, 21.5, 18.5), rind="g", flesh="y")
    return p.pixelate()


@dish("Gazpacho", "gazpacho", "salmorejo", "cold tomato soup", "chilled tomato soup",
      "ajo blanco", "andalusian gazpacho")
def gazpacho():
    """Signature: chilled orange-red soup in a glass with a diced veg garnish and a cucumber wheel."""
    p = Pen()
    glass(p, x0=4, x1=18, y0=7, y1=21.5, liquid="R", fill_top=9, rim="c")
    p.rect("r", 5.4, 9, 16.6, 10.2, obj=False)
    for x, y, ch in ((6, 6.5, "l"), (8.5, 5.5, "y"), (11, 6.2, "l"), (13.5, 6.5, "b"), (7.5, 7.5, "b"), (10.5, 7.8, "w")):
        p.rect(ch, x, y, x + 2, y + 1.8)
    p.ellipse("m", 15, 3, 21.5, 9.5, obj="cuc")
    p.ellipse("l", 16, 4, 20.5, 8.5, obj=False)
    p.ellipse("c", 17.3, 5.3, 19.2, 7.2, obj=False)
    return p.pixelate()


@dish("Spanish Tortilla", "spanish tortilla", "tortilla espanola", "tortilla de patatas",
      "spanish omelette", "spanish omelet", "potato omelette", "tortilla de patata")
def spanish_tortilla():
    """Signature: a domed golden omelette in a pan with a wedge cut out showing potato chunks."""
    p = Pen()
    skillet(p, top=9.5)
    p.pie("g", (1.5, 6, 18.5, 17.5), 110, 430, obj="tor")
    p.pie("y", (3.5, 7, 16.5, 15.5), 110, 430, obj=False)
    dots(p, "G", ((5, 9), (9, 8), (13, 10), (7, 12), (11, 13), (14, 8)))
    # cut faces of the missing wedge (between 70 and 110 degrees)
    p.poly("y", (10, 11.75), (12.9, 17.2), (12.9, 19.5), (10, 14), obj="cut")
    p.poly("y", (10, 11.75), (7.1, 17.2), (7.1, 19.5), (10, 14), obj="cut2")
    dots(p, "c", ((8, 16), (11, 15), (12, 17), (8, 18)))
    return p.pixelate()


@dish("Patatas Bravas", "patatas bravas", "patatas brava", "bravas", "papas bravas",
      "spanish potatoes", "potatoes with aioli", "patatas alioli")
def patatas_bravas():
    """Signature: big fried potato cubes in a terracotta cazuela, red sauce and white aioli, toothpick."""
    p = Pen()
    p.ellipse("p", 1, 11, 23, 21, obj="caz")
    p.ellipse("P", 2.3, 11.8, 21.7, 18.5, obj=False)
    for x, y in ((3.5, 8.5), (9.5, 7.5), (15, 8.8), (6, 12), (12.5, 12)):
        p.rrect("g", x, y, x + 5, y + 4.5, r=0.8)
        p.rect("y", x + 0.6, y + 0.5, x + 4.2, y + 1.6, obj=False)
    p.line("R", (4, 10), (8, 11), (12, 9), (17, 10.5), (20, 10), w=1)
    for x, y in ((7, 12), (14, 10), (11, 14), (18, 12)):
        p.dot("w", x, y)
    p.line("t", (14, 1), (12, 9), w=0.7)
    return p.pixelate()


# =============================== FRENCH ==========================================
@dish("French Onion Soup", "french onion soup", "onion soup", "soupe a l oignon", "onion gratinee",
      "french onion")
def french_onion_soup():
    """Signature: a crock with broiled cheese domed and dripping over the rim."""
    p = Pen()
    p.rrect("k", 0, 13, 3, 15.5, r=0.8, obj="crock")
    p.rrect("k", 21, 13, 24, 15.5, r=0.8, obj="crock")
    p.poly("k", (2, 11), (22, 11), (20, 21.5), (4, 21.5), obj="crock")
    p.rect("K", 2.6, 17, 21.4, 18, obj=False)
    p.ellipse("y", 1.5, 5, 22.5, 13.5)
    for x, y0, y1 in ((4, 12, 14.5), (9.5, 12.5, 16), (16, 12, 15)):
        p.rrect("y", x, y0, x + 2.2, y1, r=1, obj=False)
    p.ellipse("G", 5, 7, 9, 9, obj=False)
    p.ellipse("G", 13, 6, 17, 8, obj=False)
    p.ellipse("k", 10, 9, 13, 10.6, obj=False)
    dots(p, "K", ((17, 10), (7, 10)))
    dots(p, "g", ((11, 7), (19, 9), (4, 9)))
    return p.pixelate()


@dish("Quiche", "quiche", "quiche lorraine", "spinach quiche", "vegetable quiche", "savory tart",
      "savoury tart", "leek tart", "crustless quiche")
def quiche():
    """Signature: tall fluted pastry wall around a set custard dotted with greens and bacon."""
    p = Pen()
    p.rect("t", 1.5, 9, 22.5, 16, obj="qc")
    p.ellipse("t", 1.5, 11, 22.5, 21, obj="qc")
    p.ellipse("t", 1.5, 4, 22.5, 14, obj="qc")
    p.ellipse("y", 3, 5, 21, 13, obj=False)
    for x in range(3, 22, 2):
        bot = 20 - abs(x - 12) ** 2 * 0.03
        p.line("k", (x + 0.5, 13.5 - (1 if abs(x - 12) > 7 else 0)), (x + 0.5, bot), w=0.8)
    dots(p, "m", ((6, 8), (10, 7), (15, 9), (8, 10), (17, 7), (12, 11), (18, 11)))
    dots(p, "r", ((13, 7), (7, 6), (16, 11), (10, 9)))
    dots(p, "G", ((11, 8), (14, 6), (5, 10)))
    return p.pixelate()


@dish("Ratatouille", "ratatouille", "confit byaldi", "tian", "vegetable tian", "provencal vegetables",
      "baked vegetable tian")
def ratatouille():
    """Signature: rows of overlapping red, green and purple vegetable rounds in a baking dish."""
    p = Pen()
    baking_dish(p, top=10, body="p", band="P", depth=11)
    p.rrect("R", 2, 10.8, 22, 17.5, r=1, obj=False)
    cols = "bmvbmvbm"
    for row, y in enumerate((5.5, 9, 12.5)):
        for i in range(6):
            x = 1.8 + i * 3.4 + (row % 2) * 1.2
            ch = cols[(i + row) % 3]
            p.ellipse(ch, x, y, x + 4, y + 4.4)
            inner = {"b": "r", "m": "l", "v": "c"}[ch]
            p.ellipse(inner, x + 1.4, y + 1.2, x + 3, y + 3, obj=False)
    leaf(p, 17, 3.5, 3.4, 2, ch="l", vein="M", obj=False)
    return p.pixelate()


@dish("Beef Bourguignon", "bourguignon", "beef bourguignon", "boeuf bourguignon", "coq au vin",
      "beef burgundy", "red wine beef stew", "french beef stew", "daube", "carbonnade",
      "dutch oven stew")
def beef_bourguignon():
    """Signature: a red enamel Dutch oven of dark wine stew with carrots, pearl onions, bay leaf."""
    p = Pen()
    p.ellipse("B", 1.5, 8.5, 22.5, 15.5)
    for x, y in ((3, 9.5), (9, 10.5), (14.5, 9.2)):
        p.rrect("K", x, y, x + 5.5, y + 4, r=1)
        p.rect("k", x + 1, y + 0.6, x + 3, y + 1.4, obj=False)
    for x, y in ((8, 9), (18, 11.5), (4.5, 12.5)):
        p.ellipse("p", x, y, x + 3, y + 2)
    p.ellipse("c", 13, 12, 15.5, 14)
    p.ellipse("c", 9.5, 13.5, 12, 15.3)
    p.ellipse("m", 15, 6.5, 20.5, 9.5, obj="bay")
    p.line("M", (15.8, 8), (19.8, 8), w=0.5)
    dots(p, "l", ((13, 10), (7, 11)))
    pot(p, rim="b", body="b", top=13)
    p.rect("B", 2.6, 17.5, 21.4, 18.4, obj=False)
    return p.pixelate()


@dish("Croque Monsieur", "croque monsieur", "croque madame", "croque", "ham and cheese toastie",
      "monte cristo", "toastie", "ham and cheese sandwich")
def croque_monsieur():
    """Signature: a halved toasted sandwich: bubbly browned cheese top, pink ham layer at the cut."""
    p = Pen()
    plate(p, 13, 22, rim="u")
    for i, (x, y) in enumerate(((2, 7), (11, 5.5))):
        g = f"cq{i}"
        p.poly("g", (x, y + 4), (x + 10, y + 4), (x + 10, y + 12), (x, y + 12), obj=g)
        p.rect("c", x, y + 7.2, x + 10, y + 8.3, obj=False)
        p.rect("r", x, y + 8.3, x + 10, y + 9.4, obj=False)
        p.rect("c", x, y + 9.4, x + 10, y + 10.2, obj=False)
        p.rrect("y", x - 0.3, y + 1.5, x + 10.3, y + 6.5, r=1.5, obj=g)
        dots(p, "G", ((x + 2, y + 3), (x + 6, y + 2), (x + 8, y + 4.5), (x + 4, y + 5)))
        p.dot("k", x + 5, y + 3.5)
    return p.pixelate()


@dish("Steak Frites", "steak frites", "steak and fries", "steak and chips", "bistro steak",
      "entrecote", "pan seared steak", "steak au poivre")
def steak_frites():
    """Signature: seared steak with criss-cross grill marks beside a stack of fries."""
    p = Pen()
    plate(p, 12, 22)
    fries(p, 13, 4, 6, h=10, step=1.5)
    p.ellipse("K", 2, 8, 16, 18)
    p.ellipse("k", 3.2, 8.8, 14.8, 16, obj=False)
    for x in (5, 8.5, 12):
        p.line("o", (x - 1.5, 10), (x + 1.5, 15.5), w=0.7)
    p.ellipse("y", 6.5, 9.5, 10, 12)
    dots(p, "l", ((7, 10), (9, 11)))
    p.line("l", (16, 17.5), (19, 18), w=0.8)
    return p.pixelate()


@dish("Moules Frites", "moules frites", "moules mariniere", "mussel", "steamed mussel",
      "mussels in white wine")
def moules_frites():
    """Signature: a steel pot heaped with big open blue-black mussels showing orange meat, fries beside."""
    p = Pen()
    fries(p, 17.5, 1.5, 3, h=8, step=1.6, seed=8)
    for i, (x, y) in enumerate(((2, 9.5), (8.5, 8), (14.5, 9.5), (5, 5.5), (11.5, 4.5))):
        p.ellipse("S", x, y, x + 7.5, y + 4.5)
        p.ellipse("u", x + 0.6, y + 0.4, x + 6.9, y + 2, obj=False)
        p.ellipse("p", x + 1.6, y + 1.4, x + 5.9, y + 3.4, obj=False)
    dots(p, "l", ((9, 12), (15, 9), (4, 9)))
    pot(p, rim="s", body="S", top=13)
    p.rect("s", 2.6, 17.5, 21.4, 18.3, obj=False)
    return p.pixelate()


@dish("Bouillabaisse", "bouillabaisse", "cioppino", "seafood stew", "fish stew", "zarzuela",
      "caldeirada", "seafood soup", "fish soup")
def bouillabaisse():
    """Signature: saffron-orange broth with a shrimp, a mussel, white fish chunk and a rouille toast."""
    p = Pen()
    bowl(p, body="w", band="u", top=13)
    p.ellipse("p", 1.2, 9, 22.8, 16.5)
    p.rrect("w", 2.5, 11.5, 8, 15, r=1)
    mussel(p, 8.5, 12.5)
    shrimp(p, 4, 6.5, bg="p")
    p.poly("t", (13, 9), (20, 5.5), (22.5, 9), (15.5, 12.5), obj="toast")
    p.poly("g", (14, 9), (20, 6.3), (21.5, 8.8), (15.7, 11.6), obj=False)
    p.ellipse("p", 16, 7.3, 19.5, 9.8, obj=False)
    dots(p, "l", ((11, 10), (18, 14), (15, 15), (3, 10)))
    return p.pixelate()


# ============================ CENTRAL / EASTERN ==================================
@dish("Schnitzel", "schnitzel", "wiener schnitzel", "jagerschnitzel", "pork schnitzel",
      "chicken schnitzel", "tonkatsu schnitzel", "milanese", "chicken milanese", "cotoletta",
      "breaded cutlet", "chicken cutlet", "pork cutlet")
def schnitzel():
    """Signature: a huge thin wavy golden cutlet hanging over the plate, lemon slice and parsley."""
    p = Pen()
    plate(p, 13, 22, rim="s")
    p.poly("g", (1, 9), (5, 5.5), (11, 6.5), (16, 4.5), (22.5, 7.5), (23, 13), (19, 17.5),
           (12, 16), (5, 18), (1, 14))
    scatter(p, "G", (3, 7, 21, 16), 12, seed=11)
    scatter(p, "y", (3, 7, 21, 16), 6, seed=12)
    p.ellipse("g", 9, 8, 16, 13.5)
    p.ellipse("y", 10, 8.8, 15, 12.7, obj=False)
    p.line("w", (12.5, 9), (12.5, 12.5), w=0.5)
    p.line("w", (10.5, 10.8), (14.5, 10.8), w=0.5)
    herb(p, 15.5, 11.5)
    return p.pixelate()


@dish("Goulash", "goulash", "gulyas", "gulasch", "hungarian goulash", "paprikash",
      "chicken paprikash", "beef goulash", "porkolt")
def goulash():
    """Signature: a black kettle cauldron hung by a bail handle, red paprika stew, sour cream."""
    p = Pen()
    p.line("S", (3, 11), (6, 3), (12, 1.2), (18, 3), (21, 11), w=1)
    p.ellipse("R", 2, 8.5, 22, 15)
    for x, y in ((4, 9.5), (10, 10.5), (15, 9)):
        p.rrect("B", x, y, x + 4.5, y + 3.4, r=1)
    dots(p, "p", ((9, 10), (14, 12), (19, 12)))
    p.ellipse("w", 12, 10, 16.5, 13)
    p.dot("l", 14, 10)
    p.ellipse("S", 1, 11.5, 23, 22, obj="kettle")
    p.rect("S", 1, 11.5, 23, 14, obj="kettle")
    p.rect("s", 1.6, 12, 22.4, 13, obj=False)
    return p.pixelate()


@dish("Pierogi", "pierogi", "pierogy", "perogy", "perogi", "pyrohy", "varenyky", "vareniki",
      "pelmeni", "potato dumpling", "polish dumpling")
def pierogi():
    """Signature: plump flat half-moon dumplings, golden pan-fried, crimped curved edge, sour cream."""
    p = Pen()
    import math
    plate(p, 11, 21.5, rim="v")
    for i, (x, y) in enumerate(((1, 5), (10.5, 4), (6, 10))):
        g = f"pr{i}"
        p.pie("y", (x, y, x + 12, y + 13), 180, 360, obj=g)
        p.rect("g", x, y + 6.5, x + 12, y + 7.8, obj=g)
        for k in range(6):
            a = math.pi + (k + 0.5) * math.pi / 6
            p.dot("G", x + 5.6 + 5 * math.cos(a), y + 6.4 + 5.5 * math.sin(a))
        p.dot("G", x + 4, y + 4); p.dot("G", x + 7, y + 5)
    p.ellipse("w", 16, 13.5, 22, 18)
    dots(p, "l", ((18, 14), (20, 16)))
    dots(p, "k", ((3, 16), (5, 18), (2, 14)))
    return p.pixelate()


@dish("Borscht", "borscht", "borsch", "borshch", "barszcz", "beet soup", "beetroot soup",
      "beet borscht", "ukrainian borscht")
def borscht():
    """Signature: deep magenta-purple soup with a white sour cream swirl and dill."""
    p = Pen()
    bowl(p, body="c", band="v", top=13)
    p.ellipse("v", 1.2, 9, 22.8, 16.5)
    for x, y in ((3.5, 10.5), (16, 11), (8, 13)):
        p.rect("b", x, y, x + 2.4, y + 1.4, obj=False)
    p.ellipse("w", 8, 9.5, 15.5, 13)
    p.line("c", (9.5, 11.5), (12, 10.6), (14, 11.4), w=0.5)
    for x, y in ((13, 8), (6, 9.5)):
        p.line("m", (x, y + 2), (x + 1.5, y), w=0.6)
        p.line("l", (x + 0.5, y + 1), (x + 2.5, y + 1.2), w=0.6)
    p.rrect("k", 17.5, 4, 23, 9, r=1)
    p.rect("K", 18, 6.8, 22.5, 7.5, obj=False)
    return p.pixelate()


@dish("Swedish Meatballs", "swedish meatball", "kottbullar", "meatballs in gravy",
      "meatballs and gravy", "frikadeller", "meatballs with lingonberry", "ikea meatball")
def swedish_meatballs():
    """Signature: separate meatballs sitting in a pale cream gravy, bright lingonberry dollop, parsley."""
    p = Pen()
    plate(p, 11, 22, rim="u")
    p.ellipse("t", 1.5, 9, 22.5, 20.5)
    p.ellipse("c", 2.5, 9.6, 21.5, 18.5, obj=False)
    for x, y in ((2.5, 9), (9, 7.5), (4.5, 13.5), (11, 12.5)):
        p.ellipse("k", x, y, x + 5.5, y + 5)
        p.ellipse("t", x + 1.2, y + 0.8, x + 2.8, y + 2, obj=False)
    p.ellipse("b", 16.5, 7.5, 22, 12.5)
    dots(p, "r", ((18, 8),))
    dots(p, "B", ((20, 11),))
    dots(p, "m", ((9, 13), (16, 13), (17, 16), (9, 18)))
    return p.pixelate()


@dish("Cheese Fondue", "fondue", "cheese fondue", "swiss fondue", "raclette", "fondue savoyarde")
def fondue():
    """Signature: a caquelon of molten cheese and a long fork lifting a bread cube trailing cheese."""
    p = Pen()
    p.rrect("b", 18, 14, 24, 16.5, r=0.8, obj="pot")
    p.ellipse("y", 2, 9, 20, 15)
    p.poly("b", (1.5, 12), (20.5, 12), (18.5, 21.5), (3.5, 21.5), obj="pot")
    p.rect("B", 2.5, 15.5, 19.5, 16.4, obj=False)
    p.line("s", (21, 1), (11, 8.5), w=0.7)
    p.rrect("g", 8, 5, 13, 9.5, r=0.6)
    p.rect("c", 8.6, 5.5, 12.4, 6.6, obj=False)
    p.rect("y", 9.6, 8.5, 11.2, 12, obj=False)
    p.rrect("t", 3, 8, 6.5, 11, r=0.5)
    return p.pixelate()


@dish("Bratwurst", "bratwurst", "currywurst", "sauerkraut", "brat", "weisswurst",
      "knackwurst", "kielbasa", "sausage and sauerkraut", "choucroute")
def bratwurst():
    """Signature: two grilled sausages with grill marks on a pale sauerkraut heap, mustard squiggle."""
    p = Pen()
    plate(p, 13, 22, rim="m")
    p.ellipse("y", 2, 9, 22, 19)
    for a, b in (((4, 15), (8, 14)), ((12, 16.5), (16, 15.5)), ((15, 11), (19, 12)), ((5, 11), (8, 12))):
        p.line("c", a, b, w=0.6)
    for i, (a, b) in enumerate((((3, 13), (19, 5.5)), ((6, 17), (21.5, 10)))):
        p.line("o", a, b, w=4.6, obj=f"bw{i}")
        p.line("k", a, b, w=3.6)
        for f in (0.25, 0.45, 0.65, 0.85):
            x, y = a[0] + (b[0] - a[0]) * f, a[1] + (b[1] - a[1]) * f
            p.line("K", (x - 0.4, y - 1.2), (x + 0.6, y + 1), w=0.6)
    p.line("g", (8, 15), (10, 13.4), (12, 14.4), (14, 12.6), (16, 13.4), w=0.7)
    return p.pixelate()


# =============================== BRITISH =========================================
@dish("Fish and Chips", "fish and chip", "fish n chip", "fish chip", "beer battered fish",
      "battered fish", "fried fish", "fish fry", "chippy")
def fish_and_chips():
    """Signature: a big battered fish fillet over chips in a newspaper tray, lemon wedge."""
    p = Pen()
    p.poly("c", (1, 11), (23, 11), (21, 21.5), (3, 21.5), obj="tray")
    for y in (14.5, 16.5, 18.5):
        p.line("s", (3.5, y), (11, y), w=0.7)
    fries(p, 12.5, 4, 6, h=9, step=1.6, seed=5)
    p.poly("g", (1.5, 9), (5, 6), (12, 5.5), (17.5, 7.5), (18, 12), (11, 14.5), (4, 14), (1.5, 12), obj="fish")
    dots(p, "y", ((5, 8), (8, 7), (11, 8), (6, 11), (14, 10), (9, 11), (15, 8)))
    dots(p, "G", ((4, 10), (10, 13), (13, 12), (7, 13), (16, 11)))
    lime(p, (15.5, 13, 22.5, 20), rind="g", flesh="y")
    return p.pixelate()


@dish("Shepherd's Pie", "shepherd pie", "shepherds pie", "cottage pie", "hachis parmentier",
      "cumberland pie", "fish pie", "mashed potato pie")
def shepherds_pie():
    """Signature: ridged, browned mash peaks over a cut corner showing the brown mince."""
    p = Pen()
    baking_dish(p, top=10, body="w", band="u", depth=11)
    p.rrect("y", 1.8, 6, 22.2, 15, r=2, obj="mash")
    for y in (7.5, 10, 12.5):
        p.line("g", (3, y), (6, y - 1), (9, y), (12, y - 1), (15, y), (18, y - 1), (21, y), w=0.9)
        p.line("G", (3.5, y + 0.7), (20.5, y + 0.7), w=0.4)
    # spoonful scooped from front right corner reveals filling
    p.poly("K", (14, 13), (22.2, 13), (22.2, 17), (14, 17), obj="mince")
    dots(p, "p", ((16, 15), (19, 14)))
    dots(p, "l", ((18, 16), (21, 15)))
    p.rect("y", 14, 13, 22.2, 13.8, obj=False)
    return p.pixelate()


@dish("Bangers and Mash", "bangers and mash", "banger", "sausage and mash", "sausages and mash",
      "bangers mash", "toad in the hole", "sausage and mashed potato")
def bangers_and_mash():
    """Signature: two plump sausages leaning on a white mash mound, onion gravy, peas."""
    p = Pen()
    plate(p, 13, 22, rim="b")
    p.ellipse("K", 2, 14, 20, 20)
    mound(p, "w", 4, 15, 6, 16)
    p.ellipse("c", 6.5, 7.5, 10, 9.3, obj=False)
    for i, (a, b) in enumerate((((9, 13), (21, 6)), ((10, 16.5), (22, 10.5)))):
        p.line("o", a, b, w=4.6, obj=f"bg{i}")
        p.line("k", a, b, w=3.6)
        p.line("t", (a[0] + 0.8, a[1] - 1), (b[0] - 2, b[1] - 0.6), w=0.6)
    for x, y in ((2.5, 16.5), (4.5, 18), (6.5, 17)):
        p.ellipse("l", x, y, x + 2, y + 1.8)
    return p.pixelate()


@dish("Sunday Roast", "sunday roast", "roast beef", "yorkshire pudding", "roast dinner",
      "prime rib", "standing rib roast", "carvery", "popover")
def sunday_roast():
    """Signature: a tall puffy Yorkshire pudding cup beside pink roast beef slices and gravy."""
    p = Pen()
    plate(p, 12, 22)
    p.ellipse("K", 2, 13.5, 20, 19.5)
    for i, x in enumerate((2, 5.5, 9)):
        y = 9 - i * 0.5
        p.rrect("K", x, y, x + 4.5, y + 9, r=1)
        p.rrect("r", x + 0.8, y + 1, x + 3.7, y + 8, r=0.6, obj=False)
    # yorkshire pudding: crisp ruffled rim, sunken middle, puffy sides
    p.poly("g", (12.5, 8), (22.5, 8), (21, 16), (14, 16), obj="yp")
    p.ellipse("g", 12, 4, 23, 10.5, obj="yp")
    p.ellipse("G", 14, 5.3, 21, 8.8, obj=False)
    p.ellipse("k", 15.5, 6, 19.5, 8, obj=False)
    for x in (13, 15.5, 18, 20.5):
        p.dot("y", x, 4.6 if x in (15.5, 18) else 5.6)
    p.line("G", (14.5, 11), (14.5, 15), w=0.5)
    p.line("G", (18, 11), (18, 15.5), w=0.5)
    for x in (4, 8.5):
        p.ellipse("g", x, 16.5, x + 3.5, 20)
    p.ellipse("m", 15, 17, 19.5, 20)
    return p.pixelate()


# ================================ GREEK ==========================================
@dish("Moussaka", "moussaka", "musaka", "mousaka", "greek eggplant casserole", "eggplant casserole")
def moussaka():
    """Signature: a square slice with three bold layers: thick blistered bechamel, brown meat,
    purple aubergine, herbs on top."""
    p = Pen()
    plate(p, 15, 22.5, rim="v")
    p.poly("g", (3.5, 7), (15.5, 7), (20.5, 3.5), (8.5, 3.5), obj="ms")
    p.rect("y", 3.5, 7, 15.5, 11, obj="ms")
    p.poly("y", (15.5, 7), (20.5, 3.5), (20.5, 7.5), (15.5, 11), obj="ms")
    p.rect("K", 3.5, 11, 15.5, 14, obj="ms")
    p.poly("K", (15.5, 11), (20.5, 7.5), (20.5, 10.5), (15.5, 14), obj="ms")
    p.rect("v", 3.5, 14, 15.5, 16, obj="ms")
    p.poly("v", (15.5, 14), (20.5, 10.5), (20.5, 12.5), (15.5, 16), obj="ms")
    p.rect("K", 3.5, 16, 15.5, 17.2, obj="ms")
    p.poly("K", (15.5, 16), (20.5, 12.5), (20.5, 13.7), (15.5, 17.2), obj="ms")
    p.rect("v", 3.5, 17.2, 15.5, 19, obj="ms")
    p.poly("v", (15.5, 17.2), (20.5, 13.7), (20.5, 15.5), (15.5, 19), obj="ms")
    dots(p, "k", ((7, 5), (11, 6), (14, 4), (17, 5)))
    dots(p, "G", ((9, 4), (16, 4), (6, 6)))
    dots(p, "m", ((10, 4), (13, 5), (18, 4)))
    dots(p, "k", ((6, 12), (10, 12), (13, 13)))
    return p.pixelate()


@dish("Greek Salad", "greek salad", "horiatiki", "village salad", "feta salad", "shirazi salad",
      "cucumber tomato salad")
def greek_salad():
    """Signature: a white feta slab on top of tomato wedges, cucumber, black olives, red onion."""
    p = Pen()
    bowl(p, body="u", band="w", top=13)
    p.ellipse("l", 1.2, 9, 22.8, 16.5)
    for x, y in ((3, 10), (15.5, 11)):
        p.pie("b", (x, y - 2, x + 5.5, y + 4), 0, 180)
    for x, y in ((9, 12), (18, 9.5)):
        p.ellipse("m", x, y, x + 3.6, y + 3)
        p.ellipse("c", x + 0.8, y + 0.6, x + 2.8, y + 2.4, obj=False)
    for x, y in ((5, 13.5), (13.5, 13), (18.5, 13.8)):
        p.ellipse("v", x, y, x + 2.4, y + 2)
    p.line("v", (3, 12.5), (6, 11.5), w=0.5)
    p.poly("w", (6.5, 5.5), (16.5, 5), (17, 10.5), (7, 11))
    p.poly("c", (7, 9.8), (17, 9.5), (17, 10.5), (7, 11), obj=False)
    dots(p, "m", ((9, 7), (13, 6), (15, 8)))
    return p.pixelate()


@dish("Gyro", "gyro", "gyros", "souvlaki", "pita wrap",
      "chicken souvlaki", "pork souvlaki", "gyro wrap")
def gyro():
    """Signature: a tall pita cone in a paper wrap, with meat, tomato, tzatziki and fries poking out."""
    p = Pen()
    for i, (x, t) in enumerate(((9, 1.5), (12, 0.8), (15, 2))):
        p.rect("g", x, t, x + 1.4, t + 6, obj=f"fry{i}")
    p.ellipse("K", 4, 4.5, 20, 10.5)
    p.ellipse("w", 7.5, 5, 13.5, 8.5)
    p.ellipse("b", 4.5, 6.5, 8.5, 9.5)
    p.ellipse("b", 15, 6, 19, 9)
    p.ellipse("l", 12.5, 4.5, 16, 7)
    p.ellipse("t", 3, 7.5, 21, 13, obj="pita")
    p.poly("t", (3.5, 10), (20.5, 10), (14, 22), (10, 22), obj="pita")
    p.ellipse("c", 5, 8.5, 19, 10.5, obj=False)
    p.poly("w", (5, 13.5), (19, 13.5), (14, 22), (10, 22), obj="paper")
    p.line("u", (6.5, 16), (17.5, 16), w=1)
    return p.pixelate()


@dish("Spanakopita", "spanakopita", "tiropita", "spinach pie", "spinach and feta pie",
      "borek", "burek", "phyllo triangle", "filo triangle", "spinach feta triangle")
def spanakopita():
    """Signature: flaky phyllo triangles, one cut to show green spinach filling."""
    p = Pen()
    plate(p, 13, 22, rim="u")
    p.poly("g", (2, 16), (12, 16), (7, 5), obj="t1")
    for y in (9, 12):
        p.line("y", (7 - (y - 5) * 0.45, y), (7 + (y - 5) * 0.45, y), w=0.5)
    # cut triangle: phyllo top, green filling at the cut face
    p.poly("g", (11, 15.5), (22, 15.5), (17, 4.5), obj="t2")
    p.poly("m", (13, 15.5), (21, 15.5), (17, 8), obj=False)
    dots(p, "c", ((16, 12), (18, 14), (15, 14)))
    dots(p, "M", ((17, 11), (19, 13)))
    p.line("y", (12, 15.6), (22, 15.6), w=0.6)
    dots(p, "c", ((6, 7), (9, 11), (17, 6)))
    return p.pixelate()
