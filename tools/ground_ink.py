"""Hand-inked ground, one 16 m tile: R asphalt, G paving slabs, B grass, A puddles. Mid grey (128) leaves the paint colour alone.
Run: python3 tools/ground_ink.py  ->  game/assets/city/ground_ink.png"""
import math, random
from PIL import Image, ImageDraw, ImageFilter, ImageChops
N, UP = 1024, 2
S = N * UP
M = S / 16.0  # pixels per metre
random.seed(11)

def sheet(v=128): return Image.new("L", (S, S), v)

def wrap(im, draw_fn, box):
    """Draw nine times so nothing is cut at the tile edge."""
    d = ImageDraw.Draw(im)
    x0, y0, x1, y1 = box
    for ox in (-S, 0, S):
        for oy in (-S, 0, S):
            if x1 + ox > 0 and x0 + ox < S and y1 + oy > 0 and y0 + oy < S: draw_fn(d, ox, oy)

def bounds(p, g=20): return min(a for a, _ in p) - g, min(b for _, b in p) - g, max(a for a, _ in p) + g, max(b for _, b in p) + g
def line(im, p, v, w):
    wrap(im, lambda d, x, y: d.line([(a + x, b + y) for a, b in p], fill=v, width=max(1, round(w)), joint="curve"), bounds(p))
def poly(im, p, v):
    wrap(im, lambda d, x, y: d.polygon([(a + x, b + y) for a, b in p], fill=v), bounds(p))
def dot(im, x, y, r, v):
    wrap(im, lambda d, a, b: d.ellipse((x - r + a, y - r + b, x + r + a, y + r + b), fill=v), (x - r, y - r, x + r, y + r))

def walk(x, y, a, steps, step, wobble):
    p = [(x, y)]
    for _ in range(steps):
        a += random.uniform(-wobble, wobble)
        x += math.cos(a) * step; y += math.sin(a) * step
        p.append((x, y))
    return p

def crack(im, x, y, length, v, w):
    a = random.uniform(0, 6.28)
    main = walk(x, y, a, int(length * 5), M * .2, .62)
    for i in range(len(main) - 1): line(im, main[i:i + 2], v, w * (1 - i / len(main) * .75))
    for _ in range(int(length * 1.1)):
        i = random.randrange(len(main) - 1)
        side = walk(*main[i], a + random.choice((-1, 1)) * random.uniform(.7, 1.3), random.randint(2, 6), M * .16, .5)
        line(im, side, v, w * .5)

def blob(x, y, r, wob=.2, n=26, flat=1.0):
    ph = [random.uniform(0, 6.28) for _ in range(3)]
    return [(x + math.cos(t) * r * (1 + wob * math.sin(2 * t + ph[0]) + wob * .6 * math.sin(3 * t + ph[1])),
             y + math.sin(t) * r * flat * (1 + wob * math.sin(2 * t + ph[2]))) for t in [k * 2 * math.pi / n for k in range(n)]]

def tone(im, cx, cy, r, v, gap, big):
    """Halftone that fades out from the middle."""
    k = int(r / gap) + 1
    for i in range(-k, k + 1):
        for j in range(-k, k + 1):
            x, y = cx + (i + (j % 2) * .5) * gap, cy + j * gap * .87
            f = 1 - math.hypot(x - cx, y - cy) / r
            if f > .06: dot(im, x, y, big * min(1, f * 1.5), v)

# ---------- asphalt
road = sheet()
for _ in range(7): poly(road, blob(random.random() * S, random.random() * S, random.uniform(1.3, 2.9) * M, .28), random.choice((121, 134, 137)))
for _ in range(4):  # tar repairs, cut square by the road crew
    x, y, w, h, t = random.random() * S, random.random() * S, random.uniform(1.0, 2.6) * M, random.uniform(.7, 1.5) * M, random.choice((0, math.pi / 2)) + random.uniform(-.05, .05)
    r = lambda a, b: (x + a * math.cos(t) - b * math.sin(t), y + a * math.sin(t) + b * math.cos(t))
    p = [r(-w / 2, -h / 2), r(w / 2, -h / 2), r(w / 2, h / 2), r(-w / 2, h / 2)]
    poly(road, p, 104); line(road, p + p[:2], 76, M * .035)
    line(road, [r(-w / 2 + M * .1, -h / 2 + M * .1), r(w / 2 - M * .3, -h / 2 + M * .1)], 126, M * .025)
for _ in range(5): line(road, walk(random.random() * S, random.random() * S, random.choice((0, 1.57)), 26, M * .16, .2), 92, M * .065)
for _ in range(9): crack(road, random.random() * S, random.random() * S, random.uniform(1.2, 3.4), 82, M * .045)
for _ in range(5): tone(road, random.random() * S, random.random() * S, random.uniform(.5, 1.0) * M, 96, M * .1, M * .046)
for _ in range(520):
    x, y = random.random() * S, random.random() * S
    dot(road, x, y, random.uniform(.008, .022) * M, random.choice((104, 108, 150, 158)))

# ---------- paving: 2 m slabs
slab = sheet()
c = S // 8
for i in range(8):
    for j in range(8):
        v = 128 + random.choice((-9, -5, 0, 0, 3, 7, 9))
        ImageDraw.Draw(slab).rectangle((i * c, j * c, i * c + c, j * c + c), fill=v)
        if random.random() < .3:  # a corner shaded with pen strokes
            sx, sy = random.choice(((0, 0), (1, 0), (0, 1), (1, 1)))
            for k in range(5):
                a = (.12 + k * .085) * c
                cut = lambda q, s: q if s == 0 else c - q
                line(slab, [(i * c + cut(a, sx), j * c + cut(c * .035, sy)), (i * c + cut(c * .035, sx), j * c + cut(a, sy))], v - 22, M * .02)
        if random.random() < .16: crack(slab, i * c + c * random.uniform(.2, .8), j * c + c * random.uniform(.2, .8), 1.1, 88, M * .03)
        for _ in range(random.randint(0, 3)): dot(slab, i * c + random.random() * c, j * c + random.random() * c, random.uniform(.025, .05) * M, random.choice((106, 112, 144)))
for k in range(8):
    line(slab, [(k * c, -9), (k * c, S + 9)], 84, M * .04); line(slab, [(-9, k * c), (S + 9, k * c)], 84, M * .04)
    line(slab, [(k * c + M * .045, -9), (k * c + M * .045, S + 9)], 148, M * .02); line(slab, [(-9, k * c + M * .045), (S + 9, k * c + M * .045)], 148, M * .02)

# ---------- grass
lawn = sheet()
for _ in range(16): poly(lawn, blob(random.random() * S, random.random() * S, random.uniform(.9, 2.2) * M, .3), random.choice((112, 118, 139, 143)))
for _ in range(420):  # tufts: three quick strokes
    x, y, v, h = random.random() * S, random.random() * S, random.choice((92, 98, 104, 158, 166)), random.uniform(.09, .2) * M
    for t in (-.5, 0, .45): line(lawn, [(x + t * M * .05, y), (x + t * h * 1.1, y - h * (1.15 if t == 0 else .9))], v, M * .026)
for _ in range(60): dot(lawn, random.random() * S, random.random() * S, M * .035, 186)

# ---------- puddles, soft edge so the shader can grow them with the rain
wet = sheet(0)
for _ in range(13):
    x, y = random.random() * S, random.random() * S
    poly(wet, blob(x, y, random.uniform(.5, 1.6) * M, .3, 40, .62), 255)
big = Image.new("L", (S * 2, S * 2))
for a in (0, S):
    for b in (0, S): big.paste(wet, (a, b))
wet = big.filter(ImageFilter.GaussianBlur(M * .2)).crop((S // 2, S // 2, S // 2 + S, S // 2 + S))
wet = ImageChops.offset(wet, S // 2, S // 2)

out = Image.merge("RGBA", [i.resize((N, N), Image.LANCZOS) for i in (road, slab, lawn, wet)])
out.save("game/assets/city/ground_ink.png", optimize=True)
prev = Image.new("RGB", (N * 2, N))
r, g, b, a = out.split()
prev.paste(r, (0, 0)); prev.paste(g, (N, 0)); prev.save("/tmp/claude-0/s/501492526652/scratchpad/ink_a.png")
prev.paste(b, (0, 0)); prev.paste(a, (N, 0)); prev.save("/tmp/claude-0/s/501492526652/scratchpad/ink_b.png")
