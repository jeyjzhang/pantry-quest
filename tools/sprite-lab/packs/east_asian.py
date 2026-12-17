"""East Asian pack: Japanese, Chinese, Taiwanese and Korean savoury dishes.

Each dish names its ONE signature detail in its docstring.
"""
from kit import *


# --- local helpers -------------------------------------------------------------------
def rect_plate(p, y0=12, y1=20, rim="u", inner="w"):
    """Rectangular plate seen at an angle."""
    p.rrect(rim, 0.6, y0, 23.4, y1, r=1.5, obj="plate")
    p.rrect(inner, 1.6, y0 + 0.7, 22.4, y1 - 1.6, r=1, obj=False)


def spoon(p, x=10, y=13):
    """Chinese ceramic soup spoon resting in a bowl, handle up to the right."""
    p.line("w", (x + 7, y + 2), (x + 12.5, y - 2.5), w=1.4)
    p.ellipse("w", x, y, x + 9, y + 5, obj="spoon")
    p.ellipse("c", x + 1.2, y + 0.8, x + 7.8, y + 3.6, obj=False)


def scallion(p, pts, ch="l"):
    dots(p, ch, pts)


# --- Japanese ------------------------------------------------------------------------
@dish("Nigiri Sushi", "nigiri", "nigiri sushi", "sushi", "salmon nigiri", "tuna nigiri", "sake nigiri",
      "maguro", "tamago nigiri", "sushi rice")
def nigiri():
    """Signature: fish slabs draped over white rice pillows on a wooden geta."""
    p = Pen()
    board(p, 13, 20, ch="t", grain="k")
    for i, (x, fish, line) in enumerate(((1.5, "r", "w"), (8.6, "b", "r"), (15.7, "y", None))):
        p.rrect("w", x + 0.5, 10, x + 6.5, 16, r=1.5, obj=f"rice{i}")
        p.rrect(fish, x, 6.5, x + 7, 11.5, r=1.5, obj=f"fish{i}")
        if line:
            for k in range(3):
                p.line(line, (x + 1.2 + k * 2, 10.8), (x + 2.6 + k * 2, 7.2), w=0.6)
        else:
            p.rect("M", x + 2.6, 6.5, x + 4.4, 15.5, obj=f"nori{i}")
    return p.pixelate()


@dish("California Roll", "california roll", "maki", "maki roll", "makizushi", "sushi roll", "uramaki",
      "spicy tuna roll", "cucumber roll", "dragon roll", "rainbow roll", "hand roll")
def maki_roll():
    """Signature: cut roll pieces showing the rice ring, nori ring and pink/green centre."""
    p = Pen()
    rect_plate(p, 13, 21, rim="S", inner="s")
    for i, x in enumerate((1.5, 8.7, 15.9)):
        g = f"m{i}"
        p.rect("w", x, 10, x + 6.6, 16.5, obj=g)
        p.ellipse("w", x, 13.5, x + 6.6, 18, obj=g)
        p.ellipse("w", x, 7, x + 6.6, 13, obj=g)
        dots(p, "p", ((x + 1, 15), (x + 4, 16), (x + 2.5, 17), (x + 5, 14.5)))
        p.ellipse("M", x + 1, 7.8, x + 5.6, 12.2, obj=False)
        p.pie("r", (x + 1.7, 8.5, x + 4.9, 11.5), 180, 360, obj=False)
        p.pie("l", (x + 1.7, 8.5, x + 4.9, 11.5), 0, 180, obj=False)
    return p.pixelate()


@dish("Sashimi", "sashimi", "salmon sashimi", "tuna sashimi", "sashimi platter", "hamachi", "crudo")
def sashimi():
    """Signature: fanned raw salmon and tuna slices (alternating) with a shiso leaf, no rice."""
    p = Pen()
    rect_plate(p, 12, 21, rim="S", inner="K")
    p.ellipse("m", 12, 4.5, 21, 11.5)
    p.line("M", (13.5, 10), (19.5, 6), w=0.6)
    for i in range(5):
        x = 1.5 + i * 3.4
        y = 8.5 - i * 0.3
        ch = "r" if i % 2 == 0 else "b"
        p.rrect(ch, x, y, x + 4.6, y + 8.5, r=1.2)
        line = "w" if ch == "r" else "r"
        p.line(line, (x + 1, y + 7), (x + 3.4, y + 4.5), w=0.5)
        p.line(line, (x + 1, y + 4), (x + 3, y + 1.8), w=0.5)
    p.ellipse("l", 18.5, 13.5, 22.5, 17.5)
    return p.pixelate()


@dish("Onigiri", "onigiri", "omusubi", "rice ball", "japanese rice ball", "jumeokbap", "spam musubi")
def onigiri():
    """Signature: white rice triangle with a black nori band."""
    p = Pen()
    plate(p, 15, 22, rim="m", inner="l")
    p.poly("w", (12, 2.5), (13.5, 3.2), (21.5, 16), (21, 18.5), (3, 18.5), (2.5, 16), (10.5, 3.2), obj="rice")
    dots(p, "c", ((10, 7), (14, 9), (8, 12), (16, 13), (12, 5)))
    p.rect("S", 8, 12.5, 16, 18.5, obj="nori")
    p.rect("s", 9, 13.5, 10, 17.5, obj=False)
    return p.pixelate()


@dish("Tempura", "tempura", "shrimp tempura", "prawn tempura", "ebi tempura", "ebi fry", "vegetable tempura",
      "tempura shrimp")
def tempura():
    """Signature: golden battered shrimp with red tails sticking up from a basket."""
    p = Pen()
    for i, (x0, y0, x1, y1) in enumerate(((5, 17, 3.5, 5.5), (11, 17, 11.5, 4), (17, 17, 19.5, 5.5))):
        p.poly("R", (x1 - 2, y1 - 3), (x1 + 2, y1 - 3), (x1 + 0.8, y1 + 1), (x1 - 0.8, y1 + 1), obj=f"tail{i}")
        p.line("b", (x1, y1 - 2.6), (x1, y1), w=0.6)
        p.line("g", (x0, y0), (x1, y1 + 1), w=4.2, obj=f"sh{i}")
        dots(p, "y", ((x0 + (x1 - x0) * 0.3 - 1, y0 - 4), (x0 + (x1 - x0) * 0.6, y0 - 8)))
        dots(p, "G", ((x0 + (x1 - x0) * 0.45 + 0.5, y0 - 6),))
    p.rect("c", 2.5, 12, 21.5, 14, obj="paper")
    basket(p, 13.5)
    return p.pixelate()


@dish("Teriyaki Salmon", "teriyaki", "teriyaki salmon", "teriyaki chicken", "salmon teriyaki",
      "chicken teriyaki", "glazed salmon")
def teriyaki():
    """Signature: flat salmon fillet with an orange-brown glossy glaze, glaze pool and sesame."""
    p = Pen()
    rect_plate(p, 11, 21, rim="S", inner="c")
    p.ellipse("K", 2, 12.5, 22, 19.5, obj=False)
    p.rrect("r", 3, 10, 20.5, 16.5, r=2, obj="fish")
    p.rrect("p", 3, 7, 20.5, 13.5, r=2, obj="fish")
    for x in (6, 10, 14):
        p.line("P", (x, 12.8), (x + 3, 7.8), w=0.9)
    p.line("y", (5, 9.5), (7.5, 8.2), w=0.7)
    p.line("y", (12, 9.2), (13.5, 8.4), w=0.6)
    for x in (6, 10, 14, 18):
        p.line("w", (x, 15.8), (x + 1.5, 14.2), w=0.5)
    dots(p, "w", ((9, 9), (16, 10), (18, 8)))
    dots(p, "l", ((12, 11), (17, 12), (8, 11)))
    return p.pixelate()


@dish("Yakitori", "yakitori", "negima", "chicken skewer", "tsukune", "kushiyaki", "teriyaki skewer")
def yakitori():
    """Signature: bamboo skewers alternating glazed chicken and green leek."""
    p = Pen()
    rect_plate(p, 12, 21, rim="S", inner="c")
    for i, y in enumerate((7, 13)):
        p.line("t", (0.8, y + 1.5), (23, y - 1.5), w=0.9)
        for k, ch in enumerate(("k", "l", "k", "l")):
            cx = 7 + k * 4.2
            cy = y + 1.5 - (cx - 0.8) * 3 / 22.2
            p.rrect(ch, cx - 2, cy - 2.2, cx + 2, cy + 2.2, r=1)
            if ch == "k":
                p.dot("g", int(cx - 1), int(cy - 1.5))
            else:
                p.line("m", (cx - 1.5, cy + 1), (cx + 1.5, cy + 1), w=0.5)
    return p.pixelate()


@dish("Okonomiyaki", "okonomiyaki", "okonomi yaki", "japanese pancake", "cabbage pancake", "monjayaki")
def okonomiyaki():
    """Signature: thick pancake with dark sauce and a white mayo zigzag."""
    p = Pen()
    plate(p, 13, 22, rim="u", inner="w")
    p.ellipse("t", 2, 7, 22, 19.5)
    p.ellipse("K", 3, 7, 21, 16.5, obj=False)
    p.line("w", (5, 9.5), (8, 14), (11, 8.5), (14, 14), (17, 8.5), (19.5, 12.5), w=0.8)
    dots(p, "l", ((7, 10), (13, 11), (16, 14), (9, 15), (18, 10)))
    dots(p, "r", ((10, 12), (15, 10), (6, 13)))
    p.rect("k", 3, 17, 21, 17.6, obj=False)
    return p.pixelate()


@dish("Takoyaki", "takoyaki", "tako yaki", "octopus ball", "octopus balls")
def takoyaki():
    """Signature: round golden balls in a paper boat, dark sauce, a mayo zigzag and a toothpick."""
    p = Pen()
    p.line("t", (17.5, 1), (15, 8), w=0.8)
    balls = ((1, 5), (8.5, 4.5), (16, 5), (4.5, 9.5), (12.5, 9.5))
    for i, (x, y) in enumerate(balls):
        p.ellipse("g", x, y, x + 7, y + 7, obj=f"b{i}")
        p.pie("K", (x + 0.3, y + 0.3, x + 6.7, y + 6.7), 170, 370, obj=False)
        p.dot("y", int(x + 1.5), int(y + 4.5))
    p.line("w", (2, 8), (5, 6), (8, 8.5), (11, 6), (14, 8.5), (17, 6), (21, 8), w=0.6)
    p.line("w", (5.5, 12), (9, 10.5), (12.5, 12.5), (16, 10.5), (19, 12), w=0.6)
    dots(p, "l", ((4, 9), (12, 9), (19, 9), (8, 13), (16, 13)))
    dots(p, "r", ((7, 7), (14, 7), (10, 12)))
    p.poly("t", (0.8, 14), (23.2, 14), (20, 21), (4, 21), obj="boat")
    p.rect("k", 2, 15.5, 22, 16.2, obj=False)
    return p.pixelate()


@dish("Miso Soup", "miso soup", "misoshiru", "miso shiru", "tofu miso", "wakame soup", "miso broth")
def miso_soup():
    """Signature: red lacquer bowl of cloudy broth with tofu cubes and wakame."""
    p = Pen()
    deep_bowl(p, body="B", band="b", top=11)
    p.ellipse("t", 2, 7.5, 22, 14.5)
    for x, y in ((4.5, 9), (10.5, 8.2), (14, 10.5)):
        p.rect("w", x, y, x + 3, y + 3)
    p.line("M", (8, 12.5), (10, 11), (12, 12.5), w=1.2)
    p.line("M", (17, 9), (19.5, 8.5), w=1.2)
    dots(p, "l", ((9, 9), (18, 11), (6, 13), (19, 12)))
    return p.pixelate()


@dish("Gyudon", "gyudon", "gyu don", "beef bowl", "donburi", "beef rice bowl", "sukiyaki bowl",
      "japanese beef bowl")
def gyudon():
    """Signature: ribbons of simmered beef and onion over rice, a raw yolk and red pickled ginger strips."""
    p = Pen()
    bowl(p, body="u", band="w", top=13)
    p.ellipse("w", 1.2, 9.5, 22.8, 16.5)
    for i, (a, b, c) in enumerate((((3, 12.5), (6, 10), (9.5, 12.5)), ((8, 13.5), (12, 11.5), (16, 14)),
                                   ((13, 10.5), (16.5, 8.5), (20.5, 11.5)), ((15, 14.5), (18, 12.5), (21, 14)))):
        p.line("k", a, b, c, w=2.4, obj=f"bf{i}")
    for a, b in (((4.5, 14), (8, 14.8)), ((11, 10), (13.5, 9.5))):
        p.line("c", a, b, w=1)
    for x in (17.5, 19, 20.5):
        p.line("b", (x, 6.5), (x - 1, 10), w=0.9)
    p.ellipse("g", 6.5, 7.5, 11, 11)
    p.dot("y", 8, 8)
    dots(p, "l", ((3, 10), (12, 15), (14, 12)))
    return p.pixelate()


@dish("Oyakodon", "oyakodon", "oyako don", "chicken and egg bowl", "katsudon", "katsu don", "tamago don")
def oyakodon():
    """Signature: soft yellow egg with chicken pieces, mitsuba leaves, and the donburi lid behind."""
    p = Pen()
    bowl(p, body="b", band="B", top=13)
    p.ellipse("y", 1.2, 9.5, 22.8, 16.5)
    p.ellipse("w", 3, 11, 8, 14, obj=False)
    p.ellipse("w", 14, 13, 19, 15.5, obj=False)
    for box in ((7, 10, 11.5, 13.5), (13, 9.5, 17.5, 12.5), (3.5, 13, 7.5, 15.5), (16.5, 12.5, 20.5, 15)):
        p.rrect("t", *box, r=1)
        p.dot("k", int(box[0] + 1), int(box[3] - 1))
    p.ellipse("l", 10, 12.5, 13, 15); p.ellipse("m", 11.5, 11.5, 14, 13.5)
    return p.pixelate()


@dish("Zaru Soba", "soba", "zaru soba", "cold soba", "soba noodle", "buckwheat noodle", "mori soba")
def zaru_soba():
    """Signature: a nest of brown noodle strands with nori on a slatted bamboo tray, plus a dipping cup."""
    p = Pen()
    p.rrect("g", 0.6, 12, 19.5, 20.5, r=1, obj="tray")
    for y in (14, 16, 18):
        p.line("G", (1.5, y), (18.5, y), w=0.6)
    mound(p, "K", 2, 17, 5, 16)
    for y in (7.3, 9.1, 10.9, 12.7, 14.5):
        p.line("t", (3, y + 0.8), (6, y), (9.5, y + 0.8), (13, y), (16, y + 0.6), w=0.9)
    for a, b in (((6, 5.5), (8, 7.8)), ((9.5, 5), (10, 7.8)), ((13, 5.5), (12, 8))):
        p.line("o", a, b, w=0.9)
    p.rrect("u", 15.5, 12, 23, 20.5, r=1, obj="cup")
    p.ellipse("K", 16.2, 11.4, 22.3, 14, obj=False)
    p.rect("w", 16, 16, 22.5, 16.8, obj=False)
    p.ellipse("l", 18, 7.5, 21, 10)
    return p.pixelate()


@dish("Yakisoba", "yakisoba", "yaki soba", "yakiudon", "yaki udon", "japanese stir fried noodle")
def yakisoba():
    """Signature: thick saucy noodle strands on an iron pan with red pickled ginger strips and cabbage."""
    p = Pen()
    skillet(p, top=10, body="S", inner="s")
    p.ellipse("K", 2.5, 9, 17.5, 17.5)
    for y in (10.5, 12.3, 14.1, 15.9):
        p.line("t", (3.5, y + 0.7), (7, y), (10.5, y + 0.7), (14, y), (16.5, y + 0.6), w=0.9)
    p.ellipse("l", 3, 9.5, 7.5, 12.5); p.ellipse("l", 12.5, 13.5, 17, 16.5)
    for x in (9, 10.5, 12):
        p.line("b", (x + 0.8, 7.5), (x, 11), w=0.9)
    dots(p, "M", ((6, 15), (9, 13), (14, 11), (11, 16), (4, 13)))
    return p.pixelate()


@dish("Tamagoyaki", "tamagoyaki", "tamago yaki", "japanese omelette", "japanese omelet", "rolled omelette",
      "rolled omelet", "dashimaki", "gyeran mari")
def tamagoyaki():
    """Signature: rolled omelette slices showing their yellow layers."""
    p = Pen()
    board(p, 12, 20, ch="k", grain="K")
    for i, x in enumerate((1.5, 7.2, 12.9)):
        g = f"t{i}"
        p.rrect("y", x, 6.5, x + 5.6, 16, r=1.2, obj=g)
        for y in (8.5, 10.7, 12.9):
            p.line("g", (x + 0.8, y), (x + 4.8, y), w=0.5)
        p.line("g", (x + 4.4, 8.5), (x + 4.4, 12.9), w=0.5)
    p.ellipse("w", 18.5, 11, 23, 15.5)
    p.dot("R", 20, 12)
    return p.pixelate()


@dish("Unagi Don", "unagi", "unagi don", "unadon", "unaju", "eel rice", "grilled eel", "kabayaki", "unagi bowl")
def unagi_don():
    """Signature: glossy red-brown eel fillets with dark grill bars over rice in a lacquer box."""
    p = Pen()
    p.rrect("S", 0.8, 11, 23.2, 21.5, r=1, obj="box")
    p.rect("b", 1.5, 11.6, 22.5, 12.8, obj=False)
    p.rect("s", 2.5, 15, 3.5, 19, obj=False)
    p.rrect("w", 1.5, 7.5, 22.5, 12.2, r=1)
    for i, y in enumerate((5, 8)):
        x = 2.5 + i * 1
        p.rrect("P", x, y, x + 18.5, y + 4, r=1.5)
        for k in range(5):
            p.line("K", (x + 2.5 + k * 3.5, y + 0.5), (x + 1.5 + k * 3.5, y + 3.5), w=0.7)
        p.line("p", (x + 1.5, y + 0.9), (x + 3.5, y + 0.9), w=0.5)
        p.line("p", (x + 9, y + 0.9), (x + 10.5, y + 0.9), w=0.5)
    dots(p, "l", ((6, 6), (16, 9), (11, 11)))
    return p.pixelate()


# --- Chinese -------------------------------------------------------------------------
@dish("Kung Pao Chicken", "kung pao", "kung po", "gong bao", "gongbao", "kung pao chicken", "kung pao shrimp",
      "kung pao tofu")
def kung_pao():
    """Signature: bright dried red chili pods and peanuts among pale chicken cubes."""
    p = Pen()
    plate(p, 13, 22)
    p.ellipse("K", 2.5, 7, 21.5, 18.5, obj=False)
    for x, y in ((3.5, 9.5), (10.5, 7.5), (15, 11.5), (7, 13)):
        p.rrect("t", x, y, x + 4.5, y + 4, r=0.8)
        p.dot("c", int(x + 1), int(y + 1))
    for x, y in ((9, 11), (16, 8), (3.5, 14.5), (13, 15.5)):
        p.line("b", (x, y), (x + 4, y + 0.5), (x + 5, y - 0.6), w=1.8)
        p.dot("l", int(x), int(y) - 1)
    for x, y in ((13, 11), (19, 15), (6, 8)):
        p.ellipse("c", x, y, x + 2.4, y + 1.8)
    dots(p, "l", ((10, 16), (19, 11)))
    return p.pixelate()


@dish("Chow Mein", "chow mein", "chowmein", "lo mein", "lomein", "chinese takeout noodle", "hakka noodle",
      "yaka mein")
def chow_mein():
    """Signature: white takeout box with open flaps, noodles heaped out and chopsticks."""
    p = Pen()
    p.line("s", (5, 9), (12, 1.5), (19, 9), w=0.6)
    p.poly("c", (3, 11), (0.8, 6.5), (7, 8), obj="flapL")
    p.poly("c", (21, 11), (23.2, 6.5), (17, 8), obj="flapR")
    p.ellipse("g", 4, 4, 20, 12.5)
    for y in (6, 8, 10):
        p.line("G", (5.5, y + 0.6), (8.5, y), (11.5, y + 0.8), (14.5, y), (18, y + 0.5), w=0.6)
    dots(p, "l", ((8, 7), (15, 9), (11, 5)))
    dots(p, "p", ((13, 7), (7, 10)))
    p.line("k", (14, 0.8), (12, 9), w=0.9)
    p.line("k", (16.5, 0.8), (13.8, 9.2), w=0.9)
    p.poly("w", (3, 11), (21, 11), (18, 22), (6, 22), obj="box")
    p.poly("c", (3, 11), (21, 11), (19, 13.5), (5, 13.5), obj="flapF")
    p.rect("b", 4.5, 16, 19.5, 17.5, obj=False)
    return p.pixelate()


@dish("Peking Duck", "peking duck", "beijing duck", "roast duck", "cantonese roast duck", "siu ngaap",
      "crispy duck", "duck pancake")
def peking_duck():
    """Signature: carved slices of crisp mahogany skin over pale meat, thin pancakes and scallion."""
    p = Pen()
    plate(p, 12, 22, rim="u", inner="w")
    for i, y in enumerate((9, 7.5, 6)):
        p.ellipse("c", 1, y, 11, y + 4, obj=f"pc{i}")
    p.ellipse("w", 2.5, 6.5, 9.5, 8.8, obj=False)
    for a, b in (((13, 7), (21.5, 3.5)), ((13.5, 9), (22.5, 6))):
        p.line("l", a, b, w=1.2)
        p.dot("w", int(b[0]) - 1, int(b[1]))
    for i in range(4):
        x = 2.5 + i * 4.4
        y = 11 - abs(i - 1.5) * 0.6
        p.rrect("c", x, y, x + 5.2, y + 7, r=1)
        p.rect("P", x + 0.2, y + 0.2, x + 5, y + 3, obj=False)
        p.rect("r", x + 0.2, y + 4, x + 5, y + 6.8, obj=False)
        p.line("p", (x + 1, y + 0.8), (x + 3, y + 0.8), w=0.5)
    p.ellipse("K", 18.5, 16, 23, 20)
    return p.pixelate()


@dish("Spring Rolls", "spring roll", "egg roll", "chun juan", "chinese spring roll", "vegetable spring roll")
def spring_rolls():
    """Signature: crisp golden cylinders with a cut end, plus sweet chili dip."""
    p = Pen()
    plate(p, 13, 22, rim="u", inner="w")
    p.ellipse("l", 2, 10, 13, 16)
    p.ellipse("R", 16, 14.5, 22.5, 19.5)
    dots(p, "b", ((18, 16), (20, 17)))
    for i, (a, b) in enumerate((((4, 15), (18, 11)), ((3, 10.5), (16, 6)), ((10, 16.5), (21, 9)))):
        p.line("g", a, b, w=4, obj=f"r{i}")
        mx, my = (a[0] + b[0]) / 2, (a[1] + b[1]) / 2
        dots(p, "y", ((mx - 2, my), (mx + 2, my - 1)))
        dots(p, "G", ((mx, my + 1),))
    p.ellipse("c", 19.5, 7, 23.3, 11)
    p.ellipse("l", 20.3, 7.8, 22.5, 10.2, obj=False)
    return p.pixelate()


@dish("Scallion Pancake", "scallion pancake", "green onion pancake", "cong you bing", "congyoubing",
      "chinese pancake", "flaky pancake", "scallion oil pancake")
def scallion_pancake():
    """Signature: flaky golden round with a visible coil and green flecks, cut wedge pulled out."""
    p = Pen()
    board(p, 13, 21, ch="k", grain="K")
    p.ellipse("g", 1.5, 6, 18.5, 18)
    p.line("G", (10, 12), (12, 11), (12.5, 13), (10, 14.5), (7.5, 12.5), (9, 9), (13.5, 8.5),
           (16, 12), (13.5, 16), (8, 16.2), (4.5, 12.5), w=0.6)
    dots(p, "m", ((6, 9), (15, 10), (5, 14), (12, 17), (16, 15), (11, 7), (8, 11), (14, 13)))
    p.poly("g", (16.5, 9), (23.2, 11.5), (23.2, 17.5), obj="wedge")
    p.line("y", (17.5, 10), (22.5, 12), w=0.5)
    dots(p, "m", ((20, 13), (22, 15)))
    return p.pixelate()


@dish("Hot and Sour Soup", "hot and sour soup", "hot sour soup", "suan la tang", "suanla tang",
      "hot and sour")
def hot_sour_soup():
    """Signature: dark brown speckled broth with tofu strips and a white soup spoon."""
    p = Pen()
    bowl(p, body="w", band="b", top=13)
    p.ellipse("k", 1.2, 9.5, 22.8, 16.5)
    for a, b in (((3.5, 12), (6.5, 11)), ((7, 14.5), (10, 14)), ((14, 10.5), (16.5, 11.5))):
        p.line("w", a, b, w=0.9)
    for a, b in (((4, 14.5), (6, 15)), ((11, 10.5), (13, 11))):
        p.line("y", a, b, w=0.8)
    dots(p, "o", ((9, 11), (12, 13), (5, 13), (17, 14)))
    dots(p, "R", ((8, 12), (15, 13)))
    spoon(p, 11, 10)
    p.dot("l", 2, 12)
    return p.pixelate()


@dish("Egg Drop Soup", "egg drop soup", "egg drop", "egg flower soup", "dan hua tang", "egg ribbon soup",
      "corn egg drop soup")
def egg_drop_soup():
    """Signature: golden broth with white egg ribbons swirling, in a blue bowl with a spoon."""
    p = Pen()
    bowl(p, body="u", band="w", top=13)
    p.ellipse("g", 1.2, 9.5, 22.8, 16.5)
    p.line("y", (3, 13), (5.5, 11), (9, 12.5), (7, 14.5), w=1)
    p.line("w", (4, 12.5), (6, 11.5), w=0.7)
    p.line("y", (12, 14), (15, 15), (19, 13.5), w=1)
    p.line("w", (14, 14.6), (17, 14.6), w=0.7)
    dots(p, "l", ((9, 11), (4, 15), (19, 12), (11, 15)))
    spoon(p, 10, 9.5)
    return p.pixelate()


@dish("Beef and Broccoli", "beef and broccoli", "beef broccoli", "broccoli beef", "beef with broccoli",
      "chinese broccoli", "gai lan", "oyster sauce beef")
def beef_broccoli():
    """Signature: chunky green broccoli florets next to glossy dark beef slices."""
    p = Pen()
    plate(p, 13, 22)
    p.ellipse("k", 2.5, 9.5, 21.5, 18.5)
    for box in ((4, 11, 10.5, 15), (10, 13, 16.5, 17), (13.5, 10, 20, 14)):
        p.ellipse("K", *box)
        p.line("k", (box[0] + 1.5, box[1] + 1.2), (box[0] + 4, box[1] + 1.2), w=0.6)
    for i, (x, y) in enumerate(((2.5, 5.5), (9, 4), (15, 6))):
        g = f"br{i}"
        p.rect("l", x + 2.3, y + 4, x + 4.3, y + 7.5, obj=g)
        p.ellipse("m", x, y, x + 4, y + 4, obj=g)
        p.ellipse("m", x + 2.6, y - 0.5, x + 6.6, y + 3.5, obj=g)
        p.ellipse("m", x + 1, y + 2, x + 5.6, y + 5.4, obj=g)
        dots(p, "l", ((x + 1, y + 1), (x + 4, y + 0.5), (x + 3, y + 3)))
    dots(p, "w", ((8, 16), (17, 15), (5, 15)))
    return p.pixelate()


@dish("Steamed Whole Fish", "steamed fish", "steamed whole fish", "whole fish", "steamed sea bass",
      "steamed cod", "qing zheng yu", "cantonese steamed fish", "whole sea bass", "steamed tilapia")
def steamed_fish():
    """Signature: whole slim fish silhouette (forked tail, fin, pointed head) on a long plate in soy."""
    p = Pen()
    p.ellipse("u", 0.5, 10, 23.5, 21.5, obj="plate")
    p.ellipse("w", 1.6, 10.7, 22.4, 20.3, obj=False)
    p.ellipse("K", 2.5, 13, 21.5, 20, obj=False)
    p.poly("s", (9, 9), (12, 5.5), (15, 9), obj="fish")
    p.poly("s", (6, 13), (0.8, 7.5), (3, 13), (0.8, 18.5), obj="fish")
    p.ellipse("s", 4, 8, 21, 17.5, obj="fish")
    p.poly("s", (17, 8.8), (23.3, 12.8), (17, 16.8), obj="fish")
    p.line("c", (6, 15.5), (19.5, 15.5), w=1)
    p.line("S", (17.5, 9.5), (16.8, 15.5), w=0.6)
    p.dot("o", 20, 11)
    for a, b in (((6.5, 10.5), (14, 13)), ((8, 13), (14.5, 9.5))):
        p.line("l", a, b, w=0.9)
    p.line("y", (10.5, 9.5), (11.5, 13.5), w=0.8)
    dots(p, "b", ((7, 12), (13, 11)))
    return p.pixelate()


@dish("Zongzi", "zongzi", "zong zi", "joong", "bak chang", "bakcang", "sticky rice dumpling",
      "rice dumpling", "lotus leaf rice", "lo mai gai")
def zongzi():
    """Signature: green leaf pyramids tied with string."""
    p = Pen()
    plate(p, 14.5, 22, rim="t", inner="c")
    for i, (x, y, s) in enumerate(((1, 6, 12), (11, 4, 12.5))):
        g = f"z{i}"
        p.poly("m", (x + s * 0.5, y), (x + s, y + s * 0.95), (x, y + s * 0.95), obj=g)
        p.line("M", (x + s * 0.5, y + 0.8), (x + s * 0.5, y + s * 0.9), w=0.6)
        p.line("l", (x + s * 0.3, y + s * 0.5), (x + s * 0.45, y + s * 0.85), w=0.6)
        p.line("c", (x + s * 0.15, y + s * 0.62), (x + s * 0.85, y + s * 0.62), w=0.8)
        p.line("c", (x + s * 0.32, y + s * 0.3), (x + s * 0.68, y + s * 0.3), w=0.8)
    return p.pixelate()


@dish("Red Braised Pork Belly", "hong shao rou", "hongshaorou", "red braised pork", "red braised pork belly",
      "dongpo", "dongpo pork", "braised pork belly", "chinese braised pork belly", "kakuni", "buta kakuni")
def hong_shao_rou():
    """Signature: glossy cubes showing stripes of skin, fat and lean."""
    p = Pen()
    plate(p, 13.5, 22, rim="u", inner="w")
    p.ellipse("B", 2.5, 11, 21.5, 19.5, obj=False)
    for x in (2.5, 18.5):
        p.ellipse("m", x, 13.5, x + 4.5, 18)
        p.ellipse("l", x + 1, 14, x + 3.5, 16)
    cubes = ((5, 4.5), (12, 4.5), (8.5, 9.5), (15.5, 9.5))
    for x, y in cubes:
        p.rrect("R", x, y, x + 6, y + 6.5, r=0.8)
        p.rect("B", x + 0.3, y + 0.2, x + 5.7, y + 1.4, obj=False)
        p.rect("c", x + 0.3, y + 1.4, x + 5.7, y + 2.6, obj=False)
        p.rect("c", x + 0.3, y + 4, x + 5.7, y + 5, obj=False)
        p.dot("r", int(x + 1), int(y))
    return p.pixelate()


@dish("Cumin Lamb Skewers", "cumin lamb", "chuanr", "chuan r", "yang rou chuan",
      "yangrou chuan", "xinjiang lamb", "cumin lamb skewer", "chinese lamb skewer")
def cumin_lamb():
    """Signature: metal skewers of lamb chunks heavily dusted with red chili and cumin."""
    p = Pen()
    p.rrect("t", 0.6, 13, 23.4, 20.5, r=1, obj="paper")
    p.rect("k", 1.5, 18, 22.5, 18.7, obj=False)
    for i, x in enumerate((1, 8, 15)):
        p.line("s", (x, 19.5), (x + 8, 0.8), w=0.8)
        for k in range(3):
            f = 0.3 + k * 0.23
            cx, cy = x + 8 * f, 19.5 - 18.7 * f
            p.rrect("k", cx - 2.2, cy - 2, cx + 2.2, cy + 2, r=1)
            dots(p, "R", ((cx - 1.5, cy - 1.5), (cx + 0.5, cy - 0.5), (cx - 1, cy + 0.5)))
            dots(p, "y", ((cx + 0.5, cy - 1.5),))
    return p.pixelate()


@dish("Tomato Egg Stir Fry", "tomato egg", "tomato and egg", "tomato egg stir fry", "egg and tomato",
      "tomato scrambled egg", "fan qie chao dan", "xi hong shi chao ji dan", "tomato eggs")
def tomato_egg():
    """Signature: bright red tomato wedges tossed with fluffy yellow egg."""
    p = Pen()
    plate(p, 13, 22, rim="u", inner="w")
    p.ellipse("R", 2.5, 8, 21.5, 18.5, obj=False)
    for box in ((3, 9, 10, 14), (11, 7.5, 18.5, 12.5), (8, 12.5, 15, 17), (15, 12, 21, 16)):
        p.ellipse("y", *box)
        p.dot("g", int(box[0] + 2), int(box[3] - 1.5))
    for x, y in ((8.5, 8), (16.5, 10.5), (3.5, 13), (13.5, 11)):
        p.pie("b", (x, y, x + 5, y + 6), 180, 360)
        p.dot("r", int(x + 2), int(y + 1))
    dots(p, "l", ((12, 16), (6, 11), (19, 13), (15, 8)))
    return p.pixelate()


# --- Taiwanese -----------------------------------------------------------------------
@dish("Taiwanese Beef Noodle Soup", "taiwanese beef noodle", "niu rou mian", "niurou mian", "niu rou mien",
      "braised beef noodle", "red braised beef noodle", "beef shank noodle", "lanzhou beef noodle", "beef noodle soup")
def beef_noodle_soup():
    """Signature: big braised beef chunks and bok choy in red-brown broth, big red-banded bowl."""
    p = Pen()
    bowl(p, body="w", band="R", top=13)
    p.ellipse("R", 1.2, 9.5, 22.8, 16.5)
    for off in (0, 1.6):
        p.line("c", (3, 13.5 + off), (8, 12.5 + off), (13, 13.8 + off), (20, 12.8 + off), w=0.9)
    for box in ((3, 8.5, 9.5, 13), (9, 10.5, 15, 14.5)):
        p.rrect("K", *box, r=1.5)
        p.line("k", (box[0] + 1.5, box[1] + 1.2), (box[0] + 4.5, box[1] + 1.2), w=0.6)
    p.ellipse("m", 14, 6, 19, 12)
    p.ellipse("l", 17.5, 7.5, 21.5, 13)
    p.line("c", (16.5, 9), (19.5, 12.5), w=0.8)
    dots(p, "m", ((10, 10), (20, 14), (4, 14)))
    return p.pixelate()


@dish("Lu Rou Fan", "lu rou fan", "lurou fan", "lu rou", "lo bak png", "minced pork rice",
      "braised pork rice", "taiwanese braised pork", "loh bak")
def lu_rou_fan():
    """Signature: glossy dark minced pork on rice with a brown braised egg and yellow pickles."""
    p = Pen()
    bowl(p, body="c", band="u", top=14)
    p.ellipse("w", 1.2, 10.5, 22.8, 17.5)
    p.ellipse("K", 2.5, 9.5, 18, 16)
    dots(p, "k", ((5, 12), (9, 11), (12, 13), (7, 14), (15, 12), (11, 10)))
    dots(p, "g", ((8, 12), (13, 11)))
    p.ellipse("k", 13.5, 6.5, 20, 12.5)
    p.ellipse("t", 14.5, 7.5, 19, 11.5, obj=False)
    p.ellipse("p", 15.8, 8.6, 17.8, 10.6, obj=False)
    p.rrect("y", 17, 12, 21.5, 14.5, r=0.6)
    p.rrect("y", 19.5, 10.5, 22.5, 13, r=0.6)
    dots(p, "l", ((4, 11), (10, 14)))
    return p.pixelate()


# --- Korean --------------------------------------------------------------------------
@dish("Bulgogi", "bulgogi", "bulgoki", "beef bulgogi", "pork bulgogi", "dwaeji bulgogi", "korean bbq beef",
      "korean beef", "jeyuk bokkeum")
def bulgogi():
    """Signature: ribbons of marinated beef with onion and scallion on a sizzling iron plate, lettuce leaf."""
    p = Pen()
    p.ellipse("l", 12, 6, 23.4, 11.5)
    p.line("m", (13.5, 8.8), (22, 8.5), w=0.6)
    p.rrect("k", 0.6, 15, 23.4, 21, r=1.5, obj="base")
    p.rect("K", 1.5, 19, 22.5, 19.7, obj=False)
    p.ellipse("S", 1.5, 10, 22.5, 18.5, obj="iron")
    p.ellipse("s", 2.5, 10.8, 21.5, 17.2, obj=False)
    for i, (a, b, c) in enumerate((((3.5, 12.5), (7, 9), (10.5, 12)), ((9, 11), (13, 7.5), (17.5, 10.5)),
                                   ((5, 15), (9.5, 12.5), (14, 15)), ((13, 14.5), (16.5, 11.5), (20.5, 14)))):
        p.line("k", a, b, c, w=2.6, obj=f"bf{i}")
        p.line("t", (a[0] + 0.5, a[1] - 0.8), (b[0], b[1] - 0.4), w=0.5)
    for a, b in (((6, 12.5), (9, 13.5)), ((14, 13.5), (17.5, 12.5)), ((10, 9.5), (12.5, 10.5))):
        p.line("c", a, b, w=1)
    for a, b in (((8, 15.5), (10, 14.5)), ((17, 9.5), (19, 10)), ((3.5, 13.5), (5, 12.5))):
        p.line("l", a, b, w=0.9)
    dots(p, "w", ((12, 8), (16, 15), (7, 10)))
    return p.pixelate()


@dish("Korean BBQ", "korean bbq", "korean barbecue", "kbbq", "samgyeopsal", "samgyupsal", "pork belly bbq",
      "gogi gui", "korean grill")
def korean_bbq():
    """Signature: round tabletop grill grate with striped pork belly strips, garlic and tongs."""
    p = Pen()
    p.ellipse("S", 0.6, 7, 23.4, 21, obj="grill")
    p.ellipse("o", 2, 8, 22, 19.5, obj=False)
    for y in (9.5, 11.5, 13.5, 15.5, 17.5):
        p.line("s", (2.5, y), (21.5, y), w=0.5)
    for i, x in enumerate((4, 9.5, 15)):
        y = 9.5 + (i % 2) * 1.5
        p.rrect("r", x, y, x + 4.5, y + 8, r=0.8)
        p.line("w", (x + 0.5, y + 2.5), (x + 4, y + 2.5), w=0.6)
        p.line("w", (x + 0.5, y + 5.5), (x + 4, y + 5.5), w=0.6)
        p.line("R", (x + 0.5, y + 4), (x + 4, y + 4), w=0.5)
    p.ellipse("c", 19.5, 14, 22, 16.5)
    p.line("s", (15, 1.5), (19, 9), w=0.9)
    p.line("s", (17.5, 1), (20.5, 9), w=0.9)
    return p.pixelate()


@dish("Grilled Galbi", "la galbi", "grilled galbi", "kalbi", "galbi gui", "galbigui", "la kalbi",
      "flanken short rib", "grilled short rib", "korean bbq short rib", "yangnyeom galbi")
def grilled_galbi():
    """Signature: thin flanken-cut rib strips, each with a row of three white bone cross-sections."""
    p = Pen()
    p.ellipse("l", 1, 3.5, 11, 9)
    p.line("m", (2.5, 6.5), (9.5, 6), w=0.6)
    plate(p, 12, 21.5, rim="S", inner="w")
    for i, y in enumerate((6, 11.5)):
        x = 1.5 + i * 2
        p.rrect("P", x, y, x + 20, y + 5.5, r=2, obj=f"rib{i}")
        for k in range(4):
            p.line("K", (x + 5.5 + k * 4, y + 0.8), (x + 4.5 + k * 4, y + 4.8), w=0.6)
        for k in range(3):
            bx = x + 2.2 + k * 6.6
            p.ellipse("w", bx, y + 1.5, bx + 2.6, y + 4, obj=False)
    dots(p, "c", ((9, 10), (16, 16), (12, 4)))
    dots(p, "l", ((7, 16), (15, 10)))
    return p.pixelate()


@dish("Kimbap", "kimbap", "gimbap", "kim bap", "gim bap", "korean seaweed rice roll", "korean sushi roll",
      "mayak kimbap", "chungmu kimbap")
def kimbap():
    """Signature: black-wrapped roll slices with many coloured fillings in the centre."""
    p = Pen()
    board(p, 14, 21, ch="t", grain="k")
    p.rrect("S", 1, 4, 22, 9.5, r=2.5, obj="log")
    p.rect("s", 3, 5, 18, 5.8, obj=False)
    for i, x in enumerate((1, 8.2, 15.4)):
        g = f"k{i}"
        p.ellipse("S", x, 8, x + 7.6, 17, obj=g)
        p.ellipse("w", x + 0.9, 8.9, x + 6.7, 16.1, obj=False)
        p.rect("y", x + 2, 10.8, x + 5.6, 11.9, obj=False)
        p.rect("p", x + 2, 12.1, x + 3.7, 13.9, obj=False)
        p.rect("l", x + 3.9, 12.1, x + 5.6, 13.9, obj=False)
        p.rect("K", x + 2.7, 14, x + 4.9, 14.9, obj=False)
    return p.pixelate()


@dish("Naengmyeon", "naengmyeon", "naengmyun", "mul naengmyeon", "bibim naengmyeon", "korean cold noodle",
      "cold buckwheat noodle", "naeng myeon")
def naengmyeon():
    """Signature: steel bowl of icy broth with ice cubes, a noodle nest topped with half an egg."""
    p = Pen()
    bowl(p, body="s", band="S", top=13)
    p.ellipse("c", 1.2, 9.5, 22.8, 16.5)
    for x, y in ((2.2, 10.5), (18, 11.5)):
        p.rect("w", x, y, x + 3.8, y + 3.6)
        p.rect("u", x + 0.5, y + 2.4, x + 3.3, y + 3.1, obj=False)
    p.ellipse("k", 6, 7, 18, 15)
    for y in (9, 10.8, 12.6):
        p.line("t", (7, y + 0.6), (10, y), (13, y + 0.6), (16.5, y), w=0.6)
    p.line("l", (7, 14.5), (11, 13.5), w=1)
    egg_half(p, 12, 6.5, rx=3, ry=2.2, yolk="g")
    p.ellipse("c", 13.5, 13, 17.5, 15)
    return p.pixelate()


@dish("Samgyetang", "samgyetang", "samgyetang soup", "ginseng chicken soup", "korean ginseng chicken",
      "ginseng chicken", "dakbaeksuk", "whole chicken soup")
def samgyetang():
    """Signature: a whole small chicken with its drumsticks, ginseng root and jujubes in a stone pot."""
    p = Pen()
    p.ellipse("c", 1.5, 8.5, 22.5, 15.5)
    p.ellipse("t", 5, 4.5, 19, 13.5, obj="hen")
    p.ellipse("t", 3.5, 8.5, 9, 13.5, obj="leg1")
    p.ellipse("t", 15, 8.5, 20.5, 13.5, obj="leg2")
    p.ellipse("c", 3, 11.5, 5.5, 14, obj=False)
    p.ellipse("c", 18.5, 11.5, 21, 14, obj=False)
    p.line("c", (8, 6.5), (12, 5.5), w=0.8)
    p.line("y", (9, 12), (12, 9.5), (15, 12), w=1)
    p.line("y", (12, 9.5), (12.5, 13), w=0.7)
    p.ellipse("b", 1.8, 9, 4.2, 11.2); p.ellipse("b", 20, 9, 22.4, 11.2)
    dots(p, "l", ((7, 13), (17, 6), (6, 7)))
    pot(p, rim="S", body="K", top=13)
    return p.pixelate()


@dish("Pajeon", "pajeon", "pa jeon", "haemul pajeon", "korean pancake", "korean scallion pancake",
      "green onion jeon", "buchimgae", "jeon", "kimchi jeon", "kimchijeon", "kimchi pancake", "seafood pancake")
def pajeon():
    """Signature: golden pancake with whole long green onion stalks running across it."""
    p = Pen()
    plate(p, 13, 22, rim="S", inner="c")
    p.rrect("g", 2, 6, 22, 18.5, r=3)
    for y in (8, 11, 14):
        p.line("m", (3.5, y + 0.5), (20.5, y), w=1)
        p.line("l", (4, y + 1.3), (19, y + 1), w=0.5)
    dots(p, "R", ((7, 10), (15, 13), (11, 16), (18, 9)))
    p.line("G", (12, 6.5), (12, 18), w=0.5)
    p.rect("G", 3, 16.8, 21, 17.4, obj=False)
    return p.pixelate()


@dish("Jajangmyeon", "jajangmyeon", "jjajangmyeon", "jajangmyun", "jjajangmyun", "zha jiang mian",
      "zhajiangmian", "black bean noodle", "black bean sauce noodle", "jajang")
def jajangmyeon():
    """Signature: glossy near-black sauce on thick yellow noodles with green cucumber shreds."""
    p = Pen()
    bowl(p, body="w", band="S", top=13)
    p.ellipse("y", 1.2, 9.5, 22.8, 16.5)
    for y in (13, 14.6):
        p.line("g", (3, y), (7, y - 0.8), (11, y), w=0.5)
    p.ellipse("K", 4, 7, 20, 15)
    p.ellipse("o", 6, 9.5, 14, 13, obj=False)
    dots(p, "k", ((8, 10), (14, 9), (16, 12), (11, 13)))
    for a, b in (((9, 7.5), (13, 9.5)), ((11.5, 7), (14.5, 9)), ((13.5, 7.2), (15, 10))):
        p.line("l", a, b, w=0.8)
    return p.pixelate()


@dish("Tteokguk", "tteokguk", "tteok guk", "ddeokguk", "rice cake soup", "korean rice cake soup",
      "tteok mandu guk", "manduguk", "new year rice cake soup")
def tteokguk():
    """Signature: big white oval rice-cake coins in clear broth with egg strips, in a brass bowl."""
    p = Pen()
    bowl(p, body="g", band="G", top=13)
    p.ellipse("t", 1.2, 9.5, 22.8, 16.5)
    for x, y in ((2.5, 11), (9, 9.3), (15, 11), (8.5, 12.8)):
        p.ellipse("w", x, y, x + 6.5, y + 3.6)
        p.line("c", (x + 1.5, y + 2.4), (x + 4.5, y + 2.4), w=0.5)
    p.line("y", (15.5, 9.5), (19, 10), w=0.9)
    p.line("y", (3.5, 10.5), (7, 10), w=0.9)
    dots(p, "S", ((8, 15), (15, 15), (20, 10), (14, 9)))
    return p.pixelate()


@dish("Kimchi", "kimchi", "baechu kimchi", "napa cabbage kimchi", "kkakdugi", "mak kimchi", "kimchee")
def kimchi():
    """Signature: a quarter of napa cabbage: pale stalk end and red chili-rubbed leaves in layers."""
    p = Pen()
    plate(p, 14.5, 22, rim="u", inner="w")
    p.ellipse("R", 1, 5, 23, 18, obj="cab")
    p.ellipse("c", 13, 6.5, 23, 17.5, obj=False)
    for y in (8, 10.5, 13, 15.5):
        p.line("b", (2.5, y + 0.6), (5, y - 0.4), (8, y + 0.6), (11, y - 0.3), (13.5, y + 0.2), w=0.7)
        p.line("r", (13.5, y + 0.2), (21.5, y + 0.4), w=0.6)
    p.ellipse("m", 0.8, 6.5, 4.5, 10)
    p.ellipse("l", 1.5, 12.5, 5, 15.5)
    return p.pixelate()


@dish("Gyeran Jjim", "gyeran jjim", "gyeranjjim", "korean steamed egg", "steamed egg", "chawanmushi",
      "chinese steamed egg", "zheng dan", "egg custard savory")
def gyeran_jjim():
    """Signature: puffy yellow egg dome bursting above a small black stone pot."""
    p = Pen()
    p.ellipse("y", 3, 4, 21, 17)
    p.ellipse("w", 6, 5.5, 11, 8.5, obj=False)
    p.line("g", (8, 11), (11, 9.5), (14, 11), w=0.6)
    dots(p, "m", ((9, 7), (14, 6), (16, 10), (7, 10)))
    dots(p, "R", ((12, 7),))
    pot(p, rim="s", body="S", top=13)
    return p.pixelate()
