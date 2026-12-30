"""The people (and others) who work for you. python art/crew.py   They face -Y (towards +Z in Godot), feet at 0. Limbs are separate, origin at the joint;
each one is also exported whole, for the shop."""
from kit import *
FUR, FUR2, DARK, INK, W, RED, CREAM, PURPLE, PURPLE2, HAIR, BRASS, BLUE, SKIN, PALE, PINK, BOX, BOX2, TEAL, TEAL2, STEEL, CYAN, GREEN, GREEN2, MAG, ORANGE, PGREY, PGREY2, NECK, YEL = map(rgb, (
    "8a8a99", "c9c8d2", "3d3a4a", "2c2a3a", "ffffff", "c8453a", "f3e6c8", "7a3f9a", "a86ac8", "f1eef6", "e0ac4a", "3f7fae", "8fae62", "d8d6dc", "f0a0a4", "c08a52", "a06e3c", "3fa7a0", "2c7a78", "9aa6b6", "4fe6ff", "7ee04a", "b8f58a", "ff4fd0", "f08a2c", "8b93a8", "b4bccd", "3f9a7a", "ffc23a"))
T = math.tau
reset()


def eye(m, x, y, z, r, tired=False):
    m.rock(r, W, at(x, y, z, s=(1, .6, 1.1)), rough=0, sub=3); m.rock(r * .52, INK, at(x * .92, y - r * .42, z - (r * .15 if tired else 0), s=(1, .6, 1)), rough=0, sub=2); m.rock(r * .16, W, at(x * .92 + r * .2, y - r * .74, z + r * .2), rough=0)
    if tired: m.box((r * 2.1, r * .9, r * .75), PINK, at(x, y - .004, z + r * .72, ry=.12 * (1 if x > 0 else -1)), bev=r * .2)


def raccoon(m, z, fur, mask, muzzle, r=.27):
    m.rock(r, fur, at(0, 0, z, s=(1.12, .92, .92)), rough=0, sub=4)
    for s in (-1, 1):
        m.cyl(.095, .02, .16, fur, at(s * r * .72, .02, z + r * .82, ry=s * .42), n=14); m.cyl(.055, .012, .1, PINK, at(s * r * .72, -.035, z + r * .8, ry=s * .42), n=12)
        m.rock(.125, mask, at(s * .115, -r * .7, z + .02, s=(1.05, .55, .8), ry=s * .35), rough=0, sub=3)
    m.rock(.115, muzzle, at(0, -r * .88, z - .085, s=(1.05, 1.0, .75)), rough=0, sub=3); m.rock(.04, INK, at(0, -r * .88 - .115, z - .05, s=(1.2, .8, .8)), rough=0, sub=2)


def leg(name, col, shoe, h):
    m = Mesh(5); m.cyl(.065, .06, h, col, at(0, 0, -h / 2), n=12); m.rock(.09, shoe, at(0, -.035, -h + .045, s=(.9, 1.45, .62)), rough=0, sub=3); m.build(name, ao=.2, dist=.1); return m


def arm(name, col, hand, l=.3, r=.055):
    m = Mesh(6); m.cyl(r * .9, r, l, col, at(0, 0, -l / 2), n=12); m.rock(r * 1.3, hand, at(0, 0, -l), rough=0, sub=3); m.build(name, ao=.2, dist=.1); return m


def whole(name, body, bits):
    m = Mesh(1); m.join(body)
    for b, xf in bits: m.join(b, xf)
    m.build(name)


# Pigeon: a hard hat and no contract.
b = Mesh(1); b.rock(.15, PGREY, at(0, .02, .22, s=(.95, 1.35, .95), rx=.3), rough=0, sub=4, top=PGREY2); b.rock(.095, NECK, at(0, -.13, .33, s=(1, .95, 1.2)), rough=0, sub=3, top=PURPLE); b.rock(.09, PGREY, at(0, -.17, .44), rough=0, sub=3)
b.box((.17, .2, .03), PGREY2, at(0, .24, .16, rx=-.25), bev=.01); b.cyl(.028, .004, .09, ORANGE, at(0, -.28, .43, rx=math.pi / 2), n=8)
for s in (-1, 1): eye(b, s * .055, -.215, .465, .034); b.cyl(.011, .011, .1, ORANGE, at(s * .05, 0, .06), n=6); b.box((.05, .08, .012), ORANGE, at(s * .05, -.02, .008), bev=0)
b.rock(.088, YEL, at(0, -.155, .505, s=(1.05, 1.1, .7)), rough=0, sub=3); b.cyl(.118, .112, .016, YEL, at(0, -.17, .5), n=20); b.box((.025, .2, .02), W, at(0, -.155, .565), bev=.005)
b.build("pigeon_body", ao=.25, dist=.12)
w = Mesh(2); w.face([(0, -.1, 0), (.24, -.09, .02), (.38, .02, .01), (.3, .12, 0), (.02, .14, 0)], PGREY2, var=0); w.face([(0, -.1, -.012), (.02, .14, -.012), (.3, .12, -.012), (.38, .02, 0), (.24, -.09, 0)], PGREY, var=0); w.box((.05, .16, .02), INK, at(.24, .03, .006, rz=-.3), bev=0); w.build("pigeon_wing")
whole("pigeon", b, [(w, at(.09, .02, .29, ry=-.5)), (w, at(-.09, .02, .29, ry=.5) @ Matrix.Diagonal((-1, 1, 1, 1)))])

# Grandma: all day, and a handbag.
b = Mesh(3); b.cyl(.31, .17, .52, PURPLE, at(0, 0, .44), n=22, bev=.03); b.ring(.305, .02, W, at(0, 0, .19), n=26); raccoon(b, .93, FUR2, DARK, W)
b.cyl(.27, .15, .17, PURPLE2, at(0, .0, .68), n=20, bev=.02); b.rock(.035, BRASS, at(0, -.19, .67), rough=0, sub=2, slot="metal")
b.rock(.17, HAIR, at(0, .06, 1.13, s=(1.35, 1.1, .7)), rough=.12, sub=3); b.rock(.115, HAIR, at(0, .1, 1.27), rough=.1, sub=3); b.cyl(.008, .008, .34, BRASS, at(.02, .1, 1.28, ry=1.1), n=6)
for s in (-1, 1): eye(b, s * .105, -.225, .95, .058); b.ring(.082, .012, BRASS, at(s * .108, -.262, .945, rx=math.pi / 2), n=20, slot="metal"); b.rock(.03, PINK, at(s * .17, -.2, .86), rough=0)
b.box((.05, .012, .012), BRASS, at(0, -.27, .95), bev=0); b.build("grandma_body", ao=.35, dist=.2); g = Mesh(4)
g.box((.34, .2, .24), RED, at(0, 0, -.12), bev=.05, taper=.9); g.ring(.1, .014, INK, at(0, 0, .02, rx=math.pi / 2), n=18); g.cyl(.035, .035, .03, BRASS, at(0, -.105, -.05, rx=math.pi / 2), n=12, slot="metal"); g.build("grandma_bag", ao=.25, dist=.1)
l = leg("grandma_leg", FUR, INK, .2); a = arm("grandma_arm", PURPLE2, DARK)
whole("grandma", b, [(l, at(.1, 0, .2)), (l, at(-.1, 0, .2)), (a, at(.24, -.02, .72, ry=-.35)), (a, at(-.24, -.02, .72, ry=.35)), (g, at(.36, -.08, .4, s=.85))])

# Intern: a possum who was promised experience.
b = Mesh(7); b.cyl(.2, .165, .36, W, at(0, 0, .5), n=18, bev=.03); b.cyl(.2, .19, .1, BLUE, at(0, 0, .31), n=18, bev=.02); b.rock(.245, PALE, at(0, 0, .93, s=(1.0, .95, .95)), rough=0, sub=4)
b.cyl(.15, .045, .26, W, at(0, -.26, .87, rx=math.pi / 2 + .12), n=16); b.rock(.045, PINK, at(0, -.4, .865), rough=0, sub=2)
for s in (-1, 1): b.cyl(.1, .09, .03, INK, at(s * .21, .04, 1.13, rx=math.pi / 2, rz=s * .3), n=16, bev=.01); b.cyl(.06, .06, .035, PINK, at(s * .21, .036, 1.13, rx=math.pi / 2, rz=s * .3), n=14); eye(b, s * .1, -.2, .975, .062, True); b.box((.016, .012, .26), RED, at(s * .05, -.185, .56, ry=-s * .22), bev=0)
b.box((.11, .02, .14), CREAM, at(0, -.2, .4), bev=.008); b.box((.07, .024, .05), RED, at(0, -.2, .43), bev=0); b.rock(.09, FUR, at(0, -.02, 1.16, s=(1.3, 1, .5)), rough=.35, sub=2); b.build("intern_body", ao=.35, dist=.2)
g = Mesh(8)
for s in (-1, 1): g.box((.02, .3, .22), BOX, at(s * .2, 0, 0), bev=0); g.box((.42, .02, .22), BOX, at(0, s * .15, 0), bev=0); g.box((.02, .3, .1), BOX2, at(s * .25, 0, .12, ry=s * 1.0), bev=0)
g.box((.4, .3, .02), BOX2, at(0, 0, -.1), bev=0); g.box((.16, .012, .05), RED, at(0, -.163, 0), bev=0); g.build("intern_bag", ao=.25, dist=.15)
l = leg("intern_leg", BLUE, INK, .27); a = arm("intern_arm", W, PINK, .28, .048)
whole("intern", b, [(l, at(.085, 0, .28)), (l, at(-.085, 0, .28)), (a, at(.2, -.03, .62, rx=-1.2)), (a, at(-.2, -.03, .62, rx=-1.2)), (g, at(0, -.36, .56))])

# PENNY-9000: does not sleep, does not blink, does judge.
b = Mesh(9); b.box((.62, .5, .5), TEAL, at(0, 0, .55), bev=.07); b.box((.5, .03, .3), TEAL2, at(0, -.25, .56), bev=.02); b.box((.3, .03, .05), INK, at(0, -.268, .62), bev=.005); b.cyl(.05, .05, .02, ORANGE, at(.17, -.27, .47, rx=math.pi / 2), n=14); b.cyl(.05, .05, .02, YEL, at(.05, -.27, .47, rx=math.pi / 2), n=14); b.box((.16, .012, .08), CREAM, at(-.14, -.268, .47), bev=0)
b.cyl(.09, .09, .12, STEEL, at(0, 0, .84), n=14, slot="metal"); b.box((.5, .4, .36), TEAL, at(0, 0, 1.06), bev=.07); b.box((.4, .03, .24), INK, at(0, -.2, 1.06), bev=.03)
for s in (-1, 1): b.box((.085, .02, .11), CYAN, at(s * .09, -.216, 1.08), slot="glow", bev=.015); b.cyl(.05, .05, .06, STEEL, at(s * .27, 0, 1.06, ry=math.pi / 2), n=14, slot="metal"); b.box((.17, .66, .24), INK, at(s * .27, 0, .15), bev=.09); [b.cyl(.075, .075, .18, STEEL, at(s * .27, y, .13, ry=math.pi / 2), n=12, slot="metal") for y in (-.2, 0, .2)]
b.box((.12, .02, .02), CYAN, at(0, -.216, .985), slot="glow", bev=0); b.cyl(.012, .012, .2, STEEL, at(.12, 0, 1.33), n=8, slot="metal"); b.rock(.04, RED, at(.12, 0, 1.45), rough=0, sub=2, slot="glow"); b.build("robot_body", ao=.35, dist=.25)
g = Mesh(10)
for s in (-1, 1): g.box((.03, .5, .28), STEEL, at(s * .33, 0, .02), slot="metal", bev=0); g.box((.69, .03, .28), STEEL, at(0, s * .25, .02), slot="metal", bev=0)
g.box((.66, .5, .03), TEAL2, at(0, 0, -.11), bev=0); g.box((.4, .012, .1), YEL, at(0, -.27, .04), bev=0); g.build("robot_bag", ao=.25, dist=.2)
a = Mesh(11); a.cyl(.055, .055, .34, STEEL, at(0, 0, -.17), n=12, slot="metal"); a.rock(.075, TEAL, at(0, 0, 0), rough=0, sub=3); [a.box((.03, .05, .13), INK, at(s * .05, 0, -.4, ry=-s * .2), bev=.008) for s in (-1, 1)]; a.build("robot_arm", ao=.2, dist=.1)
whole("robot", b, [(a, at(.36, -.02, .7, rx=-1.15)), (a, at(-.36, -.02, .7, rx=-1.15)), (g, at(0, -.52, .6))])

# Alien: came for our leaders, stayed for the paperwork. Origin under the saucer.
b = Mesh(12); prof = [(.12, -.12), (.42, -.08), (.86, .05), (.9, .09), (.8, .14), (.42, .24), (.36, .25)]
for (r1, z1), (r2, z2) in zip(prof, prof[1:]):
    for i in range(32):
        p, q = i * T / 32, (i + 1) * T / 32; b.face([(r1 * math.cos(p), r1 * math.sin(p), z1), (r1 * math.cos(q), r1 * math.sin(q), z1), (r2 * math.cos(q), r2 * math.sin(q), z2), (r2 * math.cos(p), r2 * math.sin(p), z2)], mix(STEEL, W, .3) if z2 < .1 or z2 > .2 else PURPLE, slot="metal" if z2 < .1 else "solid", var=.02)
b.cyl(.13, .2, .04, MAG, at(0, 0, -.13), n=20, slot="glow"); b.cyl(.36, .36, .02, INK, at(0, 0, .25), n=24)
for i in range(10): b.rock(.05, MAG if i % 2 else CYAN, at(.83 * math.cos(i * T / 10), .83 * math.sin(i * T / 10), .115), rough=0, sub=2, slot="glow")
b.rock(.2, GREEN, at(0, 0, .5, s=(1.2, .95, 1)), rough=0, sub=4, top=GREEN2); b.cyl(.1, .08, .14, GREEN, at(0, .0, .3), n=14); b.box((.09, .02, .08), RED, at(0, -.1, .3), bev=.01)
for s in (-1, 1): b.rock(.085, INK, at(s * .1, -.15, .51, s=(.8, .5, 1.25), ry=s * .45), rough=0, sub=3); b.rock(.02, W, at(s * .1 + .02, -.2, .55), rough=0); b.cyl(.01, .01, .14, GREEN, at(s * .09, 0, .74, ry=s * .3), n=6); b.rock(.03, MAG, at(s * .115, 0, .82), rough=0, sub=2, slot="glow")
b.box((.08, .02, .014), INK, at(0, -.19, .405), bev=0); b.build("alien_body", ao=.2, dist=.2)
g = Mesh(13)
b2 = bmesh.new(); bmesh.ops.create_uvsphere(b2, u_segments=24, v_segments=14, radius=.4); bmesh.ops.delete(b2, geom=[v for v in b2.verts if v.co.z < -.01], context="VERTS"); g.bm(b2, W, "glass", at(0, 0, .25, s=(1, 1, 1.45)), var=0); g.build("alien_dome")
whole("alien", b, [(g, Matrix())])
g = Mesh(14)
for i in range(28):
    p, q = i * T / 28, (i + 1) * T / 28; g.face([(.16 * math.cos(p), .16 * math.sin(p), 0), (.55 * math.cos(p), .55 * math.sin(p), -1), (.55 * math.cos(q), .55 * math.sin(q), -1), (.16 * math.cos(q), .16 * math.sin(q), 0)], MAG, "beam", var=0)
g.build("beam")
m = Mesh(15)  # a mug, for the coffee upgrade, and a poster
m.cyl(.13, .14, .28, W, at(0, 0, 0), n=22, bev=.02); m.cyl(.115, .115, .01, BOX2, at(0, 0, .137), n=20); m.ring(.08, .02, W, at(.17, 0, 0, rx=math.pi / 2), n=18); m.box((.14, .02, .1), RED, at(0, -.135, 0), bev=.01); [m.rock(.035, FUR2, at(.03 * math.sin(i * 2), 0, .2 + .05 * i), rough=.2, sub=1) for i in range(3)]; m.build("i_coffee", ao=.2, dist=.1)

# ---- what they wear as they go up a level, in the same place as the body it goes on
def lens(m, x, y, z, r, rim, glass, slot="glow"): m.ring(r, r * .22, rim, at(x, y, z, rx=math.pi / 2), n=20, slot="metal"); m.cyl(r * .95, r * .95, .012, glass, at(x, y - .004, z, rx=math.pi / 2), n=18, slot=slot)
def crown(m, x, y, z, r): m.cyl(r, r * 1.08, r * .7, YEL, at(x, y, z), n=20, slot="metal"); [m.cyl(r * .26, .002, r * .8, YEL, at(x + r * math.cos(i * T / 6), y + r * math.sin(i * T / 6), z + r * .65), n=6, slot="metal") for i in range(6)]; [m.rock(r * .16, RED if i % 2 else CYAN, at(x + r * 1.05 * math.cos(i * T / 6), y + r * 1.05 * math.sin(i * T / 6), z), rough=0, sub=2, slot="glow") for i in range(6)]
def bow(m, x, y, z, r, c): [m.cyl(r * .75, r * .15, r, c, at(x + s * r * .55, y, z, ry=-s * math.pi / 2), n=10) for s in (-1, 1)]; m.rock(r * .28, c, at(x, y - .01, z), rough=0, sub=2)
def flame(m, x, y, z, r): m.cyl(r, .004, r * 4, ORANGE, at(x, y, z - r * 2, rx=math.pi), n=12, slot="glow"); m.cyl(r * .6, .004, r * 2.4, YEL, at(x, y - .002, z - r * 1.2, rx=math.pi), n=10, slot="glow")

w = Mesh(20); w.ring(.1, .013, INK, at(0, -.165, .47, rx=.15), n=22); [lens(w, s * .055, -.245, .468, .046, BRASS, CYAN) for s in (-1, 1)]; w.build("pigeon_w3")
w = Mesh(21); w.ring(.095, .03, RED, at(0, -.14, .35, rx=.25), n=20); w.box((.07, .3, .02), RED, at(.05, .12, .385, rx=.12, rz=.15), bev=.006); w.box((.06, .24, .02), RED, at(-.03, .1, .372, rx=.05, rz=-.25), bev=.006); w.build("pigeon_w4")
w = Mesh(22)
for s in (-1, 1): w.cyl(.045, .045, .2, STEEL, at(s * .052, .12, .36, rx=-.9), n=14, slot="metal", bev=.01); w.cyl(.045, .008, .08, RED, at(s * .052, .01, .45, rx=.67), n=14); w.cyl(.03, .042, .04, INK, at(s * .052, .215, .285, rx=-.9), n=12); w.cyl(.03, .003, .16, ORANGE, at(s * .052, .3, .218, rx=-2.24), n=10, slot="glow")
w.build("pigeon_w5")
w = Mesh(23); w.ring(.105, .012, YEL, at(0, -.16, .3, rx=.55), n=24, slot="metal"); w.cyl(.055, .055, .016, YEL, at(0, -.235, .245, rx=1.25), n=20, slot="metal"); w.build("pigeon_w6")
w = Mesh(24); crown(w, 0, -.155, .6, .075); w.build("pigeon_w7")

w = Mesh(25)
for s in (-1, 1): w.cyl(.105, .105, .03, MAG, at(s * .115, -.29, .95, rx=math.pi / 2), n=5); w.cyl(.075, .075, .034, INK, at(s * .115, -.293, .95, rx=math.pi / 2), n=18); w.box((.02, .22, .02), MAG, at(s * .22, -.2, .955, rz=s * .3), bev=0)
w.box((.06, .025, .02), MAG, at(0, -.295, .96), bev=0); w.build("grandma_w3")
w = Mesh(26); [w.rock(.075, MAG if i % 2 else PINK, at(.24 * math.cos(i * T / 16), .22 * math.sin(i * T / 16), .74 + .02 * math.sin(i * 2)), rough=.5, sub=2, seed=i) for i in range(16)]; [w.rock(.07, MAG if i % 2 else PINK, at(.1, -.25 - .012 * i, .68 - i * .09), rough=.5, sub=2, seed=i + 20) for i in range(4)]; w.build("grandma_w4", ao=.2, dist=.1)
w = Mesh(27); w.cyl(.13, .13, .62, RED, at(0, .34, .72), n=20, bev=.02); w.cyl(.132, .132, .08, W, at(0, .34, .82), n=20); w.cyl(.132, .132, .08, W, at(0, .34, .6), n=20); w.cyl(.15, .01, .24, YEL, at(0, .34, 1.15), n=20); flame(w, 0, .34, .41, .1)
for i in range(4): w.box((.02, .16, .2), BLUE, at(.17 * math.cos(i * T / 4 + .78), .34 + .17 * math.sin(i * T / 4 + .78), .47, rz=i * T / 4 - .78), bev=0)
for s in (-1, 1): w.box((.05, .28, .04), INK, at(s * .13, .16, .74), bev=0)
w.build("grandma_w5")

w = Mesh(28); [w.box((.03, .03, .1), INK, at(.255 * math.cos(a), -.0, .95 + .27 * math.sin(a), ry=-a), bev=0) for a in [i * math.pi / 11 for i in range(12)]]; [w.cyl(.075, .075, .05, RED, at(s * .265, -.0, .93, ry=math.pi / 2), n=16, bev=.01) for s in (-1, 1)]; w.box((.018, .24, .018), INK, at(-.24, -.14, .86, rz=-.25), bev=0); w.rock(.032, INK, at(-.2, -.26, .85), rough=0, sub=2); w.build("intern_w3")
w = Mesh(29)
for i in range(6):
    z1, z2, y1, y2, r1, r2 = .7 - i * .09, .61 - i * .09, .14 + .035 * i, .175 + .035 * i, .15 + .03 * i, .18 + .03 * i
    for j in range(4): u, v = -1 + j / 2, -.5 + j / 2; f = lambda t, y: y + .03 * math.cos(t * 6) - .06 * t * t; w.face([(u * r2, f(u, y2), z2), (v * r2, f(v, y2), z2), (v * r1, f(v, y1), z1), (u * r1, f(u, y1), z1)], RED, var=.02); w.face([(u * r1, f(u, y1) - .008, z1), (v * r1, f(v, y1) - .008, z1), (v * r2, f(v, y2) - .008, z2), (u * r2, f(u, y2) - .008, z2)], YEL, var=.02)
w.ring(.165, .025, YEL, at(0, 0, .69), n=20); w.build("intern_w4")
w = Mesh(30); w.rock(.15, BLUE, at(0, -.0, 1.17, s=(1.1, 1.1, .6)), rough=0, sub=3); w.cyl(.15, .15, .015, RED, at(0, -.09, 1.17), n=18); w.cyl(.012, .012, .09, BRASS, at(0, 0, 1.29), n=8, slot="metal"); [w.box((.17, .045, .012), YEL if s > 0 else RED, at(s * .09, 0, 1.33, rx=s * .35), bev=0) for s in (-1, 1)]; w.cyl(.06, .06, .016, YEL, at(.1, -.21, .56, rx=1.5), n=18, slot="metal"); w.box((.05, .012, .1), BLUE, at(.1, -.2, .64), bev=0); w.build("intern_w5")

w = Mesh(31); w.cyl(.2, .2, .025, INK, at(-.05, 0, 1.255), n=24); w.cyl(.135, .15, .24, INK, at(-.05, 0, 1.38), n=22, bev=.012); w.cyl(.139, .139, .05, RED, at(-.05, 0, 1.3), n=22); bow(w, 0, -.27, .8, .13, RED); w.build("robot_w3")
w = Mesh(32)
for s in (-1, 1):
    w.box((.2, .34, .22), RED, at(s * .43, .04, .97), bev=.03); w.box((.14, .1, .1), STEEL, at(s * .34, .04, .86), slot="metal", bev=.01)
    for i in range(4): w.cyl(.036, .036, .06, INK, at(s * .43 + (-.045 if i % 2 else .045), -.14, .97 + (-.05 if i > 1 else .05), rx=math.pi / 2), n=12); w.cyl(.028, .01, .06, YEL, at(s * .43 + (-.045 if i % 2 else .045), -.17, .97 + (-.05 if i > 1 else .05), rx=math.pi / 2), n=12, slot="glow")
w.build("robot_w4")
w = Mesh(33); w.cyl(.34, .34, .02, BOX, at(0, 0, .84), n=26); [w.box((.12, .5, .02), BOX, at(s * .36, 0, .88, ry=-s * .7), bev=0) for s in (-1, 1)]; w.cyl(.19, .13, .2, BOX2, at(0, 0, .94), n=20, bev=.02); w.cyl(.192, .185, .04, RED, at(0, 0, .87), n=20); w.cyl(.05, .05, .02, YEL, at(0, -.185, .9, rx=1.4), n=5, slot="metal"); [w.rock(.06, YEL if i % 2 else GREEN2, at(.6 * math.cos(i * T / 12), .6 * math.sin(i * T / 12), .215), rough=0, sub=2, slot="glow") for i in range(12)]; w.build("alien_w3")
export("crew.glb")
