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

# Dump truck. Faces -Y (towards the heap in the game); origin on the floor, middle of the load.
m = Mesh(6); m.box((1.5, 3.9, .2), INK, at(0, -.35, .55), bev=.04); m.box((1.9, 1.15, .75), GOLD, at(0, -2.05, .95), bev=.09); m.box((1.6, .75, .62), GOLD, at(0, -1.9, 1.55), bev=.09, taper=.88)
m.box((1.36, .03, .36), BLUE2, at(0, -2.27, 1.58, rx=.09), bev=.01); m.box((1.5, .08, .4), INK, at(0, -2.64, .82), bev=.03); [m.box((1.3, .03, .035), STEEL, at(0, -2.69, z), slot="metal", bev=0) for z in (.72, .82, .92)]
for s in (-1, 1):
    m.cyl(.15, .15, .06, CYAN, at(s * .72, -2.65, 1.14, rx=math.pi / 2), slot="glow", n=18); m.box((.03, .42, .34), BLUE2, at(s * .785, -1.9, 1.6), bev=.01); m.box((.1, .06, .2), INK, at(s * 1.0, -2.3, 1.45), bev=.02); m.box((.42, .95, .1), INK, at(s * .86, -1.95, .86), bev=.03); m.box((.42, 1.5, .08), INK, at(s * .86, .75, .9), bev=.03)
    tube(m, (s * .82, -1.4, .7), (s * .82, -1.4, 2.35), .055, STEEL, "metal"); m.box((.1, .02, .1), RED, at(s * .6, 1.6, .55), slot="glow", bev=0)
m.box((2.0, .1, .22), W, at(0, -2.72, .5), bev=.03); m.box((.3, .16, .1), RED, at(0, -1.9, 1.92), slot="glow", bev=.03); m.build("dumper_body", ao=.4, dist=.5)
dm = Mesh(8); tub(dm, -2.5, .02, 2.05, 0, .72, RED, W, shrink=.9, wall=.06, lift=0)
for s in (-1, 1):
    for y in (-2.0, -1.4, -.8, -.25): dm.box((.07, .09, .6), RED2, at(s * .99, y, .36, ry=s * .14), bev=.01)
dm.build("dumper_bed", ao=.35, dist=.5); wheel("dumper_tyre", .42, .34, STEEL, 6)
w = Mesh(9); w.join(m); w.join(dm, at(0, 1.3, .72)); t = Mesh(7); t.cyl(.42, .42, .34, INK, at(ry=math.pi / 2), n=22, bev=.05); t.cyl(.22, .22, .37, STEEL, at(ry=math.pi / 2), n=14); [w.join(t, at(s * .84, y, .42)) for s in (-1, 1) for y in (-1.95, .75)]; w.build("dumper")
# Magnet on a chain, origin at the plate.
m = Mesh(10); m.cyl(.62, .7, .2, RED, at(0, 0, .12), n=30, bev=.04); m.cyl(.68, .68, .06, STEEL, at(0, 0, .0), n=30, slot="metal", bev=.02); m.cyl(.3, .42, .16, GOLD, at(0, 0, .3), n=24, bev=.03); m.ring(.13, .035, INK, at(0, 0, .47, rx=math.pi / 2), n=18)
for i in range(3): tube(m, (.42 * math.cos(i * 2.09), .42 * math.sin(i * 2.09), .22), (0, 0, .5), .02, INK)
for i in range(8): m.box((.12, .02, .1), W, at(.665 * math.cos(i * .785), .665 * math.sin(i * .785), .13, rz=i * .785 + math.pi / 2), bev=0)
m.build("magnet", ao=.3, dist=.3)
m = Mesh(11); m.box((.5, .4, .24), GOLD, at(0, 0, 0), bev=.05); [m.cyl(.09, .09, .06, INK, at(x, y, .13, rx=math.pi / 2), n=12) for x in (-.16, .16) for y in (-.2, .2)]; m.build("trolley", ao=.2, dist=.2)
m = Mesh(17)  # shovel: origin where the front hand holds it, blade towards +Y
tube(m, (0, -.55, 0), (0, .62, 0), .024, WOOD); tube(m, (-.1, -.57, 0), (.1, -.57, 0), .028, GRIP); tube(m, (0, .5, 0), (0, .7, 0), .034, STEEL, "metal")
P = lambda x, y: V((x, y, .02 + .9 * x * x - (.05 if y > .75 else 0) + .02 * (y > 1.1)))
for i in range(6):
    a, b = -.21 + .07 * i, -.14 + .07 * i
    for y0, y1 in ((.68, .8), (.8, .95), (.95, 1.08 - .5 * max(abs(a), abs(b)) ** 2)): f = [P(a, y0), P(b, y0), P(b, y1), P(a, y1)]; m.face(f, STEEL, "metal"); m.face([q - V((0, 0, .012)) for q in f][::-1], mix(STEEL, INK, .3), "metal")
m.box((.42, .03, .05), STEEL, at(0, .68, .03), slot="metal", bev=.01); m.build("shovel", ao=.2, dist=.1)
m = Mesh(18); m.cyl(.13, .13, 1.36, INK, at(ry=math.pi / 2), n=16)  # brush at the front of the supercart
for i in range(9):
    for j in range(5): a = (i + .5 * (j % 2)) / 9 * math.tau; m.box((.22, .05, .17), (RED, GOLD, CYAN)[(i + j) % 3], at(-.54 + .27 * j, .19 * math.cos(a), .19 * math.sin(a), rx=a - math.pi / 2), bev=.012)
m.build("supercart_brush", ao=.2, dist=.1)
# Shop icons: foghorn, plate for bulk, ghost driver, stopwatch
m = Mesh(12); m.box((.42, .3, .3), RED, at(0, 0, .15), bev=.03); m.box((.42, .3, .3), GOLD, at(.12, 0, .45, rz=.3), bev=.03); m.box((.42, .3, .3), BLUE, at(-.05, 0, .75, rz=-.2), bev=.03); [m.box((.24, .012, .1), W, at(x, -.155, z, rz=r), bev=0) for x, z, r in ((0, .15, 0), (.12, .45, .3), (-.05, .75, -.2))]; m.build("i_bulk", ao=.3, dist=.2)
m = Mesh(13); m.rock(.2, rgb("d9a06a"), at(0, 0, .5), rough=0, sub=4); m.cyl(.205, .2, .1, RED, at(0, 0, .6), n=22, bev=.02); m.box((.3, .2, .025), RED, at(0, -.24, .565), bev=.01); m.cyl(.22, .16, .3, BLUE, at(0, 0, .15), n=20, bev=.04)
for s in (-1, 1): m.box((.13, .03, .08), INK, at(s * .075, -.185, .5), bev=.02)
m.box((.1, .02, .015), INK, at(0, -.19, .4, ry=.2), bev=0); m.ring(.17, .022, INK, at(0, -.33, .2, rx=1.1), n=24); m.build("i_nephew", ao=.3, dist=.2)
m = Mesh(14); m.cyl(.26, .26, .1, GOLD, at(0, 0, .28, rx=math.pi / 2), n=28, bev=.02, slot="metal"); m.cyl(.21, .21, .012, W, at(0, -.052, .28, rx=math.pi / 2), n=26); m.box((.02, .012, .17), INK, at(.03, -.064, .34, ry=.35), bev=0); m.box((.11, .012, .02), INK, at(-.04, -.064, .28), bev=0); m.cyl(.04, .04, .09, RED, at(0, 0, .58), n=12); m.build("i_turbo", ao=.2, dist=.1)
m = Mesh(15); m.join(Mesh(0)); b3 = Mesh(16); tub(b3, -.35, .35, .8, 0, .32, RED, W, shrink=.85, wall=.04); tub(b3, -.28, .28, .62, .34, .6, GOLD, W, shrink=.85, wall=.04); tub(b3, -.2, .2, .44, .62, .82, BLUE, W, shrink=.85, wall=.03); b3.build("i_bed", ao=.3, dist=.2)
export("rides.glb")
