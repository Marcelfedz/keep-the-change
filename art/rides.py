"""Carts and the vacuum. Carts stand on the floor with the origin at your feet; forward is +Y in Blender, -Z in Godot."""
from kit import *
INK, WOOD, BLUE, BLUE2, STEEL, W, RED, RED2, CYAN, GOLD, GRIP = map(rgb, ("2c2a3a", "a8683c", "2f86c4", "1d5f94", "a6b0be", "fbf6e8", "e0322e", "a81f2c", "4fe6ff", "ffc23a", "e8483a"))
reset()


def tub(m, y0, y1, w, z0, z1, col, rim, shrink=.72, wall=.045, lift=0.0):
    """An open box: outside, rim and inside, so the coins are seen going in."""
    c = (y0 + y1) / 2; l = (y1 - y0) / 2
    def loop(z, k, inset): return [V((sx * (w / 2 * k - inset), c + sy * (l * k - inset) + (lift if sy > 0 and z == z1 else 0), z)) for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
    a, b, d, e = loop(z0, shrink, 0), loop(z1, 1, 0), loop(z1, 1, wall), loop(z0 + wall, shrink, wall)
    for i in range(4):
        j = (i + 1) % 4; m.face([a[i], a[j], b[j], b[i]], col); m.face([b[i], b[j], d[j], d[i]], rim); m.face([d[i], d[j], e[j], e[i]], tuple(x * .62 for x in col))
    m.face(a[::-1], col); m.face(e, tuple(x * .5 for x in col))
    for i in range(4):
        p, q = b[i], b[(i + 1) % 4]; tube(m, p, q, .028, rim)


def tube(m, p, q, r, col, slot="solid", n=10, r2=None):
    p, q = V(p), V(q); d = q - p; m.cyl(r, r if r2 is None else r2, d.length, col, Matrix.Translation((p + q) / 2) @ d.to_track_quat("Z", "Y").to_matrix().to_4x4(), slot=slot, n=n)


def wheel(name, r, w, hub, spokes=5):
    m = Mesh(7); m.cyl(r, r, w, INK, at(ry=math.pi / 2), n=24, bev=.03); m.cyl(r * .62, r * .62, w + .012, W, at(ry=math.pi / 2), n=20); m.cyl(r * .54, r * .54, w + .02, INK, at(ry=math.pi / 2), n=20)
    for i in range(spokes): m.box((w + .03, r * .16, r * 1.15), hub, at(rx=math.tau / 2 * i / spokes), bev=0)
    m.cyl(r * .2, r * .2, w + .05, hub, at(ry=math.pi / 2), n=12); m.build(name, ao=.2, dist=.15)


m = Mesh(1)  # wheelbarrow
tub(m, .98, 1.98, 1.02, .46, .9, BLUE, W, lift=.07)
for s in (-1, 1):
    tube(m, (s * .3, .5, 1.1), (s * .3, 1.0, .62), .032, WOOD); tube(m, (s * .3, 1.0, .62), (s * .1, 2.12, .26), .032, WOOD); tube(m, (s * .3, .44, 1.115), (s * .3, .66, .945), .045, GRIP)
    tube(m, (s * .3, 1.12, .6), (s * .36, 1.02, .03), .026, STEEL, "metal"); tube(m, (s * .3, 1.4, .5), (s * .36, 1.02, .03), .02, STEEL, "metal")
tube(m, (-.36, 1.02, .05), (.36, 1.02, .05), .022, STEEL, "metal"); m.build("barrow", ao=.35, dist=.35); wheel("barrow_tyre", .25, .11, RED)

m = Mesh(2)  # electric supercart: half trolley, half midlife crisis
tub(m, 1.0, 2.15, 1.3, .5, 1.0, RED, W, shrink=.8, lift=.05)
m.box((1.5, 2.0, .16), RED2, at(0, 1.6, .38), bev=.05); m.box((1.56, 1.2, .05), INK, at(0, 1.55, .27), bev=.02)
for s in (-1, 1):
    pts = [(s * .8, .75, .62), (s * .8, 2.3, .56), (s * .8, 2.75, .3), (s * .8, .7, .3)]; ins = [(s * .56, y, z + .03) for _, y, z in pts]
    for i in range(4):
        q = [pts[i], pts[(i + 1) % 4], ins[(i + 1) % 4], ins[i]]; m.face(q if s > 0 else q[::-1], RED); 
    m.face(pts[::-1] if s > 0 else pts, RED); m.face(ins if s > 0 else ins[::-1], RED2)
    m.box((.03, 1.15, .06), GOLD, at(s * .81, 1.55, .47), bev=0); m.box((.05, 1.5, .03), CYAN, at(s * .74, 1.55, .235), slot="glow", bev=0)
    m.box((.3, .06, .07), CYAN, at(s * .5, 2.62, .46, rx=.5, rz=-s * .18), slot="glow", bev=.01); m.box((.08, .3, .26), INK, at(s * .72, .72, .72, rx=-.2), bev=.02)
    tube(m, (s * .3, .92, .62), (s * .3, .6, 1.08), .03, INK); m.box((.06, .05, .08), RED, at(s * .5, .56, 1.13), slot="glow", bev=0)
m.face([(-.75, 2.3, .56), (.75, 2.3, .56), (.62, 2.78, .3), (-.62, 2.78, .3)], RED); m.face([(-.62, 2.78, .3), (.62, 2.78, .3), (.62, 2.7, .2), (-.62, 2.7, .2)], INK)
m.box((1.66, .24, .035), INK, at(0, .7, .87, rx=-.18), bev=.012); m.box((.9, .16, .012), GOLD, at(0, 2.45, .5, rx=-.5), bev=0)
tube(m, (-.5, .58, 1.08), (.5, .58, 1.08), .04, INK); tube(m, (-.44, .58, 1.08), (-.2, .58, 1.08), .05, GRIP); tube(m, (.2, .58, 1.08), (.44, .58, 1.08), .05, GRIP)
m.box((.26, .04, .17), INK, at(0, .62, 1.13, rx=-.5), bev=.02); m.box((.21, .01, .12), CYAN, at(0, .597, 1.14, rx=-.5), slot="glow", bev=0)
m.build("supercart", ao=.35, dist=.4); wheel("supercart_tyre", .27, .16, GOLD, 5)

m = Mesh(3)  # vacuum, held; origin between the paws
prof = [(.05, .05), (.16, .062), (.3, .07), (.42, .1), (.52, .165), (.58, .215)]
for (a, r1), (b, r2) in zip(prof, prof[1:]): tube(m, (0, a, 0), (0, b, 0), r1, GOLD if a > .4 else INK if a < .1 else RED, r2=r2, n=22)
m.ring(.215, .022, INK, at(0, .585, 0, rx=math.pi / 2), n=26); m.cyl(.2, .2, .01, INK, at(0, .565, 0, rx=math.pi / 2), n=22)
for y in (.2, .26, .32): m.ring(.078, .012, W, at(0, y, 0, rx=math.pi / 2), n=20)
m.cyl(.12, .13, .24, RED, at(0, -.06, .0, rx=math.pi / 2), n=20, bev=.03); m.box((.05, .26, .04), INK, at(0, -.02, .16), bev=.012); [m.box((.05, .04, .08), INK, at(0, y, .12), bev=.01) for y in (-.12, .08)]
m.cyl(.03, .03, .02, CYAN, at(.09, -.06, .1, ry=.8), slot="glow", n=12); p = V((0, -.17, 0))
for i in range(9):
    q = V((.02 * i, -.17 - .05 * i, -.012 * i * i * .55)); tube(m, p, q, .055 if i % 2 else .048, INK, n=12); p = q
m.build("vac", ao=.25, dist=.15)
m = Mesh(4); m.cyl(.1, .1, .22, CYAN, at(0, 0, 0), slot="glass", n=20); m.build("vac_tank")
m = Mesh(5); m.cyl(.108, .108, .03, INK, at(0, 0, -.11), n=20, bev=.006); m.cyl(.108, .1, .035, GOLD, at(0, 0, .12), slot="metal", n=20, bev=.008); m.build("vac_caps")
export("rides.glb")
