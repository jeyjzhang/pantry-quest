"""Signature dish sprites (style B: shapes -> 24x24 pixels).

Lessons so far:
  * A dish reads at 24px only through a signature detail (bones, pleats, a soup spoon,
    a lime wedge, a fried egg). "Stuff in a bowl" never reads, however well drawn.
  * Vary the vessel: stone pot, clay pot, steamer, dark bowl, white bowl, plate, board.
  * Fewer, bigger pieces beat many small ones.
  * Light food goes in a dark vessel (and the reverse) so it doesn't merge.
  * No thin floating lines (steam): outlining turns them into ghost eyes.
  * A round dark blob with a light centre reads as an eye; two of them make a face.
  * Small cubes drown in sauce: 3-5 big pieces, one sauce colour.
"""
from kit import dish
from shapes import (Pen, bowl, galbi_jjim, pork_bone_soup, lazy_bao, chicken_udon_soup,
                    sticky_rice_shumai)


# --- shared pieces ------------------------------------------------------------
def plate(p, y0=14, y1=22):
    p.ellipse("u", 0.5, y0, 23.5, y1, obj="plate")
    p.ellipse("w", 1.8, y0 + 0.6, 22.2, y1 - 1.2, obj=False)


def pot(p, rim="k", body="K", top=13, handles=True):
    if handles:
        p.rrect(body, 0, top + 1.5, 2.5, top + 3.5, r=0.5, obj="pot")
        p.rrect(body, 21.5, top + 1.5, 24, top + 3.5, r=0.5, obj="pot")
    p.rect(rim, 1, top, 23, top + 1.6, obj="pot")
    p.poly(body, (1.5, top + 1.6), (22.5, top + 1.6), (20, 21.5), (4, 21.5), obj="pot")


def steamer(p, top=12):
    p.rect("k", 1, top, 23, top + 2, obj="st")
    p.rect("t", 1.5, top + 2, 22.5, 21, obj="st")
    p.rect("k", 1.5, top + 4.5, 22.5, top + 5.4, obj=False)


def lime(p, box):
    p.pie("m", box, 180, 360)
    x0, y0, x1, y1 = box
    p.pie("l", (x0 + 0.9, y0 + 0.9, x1 - 0.9, y1 - 0.9), 180, 360, obj=False)
    cx, cy = (x0 + x1) / 2, (y0 + y1) / 2
    p.line("y", (cx, cy), (cx - 1.8, cy - 1.8), w=0.5)
    p.line("y", (cx, cy), (cx + 1.8, cy - 1.8), w=0.5)


def steam(p, *xs, top=1):
    for x in xs:
        p.line("c", (x, top + 4), (x + 1, top + 2.5), (x, top + 1), w=0.8)


def dots(p, ch, pts):
    for x, y in pts:
        p.dot(ch, x, y)


# --- fixed from round 1 ---------------------------------------------------------
def hainan_chicken_rice():
    p = Pen()
    plate(p, 9.5, 19)
    p.pie("w", (2, 3, 12, 15), 180, 360, obj="rice")
    p.rect("w", 2, 9, 12, 13.5, obj="rice")
    dots(p, "c", ((4, 6), (7, 5), (9, 8), (5, 10), (10, 11), (3, 9)))
    for i, x in enumerate((12.3, 14.8, 17.3, 19.8)):
        p.rrect("c", x, 6 + i * 0.4, x + 2.5, 13, r=0.6)
        p.rect("y", x, 6 + i * 0.4, x + 2.5, 7.6 + i * 0.4, obj=False)
    for x in (13, 16, 19):
        p.ellipse("l", x, 13.3, x + 2.6, 15.6)
        p.dot("w", x + 1, 14)
    p.rect("m", 15, 5, 16, 6, obj=False); p.rect("l", 16, 4.5, 17, 5.5, obj=False)
    p.ellipse("R", 2, 17, 8, 22); p.dot("b", 4, 19); p.dot("b", 6, 18)
    return p.pixelate()


def spicy_wonton_chili_oil():
    p = Pen()
    bowl(p, body="K", band="k")
    p.ellipse("R", 1.2, 9.5, 22.8, 16.5)
    for i, (x, y) in enumerate(((9.5, 6), (3, 8), (15, 8.5))):
        g = f"w{i}"
        p.ellipse("w", x, y, x + 6.5, y + 5.5, obj=g)
        p.ellipse("c", x + 4, y + 3, x + 8, y + 6.5, obj=g)       # flowing tail
        p.ellipse("c", x + 2, y - 1, x + 4.5, y + 1.5, obj=g)     # pinched top
    dots(p, "b", ((3, 14), (12, 13), (20, 12), (8, 15), (17, 15)))
    dots(p, "l", ((6, 14), (14, 14), (21, 14), (11, 9)))
    dots(p, "w", ((5, 15), (18, 13)))
    return p.pixelate()


def beef_chow_fun():
    p = Pen()
    plate(p, 13.5, 22)
    p.ellipse("t", 2, 7, 22, 19)
    for i, y in enumerate((9, 11.5, 14)):
        x = 3 + (i % 2) * 1.5
        p.rrect("g", x, y, x + 16, y + 1.6, r=0.6, obj=False)
        p.rect("y", x + 2, y + 0.3, x + 7, y + 0.9, obj=False)
    for box in ((5, 10, 9.5, 12.5), (13, 8.5, 17.5, 11), (10, 13, 14.5, 15.5), (16, 12.5, 20.5, 15)):
        p.ellipse("K", *box)
    for a, b in (((11, 8), (13, 10)), ((4, 14), (6.5, 15)), ((17, 16), (19.5, 16.5)), ((8, 9), (9, 11))):
        p.line("w", a, b, w=0.9)
    for a, b in (((6, 16), (9, 16.5)), ((14, 9.5), (16, 10.5))):
        p.line("l", a, b, w=0.9)
    return p.pixelate()


def beef_flatbread():
    p = Pen()
    p.ellipse("K", 4.5, 2, 19.5, 7)
    dots(p, "l", ((7, 3), (11, 2), (15, 3), (17, 5)))
    dots(p, "R", ((9, 4), (13, 3)))
    p.ellipse("g", 2, 4, 22, 20)
    p.ellipse("G", 6, 7.5, 18, 16.5, obj=False)
    p.ellipse("g", 7.3, 8.6, 16.7, 15.4, obj=False)
    p.ellipse("G", 10.5, 11, 13.5, 13, obj=False)
    p.poly("t", (2.5, 15), (21.5, 15), (20, 21.5), (4, 21.5), obj="sleeve")
    p.rect("k", 3, 17, 21, 17.8, obj=False)
    return p.pixelate()


def shiitake_chicken():
    p = Pen()
    plate(p, 12, 21.5)
    p.ellipse("k", 2.5, 9, 21.5, 18)
    for box in ((3, 11, 9.5, 16), (14, 11.5, 20.5, 16.5), (8.5, 13, 15, 17.5)):
        p.ellipse("t", *box)
        p.dot("g", box[0] + 2, box[1] + 1)
    for box in ((4, 5, 11.5, 11), (12.5, 4, 20, 10)):
        p.ellipse("K", *box)
        cx, cy = (box[0] + box[2]) / 2, (box[1] + box[3]) / 2
        p.line("c", (cx - 1.8, cy), (cx + 1.8, cy), w=0.7)
        p.line("c", (cx, cy - 1.6), (cx, cy + 1.6), w=0.7)
    for a, b in (((9, 9.5), (11.5, 11)), ((17, 15), (19.5, 14))):
        p.line("l", a, b, w=0.9)
    return p.pixelate()


# --- new ------------------------------------------------------------------------
def ramen():
    p = Pen()
    p.rect("M", 16.5, 3.5, 20.5, 11, obj="nori")
    p.rect("m", 17.3, 4.5, 18, 9, obj=False)
    bowl(p, body="S", band="b")
    p.ellipse("g", 1.2, 9.5, 22.8, 16.5)
    for off in (0, 1.6):
        p.line("c", (3, 13 + off), (7, 11.8 + off), (11, 13.3 + off), (15, 12 + off), (20, 13.5 + off), w=0.9)
    p.ellipse("k", 3, 9.5, 9.5, 13.5); p.ellipse("t", 3.9, 10.2, 8.6, 12.8, obj=False)
    p.ellipse("w", 13.5, 10, 19, 13.8); p.ellipse("p", 15.2, 10.9, 17.4, 12.9, obj=False)
    p.ellipse("w", 9, 9, 12.5, 12); p.dot("r", 10, 10)
    dots(p, "l", ((12, 13), (20, 12), (6, 15)))
    return p.pixelate()


def pho():
    p = Pen()
    bowl(p, top=12.5)
    p.ellipse("t", 1.2, 9, 22.8, 16)
    for off in (0, 1.5):
        p.line("w", (3, 12.5 + off), (8, 11.5 + off), (13, 13 + off), (19, 12 + off), w=0.9)
    p.ellipse("r", 4, 9.5, 9, 12); p.ellipse("k", 7, 10.5, 12, 13)
    p.ellipse("m", 13, 8.5, 16.5, 11); p.ellipse("M", 15.5, 9.5, 19, 12)
    p.line("w", (11, 9.5), (13, 11.5), w=0.8); p.line("w", (16, 13), (19, 13.5), w=0.8)
    dots(p, "R", ((12, 14), (5, 14)))
    lime(p, (16.5, 6.5, 23.5, 13.5))
    return p.pixelate()


def bibimbap():
    p = Pen()
    p.ellipse("w", 1.5, 7.5, 22.5, 15.5)
    for ch, box in (("m", (2.5, 8.5, 8, 12)), ("p", (7.5, 7.5, 12.5, 10)), ("y", (12, 7.5, 17, 10)),
                    ("k", (16.5, 8.5, 21.5, 12)), ("K", (14, 11.5, 19.5, 14.5)), ("R", (4.5, 11.5, 10, 14.5))):
        p.ellipse(ch, *box)
    p.ellipse("w", 8.5, 9, 15.5, 13.5)
    p.ellipse("g", 10.6, 10, 13.4, 12.4, obj=False)
    dots(p, "c", ((6, 9), (19, 10)))
    pot(p, rim="s", body="S", top=13)
    return p.pixelate()


def kimchi_jjigae():
    p = Pen()
    p.ellipse("R", 1.5, 8.5, 22.5, 15.5)
    for box in ((3.5, 9.5, 8, 13), (14, 9, 18.5, 12.5)):
        p.rect("w", *box)
    p.ellipse("b", 8.5, 8.5, 13.5, 12); p.ellipse("b", 17.5, 11, 21.5, 14); p.ellipse("r", 9, 11.5, 14, 14.5)
    dots(p, "l", ((13, 10), (16, 13), (5, 14)))
    pot(p, top=13)
    return p.pixelate()


def tteokbokki():
    p = Pen()
    plate(p, 13, 22)
    p.ellipse("R", 2, 6.5, 22, 18.5)
    for box in ((3.5, 8.5, 12, 11.5), (11, 9.5, 19.5, 12.5), (5, 12.5, 13.5, 15.5)):
        p.rrect("w", *box, r=1.5)
        p.rect("c", box[0] + 1.5, box[3] - 1, box[2] - 1.5, box[3] - 0.4, obj=False)
    p.ellipse("w", 14, 13, 19.5, 17); p.ellipse("g", 15.6, 14, 17.9, 16, obj=False)
    dots(p, "l", ((19, 9), (4, 15), (13, 8)))
    return p.pixelate()


def mapo_tofu():
    p = Pen()
    bowl(p, top=12.5)
    p.ellipse("R", 1.2, 8.5, 22.8, 16)
    for x, y in ((3.5, 9.5), (9.5, 9), (15.5, 9.5), (6.5, 12.3), (12.5, 12.3)):
        p.rect("w", x, y, x + 4.5, y + 3)
    dots(p, "K", ((9, 13), (15, 12), (19, 13), (3, 13), (14, 9)))
    dots(p, "l", ((8, 9), (18, 12), (12, 15)))
    return p.pixelate()


def dan_dan_noodles():
    p = Pen()
    bowl(p)
    p.ellipse("R", 1.2, 9.5, 22.8, 16.5)
    p.ellipse("y", 4, 8, 18, 15.5)
    for y in (10, 12, 14):
        p.line("g", (5, y), (9, y - 1), (13, y), (17, y - 1), w=0.6)
    p.ellipse("k", 7.5, 6.5, 14.5, 10.5)
    dots(p, "K", ((9, 8), (12, 7), (11, 9)))
    p.ellipse("l", 16.5, 8.5, 22, 12); p.rect("m", 17.5, 9.9, 21.5, 10.5, obj=False)
    dots(p, "t", ((4, 14), (19, 14)))
    dots(p, "l", ((15, 13),))
    return p.pixelate()


def xiao_long_bao():
    p = Pen()
    for i, (x, y) in enumerate(((2, 6.5), (8.5, 5), (15, 6.5))):
        g = f"x{i}"
        p.ellipse("c", x, y, x + 7, y + 7, obj=g)
        p.ellipse("t", x + 2.8, y - 0.6, x + 4.2, y + 0.8, obj=g)
        for dx in (-2, -0.7, 0.7, 2):
            p.line("t", (x + 3.5, y + 0.4), (x + 3.5 + dx, y + 2.4), w=0.55)
    steamer(p, top=12)
    p.line("w", (18, 16.5), (23, 13), w=1.3)
    p.ellipse("w", 10, 15, 20, 21, obj="spoon")
    p.ellipse("c", 12, 13.2, 18, 18.5)
    p.ellipse("t", 14.4, 12.8, 15.6, 14)
    dots(p, "y", ((12, 19), (17, 19)))
    return p.pixelate()


def gyoza():
    p = Pen()
    plate(p, 11.5, 20.5)
    for i, x in enumerate((1.5, 7, 12.5)):
        g = f"g{i}"
        p.pie("c", (x, 4.5, x + 8, 17), 180, 360, obj=g)
        p.rect("g", x, 10.7, x + 8, 12.8, obj=g)
        for k in range(4):
            p.dot("t", x + 1.5 + k * 1.6, 5.5 + abs(1.5 - k) * 0.6)
    p.ellipse("K", 17, 14, 23, 19)
    p.dot("R", 19, 16)
    return p.pixelate()


def fried_rice():
    p = Pen()
    plate(p, 13, 22)
    p.pie("y", (3.5, 4, 20.5, 22), 180, 360, obj="rice")
    p.rect("y", 3.5, 12.8, 20.5, 16.5, obj="rice")
    dots(p, "l", ((6, 11), (11, 7), (16, 10), (9, 14), (18, 14), (13, 12)))
    dots(p, "p", ((8, 9), (14, 8), (12, 15), (5, 14), (17, 12)))
    dots(p, "w", ((10, 11), (15, 14), (7, 13)))
    dots(p, "G", ((12, 10), (6, 15), (16, 15)))
    return p.pixelate()


def pad_thai():
    p = Pen()
    plate(p, 13, 22)
    p.ellipse("g", 2, 6.5, 21, 18.5)
    for y in (9, 11.5, 14):
        p.line("p", (3.5, y + 1), (8, y), (13, y + 1.5), (19, y), w=0.9)
    for x, y in ((5, 8), (11.5, 7)):
        p.ellipse("r", x, y, x + 5, y + 4)
        p.line("R", (x + 1.5, y + 0.8), (x + 1.5, y + 3), w=0.6)
        p.line("R", (x + 3, y + 0.8), (x + 3, y + 3), w=0.6)
    p.line("w", (8, 14), (10.5, 15.5), w=0.8); p.line("w", (14, 13), (16.5, 13.5), w=0.8)
    p.line("l", (4, 13), (7.5, 12), w=0.8); p.line("l", (12, 16), (15.5, 15.5), w=0.8)
    dots(p, "t", ((9, 11), (14, 11), (6, 15), (17, 15)))
    lime(p, (15.5, 9, 23, 16.5))
    return p.pixelate()


def katsu_curry():
    p = Pen()
    p.ellipse("u", 0.5, 8.5, 23.5, 20.5, obj="plate")
    p.ellipse("w", 1.8, 9, 22.2, 19.4, obj=False)
    p.ellipse("w", 2.5, 9.5, 12, 18, obj="rice")
    p.ellipse("k", 9.5, 10, 22, 19)
    p.rect("p", 18, 16, 19.9, 17.4, obj=False)
    p.rrect("g", 5, 6, 19, 12.5, r=1.5)
    for x in (8.5, 12, 15.5):
        p.line("G", (x, 6.3), (x, 12.2), w=0.6)
    dots(p, "b", ((4, 15), (5, 16), (6, 15)))
    return p.pixelate()


def korean_fried_chicken():
    p = Pen()
    p.poly("t", (1.5, 13), (22.5, 13), (20, 21.5), (4, 21.5), obj="basket")
    p.rect("k", 1.5, 15.5, 22.5, 16.3, obj=False); p.rect("k", 1.8, 18.5, 22, 19.3, obj=False)
    p.line("c", (16, 3), (18, 6), w=1.4); p.ellipse("c", 15, 1.5, 18, 4)
    pieces = ((2.5, 9, 9, 14.5), (8, 8, 15, 14), (14, 9, 21.5, 14.5), (5, 5, 11.5, 10.5), (11.5, 4.5, 18.5, 10))
    for box in pieces:
        p.ellipse("R", *box)
        p.dot("r", box[0] + 2, box[1] + 1)
    dots(p, "w", ((6, 11), (11, 10), (17, 11), (8, 7), (14, 7)))
    dots(p, "l", ((12, 12), (5, 13)))
    return p.pixelate()


def char_siu():
    p = Pen()
    p.rrect("t", 1, 11, 23, 18, r=1, obj="board")
    p.rect("k", 1.5, 16, 22.5, 16.7, obj=False)
    for i, x in enumerate((3, 6.5, 10, 13.5, 17)):
        y = 6.5 - i * 0.3
        p.rrect("b", x, y, x + 4, y + 8.5, r=0.8)
        p.rrect("r", x + 0.9, y + 1, x + 3.1, y + 7.5, r=0.5, obj=False)
    p.line("R", (4, 9), (20, 8), w=0.6)
    dots(p, "l", ((8, 5), (15, 5)))
    return p.pixelate()


def hot_pot():
    p = Pen()
    box = (1.5, 8.5, 22.5, 15.5)
    p.ellipse("R", *box)
    p.pie("y", box, 270, 90, obj="white")
    p.line("s", (12, 8.6), (12, 15.4), w=0.9)
    dots(p, "b", ((4, 11), (7, 13), (9, 10), (5, 13)))
    dots(p, "l", ((15, 11), (19, 12)))
    p.ellipse("r", 13.5, 12, 17.5, 14.5)
    pot(p, rim="s", body="S", top=13)
    return p.pixelate()


def congee():
    p = Pen()
    p.rrect("g", 15, 4, 17.5, 12, r=1, obj="yt1")
    p.rrect("G", 15.6, 5, 16.4, 11, r=0.4, obj=False)
    p.rrect("g", 18, 5, 20.5, 12.5, r=1, obj="yt2")
    bowl(p)
    p.ellipse("c", 1.2, 9.5, 22.8, 16.5)
    for x, y in ((3.5, 10.5), (8, 11.5)):
        p.poly("K", (x, y + 3), (x + 4.5, y + 3), (x + 2.2, y))
        p.rect("M", x + 1.8, y + 1.8, x + 2.7, y + 2.6, obj=False)
    dots(p, "l", ((10, 10), (14, 13), (6, 14), (17, 12)))
    dots(p, "y", ((12, 11), (13, 14)))
    return p.pixelate()


def japchae():
    p = Pen()
    plate(p, 13, 22)
    p.ellipse("k", 2.5, 6.5, 21.5, 18.5)
    for y in (8.5, 10.5, 12.5, 14.5):
        p.line("t", (4, y + 1), (8, y), (13, y + 1.2), (19, y), w=0.6)
    for ch, a, b in (("p", (5, 9), (8, 10)), ("m", (12, 8), (15, 9.5)), ("y", (16, 12), (19.5, 12.5)),
                     ("K", (7, 13), (10, 14)), ("p", (13, 15), (16, 15.5)), ("m", (4, 14), (6, 12.5)),
                     ("y", (9, 7.5), (12, 8)), ("K", (17, 9), (19, 10.5))):
        p.line(ch, a, b, w=0.9)
    dots(p, "w", ((11, 11), (15, 13), (8, 16)))
    return p.pixelate()


# --- registration (label, then title keywords) -----------------------------------------
dish("Galbi Jjim", "galbi jjim", "galbijjim", "kalbi jjim", "kalbijjim", "galbitang", "braised short rib", "short rib stew", "korean short rib", "korean braised short rib", "beef short rib stew")(galbi_jjim)
dish("Hainan Chicken Rice", "hainan chicken", "hainanese chicken", "khao man gai", "khao mun gai", "com ga", "nasi ayam", "white cut chicken", "poached chicken rice")(hainan_chicken_rice)
dish("Wontons in Chili Oil", "wonton", "won ton", "wantan", "chao shou", "hun tun", "wonton soup", "wontons in chili oil")(spicy_wonton_chili_oil)
dish("Beef Chow Fun", "chow fun", "chow foon", "ho fun", "hor fun", "kway teow", "char kway teow", "pad see ew", "pad kee mao", "drunken noodles", "rice noodle stir fry", "wide rice noodles")(beef_chow_fun)
dish("Pork Bone Soup", "gamjatang", "gamja tang", "pork bone soup", "pork bone stew", "pork backbone", "bak kut teh", "pork rib soup", "pork ribs soup", "spare rib soup", "seolleongtang")(pork_bone_soup)
dish("Bao", "bao", "baozi", "bao bun", "gua bao", "steamed bun", "pork bun", "char siu bao", "cha siu bao", "mantou", "lazy bao", "hirata bun")(lazy_bao)
dish("Udon Soup", "udon", "kitsune udon", "tempura udon", "nabeyaki", "kake udon")(chicken_udon_soup)
dish("Shao Mai", "shumai", "shu mai", "shao mai", "siu mai", "siomai", "dim sum", "sticky rice bun")(sticky_rice_shumai)
dish("Rou Jia Mo", "rou jia mo", "roujiamo", "rou jia muo", "chinese burger", "chinese hamburger", "chinese flatbread", "beef flatbread", "pork flatbread")(beef_flatbread)
dish("Shiitake Chicken", "shiitake chicken", "chicken with shiitake", "chicken and shiitake", "mushroom chicken", "chicken with mushroom", "chicken and mushroom", "chicken mushroom")(shiitake_chicken)
dish("Ramen", "ramen", "tonkotsu", "shoyu ramen", "miso ramen", "shio ramen", "tsukemen", "jjamppong")(ramen)
dish("Pho", "pho", "pho bo", "pho ga", "bun bo hue", "vietnamese noodle soup", "hu tieu")(pho)
dish("Bibimbap", "bibimbap", "bibim bap", "bibimbab", "dolsot")(bibimbap)
dish("Kimchi Jjigae", "kimchi jjigae", "kimchi stew", "kimchi soup", "jjigae", "sundubu", "soondubu", "tofu stew", "budae", "army stew", "doenjang")(kimchi_jjigae)
dish("Tteokbokki", "tteokbokki", "ddeokbokki", "topokki", "tteok bokki", "tteok", "spicy rice cake", "korean rice cake")(tteokbokki)
dish("Mapo Tofu", "mapo", "ma po", "mabo", "mapo tofu", "mapo doufu", "braised tofu", "spicy tofu")(mapo_tofu)
dish("Dan Dan Noodles", "dan dan", "dandan", "tantanmen", "tan tan", "sesame paste noodle", "sesame noodle", "chili oil noodle", "liang mian", "cold noodle")(dan_dan_noodles)
dish("Xiao Long Bao", "xiao long bao", "xiaolongbao", "xlb", "soup dumpling", "tang bao", "sheng jian bao")(xiao_long_bao)
dish("Gyoza", "gyoza", "potsticker", "pot sticker", "jiaozi", "mandu", "momo", "guo tie", "pan fried dumpling", "pork dumpling", "chinese dumpling", "pork and chive dumpling")(gyoza)
dish("Fried Rice", "fried rice", "nasi goreng", "chahan", "khao pad", "bokkeumbap", "yangzhou rice", "egg fried rice", "kimchi fried rice")(fried_rice)
dish("Pad Thai", "pad thai", "phad thai", "pad thai noodles")(pad_thai)
dish("Katsu Curry", "katsu", "tonkatsu", "japanese curry", "curry rice", "kare raisu", "katsu curry")(katsu_curry)
dish("Korean Fried Chicken", "korean fried chicken", "yangnyeom", "dakgangjeong", "chikin", "general tso", "orange chicken", "sesame chicken", "sweet and sour chicken", "sweet and sour pork", "karaage", "gochujang chicken")(korean_fried_chicken)
dish("Char Siu", "char siu", "cha siu", "chashu", "chinese bbq pork", "chinese barbecue pork", "siu yuk", "chinese roast pork", "crispy pork belly")(char_siu)
dish("Hot Pot", "hot pot", "hotpot", "shabu shabu", "shabu", "sukiyaki", "steamboat", "huo guo", "malatang", "mala tang")(hot_pot)
dish("Congee", "congee", "jook", "juk", "rice porridge", "chicken porridge", "century egg", "lugaw", "arroz caldo", "white porridge")(congee)
dish("Japchae", "japchae", "chapchae", "jap chae", "glass noodle", "sweet potato noodle", "cellophane noodle")(japchae)
