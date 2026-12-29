"""The Department of Fines: hall, Gerald's office and the truck. python art/office.py"""
from kit import *
MINT, MINT2, CREAM, WOOD, WOOD2, INK = map(rgb, ("8fc4ae", "6ba692", "f3e6c8", "9a5f38", "c48a56", "2c2a3a"))
TILE, TILE2, RED, BRASS, STEEL, PAPER, LEAF = map(rgb, ("e6dabd", "d3c19c", "c8453a", "e0ac4a", "8d97a6", "fbf6e8", "4f9a5a"))
G = lambda x, y, z, **k: at(x, -z, y, **k)  # Godot coordinates in, Blender matrix out
X, Z0, Z1, ZO, H = 9, -3, 22, -9.5, 6.5


def quad(m, f, w, h, col, slot="solid", var=.03):
    m.face([f(0, 0), f(w, 0), f(w, h), f(0, h)], col, slot, var)


def wall(m, p, d, n, w, holes=(), h=H):
    """Panelled wall from p along d; n faces the room. Holes are (from, to, bottom, top)."""
    ys = sorted({0, .25, 1.05, 1.2, 2.2, 3.2, 4.2, 5.2, h - .3, h, *[q for o in holes for q in o[2:]]}); xs = sorted({*[min(i, w) for i in range(int(w) + 2)], *[q for o in holes for q in o[:2]]})
    for a, b in zip(xs, xs[1:]):
        for c, e in zip(ys, ys[1:]):
            u, v = (a + b) / 2, (c + e) / 2
            if any(o[0] < u < o[1] and o[2] < v < o[3] for o in holes): continue
            col = WOOD if v < .25 else MINT2 if v < 1.05 else WOOD2 if v < 1.2 else WOOD2 if v > h - .3 else mix(CREAM, MINT, .35)
            P = lambda s, t: V((p[0] + d[0] * s, -(p[1] + d[1] * s), t))
            f = [P(a, c), P(b, c), P(b, e), P(a, e)]
            if (f[1] - f[0]).cross(f[2] - f[0]).dot(V((n[0], -n[1], 0))) < 0: f.reverse()
            m.face(f, col, "solid", .015)


reset()
m = Mesh(1)
for i in range(-X, X):
    for j in range(int(ZO) - 1, Z1):
        z = max(j, ZO); m.face([V((i, -z, 0)), V((i, -j - 1, 0)), V((i + 1, -j - 1, 0)), V((i + 1, -z, 0))], TILE if (i + j) % 2 else TILE2, "floor", .04)
wall(m, (-X, Z0), (0, 1), (1, 0), Z1 - Z0, [(5, 8, 2.4, 5), (11, 14, 2.4, 5), (17, 20, 2.4, 5)]); wall(m, (X, Z0), (0, 1), (-1, 0), Z1 - Z0, [(5, 8, 2.4, 5), (11, 14, 2.4, 5), (17, 20, 2.4, 5)])
wall(m, (-X, Z1), (1, 0), (0, -1), 2 * X, [(5.6, 12.4, 0, 5)])
O = [(1.5, 6.4, 1.2, 3.4), (7.2, 10.8, 1.2, 3.4), (11.6, 16.5, 1.2, 3.4)]
wall(m, (-X, Z0), (1, 0), (0, 1), 2 * X, O); wall(m, (-X, Z0 - .4), (1, 0), (0, -1), 2 * X, O)
wall(m, (-X, ZO), (0, 1), (1, 0), -ZO - 3.4); wall(m, (X, ZO), (0, 1), (-1, 0), -ZO - 3.4); wall(m, (-X, ZO), (1, 0), (0, 1), 2 * X)
for a, b, c, e in O:  # frames
    x = (a + b) / 2 - X; w = b - a
    for y in (c, e): m.box((w + .3, .62, .16), WOOD, G(x, y, Z0 - .2), bev=.04)
    for s in (-1, 1): m.box((.16, .6, e - c), WOOD, G(x + s * w / 2, (c + e) / 2, Z0 - .2), bev=.04)
for i in range(-X, X, 2):
    for j in range(-10, Z1, 2): m.face([V((i, -j, H)), V((i + 2, -j, H)), V((i + 2, -j - 2, H)), V((i, -j - 2, H))], mix(CREAM, MINT, .2), "solid", .02)
for z in (2, 8, 14, 20): m.box((2 * X, .5, .5), WOOD, G(0, H - .25, z), bev=.06)
for s in (-1, 1):
    for a in (2, 8, 14):
        for y in (2.4, 5): m.box((.3, 3.3, .18), WOOD, G(s * X, y, a + 1.5), bev=.04)
        for q in (0, 1.5, 3): m.box((.24, .14, 2.6), WOOD, G(s * X, 3.7, a + q), bev=.03)
        m.box((.02, 3, 2.6), rgb("ffe9b0"), G(s * (X + .12), 3.7, a + 1.5), slot="glow", bev=0)
# broken wall where the truck came in
import random as R; R.seed(4)
for i in range(46):
    t = i / 45; x, y = (-3.5, t * 15) if t < 1 / 3 else (-3.5 + (t - 1 / 3) * 21, 5) if t < 2 / 3 else (3.5, (1 - t) * 15)
    m.rock(R.uniform(.22, .5), mix(CREAM, rgb("b0603f"), R.random()), G(x + R.uniform(-.15, .15), y, Z1 - .05), rough=.5, seed=i)
m.build("hall", ao=.55, dist=2.2, rays=16)

m = Mesh(2)  # main counter
m.box((4.2, 1.5, .16), WOOD2, G(0, 1.16, -3.05), bev=.05); m.box((3.9, .9, 1.1), WOOD, G(0, .55, -2.95), bev=.04)
for i in range(5): m.box((.62, .06, .8), WOOD2, G(-1.52 + .76 * i, .56, -2.48), bev=.03)
m.box((4.3, 1.0, .12), INK, G(0, .06, -2.95), bev=.03); m.box((3.6, .5, .55), RED, G(0, 3.9, -2.75), bev=.06)
m.build("counter", ao=.5, dist=.8)

m = Mesh(3)  # truck, tail first through the wall
T1, T2 = rgb("3f7fae"), rgb("e8e2d0")
m.box((3.9, 5.2, .35), INK, G(0, 1.05, 23.6), bev=.05)
for s in (-1, 1):
    m.box((.2, 5.4, 1.7), T1, G(s * 1.95, 2.6, 24, rx=.0), bev=.05); m.box((.28, 5.4, .2), T2, G(s * 1.95, 3.5, 24), bev=.04)
    for q in range(4): m.box((.3, .2, 1.6), T2, G(s * 1.98, 2.55, 21.7 + 1.4 * q), bev=.03)
    m.cyl(.62, .62, .5, INK, G(s * 1.75, .62, 22.6, ry=math.pi / 2), n=18, bev=.06); m.cyl(.3, .3, .54, STEEL, G(s * 1.75, .62, 22.6, ry=math.pi / 2), n=10, bev=.03)
    m.box((.34, .1, .24), rgb("ff5a3a"), G(s * 1.6, 1.05, 20.98), slot="glow", bev=.03)
m.box((3.8, .2, 1.7), T1, G(0, 2.6, 26.6), bev=.05); m.box((3.7, 1.5, .14), STEEL, G(0, 1.0, 20.6, rx=.5), bev=.04); m.box((1, .06, .3), PAPER, G(0, 1.02, 20.96), bev=.02)
m.build("truck", ao=.5, dist=1)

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
