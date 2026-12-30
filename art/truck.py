"""What every truck upgrade bolts on. python art/truck.py   Same origins as dumper_body and dumper_bed in rides.py; the truck faces -Y."""
from kit import *
INK, W, RED, RED2, GOLD, GOLD2, STEEL, CYAN, FIRE, WOOD, BLUE, PURPLE, GREEN = map(rgb, ("2c2a3a", "fbf6e8", "e0322e", "a81f2c", "ffc23a", "d98a1a", "c4ccd8", "4fe6ff", "ff7a1a", "b87a44", "2f86c4", "8a4ac8", "4fae6a"))
T = math.tau
reset()


def tube(m, p, q, r, col, slot="solid", n=12, r2=None):
    p, q = V(p), V(q); d = q - p; m.cyl(r, r if r2 is None else r2, d.length, col, Matrix.Translation((p + q) / 2) @ d.to_track_quat("Z", "Y").to_matrix().to_4x4(), slot=slot, n=n)


# Bigger Bed: one more storey each time, origin at the bed, first one sits on the rim (z = .72).
for i, (c, c2) in enumerate(((WOOD, "8a5530"), (STEEL, "7a8596"), (GOLD, "b8741a"), (BLUE, "1d5f94"), (PURPLE, "5a2a8a"), (GOLD, "ff7a1a"))):
    m = Mesh(10 + i); c2 = rgb(c2) if isinstance(c2, str) else c2; g = .012 * i; h = .2; w = 1.025 + g
    for s in (-1, 1): m.box((.07, 2.56 + 2 * g, h), c, at(s * w, -1.24, h / 2), bev=.02); [m.box((.05, .1, h + .03), c2, at(s * (w + .045), y, h / 2), bev=.012) for y in (-2.3, -1.6, -.88, -.18)]
    for y in (-2.52 - g, .04 + g): m.box((2 * w + .07, .07, h), c, at(0, y, h / 2), bev=.02)
    if i == 5: [m.cyl(.07, 0, .2, GOLD, at(s * w, y, h + .08), n=8) for s in (-1, 1) for y in (-2.5, -1.87, -1.24, -.6, .03)]
    m.build("up_bed%d" % (i + 1), ao=.2, dist=.15)
# Bulk Discount: gold, more of it every time.
m = Mesh(20); m.box((2.16, .16, .27), GOLD, at(0, -2.74, .5), slot="metal", bev=.05); [m.box((1.34, .05, .05), GOLD, at(0, -2.7, z), slot="metal", bev=.01) for z in (.72, .82, .92, 1.02)]; [m.cyl(.09, .09, .06, GOLD2, at(s * .8, -2.84, .5, rx=math.pi / 2), slot="metal", n=14) for s in (-1, 1)]; m.build("up_bulk1")
m = Mesh(21)
for s in (-1, 1):
    for y in (-1.95, .75):
        m.cyl(.27, .27, .05, GOLD, at(s * 1.02, y, .42, ry=math.pi / 2), slot="metal", n=20, bev=.015); m.cyl(.08, .02, .16, GOLD, at(s * 1.1, y, .42, ry=s * math.pi / 2), slot="metal", n=10); [m.cyl(.03, .03, .06, GOLD2, at(s * 1.05, y + .18 * math.cos(i * T / 5), .42 + .18 * math.sin(i * T / 5), ry=math.pi / 2), n=8) for i in range(5)]
m.build("up_bulk2")
m = Mesh(22)  # a sign on the roof
for s in (-1, 1): tube(m, (s * .5, -1.5, 1.8), (s * .5, -1.5, 2.5), .025, INK)
m.box((1.7, .1, .5), RED, at(0, -1.5, 2.72), bev=.04); m.box((1.78, .07, .58), GOLD, at(0, -1.5, 2.72), slot="metal", bev=.04)
for i in range(14): a = i / 14; x, z = (-.83 + 1.66 * (a * 2), 2.98) if a < .5 else (-.83 + 1.66 * (a * 2 - 1), 2.46); m.rock(.035, rgb("fff0c0"), at(x, -1.56, z), rough=0, sub=2, slot="glow")
m.build("up_bulk3")
m = Mesh(23); m.cyl(.36, .36, .08, GOLD, at(0, -2.42, 1.68, rx=math.pi / 2), slot="metal", n=32, bev=.02); m.ring(.3, .02, GOLD2, at(0, -2.465, 1.68, rx=math.pi / 2), n=30); m.box((.08, .05, .34), GOLD2, at(0, -2.46, 1.68), bev=.01); m.box((.16, .05, .05), GOLD2, at(-.02, -2.46, 1.5), bev=.01); m.box((.3, .2, .1), INK, at(0, -2.42, 1.34), bev=.02); m.build("up_bulk4")
m = Mesh(24)  # chandeliers and fringe
for s in (-1, 1):
    for i in range(12): m.cyl(.0, .05, .16, GOLD, at(s * 1.09, -1.4 + 1.2 + -2.35 + .21 * i + 1.3, .62), slot="metal", n=8)
    m.box((.04, 2.6, .05), GOLD, at(s * 1.09, -.05, .72), slot="metal", bev=.01)
    m.cyl(.13, .15, .1, GOLD, at(s * .62, -2.0, 1.93), slot="metal", n=14); [m.cyl(.03, 0, .1, GOLD, at(s * .62 + .12 * math.cos(k * T / 6), -2.0 + .12 * math.sin(k * T / 6), 2.02), slot="metal", n=6) for k in range(6)]
m.build("up_bulk5")
# Nitro: faster, louder, less legal.
m = Mesh(30)
for s in (-1, 1): tube(m, (s * 1.0, -1.42, .6), (s * 1.0, -1.42, 2.3), .085, STEEL, "metal", 16); tube(m, (s * 1.0, -1.42, 2.3), (s * 1.14, -1.2, 2.62), .085, STEEL, "metal", 16, .12); [m.ring(.092, .014, INK, at(s * 1.0, -1.42, z), n=16) for z in (1.0, 1.5, 2.0)]; m.cyl(.09, .09, .02, FIRE, at(s * 1.145, -1.19, 2.63, rx=-.98), slot="glow", n=14)
m.build("up_turbo1")
m = Mesh(31); m.box((.7, .5, .26), STEEL, at(0, -2.33, 1.4), slot="metal", bev=.04); m.box((.6, .42, .2), RED, at(0, -2.36, 1.6, rx=.12), bev=.05); m.box((.5, .04, .13), INK, at(0, -2.575, 1.6, rx=.12), bev=.01); [tube(m, (s * .3, -2.45 + .12 * k, 1.4), (s * .62, -2.45 + .12 * k, 1.26), .035, STEEL, "metal") for s in (-1, 1) for k in range(3)]; m.build("up_turbo2")
m = Mesh(32)  # flames down the side
for s in (-1, 1):
    for i, (y, l, z, c) in enumerate(((-2.45, 1.15, .82, FIRE), (-2.45, .95, .96, GOLD), (-2.45, .8, 1.12, FIRE), (-2.45, .55, .9, W))): p = [(s * (.962 + .004 * i), y, z - .07), (s * (.962 + .004 * i), y + l, z + .03), (s * (.962 + .004 * i), y, z + .1)]; m.face(p if s > 0 else p[::-1], c, "glow", 0)
    tube(m, (s * .7, -1.5, 1.86), (s * .7, -1.38, 2.2), .03, INK); m.box((.05, .5, .3), RED2, at(s * 1.12, -1.3, 2.26), bev=.02)
m.box((2.2, .42, .05), RED, at(0, -1.3, 2.24, rx=-.2), bev=.02); m.build("up_turbo3")
m = Mesh(33)
for s in (-1, 1):
    for k in range(2): y = -.35 + .62 * k; m.cyl(.13, .13, .5, CYAN, at(s * 1.02, y, .78, rx=math.pi / 2), n=18, bev=.04); m.cyl(.05, .05, .1, STEEL, at(s * 1.02, y + .3, .78, rx=math.pi / 2), slot="metal", n=10); m.ring(.135, .015, INK, at(s * 1.02, y - .1, .78, rx=math.pi / 2), n=18)
m.build("up_turbo4")
m = Mesh(34)
for s in (-1, 1):
    m.cyl(.3, .24, .95, STEEL, at(s * 1.2, -1.75, 1.75, rx=math.pi / 2), slot="metal", n=22, bev=.03); m.ring(.27, .05, RED, at(s * 1.2, -2.24, 1.75, rx=math.pi / 2), n=24); m.cyl(.07, .0, .2, W, at(s * 1.2, -2.28, 1.75, rx=math.pi / 2), n=12)
    for k in range(8): m.box((.05, .02, .42), INK, at(s * 1.2, -2.2, 1.75, ry=k * T / 16), bev=0)
    m.cyl(.2, .2, .03, FIRE, at(s * 1.2, -1.26, 1.75, rx=math.pi / 2), slot="glow", n=18); m.box((.3, .3, .1), INK, at(s * .98, -1.75, 1.7), bev=.03)
m.build("up_turbo5")
m = Mesh(35); m.cyl(.16, .0, .9, rgb("ffb03a"), at(0, 0, -.45), slot="beam", n=12); m.cyl(.09, .0, .6, W, at(0, 0, -.3), slot="beam", n=10); m.build("flame")
m = Mesh(36); m.ring(.72, .05, CYAN, at(0, 0, .12), n=34, slot="glow"); m.build("up_magnet")
m = Mesh(37); m.rock(.5, rgb("d8c8a8"), rough=.7, sub=1, seed=3, var=.15); m.build("chunk")
m = Mesh(38); m.box((1, .55, .4), rgb("b0603f"), bev=.05); m.build("brick")
export("truck.glb")
