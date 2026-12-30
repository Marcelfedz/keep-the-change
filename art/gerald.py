"""Gerald, his bell and his shutter. python art/gerald.py   He faces -Y (towards you in the game); every part has its origin at its joint."""
from kit import *
SKIN, SKIN2, SHELL, SHELL2, RIM, SHIRT, TIE, INK, VIS, BRASS, W, STEEL, PAPER = map(rgb, ("8fae62", "b9cc86", "7a5a34", "a8824c", "e6cf9a", "f6f1e4", "c8453a", "2c2a3a", "3f9a6a", "e0ac4a", "ffffff", "8d97a6", "fbf6e8"))
T = math.tau
reset()
m = Mesh(1)  # shell and shirt, origin at the ground
m.rock(.78, SHELL, at(0, .22, 1.02, s=(1, .78, 1.15)), rough=0, sub=4)
for r, z, n in ((.0, 0, 1), (.42, 0, 6), (.68, 0, 10)):  # plates on the back
    for i in range(n):
        a = i * T / n; x, q = r * math.cos(a), r * math.sin(a) * 1.12; y = .22 + .78 * .78 * math.sqrt(max(0, 1 - (r / .78) ** 2)); d = V((x / .61, (y - .22) / .37, q / .8)).normalized(); m.cyl(.2, .14, .07, SHELL2, Matrix.Translation((x, y, 1.02 + q)) @ V((0, 0, 1)).rotation_difference(d).to_matrix().to_4x4(), n=6, bev=.015)
m.ring(.74, .1, RIM, at(0, .02, 1.02, rx=math.pi / 2, s=(1, 1.15, 1)), n=36, m=10)
m.rock(.69, SHIRT, at(0, .04, 1.0, s=(.98, .52, 1.12)), rough=0, sub=4)
for s in (-1, 1): m.box((.26, .05, .13), W, at(s * .13, -.27, 1.55, rz=s * .3, ry=s * .5), bev=.02)
m.box((.13, .07, .1), TIE, at(0, -.33, 1.5), bev=.025); m.blade([(.045, .045, 0), (.09, .09, -.42), (.0, .0, -.56)][::-1], .03, TIE, mix(TIE, INK, .15), at(0, -.36, 1.46, rx=-.12))
m.box((.2, .03, .12), W, at(.33, -.33, 1.2, rz=.2), bev=.01); m.box((.14, .035, .025), INK, at(.33, -.337, 1.2, rz=.2), bev=0)
for z in (1.05, .85): m.rock(.02, INK, at(0, -.335, z), rough=0, sub=1)
for s in (-1, 1): m.rock(.2, SKIN, at(s * .36, -.08, .14, s=(1, 1.3, .8)), rough=.03, sub=3)
m.build("g_body", ao=.45, dist=.4)
m = Mesh(2)  # head, origin at the base of the neck
m.cyl(.17, .15, .42, SKIN, at(0, 0, .12), n=18)
for i in range(3): m.ring(.165 - .004 * i, .02, mix(SKIN, SHELL, .25), at(0, 0, .02 + .09 * i), n=18)
m.rock(.3, SKIN, at(0, -.06, .5, s=(1.0, 1.05, .86)), rough=0, sub=4, top=SKIN2); m.rock(.2, SKIN2, at(0, -.27, .41, s=(1.1, .9, .72)), rough=0, sub=4)
for s in (-1, 1): m.rock(.016, INK, at(s * .06, -.445, .47), rough=0); m.rock(.105, W, at(s * .125, -.28, .6, s=(1, .75, 1.05)), rough=0, sub=3); m.ring(.125, .016, INK, at(s * .135, -.37, .59, rx=math.pi / 2), n=22); m.box((.02, .3, .02), INK, at(s * .27, -.24, .6, rz=-s * .1), bev=0)
m.box((.05, .02, .02), INK, at(0, -.38, .61), bev=0)
m.ring(.29, .03, VIS, at(0, -.05, .72, s=(1, 1.03, 1)), n=28, slot="solid"); m.cyl(.36, .33, .025, VIS, at(0, -.22, .73, rx=.16, s=(.95, .95, 1)), n=28, bev=.008)
m.build("g_head", ao=.35, dist=.2)
m = Mesh(3); m.box((.24, .02, .022), INK, at(0, 0, 0), bev=.008); m.build("g_mouth")
m = Mesh(4); m.rock(.045, INK, at(0, 0, 0, s=(1, .5, 1)), rough=0, sub=2); m.rock(.014, W, at(.015, -.024, .018), rough=0); m.build("g_pupil")
m = Mesh(5); m.rock(.112, SKIN, at(0, 0, 0, s=(1, .8, 1.02)), rough=0, sub=3)  # upper lid: half a ball, turns down over the eye
keep = [i for i, f in enumerate(m.f) if sum(m.v[k].z for k in f) / len(f) > 0]; n = Mesh(5)
for i in keep: n.face([m.v[k] for k in m.f[i]], m.c[i], var=0)
n.build("g_lid")
m = Mesh(6); m.box((.17, .05, .045), SHELL, bev=.018); m.build("g_brow")
m = Mesh(7); m.cyl(.1, .085, .42, SHIRT, at(0, 0, -.2), n=14, bev=.02); m.cyl(.1, .1, .05, W, at(0, 0, -.4), n=14, bev=.015); m.rock(.11, SKIN, at(0, -.01, -.5, s=(1, 1.1, .9)), rough=.03, sub=3); m.build("g_arm", ao=.3, dist=.15)
m = Mesh(8); m.cyl(.05, .05, .14, SHELL, at(0, 0, .12), n=12, bev=.01); m.rock(.06, SHELL, at(0, 0, .2), rough=0, sub=2); m.box((.17, .11, .07), INK, at(0, 0, .03), bev=.012); m.box((.16, .1, .015), TIE, at(0, 0, -.01), bev=0); m.build("stamp", ao=.3, dist=.1)
m = Mesh(9); m.cyl(.17, .15, .04, INK, at(0, 0, .02), n=24, bev=.01); m.rock(.13, BRASS, at(0, 0, .05, s=(1, 1, .85)), rough=0, sub=3, slot="metal"); m.build("bell", ao=.2, dist=.1)
m = Mesh(10); m.cyl(.022, .022, .06, BRASS, at(0, 0, 0), n=10, slot="metal", bev=.006); m.build("bell_button")
m = Mesh(11)  # shutter, origin at the top
for i in range(11): m.box((3.55, .07, .19), mix(STEEL, W, .25 if i % 2 else .1), at(0, 0, -.1 - .2 * i), bev=.03, slot="metal")
m.box((3.55, .1, .07), INK, at(0, 0, -2.22), bev=.02); m.box((1.7, .05, .62), PAPER, at(0, -.06, -1.15, ry=.04), bev=.01); m.build("shutter", ao=.3, dist=.15)
m = Mesh(12); m.box((.21, .29, .004), PAPER, bev=0); [m.box((.14, .012, .006), STEEL, at(0, .09 - .04 * i), bev=0) for i in range(5)]; m.build("sheet")
# The other three clerks use the same bones: body, head, mouth, pupil, lid, brow, arm.
def lid(name, col, r=.112):
    m = Mesh(5); m.rock(r, col, at(0, 0, 0, s=(1, .8, 1.02)), rough=0, sub=3); n = Mesh(5)
    for i, f in enumerate(m.f):
        if sum(m.v[k].z for k in f) / len(f) > 0: n.face([m.v[k] for k in f], m.c[i], var=0)
    n.build(name)


def tube(m, pts, r, col, n=12, slot="solid"):
    for i, (p, q) in enumerate(zip(pts, pts[1:])):
        p, q = V(p), V(q); d = q - p; a, b = (r[i], r[i + 1]) if isinstance(r, (list, tuple)) else (r, r); m.cyl(a, b, d.length * 1.06, col, Matrix.Translation((p + q) / 2) @ d.to_track_quat("Z", "Y").to_matrix().to_4x4(), n=n, slot=slot)


PINK, PINK2, PLUM, PLUM2, BEAK, FEA, FEA2, OCT, OCT2, SUCK, FURH, FURH2, LEA, LEA2, SUIT = map(rgb, ("f2b3a8", "f9d3c6", "d8487a", "a82f5c", "f0953a", "4a4258", "6f6488", "e8734a", "f59a6a", "ffd9c0", "d99a5a", "fbe6c4", "b8324a", "7f1f36", "33394f"))
# Brenda, ostrich, Complaints. All neck.
m = Mesh(31); m.rock(.6, FEA, at(0, .16, .72, s=(1.05, .95, .95)), rough=.05, sub=4, top=FEA2)
for i in range(26): a = i * 2.4; q = .3 + .5 * (i / 26); m.rock(.13, FEA2 if i % 3 else W, at(.62 * math.cos(a) * math.sin(q * 3), .3 + .36 * abs(math.sin(a)), .5 + .7 * q, s=(1.3, .7, .6), rz=a), rough=.2, sub=2, seed=i)
m.rock(.5, PLUM, at(0, -.02, .82, s=(1.02, .72, .92)), rough=0, sub=4); m.box((.03, .02, .6), PLUM2, at(0, -.385, .8, rx=-.1), bev=0); [m.rock(.028, BRASS, at(.05, -.39 + .06 * abs(z - .8), z), rough=0, sub=2) for z in (.65, .82, .99)]
for i in range(15): a = i / 15 * T; m.rock(.036, W, at(.17 * math.cos(a), -.1 + .15 * math.sin(a), 1.24 - .05 * math.sin(a + .6)), rough=0, sub=2)
m.cyl(.16, .24, .12, FEA2, at(0, -.06, 1.2), n=18, bev=.03); m.box((.22, .03, .12), W, at(.24, -.33, 1.0, rz=.35), bev=.01); m.box((.15, .035, .025), INK, at(.24, -.34, 1.0, rz=.35), bev=0); m.build("b_body", ao=.4, dist=.35)
m = Mesh(32); tube(m, [(0, 0, -.08), (0, .05, .12), (0, .06, .32), (0, .01, .52), (0, -.05, .7)], [.125, .1, .088, .085, .1], PINK, 16); m.rock(.2, PINK, at(0, -.08, .84, s=(1, 1.1, .86)), rough=0, sub=4, top=PINK2)
m.rock(.17, BEAK, at(0, -.34, .765, s=(.86, 1.25, .3)), rough=0, sub=4, top=rgb("ffb45a")); m.rock(.15, mix(BEAK, INK, .2), at(0, -.3, .715, s=(.82, 1.15, .22)), rough=0, sub=3)
for s in (-1, 1): m.rock(.012, INK, at(s * .035, -.45, .81), rough=0); m.rock(.125, W, at(s * .13, -.2, .92, s=(1, .75, 1.08)), rough=0, sub=3); m.ring(.142, .02, PLUM, at(s * .138, -.295, .92, rx=math.pi / 2, s=(1.08, 1, 1)), n=24); m.box((.15, .03, .05), PLUM, at(s * .27, -.285, 1.03, ry=-s * .55), bev=.015)
for i in range(9): a = (i - 4) * .3; tube(m, [(0, -.02, .98), (.1 * math.sin(a), .03, 1.14), (.26 * math.sin(a), .06 + .04 * math.cos(i), 1.2 + .06 * math.cos(a))], [.014, .016, .03], FEA, 6)
m.build("b_head", ao=.3, dist=.18)
m = Mesh(33); m.box((.2, .02, .022), PLUM2, bev=.008); m.build("b_mouth"); lid("b_lid", rgb("9a6ac8"), .134); m = Mesh(34); m.box((.16, .04, .03), FEA, bev=.012); m.build("b_brow")
m = Mesh(35); m.cyl(.1, .1, .34, PLUM, at(0, 0, -.16), n=14, bev=.02); [m.rock(.09, FEA2 if i % 2 else FEA, at((i - 2) * .05, -.01, -.42 - .03 * (2 - abs(i - 2)), s=(.5, .5, 1.5), ry=(i - 2) * .16), rough=.05, sub=3) for i in range(5)]; m.build("b_arm", ao=.3, dist=.15)
# Kevin, octopus, Accounts. Six of the arms are working.
m = Mesh(41); m.rock(.42, OCT, at(0, .05, 1.0, s=(1, .9, .75)), rough=0, sub=4); m.cyl(.34, .44, .7, OCT, at(0, .05, .7), n=24)
m.box((.6, .5, .1), SUIT, at(0, .02, 1.17), bev=.04); m.box((.11, .05, .09), RIM, at(0, -.33, 1.18), bev=.02); m.blade([(.04, .04, 0), (.075, .075, -.36), (0, 0, -.47)][::-1], .03, RIM, mix(RIM, INK, .2), at(0, -.36, 1.15, rx=-.08))
for i in range(10):
    a = i / 10 * T; tube(m, [(.34 * math.cos(a), .05 + .3 * math.sin(a), .5), (.55 * math.cos(a), .05 + .5 * math.sin(a), .22), (.8 * math.cos(a + .15), .05 + .72 * math.sin(a + .15), .1), (.98 * math.cos(a + .4), .05 + .86 * math.sin(a + .4), .16)], [.14, .12, .085, .03], OCT, 12)
m.build("k_body", ao=.45, dist=.35)
m = Mesh(42); m.rock(.42, OCT, at(0, .06, .62, s=(1.05, 1, 1.12)), rough=0, sub=4, top=OCT2); m.cyl(.36, .34, .5, OCT, at(0, .02, .08), n=22, bev=.05); m.rock(.3, OCT2, at(0, -.16, .36, s=(1.1, .7, .62)), rough=0, sub=4)
for x, y, z, r in ((.24, .1, .98, .07), (-.14, .02, 1.05, .05), (-.3, .1, .84, .06), (.08, .2, 1.06, .05)): m.rock(r, mix(OCT, RIM, .5), at(x, y - .08, z, s=(1, 1, .5)), rough=0, sub=2)
for s in (-1, 1): m.rock(.14, W, at(s * .16, -.29, .6, s=(1, .7, 1.05)), rough=0, sub=3); m.ring(.155, .018, INK, at(s * .165, -.385, .6, rx=math.pi / 2), n=26); m.box((.02, .32, .02), INK, at(s * .32, -.25, .6, rz=-s * .1), bev=0); m.cyl(.1, .1, .07, INK, at(s * .44, .03, .58, ry=math.pi / 2), n=18, bev=.02)
m.ring(.45, .022, INK, at(0, .03, .6, rx=math.pi / 2), n=32); tube(m, [(-.44, -.02, .52), (-.38, -.3, .36), (-.16, -.42, .3)], .014, INK, 8); m.rock(.035, INK, at(-.15, -.43, .3), rough=0, sub=2); m.build("k_head", ao=.3, dist=.2)
m = Mesh(43); m.box((.2, .02, .024), mix(OCT, INK, .7), bev=.008); m.build("k_mouth"); lid("k_lid", mix(OCT, INK, .15), .15); m = Mesh(44); m.box((.2, .05, .05), mix(OCT, INK, .45), bev=.02); m.build("k_brow")
m = Mesh(45); tube(m, [(0, 0, .02), (0, .02, -.18), (0, -.02, -.36), (0, 0, -.52)], [.1, .09, .075, .065], OCT, 14); m.cyl(.105, .1, .07, W, at(0, .01, -.13), n=14, bev=.02); [m.cyl(.028, .028, .03, SUCK, at(0, -.075 + .012 * i, -.24 - .07 * i, rx=math.pi / 2), n=10) for i in range(4)]; m.rock(.08, OCT, at(0, 0, -.55), rough=0, sub=3); m.build("k_arm", ao=.3, dist=.12)
# The Director. Hamster. The chair does most of the work.
m = Mesh(51); m.box((1.5, .3, 1.75), LEA, at(0, .42, 1.55, rx=.06), bev=.13)
for i in range(4):
    for j in range(5): m.rock(.035, BRASS, at(-.48 + .32 * i, .27, .95 + .3 * j), rough=0, sub=2, slot="metal")
for s in (-1, 1): m.box((.26, .9, .24), LEA2, at(s * .72, -.02, 1.02), bev=.08); m.rock(.14, BRASS, at(s * .72, .42, 2.45), rough=0, sub=3, slot="metal"); m.box((.2, .8, .5), LEA, at(s * .72, .02, .72), bev=.05)
m.box((1.3, .9, .4), LEA2, at(0, 0, .75), bev=.1)
for i, c in enumerate((TIE, BRASS, VIS, TIE)): m.box((.72 - .03 * i, .56, .12), c, at(.02 * (-1) ** i, -.06, 1.01 + .115 * i, rz=.08 * (-1) ** i), bev=.04)
m.rock(.25, SUIT, at(0, -.08, 1.62, s=(1, .85, 1)), rough=0, sub=4); m.rock(.17, W, at(0, -.19, 1.64, s=(.7, .7, 1.1)), rough=0, sub=3); m.blade([(.02, .02, 0), (.045, .045, -.18), (0, 0, -.24)][::-1], .02, TIE, TIE, at(0, -.325, 1.75, rx=-.05))
for s in (-1, 1): m.rock(.075, FURH, at(s * .13, -.27, 1.45, s=(.9, 1.5, .8)), rough=0, sub=3)
m.box((.8, .12, .2), BRASS, at(0, -.52, 1.12, rx=-.2), slot="metal", bev=.03); m.build("d_body", ao=.4, dist=.35)
m = Mesh(52); m.rock(.27, FURH, at(0, -.02, .24, s=(1.1, .95, .92)), rough=0, sub=4)
for s in (-1, 1): m.rock(.14, FURH2, at(s * .13, -.17, .15, s=(1.1, .8, .9)), rough=0, sub=3); m.rock(.085, FURH, at(s * .2, .02, .47, s=(1, .5, 1)), rough=0, sub=3); m.rock(.055, PINK, at(s * .2, -.025, .47, s=(1, .4, 1)), rough=0, sub=3); m.rock(.078, W, at(s * .105, -.215, .3, s=(1, .7, 1.1)), rough=0, sub=3); [tube(m, [(s * .1, -.28, .17), (s * .33, -.27, .2 - .05 * k)], .005, INK, 4) for k in range(3)]
m.rock(.03, rgb("e0607a"), at(0, -.29, .21, s=(1.2, .8, .8)), rough=0, sub=2); m.box((.07, .02, .06), W, at(0, -.285, .1), bev=.008); m.cyl(.2, .19, .03, INK, at(.03, 0, .49, ry=.12), n=22, bev=.008); m.cyl(.13, .13, .17, INK, at(.045, 0, .58, ry=.12), n=22, bev=.01); m.cyl(.134, .134, .04, TIE, at(.037, 0, .53, ry=.12), n=22); m.build("d_head", ao=.3, dist=.15)
m = Mesh(53); m.box((.1, .02, .016), INK, bev=.006); m.build("d_mouth"); lid("d_lid", mix(FURH, INK, .12), .086); m = Mesh(54); m.box((.2, .07, .07), rgb("6a4020"), bev=.03); m.build("d_brow")
m = Mesh(55); m.cyl(.06, .055, .2, SUIT, at(0, 0, -.1), n=12, bev=.015); m.cyl(.062, .062, .03, W, at(0, 0, -.2), n=12); m.rock(.06, FURH, at(0, -.01, -.25), rough=0, sub=3); m.build("d_arm", ao=.3, dist=.1)
export("gerald.glb")
