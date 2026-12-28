#!/usr/bin/env python3
"""Draws the leaf that falls into a new terminal (terminal/leaf.frames), and only that.
Run it after changing the leaf or its path:  python3 docs/make-leaf.py   (needs Pillow)

Each frame is ROWS lines of text in coloured half blocks, so terminal/hello only has to print them.
Preview as a picture instead:  python3 docs/make-leaf.py sheet.png"""
import math, os, random, sys
from PIL import Image, ImageDraw

COLS, ROWS = 76, 14                     # the canvas, in characters; a character is two pixels tall
FALL, SHINE = 30, 9                     # frames: falling, then a glint of light over it
REST = (15.5, 13.6)                     # where it lands (pixels), and how big it is
SIZE = 12.6
# Half a maple leaf, from the tip round to the stem; the other half is its mirror
HALF = [(0, -1), (.10, -.76), (.20, -.66), (.36, -.74), (.30, -.50), (.26, -.28), (.40, -.38), (.52, -.56), (.60, -.44),
        (.76, -.50), (.96, -.46), (.88, -.30), (.98, -.14), (.80, -.02), (.56, .16), (.46, .27), (.60, .44), (.34, .42), (.05, .36)]
VEINS = [(0, -.74), (.44, -.36), (.72, -.28), (.36, .30)]
TOP, MID, LOW, VEIN = (250, 196, 112), (238, 120, 78), (190, 50, 76), (255, 214, 150)

def mix(a, b, t): return tuple(a[i] + (b[i] - a[i]) * t for i in range(3))

def leaf(cx, cy, size, angle, flip, glint=None, fade=1.0, veins=True):
    """Pixels {(x, y): colour}. flip: 1 = facing you, 0 = edge on, -1 = its back"""
    k = 8; W, H = COLS * k, ROWS * 2 * k; ca, sa = math.cos(angle), math.sin(angle)
    def at(x, y):
        x *= flip; return ((cx + (x * ca - y * sa) * size) * k, (cy + (x * sa + y * ca) * size) * k)
    shape = Image.new("L", (W, H)); d = ImageDraw.Draw(shape)
    d.polygon([at(x, y) for x, y in HALF] + [at(-x, y) for x, y in reversed(HALF[1:])], fill=255)
    stem = Image.new("L", (W, H)); s = ImageDraw.Draw(stem)
    s.line([at(0, .3), at(.02, .62), at(.10, .98)], fill=255, width=max(3, int(size * k * .085)))
    vein = Image.new("L", (W, H)); v = ImageDraw.Draw(vein)
    for x, y in VEINS:
        for m in ((1, -1) if x else (1,)): v.line([at(0, .34), at(x * m, y)], fill=255, width=max(2, int(k * .62)))
    small = [i.resize((COLS, ROWS * 2), Image.BOX).load() for i in (shape, stem, vein)]
    out = {}
    for y in range(ROWS * 2):
        for x in range(COLS):
            a, b = small[0][x, y], small[1][x, y]
            if a < 118 and b < 90: continue
            # back to the leaf's own coordinates: light comes from the top left, and it folds along the middle
            dx, dy = (x + .5 - cx) / size, (y + .5 - cy) / size
            u, w = (dx * ca + dy * sa) / (flip or .01), -dx * sa + dy * ca
            if a < 118: c = (160, 74, 70)
            else:
                t = min(1, max(0, (w + 1) / 1.5 + u * .12))
                c = mix(TOP, MID, t * 2) if t < .5 else mix(MID, LOW, t * 2 - 1)
                c = mix(c, (120, 24, 58), .20 if (u > 0) == (flip > 0) else 0)
                if veins: c = mix(c, VEIN, small[2][x, y] / 255 * .42)
                if flip < 0: c = mix(c, (110, 40, 60), .25)
                if glint is not None: c = mix(c, (255, 246, 226), max(0, 1 - abs((x + y * .8) - glint) / 4.2) * .55)
            out[x, y] = tuple(int(n * fade) for n in c)
    return out

def frames():
    rnd = random.Random(4)
    small = [(rnd.uniform(24, 70), rnd.uniform(-16, 2), rnd.uniform(1.9, 2.7), rnd.uniform(0, 6), rnd.uniform(.7, 1.1)) for _ in range(5)]
    for i in range(FALL + SHINE):
        t = min(1, i / (FALL - 1)); e = 1 - (1 - t) ** 2.4          # quick at first, then settling
        px = {}
        for x, y, s, a, v in small:                                 # a few small ones blow past
            if t < 1: px.update(leaf(x - 46 * t * v, y + 44 * t * v, s, a + t * 7 * v, math.cos(a + t * 9), veins=False, fade=.85))
        sway = math.sin(t * math.pi * 2.5) * (1 - t)
        glint = None if i < FALL else -4 + (i - FALL + 1) * 6.2
        px.update(leaf(REST[0] + 50 * (1 - e) + 7 * sway, REST[1] - 25 * (1 - e) + 3 * abs(sway), SIZE,
                       2.6 * (1 - e) + .55 * sway, math.cos((1 - e) * math.pi * 2.0) if t < 1 else 1, glint))
        yield px

def text(px):
    lines = []
    for r in range(ROWS):
        out, col, now = "", 0, None
        for x in range(COLS):
            a, b = px.get((x, r * 2)), px.get((x, r * 2 + 1))
            if not a and not b: continue
            if col != x: out += f"\x1b[{x + 1}G"
            fg, bg, ch = (a, b, "▀") if a else (b, None, "▄")
            style = ("" if bg else "49;") + "38;2;%d;%d;%d" % fg + (";48;2;%d;%d;%d" % bg if bg else "")
            if style != now: out += f"\x1b[{style}m"; now = style
            out += ch; col = x + 1
        lines.append(out + ("\x1b[0m" if out else ""))
    return "\n".join(lines) + "\n"

if __name__ == "__main__":
    every = list(frames())
    if len(sys.argv) > 1:
        z = 5; pick = every[::4] + [every[-4], every[-1]]; sheet = Image.new("RGB", (COLS * z * 3 + 20, (ROWS * 2 * z + 10) * -(-len(pick) // 3)), (15, 20, 22)); d = ImageDraw.Draw(sheet)
        for n, px in enumerate(pick):
            ox, oy = n % 3 * (COLS * z + 10), n // 3 * (ROWS * 2 * z + 10)
            for (x, y), c in px.items(): d.rectangle((ox + x * z, oy + y * z, ox + x * z + z - 1, oy + y * z + z - 1), fill=c)
        sheet.save(sys.argv[1])
    else:
        path = os.path.join(os.path.dirname(os.path.realpath(__file__)), "..", "terminal", "leaf.frames")
        open(path, "w").write("".join(text(px) for px in every))
