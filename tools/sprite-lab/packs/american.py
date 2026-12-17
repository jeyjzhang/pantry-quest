"""American & Canadian savoury dishes (style B)."""
from kit import *


# --- local helpers -------------------------------------------------------------------
def layered_tri(p, apex, base_y, half_w, bands, obj):
    """Triangle (apex on top) built from horizontal bands [(colour, thickness), ...] listed
    from the top down; each band is a trapezoid slice of the same triangle."""
    ax, ay = apex
    h = base_y - ay
    y = ay
    for ch, t in bands:
        y2 = min(base_y, y + t)
        w0 = half_w * (y - ay) / h
        w1 = half_w * (y2 - ay) / h
        p.poly(ch, (ax - w0, y), (ax + w0, y), (ax + w1, y2), (ax - w1, y2), obj=obj)
        y = y2


def shrimp(p, cx, cy, s=1.0, ch="r", tail="R", flip=False):
    """Curled shrimp: a thick C-arc with a fanned tail."""
    d = -1 if flip else 1
    pts = [(cx + d * 2.2 * s, cy - 1.6 * s), (cx, cy - 2.2 * s), (cx - d * 2 * s, cy - 0.6 * s),
           (cx - d * 1.4 * s, cy + 1.4 * s), (cx + d * 0.6 * s, cy + 1.8 * s)]
    p.line(ch, *pts, w=1.7 * s, obj=True)
    tx, ty = cx + d * 1.4 * s, cy + 1.6 * s
    p.poly(tail, (tx, ty - 0.8), (tx + d * 2 * s, ty - 0.6), (tx + d * 1.6 * s, ty + 1.2), obj=False)


def drumstick(p, x, y, ang_right=True, crust="p", crag="g", bone="c", obj=True):
    """Meaty drumstick: big oval at (x,y) with a bone knob pointing up-right (or up-left)."""
    d = 1 if ang_right else -1
    p.ellipse(crust, x - 3.5, y - 3, x + 3.5, y + 3.5, obj=obj)
    p.poly(crust, (x + d * 1.5, y - 2.5), (x + d * 3.3, y - 0.8), (x + d * 5.2, y - 4), (x + d * 4.2, y - 5), obj=obj)
    p.ellipse(bone, x + d * 4.2 - 1.3, y - 6.8, x + d * 4.2 + 1.3, y - 4.3, obj=obj)
    p.ellipse(bone, x + d * 5.6 - 1.3, y - 5.6, x + d * 5.6 + 1.3, y - 3.1, obj=obj)
    dots(p, crag, ((x - 2, y - 1), (x + 1, y + 1), (x - 1, y + 2), (x + 1, y - 2)))


def long_roll(p, x0, x1, y0, y1, ch="g", obj="roll"):
    p.rrect(ch, x0, y0, x1, y1, r=(y1 - y0) / 2, obj=obj)


def lemon(p, box):
    lime(p, box, rind="g", flesh="y")


# --- burgers & sandwiches ------------------------------------------------------------
@dish("Cheeseburger", "cheeseburger", "hamburger", "smash burger", "smashburger",
      "bacon cheeseburger", "beef burger", "cheese burger", "double cheeseburger", "patty melt")
def cheeseburger():
    p = Pen()
    p.rrect("t", 3.5, 16.5, 20.5, 21.5, r=2, obj="bot")
    p.rrect("K", 2.5, 13, 21.5, 17, r=1.8)
    p.poly("y", (2.5, 12.5), (21.5, 12.5), (21.5, 14), (18, 14), (16.5, 16.5), (15, 14),
           (8.5, 14), (7, 16), (5.5, 14), (2.5, 14), obj="cheese")
    p.rrect("l", 2, 11, 22, 12.8, r=0.8, obj="let")
    for x in (3, 7, 11, 15, 19):
        p.ellipse("l", x, 11.5, x + 3, 13.6, obj="let")
    p.rect("R", 3.5, 10, 20.5, 11.3, obj=False)
    p.pie("t", (3, 2, 21, 20), 180, 360, obj="top")
    p.rect("t", 3, 10.5, 21, 11.3, obj="top")
    p.ellipse("g", 6, 3.5, 13, 6.5, obj=False)
    dots(p, "c", ((8, 5), (12, 4), (15, 6), (10, 7), (17, 8), (6, 8)))
    return p.pixelate()


@dish("Hot Dog", "hot dog", "hotdog", "frankfurter", "wiener", "chili dog", "coney dog",
      "chicago dog")
def hot_dog():
    p = Pen()
    p.rrect("w", 1, 15.5, 23, 21.5, r=1, obj="tray")
    p.rect("b", 1.5, 18.5, 22.5, 19.5, obj=False)
    p.rrect("t", 3, 7, 21, 12, r=2.5, obj="bunback")
    p.rrect("R", 0.8, 9, 23.2, 13.5, r=2.2)
    p.rect("r", 2.5, 9.8, 21, 10.4, obj=False)
    p.line("y", (3.5, 12), (5.5, 10.3), (7.5, 12), (9.5, 10.3), (11.5, 12), (13.5, 10.3),
           (15.5, 12), (17.5, 10.3), (19.5, 12), w=1)
    p.rrect("t", 3, 12.8, 21, 17.5, r=2.2, obj="bunfront")
    p.rect("g", 5, 13.8, 19, 14.6, obj=False)
    return p.pixelate()


@dish("Pulled Pork Sandwich", "pulled pork", "pulled pork sandwich", "bbq pork sandwich",
      "barbecue pork sandwich", "pulled chicken sandwich", "carolina pulled pork")
def pulled_pork():
    p = Pen()
    plate(p, 15, 22.5)
    p.rrect("t", 4, 16, 20, 20, r=2, obj="bot")
    # shaggy pile of pork
    p.ellipse("k", 2.5, 11, 21.5, 17.5, obj="pork")
    for x, y in ((2, 15), (5, 16.5), (18, 16.5), (20.5, 15), (11, 17)):
        p.line("k", (x, y - 1.5), (x + 0.5, y + 1), w=1.2, obj="pork")
    for a, b in (((4, 13), (8, 14.5)), ((9, 12.5), (13, 14)), ((14, 13), (19, 15)),
                 ((6, 15.5), (10, 16)), ((12, 15.5), (16, 16.5))):
        p.line("r", a, b, w=0.7)
    for a, b in (((7, 12), (10, 13.5)), ((15, 12), (18, 13)), ((3.5, 15.5), (5, 13.5))):
        p.line("K", a, b, w=0.7)
    # coleslaw
    p.ellipse("c", 5, 9.5, 19, 13, obj="slaw")
    dots(p, "l", ((7, 11), (11, 10), (15, 11), (13, 12)))
    dots(p, "v", ((9, 11), (16, 12)))
    # top bun, tilted
    p.poly("t", (4.5, 9.5), (19.5, 7), (18.5, 3.5), (14, 1.5), (8, 2.5), (4.5, 6), obj="top")
    p.ellipse("g", 8, 3.5, 13, 5.5, obj=False)
    return p.pixelate()


@dish("Sloppy Joe", "sloppy joe", "sloppy jo", "manwich", "loose meat sandwich", "maid rite")
def sloppy_joe():
    p = Pen()
    plate(p, 14.5, 22.5)
    p.rrect("t", 3.5, 15, 20.5, 19.5, r=2, obj="bot")
    p.ellipse("R", 1.5, 10, 22.5, 16.5, obj="meat")
    for x, y1 in ((3, 18), (7, 19.5), (12.5, 20.5), (17.5, 19), (20.5, 17.5)):
        p.rrect("R", x, 15, x + 1.8, y1, r=0.9, obj="meat")
    p.ellipse("R", 14, 19.5, 18, 21.5, obj="puddle")
    dots(p, "B", ((4, 13), (8, 14), (13, 13), (17, 14), (11, 15), (19, 13), (6, 15), (15, 15)))
    dots(p, "p", ((6, 13), (15, 13), (10, 14)))
    p.poly("t", (3, 11.5), (21, 10), (20.5, 6), (16, 2), (9, 2), (4.5, 5.5), obj="top")
    p.ellipse("g", 7, 3, 12, 5.5, obj=False)
    return p.pixelate()


@dish("Philly Cheesesteak", "cheesesteak", "cheese steak", "philly cheesesteak", "philly cheese steak",
      "philly steak", "steak sandwich", "steak and cheese", "chicken cheesesteak")
def philly_cheesesteak():
    p = Pen()
    p.poly("c", (0.5, 16), (23.5, 13), (23.5, 20), (1, 22.5), obj="paper")
    p.poly("t", (2, 9), (21, 4), (23, 8), (4, 13), obj="rolltop")
    p.line("g", (5, 9.5), (20, 5.5), w=0.8)
    p.rrect("t", 1, 12, 23, 18.5, r=3, obj="rollbot")
    p.rrect("K", 2, 8.5, 22, 14, r=2.5, obj="meat")
    for x, y in ((4, 10), (8, 9), (12, 10), (16, 9), (19, 10.5), (6, 12), (14, 12)):
        p.rect("k", x, y, x + 1.5, y + 0.8, obj=False)
    p.line("y", (3, 12), (5.5, 10.5), (8, 12.5), (10.5, 10.5), (13, 12.5), (15.5, 10.5), (18, 12.5),
           (20.5, 10.8), w=1.4)
    for x, y in ((4.5, 9), (11, 8.5), (17, 9.5)):
        p.rect("m", x, y, x + 2, y + 1.2, obj=False)
    p.rect("g", 4, 15, 20, 15.8, obj=False)
    return p.pixelate()


@dish("Meatball Sub", "meatball sub", "meatball sandwich", "meatball hero", "meatball hoagie",
      "meatball grinder", "meatball parm", "chicken parm sub")
def meatball_sub():
    p = Pen()
    board(p, 14, 21)
    long_roll(p, 1, 23, 9, 14, ch="g", obj="back")
    for i, x in enumerate((2, 7.5, 13, 18.2)):
        y = 6 if i % 2 else 7
        p.ellipse("K", x, y, x + 5.5, y + 5.5)
        p.ellipse("R", x + 0.5, y + 2.5, x + 5, y + 5.5, obj=False)
        p.dot("k", int(x + 1.5), int(y + 1))
    p.line("c", (2, 10.5), (6, 12), (10, 10.2), (14, 12), (18, 10.5), (22, 11.5), w=1)
    p.rrect("t", 1, 11.5, 23, 17, r=2.5, obj="front")
    p.rect("g", 3, 12.3, 21, 13.1, obj=False)
    dots(p, "l", ((5, 8), (16, 7)))
    return p.pixelate()


@dish("Lobster Roll", "lobster roll", "lobster sandwich", "crab roll", "shrimp roll",
      "connecticut lobster roll", "maine lobster roll")
def lobster_roll():
    p = Pen()
    p.ellipse("u", 0.5, 14, 23.5, 22.5, obj="plate")
    p.ellipse("w", 1.8, 14.6, 22.2, 21.2, obj=False)
    p.rrect("g", 2, 10, 19, 19, r=2, obj="bun")
    p.rect("y", 3, 13, 18, 18, obj=False)
    p.rect("G", 3, 12.5, 18, 13, obj=False)
    for i, box in enumerate(((1.5, 7, 7.5, 12), (6, 5.5, 12, 11), (10.5, 6.5, 16.5, 11.5), (14, 8, 19.5, 12.5))):
        p.ellipse("r", *box)
        p.ellipse("R", box[0] + 0.5, box[1] + 0.3, box[2] - 1.5, box[1] + 2.5, obj=False)
        p.dot("w", int(box[0] + 3), int(box[1] + 3))
    dots(p, "l", ((5, 7), (10, 6), (14, 7), (17, 9), (8, 9)))
    lemon(p, (16, 11, 23.5, 18.5))
    return p.pixelate()


@dish("Grilled Cheese & Tomato Soup", "grilled cheese", "grilled cheese sandwich", "cheese toastie", "toasted cheese")
def grilled_cheese():
    p = Pen()
    bowl(p, body="w", band="u", top=12.5)
    p.ellipse("R", 1.2, 8.5, 22.8, 16)
    p.ellipse("b", 2.5, 11, 11, 15.5, obj=False)
    dots(p, "l", ((5, 11), (8, 12), (4, 13)))
    p.dot("w", 7, 13)
    p.poly("k", (9.5, 14.5), (21, 1.5), (23.5, 13.5), obj="toast")
    p.poly("c", (11.6, 13.5), (20.6, 3.6), (22.3, 12.6), obj=False)
    p.line("y", (13.5, 13.5), (21.2, 6.5), w=1.8)
    p.poly("y", (15, 13.5), (18.5, 11), (17, 17.5), obj="ooze")
    return p.pixelate()


@dish("Club Sandwich", "club sandwich", "blt", "turkey club", "clubhouse sandwich",
      "bacon lettuce tomato", "turkey sandwich", "chicken club")
def club_sandwich():
    p = Pen()
    plate(p, 16, 22.5)
    bands = [("t", 4.5), ("l", 1.4), ("R", 1.4), ("c", 1.2), ("b", 1.5), ("t", 1.2), ("l", 1.3), ("c", 1.2), ("t", 1.8)]
    layered_tri(p, (13, 4), 19.5, 10.5, bands, obj="s1")
    p.line("t", (13, 7), (13, 0.8), w=0.8, obj="pick")
    p.poly("b", (11.5, 0.5), (14.5, 0.5), (14, 2.5), (12, 2.5), obj="pick")
    p.ellipse("m", 0.8, 14, 5, 19.5)
    p.rect("l", 1.8, 15.5, 3.5, 16.2, obj=False)
    return p.pixelate()


@dish("BBQ Ribs", "bbq ribs", "bbq rib", "barbecue rib", "baby back rib", "spare rib", "spareribs",
      "pork rib", "st louis rib", "smoked rib", "beef rib", "dry rub rib", "rack of ribs")
def bbq_ribs():
    p = Pen()
    board(p, 13, 21)
    for x in (3.5, 8, 12.5, 17):
        p.rrect("c", x, 4, x + 2.4, 10, r=1, obj="bones")
        p.rrect("c", x + 1, 15, x + 3.4, 20.5, r=1, obj="bones2")
    p.poly("B", (1.5, 9), (22.5, 7.5), (22, 16.5), (2, 17.5), obj="rack")
    p.poly("b", (2.5, 9.6), (21.5, 8.2), (21.4, 10.5), (2.6, 11.8), obj=False)
    for x in (7, 11.5, 16):
        p.line("K", (x, 9), (x + 0.6, 17), w=0.7)
    p.line("r", (3.5, 10.3), (6, 10.1), w=0.6)
    p.line("r", (12.5, 9.5), (15, 9.3), w=0.6)
    dots(p, "l", ((5, 13), (14, 12), (19, 14)))
    return p.pixelate()


@dish("Brisket", "brisket", "smoked brisket", "beef brisket", "texas brisket", "burnt end",
      "corned beef", "montreal smoked meat", "pastrami")
def brisket():
    p = Pen()
    p.poly("c", (0.5, 12), (21, 10), (23.5, 20.5), (2, 22.5), obj="paper")
    p.line("t", (3, 20.5), (21, 18.5), w=0.6)
    for i in range(4):
        x, y = 2 + i * 1.6, 4 + i * 3.2
        p.rrect("k", x, y, x + 14, y + 5, r=1.2)
        p.rrect("K", x, y, x + 14, y + 1.6, r=0.8, obj=False)
        p.rect("R", x + 0.3, y + 1.6, x + 13.7, y + 2.5, obj=False)
        p.dot("t", int(x + 5), int(y + 3.2))
    herb(p, 18.5, 4.5)
    p.ellipse("p", 18, 7.5, 22.5, 10)
    p.ellipse("y", 19, 15, 22.5, 18)
    return p.pixelate()


@dish("Southern Fried Chicken", "fried chicken", "buttermilk fried chicken", "southern fried chicken",
      "nashville hot chicken", "hot chicken", "crispy fried chicken", "fried drumstick", "kfc")
def southern_fried_chicken():
    p = Pen()
    p.rrect("w", 1, 13, 23, 21.5, r=1, obj="paper")
    for y in (14, 17, 20):
        for x in range(2, 23, 3):
            p.rect("b", x + (1.5 if y == 17 else 0), y, x + 1.5 + (1.5 if y == 17 else 0), y + 1.5, obj=False)
    drumstick(p, 7, 13, ang_right=False)
    drumstick(p, 16.5, 12.5, ang_right=True)
    p.ellipse("p", 7.5, 13.5, 17, 20)
    dots(p, "g", ((10, 15), (13, 17), (15, 15), (9, 18)))
    dots(p, "P", ((12, 15), (11, 18), (14, 19)))
    return p.pixelate()


@dish("Buffalo Wings", "buffalo wing", "chicken wing", "hot wing", "buffalo chicken",
      "honey garlic wing", "lemon pepper wing", "garlic parmesan wing")
def buffalo_wings():
    p = Pen()
    plate(p, 12, 22)
    for x in (2.5, 5):
        p.rrect("l", x, 3, x + 2.2, 15, r=1)
        p.rect("m", x + 0.8, 4, x + 1.3, 14, obj=False)
    for box in ((7, 10, 14.5, 15.5), (12, 8, 19.5, 13.5), (3.5, 13, 11, 18.5), (10, 14, 17.5, 19.5)):
        p.ellipse("p", *box)
        p.ellipse("R", box[0] + 1, box[1] + 2, box[2] - 1, box[3] - 0.5, obj=False)
        p.dot("y", int(box[0] + 2), int(box[1] + 1))
    p.ellipse("w", 16.5, 13, 23, 19, obj="cup")
    p.ellipse("c", 17.3, 13.6, 22.2, 16, obj=False)
    dots(p, "u", ((18, 14), (20, 15), (21, 14)))
    return p.pixelate()


@dish("Meatloaf", "meatloaf", "meat loaf", "turkey meatloaf", "glazed meatloaf")
def meatloaf():
    p = Pen()
    plate(p, 13, 22.5)
    p.rrect("k", 2, 6, 15.5, 16, r=1.5, obj="loaf")
    p.rrect("R", 2, 5, 15.5, 8.5, r=1.5, obj="loaf")
    p.rrect("b", 3, 5.5, 9, 6.5, r=0.5, obj=False)
    for x in (4, 8, 12.5):
        p.rrect("R", x, 8, x + 1.4, 10.5, r=0.6, obj=False)
    dots(p, "K", ((5, 12), (9, 13), (13, 11), (7, 14)))
    for i, x in enumerate((13.5, 17)):
        p.rrect("k", x, 8.5 + i, x + 4.5, 19 + i * 0.3, r=1)
        p.rect("R", x, 8.5 + i, x + 4.5, 10 + i, obj=False)
        dots(p, "K", ((int(x + 2), 13 + i), (int(x + 1), 16)))
    p.ellipse("l", 2.5, 16, 6, 19); p.ellipse("m", 5, 17, 8.5, 20)
    return p.pixelate()


@dish("Roast Turkey", "roast turkey", "thanksgiving turkey", "turkey roast", "roasted turkey",
      "turkey breast", "smoked turkey", "whole turkey", "turkey dinner", "thanksgiving dinner")
def roast_turkey():
    p = Pen()
    p.ellipse("c", 0.5, 13, 23.5, 22.5, obj="platter")
    p.ellipse("w", 1.8, 13.6, 22.2, 21, obj=False)
    for x in (1.5, 18.5):
        p.ellipse("l", x, 14.5, x + 4, 18)
    p.ellipse("p", 3.5, 4.5, 20.5, 18, obj="body")
    p.ellipse("g", 7, 6, 15, 10, obj=False)
    p.ellipse("P", 5, 13, 19, 17, obj=False)
    # drumsticks with paper frills
    for d, x in ((-1, 5.5), (1, 18.5)):
        p.ellipse("P", x - 3, 10, x + 3, 16)
        bx = x + d * 2.5
        p.line("c", (x + d * 1.5, 12), (bx, 8), w=1.2, obj=True)
        p.rrect("w", bx - 1.5, 5, bx + 1.5, 8.5, r=0.6)
        p.rect("c", bx - 1.5, 6, bx + 1.5, 6.6, obj=False)
        p.rect("c", bx - 1.5, 7.3, bx + 1.5, 7.9, obj=False)
    dots(p, "b", ((10, 19), (14, 19)))
    return p.pixelate()


@dish("Roast Chicken", "roast chicken", "roasted chicken", "whole chicken", "rotisserie chicken",
      "lemon chicken", "herb roasted chicken", "spatchcock chicken", "beer can chicken", "cornish hen")
def roast_chicken():
    p = Pen()
    skillet(p, top=11, handle_right=True)
    for x, d in ((4.5, -1), (14.5, 1)):
        p.ellipse("P", x - 3, 9, x + 3, 16)
        p.rrect("c", x + d * 1 - 1, 6.5, x + d * 1 + 1, 9.5, r=0.8)
    p.ellipse("p", 3.5, 5, 15.5, 16.5, obj="bird")
    p.ellipse("g", 6, 6.5, 11.5, 10, obj=False)
    p.ellipse("P", 4.5, 13, 14.5, 16.3, obj=False)
    p.line("P", (9.5, 6), (9.5, 15), w=0.6)
    lemon(p, (12, 12.5, 18.5, 19))
    herb(p, 1.5, 15.5)
    herb(p, 7, 16.5)
    return p.pixelate()


@dish("Steak & Potatoes", "ribeye", "rib eye", "sirloin", "new york strip", "strip steak",
      "t bone", "porterhouse", "filet mignon", "tomahawk steak", "steak and potato", "tri tip")
def steak():
    p = Pen()
    board(p, 11, 21)
    p.rrect("k", 1.5, 5.5, 14.5, 15.5, r=3)
    p.rrect("K", 1.5, 13.5, 14.5, 15.5, r=1, obj=False)
    for x in (3, 6.5, 10):
        p.line("K", (x, 6.5), (x + 3, 13.5), w=1)
    p.rrect("y", 6.5, 3.8, 10.5, 6.8, r=0.6)
    p.dot("l", 8, 4)
    for i, x in enumerate((13, 15.6, 18.2)):
        p.rrect("K", x, 9 - i * 0.5, x + 2.8, 17.5 - i * 0.5, r=0.6)
        p.rrect("r", x + 0.7, 9.8 - i * 0.5, x + 2.1, 16.7 - i * 0.5, r=0.4, obj=False)
    for x, y in ((1.5, 16), (6, 16.5), (18.5, 16)):
        p.poly("y", (x, y + 3.5), (x + 4.5, y + 3.5), (x + 3.5, y), obj=True)
        p.line("k", (x + 0.3, y + 3.4), (x + 3.5, y + 0.2), w=0.7)
    dots(p, "l", ((11, 17), (5, 15)))
    return p.pixelate()


@dish("Pot Roast", "pot roast", "yankee pot roast", "beef roast", "braised beef", "chuck roast", "rump roast", "beef pot roast")
def pot_roast():
    p = Pen()
    p.ellipse("K", 2, 8.5, 22, 15.5)
    p.rrect("k", 4, 5, 15, 12.5, r=2.5)
    p.rrect("K", 5, 9, 14, 10, r=0.5, obj=False)
    p.line("t", (6, 7), (12, 6.5), w=0.6)
    for box in ((14, 7, 18, 10.5), (17.5, 9, 21.5, 12.5)):
        p.rrect("p", *box, r=0.8)
    p.ellipse("y", 2.5, 10.5, 7, 14)
    p.ellipse("y", 12, 11, 16.5, 14)
    herb(p, 9, 11.5)
    pot(p, rim="B", body="b", top=13)
    p.rect("r", 4, 15.5, 5, 18, obj=False)
    return p.pixelate()


@dish("Chicken Fried Steak", "chicken fried steak", "country fried steak", "country fried chicken",
      "chicken fried chicken", "steak and gravy", "pork schnitzel sandwich")
def chicken_fried_steak():
    p = Pen()
    plate(p, 12, 22.5)
    mound(p, "w", 14.5, 22.5, 5.5, 13)
    p.rrect("y", 17.5, 6.5, 19.5, 8, r=0.4, obj=False)
    p.poly("g", (1.5, 11), (4, 7.5), (8, 8), (11, 6), (15, 9), (16.5, 14), (13.5, 19), (8, 18.5),
           (4, 20), (1.5, 16), obj="cutlet")
    p.poly("p", (1.5, 16), (4, 20), (8, 18.5), (13.5, 19), (14.5, 17), (2, 15), obj=False)
    dots(p, "G", ((3, 10), (14, 11), (4, 17), (12, 17)))
    p.poly("c", (3, 9.5), (8, 8.5), (12, 7.5), (14, 10), (13, 13), (11.5, 15.5), (10, 13), (8, 16.5), (6, 13), (4, 14.5), obj=False)
    p.line("w", (5, 10), (10, 9), w=0.7)
    return p.pixelate()


@dish("Chili con Carne", "chili con carne", "beef chili", "texas chili",
      "turkey chili", "white chicken chili", "chilli con carne", "three bean chili", "cincinnati chili")
def chili_con_carne():
    p = Pen()
    p.poly("b", (15, 6), (22.5, 2), (23, 4), (17.5, 9), obj="pep")
    p.rect("m", 21.5, 1, 23, 3, obj="pep")
    bowl(p, body="w", band="b", top=12.5)
    p.ellipse("B", 1.2, 9, 22.8, 16)
    for x, y in ((4, 12), (8, 14), (15, 13.5), (19, 12), (11, 11.5)):
        p.ellipse("R", x, y, x + 2.5, y + 1.6, obj=False)
    for a, b in (((6, 10.5), (9, 11.5)), ((13, 10), (16, 11)), ((15, 14), (18, 14.5)), ((4, 13.5), (6.5, 14.5))):
        p.line("y", a, b, w=0.9)
    p.ellipse("w", 8.5, 9, 14.5, 12.5)
    p.ellipse("c", 9.5, 10.5, 13, 12.3, obj=False)
    dots(p, "l", ((12, 9), (7, 12), (17, 12), (20, 14)))
    return p.pixelate()


@dish("Clam Chowder", "clam chowder", "new england clam chowder", "bread bowl", "corn chowder",
      "chowder", "seafood chowder", "fish chowder", "boston clam chowder")
def clam_chowder():
    p = Pen()
    p.ellipse("k", 13, 1.5, 22.5, 7.5, obj="lid")
    p.ellipse("t", 14.3, 2.3, 21.2, 5.5, obj=False)
    p.ellipse("k", 1.5, 7, 22.5, 22.5, obj="boule")
    p.ellipse("t", 3.5, 15, 10, 19, obj=False)
    p.line("K", (8, 18.5), (11, 17), w=0.6)
    p.line("K", (14, 19), (17, 17.5), w=0.6)
    p.ellipse("K", 3.5, 7.8, 20.5, 13.6, obj=False)
    p.ellipse("c", 4.2, 8.4, 19.8, 13.2, obj="soup")
    dots(p, "t", ((7, 10), (12, 11), (16, 10), (9, 12)))
    dots(p, "y", ((10, 9), (15, 12)))
    dots(p, "l", ((8, 11), (13, 9), (17, 11), (11, 10)))
    return p.pixelate()


@dish("Jambalaya", "jambalaya", "cajun rice", "creole rice", "dirty rice", "chicken and sausage jambalaya",
      "shrimp jambalaya")
def jambalaya():
    p = Pen()
    mound(p, "p", 2.5, 21.5, 4.5, 15, obj="rice")
    dots(p, "P", ((5, 10), (9, 13), (15, 8), (19, 12), (12, 14), (7, 7), (17, 14)))
    dots(p, "y", ((6, 12), (13, 7), (18, 10), (10, 10)))
    p.poly("b", (3.5, 12.5), (7.5, 11), (8, 13.5), (4, 14.5))
    p.poly("b", (15.5, 11), (19.5, 10.5), (19.5, 13), (15.5, 13.5))
    p.rect("r", 4.5, 12.3, 6.5, 12.9, obj=False)
    p.rect("r", 16.5, 11.2, 18.5, 11.8, obj=False)
    shrimp(p, 11.5, 8, 1.6)
    dots(p, "l", ((6, 7), (12, 12), (19, 8), (8, 10), (15, 14), (17, 6)))
    pot(p, rim="S", body="S", top=14)
    p.rect("s", 4, 16.5, 20, 17.2, obj=False)
    return p.pixelate()


@dish("Gumbo", "gumbo", "seafood gumbo", "chicken and sausage gumbo", "okra gumbo", "file gumbo",
      "etouffee", "crawfish etouffee", "shrimp etouffee")
def gumbo():
    p = Pen()
    bowl(p, body="w", band="u", top=12.5)
    p.ellipse("k", 1.2, 9, 22.8, 16)
    p.ellipse("K", 2.5, 12.5, 21.5, 15.8, obj=False)
    mound(p, "w", 7.5, 16.5, 5, 12)
    dots(p, "c", ((10, 7), (13, 8), (9, 10), (14, 10)))
    p.dot("l", 11, 6); p.dot("l", 12, 5)
    p.ellipse("B", 2.5, 11, 6.5, 13.5); p.ellipse("B", 17.5, 11.5, 21.5, 14)
    shrimp(p, 5.5, 13.5, 0.9, flip=True)
    p.rect("m", 15, 13.5, 17, 15, obj=True); p.dot("l", 15, 13)
    dots(p, "l", ((9, 14), (20, 11), (4, 11)))
    return p.pixelate()


@dish("Shrimp & Grits", "shrimp and grits", "shrimp n grits", "grits", "cheesy grits", "shrimp grits",
      "polenta and shrimp")
def shrimp_and_grits():
    p = Pen()
    bowl(p, body="S", band="s", top=12.5)
    p.ellipse("y", 1.2, 9, 22.8, 16)
    p.ellipse("c", 3, 12, 11, 15, obj=False)
    shrimp(p, 7.5, 9.5, 1.7, ch="r", tail="R")
    shrimp(p, 16, 10, 1.7, ch="r", tail="R", flip=True)
    p.rect("b", 11, 13, 13, 14.5, obj=True)
    p.rect("b", 3, 13, 5, 14, obj=False)
    dots(p, "l", ((3, 11), (12, 11), (20, 13), (9, 14), (17, 14), (14, 13)))
    return p.pixelate()


@dish("Chicken Pot Pie", "pot pie", "chicken pot pie", "turkey pot pie", "beef pot pie",
      "chicken pie", "steak pie", "tourtiere", "meat pie")
def chicken_pot_pie():
    p = Pen()
    p.poly("w", (1.5, 13), (22.5, 13), (20, 21.5), (4, 21.5), obj="dish")
    p.rect("u", 2.2, 16, 21.8, 17.2, obj=False)
    p.ellipse("g", 1, 5, 23, 15.5, obj="crust")
    for i in range(9):
        x = 1.5 + i * 2.4
        y = 9.6 + 4.2 * (1 - ((x - 12) / 11) ** 2) ** 0.5
        p.ellipse("t", x - 1.1, y - 0.9, x + 1.3, y + 1.1, obj="crust")
    p.ellipse("y", 6, 6.5, 13, 9, obj=False)
    for a, b in (((8, 10), (10, 8.5)), ((12, 9.5), (14, 8)), ((10, 12.5), (12, 11)), ((15, 11.5), (17, 10))):
        p.line("G", a, b, w=0.8)
    # slice cut away on the right showing filling
    p.poly("y", (14, 12.5), (21, 11), (22, 14), (15.5, 15.5), obj="fill")
    dots(p, "m", ((16, 13), (19, 12), (18, 14)))
    dots(p, "p", ((17, 13), (20, 13)))
    return p.pixelate()


@dish("Casserole", "casserole", "green bean casserole", "tuna casserole", "tuna noodle casserole",
      "baked ziti", "chicken casserole", "hotdish", "hot dish", "tater tot hotdish", "king ranch chicken",
      "chicken divan", "broccoli casserole", "funeral potato")
def casserole():
    p = Pen()
    p.line("s", (16, 1), (19.5, 8), w=1.4, obj="spoon")
    p.ellipse("s", 14, 6.5, 19, 10, obj="spoon")
    p.rrect("w", 0.8, 8, 23.2, 21, r=1.5, obj="dish")
    p.rect("b", 1.5, 18.2, 22.5, 19.2, obj=False)
    p.rrect("g", 1.8, 8.8, 22.2, 17, r=1.2, obj="top")
    for a, b in (((3.5, 10.5), (7, 12)), ((8, 14), (12, 14.8)), ((14.5, 11), (18, 12.5)), ((17, 15), (21, 15.2)), ((3, 15.5), (5, 14))):
        p.line("l", a, b, w=1.5, obj=True)
    for x, y in ((6, 9.8), (10.5, 11.5), (15, 13.8), (19.5, 10), (4, 13), (12.5, 9.8), (20, 13.5), (8.5, 16)):
        p.line("k", (x, y), (x + 1.8, y + 0.6), w=1)
        p.dot("K", int(x + 1), int(y + 1))
    return p.pixelate()


@dish("Mac & Cheese", "mac and cheese", "macaroni and cheese", "mac n cheese", "mac and cheez",
      "baked mac", "macaroni cheese", "kraft dinner", "cheesy macaroni", "lobster mac")
def mac_and_cheese():
    p = Pen()
    p.line("s", (16, 1), (19, 8.5), w=1.3, obj="spoon")
    bowl(p, body="u", band="w", top=12.5)
    p.ellipse("p", 1.2, 8.5, 22.8, 16, obj="sauce")
    p.ellipse("g", 2, 9, 22, 15.2, obj=False)
    pieces = ((2.5, 11), (7, 9.5), (12, 10.5), (16.5, 10), (5, 13), (10, 13), (15.5, 12.8), (9, 8), (14, 8))
    for i, (x, y) in enumerate(pieces):
        pts = ((x, y + 2), (x + 1, y + 0.5), (x + 2.5, y), (x + 3.8, y + 0.7))
        p.line("G", *[(a + 0.3, b + 0.8) for a, b in pts], w=1.4)
        p.line("y", *pts, w=1.3)
        p.dot("c", int(x + 2), int(y))
    return p.pixelate()


@dish("Cornbread", "cornbread", "skillet cornbread", "corn bread", "johnnycake", "johnny cake",
      "corn muffin", "spoonbread", "hush puppy", "hushpuppy")
def cornbread():
    p = Pen()
    p.rrect("S", 18, 11, 24, 13.5, r=0.8, obj="pan")
    p.ellipse("S", 0.5, 6, 20.5, 20, obj="pan")
    p.ellipse("S", 0.5, 8, 20.5, 21.5, obj="pan")
    p.ellipse("g", 2, 7.2, 19, 18.5, obj="bread")
    p.ellipse("y", 4, 8.2, 11, 11.5, obj=False)
    # one wedge already served
    p.pie("S", (2, 7.2, 19, 18.5), 0, 55, obj=False)
    p.line("G", (10.5, 12.8), (19, 12.8), w=0.7)
    p.line("G", (10.5, 12.8), (14.5, 18.2), w=0.7)
    p.line("G", (10.5, 7.4), (10.5, 12.8), w=0.6)
    p.line("G", (2.2, 12.8), (10.5, 12.8), w=0.6)
    p.rrect("y", 5.5, 9.5, 10, 12.5, r=0.6)
    p.rect("w", 6, 9.8, 8, 10.5, obj=False)
    p.rrect("G", 6, 15.5, 9, 16.3, r=0.3, obj=False)
    return p.pixelate()


@dish("Caesar Salad", "caesar salad", "caesar", "chicken caesar", "kale caesar", "romaine salad")
def caesar_salad():
    p = Pen()
    bowl(p, body="k", band="K", top=12)
    for box, ch in (((1.5, 5, 9, 13), "l"), ((8, 3, 16, 12), "m"), ((14.5, 4.5, 22.5, 13), "l"),
                    ((4, 8, 12, 14), "m"), ((12, 8, 20, 14), "l")):
        p.ellipse(ch, *box)
    for a, b in (((5, 6.5), (6, 12)), ((12, 4.5), (12, 11)), ((18.5, 6), (18, 12))):
        p.line("y", a, b, w=0.6)
    for x, y in ((3.5, 9), (13, 9.5), (16.5, 5.5), (8.5, 5.5)):
        p.rrect("g", x, y, x + 3.4, y + 3.2, r=0.4)
        p.rect("y", x + 0.4, y + 0.4, x + 1.6, y + 1.4, obj=False)
    for a, b in (((7.5, 11.5), (11, 11)), ((15.5, 12), (19.5, 12.5))):
        p.line("w", a, b, w=1)
    lemon(p, (17, 7, 23.5, 13.5))
    return p.pixelate()


@dish("Cobb Salad", "cobb salad", "cobb", "chef salad", "chefs salad", "wedge salad", "chopped salad")
def cobb_salad():
    p = Pen()
    p.ellipse("S", 0.5, 7, 23.5, 21.5, obj="bowl")
    p.ellipse("l", 1.8, 7.8, 22.2, 19)
    rows = (("y", "w"), ("b", "B"), ("l", "m"), ("R", "r"), ("c", "u"))
    for i, (ch, fl) in enumerate(rows):
        x = 4 + i * 3.4
        p.poly(ch, (x, 8.5), (x + 3, 8.5), (x + 2.5, 18.5), (x - 0.5, 18.5), obj=True)
        dots(p, fl, ((int(x + 1), 11), (int(x + 1), 15)))
    p.ellipse("m", 1.8, 11, 4.5, 15, obj=False)
    p.ellipse("m", 20.5, 11, 22.2, 15, obj=False)
    return p.pixelate()


@dish("Poutine", "poutine", "cheese curd fries", "gravy fries", "disco fries", "chips and gravy",
      "loaded fries", "chili cheese fries")
def poutine():
    p = Pen()
    for x, y, h in ((3.5, 4, 8), (6.5, 2.5, 9), (10, 3.5, 8), (13.5, 1.5, 9), (17, 3, 8), (19.5, 5, 6)):
        p.rect("y", x, y, x + 2.4, y + h)
        p.rect("g", x, y, x + 2.4, y + 0.8, obj=False)
    p.poly("w", (1, 12), (23, 12), (20.5, 21.5), (3.5, 21.5), obj="dish")
    p.rect("b", 1.6, 14.5, 22.4, 15.5, obj=False)
    p.rect("b", 2.6, 18, 21.4, 19, obj=False)
    p.ellipse("k", 2, 8.5, 22, 14, obj="gravy")
    for x, y in ((3, 8), (9.5, 9), (15.5, 7.5)):
        p.rrect("w", x, y, x + 5.5, y + 4, r=1.5)
        p.rect("c", x + 1, y + 2.8, x + 4.5, y + 3.6, obj=False)
    p.line("k", (4, 10.5), (6.5, 9.5), (8.5, 11), w=1)
    p.line("k", (16, 10), (19, 9), w=1)
    return p.pixelate()


@dish("Corn Dog", "corn dog", "corndog", "pogo", "corny dog", "pronto pup")
def corn_dog():
    p = Pen()
    p.line("t", (3, 22), (10, 14), w=1.3, obj=True)
    p.line("g", (8.5, 15.5), (19, 4.5), w=6.5, obj="dog")
    p.ellipse("g", 5.5, 12.5, 11.5, 18.5, obj="dog")
    p.ellipse("g", 16, 1.5, 22, 7.5, obj="dog")
    p.line("y", (9, 12.5), (16.5, 4.5), w=1.2)
    p.line("G", (11.5, 17), (20, 8), w=1)
    p.line("R", (8, 15.5), (10.5, 13), (11, 15.5), (13.5, 12), (14, 14.5), (16.5, 10), (17, 12.5),
           (19, 9), w=0.9)
    return p.pixelate()


@dish("Chicken Tenders", "chicken tender", "chicken finger", "chicken strip", "chicken nugget",
      "nugget", "chicken goujon", "popcorn chicken", "crispy chicken strip")
def chicken_tenders():
    p = Pen()
    for i, (x, y, a) in enumerate(((3, 4, 1.5), (8, 2.5, -0.5), (13, 3.5, -2))):
        p.poly("p", (x, y + 1), (x + 3, y), (x + 4.2 + a * 0.3, y + 11), (x + 0.8 + a * 0.3, y + 11.5), obj=f"t{i}")
        p.ellipse("p", x - 0.3, y - 1, x + 3.3, y + 2, obj=f"t{i}")
        dots(p, "g", ((int(x + 1), int(y + 2)), (int(x + 2), int(y + 6)), (int(x + 1), int(y + 9))))
    p.ellipse("w", 16, 6.5, 23, 12.5, obj="cup")
    p.ellipse("g", 16.8, 7, 22.2, 9.5, obj=False)
    basket(p, top=12, ch="b", stripe="B")
    p.rect("w", 2, 12, 22, 13, obj=False)
    return p.pixelate()


@dish("Crab Cakes", "crab cake", "crabcake", "maryland crab cake", "fish cake", "salmon cake",
      "salmon patty", "salmon croquette", "codfish cake")
def crab_cakes():
    p = Pen()
    p.ellipse("S", 0.5, 11, 23.5, 22, obj="plate")
    p.ellipse("s", 1.8, 11.6, 22.2, 20.5, obj=False)
    for i, (x, y) in enumerate(((2, 9), (10, 11))):
        g = f"c{i}"
        p.rect("p", x, y + 2.5, x + 10, y + 6, obj=g)
        p.ellipse("p", x, y + 4, x + 10, y + 8, obj=g)
        p.ellipse("g", x, y, x + 10, y + 5, obj=g)
        dots(p, "G", ((x + 2, y + 2), (x + 5, y + 1), (x + 7, y + 3), (x + 4, y + 3)))
        dots(p, "l", ((x + 3, y + 1), (x + 6, y + 3)))
    p.ellipse("c", 4.5, 7.5, 9.5, 11)
    p.dot("R", 6, 9)
    lemon(p, (15, 4.5, 22.5, 12))
    return p.pixelate()


@dish("Loaded Baked Potato", "baked potato", "loaded baked potato", "jacket potato", "loaded potato",
      "twice baked potato", "stuffed potato", "potato skin")
def loaded_baked_potato():
    p = Pen()
    p.poly("s", (0.5, 15), (4, 9), (20, 9), (23.5, 15), (21, 21.5), (3, 21.5), obj="foil")
    dots(p, "w", ((3, 15), (6, 19), (19, 18), (21, 15), (12, 20)))
    p.line("S", (4, 17), (8, 20), w=0.6); p.line("S", (16, 20), (20, 17), w=0.6)
    p.ellipse("k", 3, 6, 21, 17, obj="spud")
    p.ellipse("c", 5, 7, 19, 14, obj=False)
    p.ellipse("y", 6, 7.5, 18, 13, obj=False)
    p.ellipse("w", 8, 3, 16, 9)
    p.ellipse("c", 9.5, 6, 14.5, 8.5, obj=False)
    dots(p, "b", ((6, 10), (17, 9), (10, 11), (14, 12), (8, 12)))
    dots(p, "l", ((9, 4), (12, 3), (14, 5), (7, 9), (16, 11), (11, 9)))
    return p.pixelate()


@dish("Tater Tots", "tater tot", "tatertot", "potato puff", "potato gem", "potato tot")
def tater_tots():
    p = Pen()
    p.poly("w", (2, 12), (22, 12), (20.5, 21.5), (3.5, 21.5), obj="tray")
    for x in (5, 9, 13, 17):
        p.rect("b", x, 12.5, x + 2, 21, obj=False)
    tots = ((3, 9), (7.5, 8), (12, 9), (16.5, 8.5), (5, 5), (9.5, 4.5), (14, 5), (18.5, 10))
    for i, (x, y) in enumerate(tots):
        g = f"t{i}"
        p.rrect("g", x, y, x + 4.5, y + 4, r=1.2, obj=g)
        p.ellipse("y", x + 0.3, y + 0.3, x + 1.8, y + 3.7, obj=False)
        p.dot("G", int(x + 3), int(y + 2))
    p.ellipse("R", 17, 2.5, 22, 6)
    return p.pixelate()


@dish("Deviled Eggs", "deviled egg", "devilled egg", "stuffed egg", "egg mayonnaise", "russian egg")
def deviled_eggs():
    p = Pen()
    p.ellipse("S", 0.5, 11, 23.5, 22, obj="plate")
    p.ellipse("s", 1.8, 11.6, 22.2, 20.5, obj=False)
    for x, y in ((1, 9), (12, 9)):
        p.ellipse("w", x, y + 1, x + 11, y + 9.5)
        p.ellipse("c", x + 0.5, y + 6.5, x + 10.5, y + 9.5, obj=False)
        p.ellipse("y", x + 2.3, y - 1.5, x + 8.7, y + 5.5)
        p.line("g", (x + 3.3, y + 3.5), (x + 7.7, y + 3.5), w=0.7)
        p.line("g", (x + 3.8, y + 1), (x + 7.2, y + 1), w=0.7)
        p.dot("R", int(x + 4), int(y + 2)); p.dot("R", int(x + 7), int(y)); p.dot("R", int(x + 6), int(y + 4))
        p.dot("m", int(x + 5), int(y - 1.5))
    p.ellipse("l", 8.5, 17, 15.5, 20.5)
    p.dot("m", 11, 18)
    return p.pixelate()
