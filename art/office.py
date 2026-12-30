"""The Department of Fines: a square hall with a window on each side. python art/office.py
Everything hangs from the middle of the floor; a side is drawn as the front one (z = -16) and the game turns it."""
from kit import *
MINT, MINT2, CREAM, WOOD, WOOD2, INK = map(rgb, ("8fc4ae", "6ba692", "f3e6c8", "9a5f38", "c48a56", "2c2a3a"))
TILE, TILE2, RED, BRASS, STEEL, PAPER, LEAF = map(rgb, ("e6dabd", "d3c19c", "c8453a", "e0ac4a", "8d97a6", "fbf6e8", "4f9a5a"))
G = lambda x, y, z, **k: at(x, -z, y, **k)  # Godot coordinates in, Blender matrix out
S, ZO, H = 16, -22.5, 6.5  # half the hall, back of the offices, height
import random as R


def wall(m, p, d, n, w, holes=(), h=H, pal=(MINT, MINT2, CREAM)):
    """Panelled wall from p along d; n faces the room. Holes are (from, to, bottom, top)."""
    ys = sorted({0, .25, 1.05, 1.2, 2.2, 3.2, 4.2, 5.2, h - .3, h, *[q for o in holes for q in o[2:]]}); xs = sorted({*[min(i, w) for i in range(int(w) + 2)], *[q for o in holes for q in o[:2]]})
    for a, b in zip(xs, xs[1:]):
        for c, e in zip(ys, ys[1:]):
            u, v = (a + b) / 2, (c + e) / 2
            if any(o[0] < u < o[1] and o[2] < v < o[3] for o in holes): continue
            col = WOOD if v < .25 else pal[1] if v < 1.05 else WOOD2 if v < 1.2 else WOOD2 if v > h - .3 else mix(pal[2], pal[0], .35)
            P = lambda s, t: V((p[0] + d[0] * s, -(p[1] + d[1] * s), t))
            f = [P(a, c), P(b, c), P(b, e), P(a, e)]
            if (f[1] - f[0]).cross(f[2] - f[0]).dot(V((n[0], -n[1], 0))) < 0: f.reverse()
            m.face(f, col, "solid", .015)


reset()
m = Mesh(1)  # floor, ceiling and beams
for i in range(-S, S):
    for j in range(-S, S): m.face([V((i, -j, 0)), V((i, -j - 1, 0)), V((i + 1, -j - 1, 0)), V((i + 1, -j, 0))], TILE if (i + j) % 2 else TILE2, "floor", .04)
for i in range(-S, S, 2):
    for j in range(-S, S, 2): m.face([V((i, -j, H)), V((i + 2, -j, H)), V((i + 2, -j - 2, H)), V((i, -j - 2, H))], mix(CREAM, MINT, .2), "solid", .02)
for z in (-12, -7, 7, 12): m.box((2 * S, .5, .5), WOOD, G(0, H - .25, z), bev=.06); m.box((.5, 2 * S, .4), WOOD, G(z, H - .2, 0), bev=.06)
for x in (-S, S):
    for z in (-S, S): m.box((.9, .9, H), WOOD2, G(x, H / 2, z), bev=.08)
m.build("hall", ao=.5, dist=2.2, rays=16)

# One wall per window: colours for paint, skirting, plaster, office floor.
PAL = [("8fc4ae", "6ba692", "f3e6c8", "e6dabd"), ("f0a6b4", "cf6f88", "ffeedd", "f3d3cf"), ("8fb4e0", "4f7fb8", "e6eef4", "c9d6e2"), ("b0707a", "8a3f56", "ecd3a4", "b8544a")]
O = [(8.5, 13.4, 1.2, 3.4), (14.2, 17.8, 1.2, 3.4), (18.6, 23.5, 1.2, 3.4)]; GAP = (2.8, 6.2, 0, 3.6); GLASS = [(25, 28, 2.4, 5)]
for k, q in enumerate(PAL):
    pal = [rgb(c) for c in q]; m = Mesh(20 + k)
    wall(m, (-S, -S), (1, 0), (0, 1), 2 * S, O + [GAP] + GLASS, pal=pal); wall(m, (-9, -S - .4), (1, 0), (0, -1), 18, [(a - 7, b - 7, c, e) for a, b, c, e in O], pal=pal)
    for i in range(-9, 9):
        for j in range(7):
            z = -S - .4 - j; e = max(z - 1, ZO)
            if e < z: m.face([V((i, -z, .004)), V((i + 1, -z, .004)), V((i + 1, -e, .004)), V((i, -e, .004))][::1], mix(pal[3], INK, .12 * ((i + j) % 2)), "floor", .04)
    wall(m, (-9, ZO), (0, 1), (1, 0), -ZO - S - .4, pal=pal); wall(m, (9, ZO), (0, 1), (-1, 0), -ZO - S - .4, pal=pal); wall(m, (-9, ZO), (1, 0), (0, 1), 18, pal=pal)
    for i in range(-9, 9, 3): m.face([V((i, S + .4, H)), V((i + 3, S + .4, H)), V((i + 3, -ZO, H)), V((i, -ZO, H))][::-1], mix(pal[2], pal[0], .2), "solid", .02)
    for a, b, c, e in O:  # frames
        x = (a + b) / 2 - S; w = b - a
        for y in (c, e): m.box((w + .3, .62, .16), WOOD, G(x, y, -S - .2), bev=.04)
        for s in (-1, 1): m.box((.16, .6, e - c), WOOD, G(x + s * w / 2, (c + e) / 2, -S - .2), bev=.04)
    for y in (2.4, 5): m.box((3.3, .3, .18), WOOD, G(10.5, y, -S), bev=.04)
    for x in (9, 10.5, 12): m.box((.14, .24, 2.6), WOOD, G(x, 3.7, -S), bev=.03)
    m.box((3, .02, 2.6), rgb("ffe9b0"), G(10.5, 3.7, -S - .12), slot="glow", bev=0)
    # What each clerk keeps in the back.
    B = ZO + .1
    if k == 0:
        for x in (-7.5, -6.6, 6.6, 7.5): m.box((.8, .8, 1.9), STEEL, G(x, .95, ZO + .5), bev=.04); [m.box((.7, .05, .4), mix(STEEL, PAPER, .25), G(x, .3 + .45 * i, ZO + .91), bev=.02) for i in range(4)]
        for x in (-3, 3): m.box((1.5, .06, 1.1), WOOD2, G(x, 3.6, B), bev=.02); m.box((1.3, .07, .9), rgb("bfe0f0"), G(x, 3.6, B + .02), bev=0); m.rock(.28, LEAF, G(x, 3.45, B + .06, s=(1, .2, .7)), rough=0, sub=3)
    if k == 1:  # hearts, flowers and a great many complaints
        for i, x in enumerate((-7, -4.6, 4.6, 7)): m.box((1.6, .5, 2.6), WOOD2, G(x, 1.3, ZO + .4), bev=.04); [m.box((1.3, .4, .1 + .3 * R.random()), mix(PAPER, rgb("f0a6b4"), R.random()), G(x, .5 + .62 * j, ZO + .5), bev=.01) for j in range(4)]
        for x in (-2.6, 0, 2.6): m.rock(.32, rgb("e0506a"), G(x - .15, 4.3, B, s=(1, .2, 1)), rough=0, sub=3); m.rock(.32, rgb("e0506a"), G(x + .15, 4.3, B, s=(1, .2, 1)), rough=0, sub=3); m.cyl(.03, .43, .55, rgb("e0506a"), G(x, 3.95, B, s=(1, .2, 1)), n=16)
    if k == 2:  # numbers, everywhere
        for x in (-6.4, 6.4):
            m.box((3, .2, 2.4), WOOD, G(x, 3.0, B), bev=.05)
            for j in range(5): m.cyl(.025, .025, 2.8, STEEL, G(x, 2.15 + .42 * j, B + .2, ry=math.pi / 2), n=8); [m.rock(.15, (RED, BRASS, LEAF, rgb("4f7fb8"), PAPER)[j], G(x - 1.25 + .28 * q2 + (1.0 if q2 > 2 + j % 3 else 0), 2.15 + .42 * j, B + .2, s=(.7, 1, 1)), rough=0, sub=2) for q2 in range(6)]
        for i in range(5): m.box((.16, .06, 1.2 - .2 * i + .8 * (i % 2)), RED, G(-1.6 + .8 * i, 3.4 + .1 * i, B), bev=.02)
    if k == 3:  # velvet, gold and himself
        for x in (-7.2, -4.2, 4.2, 7.2): m.box((.7, .5, 5.6), rgb("8a1f34"), G(x, 3, ZO + .3), bev=.12); m.box((.9, .6, .25), BRASS, G(x, 5.7, ZO + .3), slot="metal", bev=.05)
        m.box((2.9, .12, 2.5), BRASS, G(0, 4.6, B), slot="metal", bev=.06); m.box((2.5, .14, 2.1), rgb("2f4a5a"), G(0, 4.6, B + .02), bev=0); m.rock(.6, rgb("d99a5a"), G(0, 4.6, B + .1, s=(1.1, .12, 1)), rough=0, sub=4)
        for s in (-1, 1): m.rock(.2, rgb("d99a5a"), G(s * .45, 5.15, B + .1, s=(1, .15, 1)), rough=0, sub=3); m.rock(.1, INK, G(s * .22, 4.7, B + .2, s=(1, .15, 1)), rough=0, sub=3); m.box((.34, .04, .1), INK, G(s * .24, 4.92, B + .2, ry=s * .3), bev=.02)
    m.build("wall%d" % k, ao=.5, dist=1.6, rays=14)
    m = Mesh(40 + k); wall(m, (-S + GAP[0], -S), (1, 0), (0, 1), GAP[1] - GAP[0], h=H, holes=[(0, 4, 3.6, H)], pal=pal); m.build("plug%d" % k)

m = Mesh(5)  # the yard behind a broken wall, and the edge of the hole
R.seed(4); xc = -11.5
for i in range(50):
    t = i / 49 * 10.6; x, y = (xc - 1.7, t) if t < 3.6 else (xc - 1.7 + t - 3.6, 3.6) if t < 7 else (xc + 1.7, 10.6 - t)
    m.rock(R.uniform(.16, .4), mix(CREAM, rgb("b0603f"), R.random()), G(x + R.uniform(-.1, .1), y, -S - .1), rough=.5, seed=i)
m.face([V((-15.6, S, -.01)), V((-9.2, S, -.01)), V((-9.2, S + 9, -.01)), V((-15.6, S + 9, -.01))], rgb("5a5868"), "solid", 0)
for i in range(4): m.box((.14, 2.6, .01), PAPER, G(-14.6 + 2 * i, .005, -S - 5.5), bev=0)
for j in range(9):
    for i in range(8): m.box((.78, .2, .3), mix(rgb("b0603f"), rgb("d08a60"), R.random()), G(-15.4 + .82 * i + (.4 if j % 2 else 0), .16 + .33 * j, -S - 8.8), bev=.02)
for s, x in ((1, -15.7), (-1, -9.1)): m.box((.2, 9, 3), rgb("6f9a5a"), G(x, 1.5, -S - 4.6), bev=.1, var=.08)
m.cyl(.05, .05, 2.4, STEEL, G(-13.3, 1.2, -S - 4), n=10); m.cyl(.45, .45, .05, RED, G(-13.3, 2.5, -S - 3.95, rx=math.pi / 2), n=28); m.cyl(.36, .36, .06, PAPER, G(-13.3, 2.5, -S - 3.94, rx=math.pi / 2), n=28); m.cyl(.06, .06, .5, INK, G(-13.33, 2.5, -S - 3.9), n=6); m.box((.09, .05, .7), RED, G(-13.3, 2.5, -S - 3.88, ry=.78), bev=0)
m.build("yard", ao=.35, dist=.8)
m = Mesh(6)  # wide shutter for the side windows, origin at the top
for i in range(12): m.box((4.95, .07, .19), mix(STEEL, PAPER, .25 if i % 2 else .1), at(0, 0, -.1 - .19 * i), bev=.03, slot="metal")
m.box((4.95, .1, .07), INK, at(0, 0, -2.3), bev=.02); m.build("shutter_side", ao=.3, dist=.15)

m = Mesh(2)  # main counter
m.box((4.2, 1.5, .16), WOOD2, G(0, 1.16, -3.05), bev=.05); m.box((3.9, .9, 1.1), WOOD, G(0, .55, -2.95), bev=.04)
for i in range(5): m.box((.62, .06, .8), WOOD2, G(-1.52 + .76 * i, .56, -2.48), bev=.03)
m.box((4.3, 1.0, .12), INK, G(0, .06, -2.95), bev=.03); m.box((3.6, .5, .55), RED, G(0, 3.9, -2.75), bev=.06)
m.build("counter", ao=.5, dist=.8)

m = Mesh(4)  # queue posts and rope
for i in range(4):
    z = -.2 + 1.5 * i
    m.cyl(.2, .17, .07, BRASS, G(0, .04, z), n=14, slot="metal", bev=.02); m.cyl(.04, .04, .95, BRASS, G(0, .5, z), n=10, slot="metal"); m.rock(.075, BRASS, G(0, 1.0, z), rough=0, sub=2, slot="metal")
    if i < 3:
        for k in range(8): a, b = k / 8, (k + 1) / 8; y = .9 - 1.0 * (a + .06) * (1 - a - .06); m.cyl(.035, .035, .215, RED, G(0, y, z + 1.5 * (a + b) / 2, rx=math.pi / 2 + (.5 - (a + b) / 2) * .72), n=7)
m.build("queue", ao=.3, dist=.5)

m = Mesh(5)  # bench
for i in range(4): m.box((.13, 2.4, .07), WOOD2, G(-.24 + .16 * i, .48, 0), bev=.02)
for i in range(3): m.box((.06, 2.4, .13), WOOD2, G(-.36 - .03 * i, .68 + .17 * i, 0), bev=.02)
for s in (-1, 1): m.box((.62, .08, .44), INK, G(-.04, .22, s), bev=.02); m.box((.07, .08, .7), INK, G(-.38, .7, s), bev=.02)
m.build("bench", ao=.5, dist=.4)

m = Mesh(6)  # tired plant
m.cyl(.24, .33, .5, RED, G(0, .25, 0), n=14, bev=.03); m.cyl(.28, .28, .04, INK, G(0, .49, 0), n=14)
for i in range(9):
    a = i * 2.4; L = .75 + .3 * math.sin(i * 1.7)
    for k in range(4): t = k / 4; r = .08 + t * L * .6; m.box((.17 * (1 - t * .6), .26, .03), mix(LEAF, rgb("b7a24a"), t), at(r * math.cos(a), r * math.sin(a), .55 + L * (1.35 * t - 1.0 * t * t), rz=a - math.pi / 2, rx=.95 - 1.9 * t), bev=.01)
m.build("plant", ao=.4, dist=.4)

m = Mesh(7)  # filing cabinet
m.box((.8, .8, 1.9), STEEL, G(0, .95, 0), bev=.04)
for i in range(4): m.box((.7, .05, .4), mix(STEEL, PAPER, .25), G(0, .3 + .45 * i, .41), bev=.02); m.box((.22, .06, .05), INK, G(0, .38 + .45 * i, .46), bev=.015)
for i in range(7): m.box((.5, .36, .03), mix(PAPER, TILE2, R.random() * .5), G(R.uniform(-.05, .05), 1.92 + .035 * i, 0, rz=R.uniform(-.2, .2)), bev=0)
m.build("cabinet", ao=.5, dist=.4)

m = Mesh(8)  # lamp
m.cyl(.02, .02, 1.2, INK, G(0, .7, 0), n=6); m.cyl(.62, .12, .34, MINT2, G(0, 0, 0), n=20, bev=.02); m.cyl(.5, .5, .03, rgb("fff0c0"), G(0, -.16, 0), n=18, slot="glow")
m.build("lamp")

m = Mesh(9)  # clock without hands
m.cyl(.55, .55, .12, WOOD, G(0, 0, 0, rx=math.pi / 2), n=28, bev=.03); m.cyl(.47, .47, .04, PAPER, G(0, 0, .06, rx=math.pi / 2), n=28)
for i in range(12): a = i * TAU / 12 if (TAU := 2 * math.pi) else 0; m.box((.03, .03, .09), INK, G(.39 * math.sin(a), .39 * math.cos(a), .09, ry=a), bev=0)
m.build("clock", ao=.2, dist=.2)

m = Mesh(10)  # Gerald's desk
m.box((2.6, 1.1, .1), WOOD2, G(0, .95, 0), bev=.03)
for s in (-1, 1): m.box((.6, 1.0, .9), WOOD, G(s * .95, .45, 0), bev=.03)
m.build("desk", ao=.5, dist=.5)
export("office.glb")
