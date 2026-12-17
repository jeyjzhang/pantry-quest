"""Drawing kit for Pantry Quest signature dish sprites (style B).

Every dish is a function that draws onto a Pen with simple shapes in sprite-pixel
coordinates (the canvas is 24x24; x grows right, y grows down) and returns p.pixelate().
Register it with @dish(label, keywords...) so the exporter and sheet pick it up.

PALETTE (one letter each; no other colours exist)
  o outline cocoa   c cream        w white        p pumpkin      P dark pumpkin
  g gold            G dark gold    m moss green   M dark moss    b berry red
  B dark berry      k crust brown  K dark brown   t tan          s steel grey
  S dark steel      l fresh green  y butter       r salmon pink  R dark salmon/red
  v plum            u dusk blue

PEN PRIMITIVES (all take obj=...; see "objects" below)
  p.ellipse(ch, x0, y0, x1, y1)        p.rect(ch, x0, y0, x1, y1)
  p.rrect(ch, x0, y0, x1, y1, r=1)     p.poly(ch, (x, y), (x, y), ...)
  p.pie(ch, (x0, y0, x1, y1), a0, a1)  angles in degrees, 0 = right, clockwise; 180..360 = top half
  p.line(ch, (x, y), (x, y), ..., w=1) thick line (obj=False by default)
  p.dot(ch, x, y)                       a single pixel (never outlined)

OBJECTS AND OUTLINES
  pixelate() outlines the silhouette, shades bottom edges, and draws an outline
  wherever an object overlaps something drawn earlier. Each shape is its own object
  by default (obj=True). Use obj="name" to join several shapes into one object (a bun
  and its pleats, a pot's rim and body), obj=False for surface detail that should
  not be outlined (stripes, highlights, sauce on top of food). Draw back to front.

LESSONS (from reviewing earlier rounds)
  * A dish reads at 24px only through ONE signature detail: rib bones, a fried egg,
    a soup spoon, a lime wedge, nori, a split pot, candles, latte art. "Stuff in a
    bowl" never reads, however well drawn. Decide the signature before drawing.
  * Vary the vessel: stone pot, clay pot, steamer, dark bowl, white bowl, plate,
    board, skillet, glass, mug, basket, paper wrap, baking dish.
  * Fewer, bigger pieces beat many small ones: 3-5 big pieces and one sauce colour.
  * Light food goes in a dark vessel (and the reverse) so it doesn't merge.
  * No thin floating lines (steam): outlining turns them into ghost eyes.
  * A round dark blob with a light centre reads as an eye; two make a face. Avoid.
  * Thin lines under ~0.6 wide vanish; details under 1px vanish.
  * Leave a 1px margin: draw inside x 0.5..23.5 so the outline fits.
  * Small curly things (shrimp, mussels) drawn as outlined thin strokes turn into dark
    noise. Draw them filled, and cut the hole in the colour underneath with obj=False.
  * Several outlined dark dollops on a light base read as a face (injera). Flat colour
    patches with obj=False read as food.
  * Two eggs side by side read as eyes: use one egg, or overlap them.
  * Drinks are told apart by vessel first (cup, demitasse, mason jar, stein, V glass,
    boba cup, teapot), then by colour and garnish.
  * Keywords: whole dish names only. No sauce or seasoning words that name other dishes
    ("oyster sauce", "chipotle in adobo", "Tajín", "braised in red wine").
"""
import random
from shapes import Pen, PAL, bowl as _bowl

REGISTRY = {}


class Dish:
    def __init__(self, fn, label, keywords):
        self.id, self.fn, self.label, self.keywords = fn.__name__, fn, label, keywords


def dish(label, *keywords):
    """@dish("Pad Thai", "pad thai", "phad thai") -- keywords are matched as whole words in
    recipe titles/tags (lower-case, letters and spaces only; plurals are handled for you,
    so give the singular). Keep them specific to THIS picture."""
    def deco(fn):
        assert fn.__name__ not in REGISTRY, f"duplicate dish id {fn.__name__}"
        REGISTRY[fn.__name__] = Dish(fn, label, list(keywords))
        return fn
    return deco


# --- vessels -----------------------------------------------------------------------
def bowl(p, body="w", band="u", top=13):
    """Rounded bowl from y=top down to y=22. Call it first, then draw the food surface
    ellipse, e.g. p.ellipse(ch, 1.2, top - 3.5, 22.8, top + 3.5), and toppings over that."""
    _bowl(p, body, band, top)


def deep_bowl(p, body="w", band="u", top=11):
    p.poly(body, (2, top), (22, top), (19.5, 21.5), (4.5, 21.5), obj="bowl")
    p.rect(band, 2.6, top + 3, 21.4, top + 4.2, obj=False)
    p.rect(body, 8, 21.5, 16, 22.5, obj="bowl")


def plate(p, y0=14, y1=22, rim="u", inner="w"):
    """Oval plate seen at an angle. Food sits on/above it (draw food after)."""
    p.ellipse(rim, 0.5, y0, 23.5, y1, obj="plate")
    p.ellipse(inner, 1.8, y0 + 0.6, 22.2, y1 - 1.2, obj=False)


def pot(p, rim="k", body="K", top=13, handles=True):
    """Pot/stew vessel. Draw the surface ellipse and food FIRST, then the pot over it."""
    if handles:
        p.rrect(body, 0, top + 1.5, 2.5, top + 3.5, r=0.5, obj="pot")
        p.rrect(body, 21.5, top + 1.5, 24, top + 3.5, r=0.5, obj="pot")
    p.rect(rim, 1, top, 23, top + 1.6, obj="pot")
    p.poly(body, (1.5, top + 1.6), (22.5, top + 1.6), (20, 21.5), (4, 21.5), obj="pot")


def skillet(p, top=12, body="S", inner="s", handle_right=True):
    """Cast-iron pan seen at an angle; draw food after, inside y top+1..top+7."""
    if handle_right:
        p.rrect(body, 18, top + 3, 24, top + 5, r=0.8, obj="pan")
    else:
        p.rrect(body, 0, top + 3, 6, top + 5, r=0.8, obj="pan")
    x0, x1 = (0.5, 19.5) if handle_right else (4.5, 23.5)
    p.ellipse(body, x0, top, x1, top + 9.5, obj="pan")
    p.ellipse(inner, x0 + 1.2, top + 0.8, x1 - 1.2, top + 7.5, obj=False)


def steamer(p, top=12):
    p.rect("k", 1, top, 23, top + 2, obj="st")
    p.rect("t", 1.5, top + 2, 22.5, 21, obj="st")
    p.rect("k", 1.5, top + 4.5, 22.5, top + 5.4, obj=False)


def board(p, y0=12, y1=19, ch="t", grain="k"):
    p.rrect(ch, 0.8, y0, 23.2, y1, r=1, obj="board")
    p.rect(grain, 1.5, y1 - 2, 22.5, y1 - 1.3, obj=False)


def baking_dish(p, top=11, body="w", band="b", depth=8):
    """Rectangular casserole seen at an angle. Draw the food surface after, then call
    dish_front(p, ...) if you want the front wall over the food."""
    p.rrect(body, 0.8, top, 23.2, top + depth, r=1.5, obj="dish")
    p.rect(band, 1.5, top + depth - 3, 22.5, top + depth - 2, obj=False)


def glass(p, x0=6, x1=18, y0=3, y1=21, liquid="p", fill_top=7, rim="c"):
    """Tall glass with liquid. Add straws/garnish/ice after."""
    p.poly(rim, (x0, y0), (x1, y0), (x1 - 1, y1), (x0 + 1, y1), obj="glass")
    p.poly(liquid, (x0 + 0.7, fill_top), (x1 - 0.7, fill_top), (x1 - 1.5, y1 - 0.7), (x0 + 1.5, y1 - 0.7), obj=False)


def mug(p, body="w", liquid="K", x0=4, x1=17, y0=7, y1=21, band=None):
    p.rrect(body, x1 - 1, y0 + 3, x1 + 5, y0 + 10, r=2.5, obj="mug")
    p.rrect("c" if body == "w" else body, x1 + 0.5, y0 + 5, x1 + 3, y0 + 8, r=1, obj=False)
    p.rrect(body, x0, y0, x1, y1, r=1.5, obj="mug")
    p.ellipse(liquid, x0 + 0.8, y0 - 0.6, x1 - 0.8, y0 + 2.4, obj=False)
    if band:
        p.rect(band, x0, y0 + 7, x1, y0 + 8.5, obj=False)


def cup_saucer(p, body="w", liquid="K", top=9):
    p.ellipse(body, 1, 17, 23, 22, obj="saucer")
    p.rrect(body, 16, top + 2, 21.5, top + 7, r=2, obj="cup")
    p.pie(body, (4, top - 3, 18, 20), 0, 180, obj="cup")
    p.rect(body, 4, top, 18, top + 3.5, obj="cup")
    p.ellipse(liquid, 4.8, top - 1, 17.2, top + 2, obj=False)


def basket(p, top=13, ch="t", stripe="k"):
    p.poly(ch, (1.5, top), (22.5, top), (20, 21.5), (4, 21.5), obj="basket")
    p.rect(stripe, 1.8, top + 2.5, 22.2, top + 3.3, obj=False)
    p.rect(stripe, 2.5, top + 5.5, 21.5, top + 6.3, obj=False)


def paper_wrap(p, top=13, ch="c", fold="t"):
    p.poly(ch, (3, top), (21, top), (19, 21.5), (5, 21.5), obj="paper")
    p.line(fold, (5.5, top + 2), (18.5, top + 2), w=0.8)


def jar(p, body="c", lid="k", fill="R", x0=5, x1=19, y0=5, y1=21):
    p.rect(lid, x0 + 1, y0, x1 - 1, y0 + 2.5, obj="lid")
    p.rrect(body, x0, y0 + 2, x1, y1, r=2, obj="jar")
    p.rrect(fill, x0 + 1, y0 + 5, x1 - 1, y1 - 1, r=1.5, obj=False)


def tagine(p, base="p", lid="P", top=12):
    p.ellipse(base, 1, top + 4, 23, top + 9, obj="base")
    p.poly(lid, (3, top + 6), (21, top + 6), (13.5, top - 6), (10.5, top - 6), obj="lid")
    p.ellipse(lid, 10, top - 8, 14, top - 5, obj="lid")


# --- garnish and food pieces --------------------------------------------------------
def dots(p, ch, pts):
    for x, y in pts:
        p.dot(ch, x, y)


def scatter(p, ch, box, n, seed=1):
    """n single-pixel specks inside box, deterministic."""
    rnd = random.Random(seed)
    x0, y0, x1, y1 = box
    for _ in range(n):
        p.dot(ch, int(rnd.uniform(x0, x1)), int(rnd.uniform(y0, y1)))


def lime(p, box, rind="m", flesh="l"):
    """Citrus wedge (top half of box). Lemon: rind="g", flesh="y"."""
    p.pie(rind, box, 180, 360)
    x0, y0, x1, y1 = box
    p.pie(flesh, (x0 + 0.9, y0 + 0.9, x1 - 0.9, y1 - 0.9), 180, 360, obj=False)
    cx, cy = (x0 + x1) / 2, (y0 + y1) / 2
    p.line("c" if flesh == "l" else "w", (cx, cy), (cx - 1.8, cy - 1.8), w=0.5)
    p.line("c" if flesh == "l" else "w", (cx, cy), (cx + 1.8, cy - 1.8), w=0.5)


def fried_egg(p, cx, cy, rx=3.5, ry=2.3):
    p.ellipse("w", cx - rx, cy - ry, cx + rx, cy + ry)
    p.ellipse("g", cx - 1.2, cy - 1, cx + 1.2, cy + 1, obj=False)


def egg_half(p, cx, cy, rx=2.6, ry=2, yolk="p"):
    p.ellipse("w", cx - rx, cy - ry, cx + rx, cy + ry)
    p.ellipse(yolk, cx - 1.1, cy - 0.9, cx + 1.1, cy + 0.9, obj=False)


def herb(p, x, y, ch="l", dark="m"):
    """Small leaf sprig (about 3x3)."""
    p.ellipse(ch, x, y, x + 2.4, y + 1.6, obj=False)
    p.ellipse(dark, x + 1.2, y + 0.8, x + 3.2, y + 2.4, obj=False)


def chopsticks(p, x0=14, y0=1, x1=21, y1=11, ch="k"):
    p.line(ch, (x0, y0), (x1, y1), w=0.8)
    p.line(ch, (x0 + 2, y0), (x1 + 1, y1), w=0.8)


def noodles(p, ch, x0, x1, y, rows=3, gap=1.5, w=0.9, wave=1.2):
    for i in range(rows):
        yy = y + i * gap
        p.line(ch, (x0, yy + wave), ((x0 * 3 + x1) / 4, yy), ((x0 + x1) / 2, yy + wave),
               ((x0 + x1 * 3) / 4, yy), (x1, yy + wave * 0.6), w=w)


def mound(p, ch, x0, x1, top, base, obj=True):
    """Dome of rice/food: rounded top, flat bottom at y=base."""
    h = base - top
    p.pie(ch, (x0, top, x1, top + 2 * h * 0.8), 180, 360, obj=obj)
    p.rect(ch, x0, top + h * 0.8, x1, base, obj=obj)


def slices(p, ch, inner, x0, y0, n, w=2.5, h=6, step=None, rise=0.3):
    """A fanned row of slices (meat, cake, bread)."""
    step = step or w
    for i in range(n):
        x, y = x0 + i * step, y0 - i * rise
        p.rrect(ch, x, y, x + w, y + h, r=0.6)
        if inner:
            p.rrect(inner, x + 0.6, y + 0.9, x + w - 0.6, y + h - 0.9, r=0.4, obj=False)


def skewer(p, x0, y0, x1, y1, pieces, stick="t", size=2.6):
    """Diagonal stick with chunks: pieces is a list of colour letters."""
    p.line(stick, (x0, y0), (x1, y1), w=0.7)
    n = len(pieces)
    for i, ch in enumerate(pieces):
        f = (i + 1) / (n + 1)
        cx, cy = x0 + (x1 - x0) * f, y0 + (y1 - y0) * f
        p.rrect(ch, cx - size / 2, cy - size / 2, cx + size / 2, cy + size / 2, r=0.7)


def straw(p, x0, y0, x1, y1, ch="b"):
    p.line(ch, (x0, y0), (x1, y1), w=1)


def candle(p, x, y, ch="u", flame="g"):
    p.rect(ch, x, y, x + 1, y + 3.5, obj=False)
    p.dot(flame, x, y - 1.5)
