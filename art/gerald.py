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
export("gerald.glb")
