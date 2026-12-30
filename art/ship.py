"""The Mother Ship, only for the last window. python art/ship.py   Origin in the middle of the hull; the captain looks to -Y (towards +Z in Godot)."""
from kit import *
STEEL, STEEL2, DARK, PURPLE, MAG, CYAN, YEL, GREEN, GREEN2, INK, W, RED, WOOD, WALL, ORANGE = map(rgb, ("9aa6b6", "c9d2de", "3a3550", "7a3f9a", "ff4fd0", "4fe6ff", "ffc23a", "7ee04a", "b8f58a", "2c2a3a", "ffffff", "c8453a", "5a3423", "8d8f7c", "f08a2c"))
T = math.tau; reset(); N = 56


def spin(m, prof, tone, slot="solid", n=N):
    for k, ((r1, z1), (r2, z2)) in enumerate(zip(prof, prof[1:])):
        for i in range(n):
            p, q = i * T / n, (i + 1) * T / n; c, s = tone(k, i); m.face([(r1 * math.cos(p), r1 * math.sin(p), z1), (r1 * math.cos(q), r1 * math.sin(q), z1), (r2 * math.cos(q), r2 * math.sin(q), z2), (r2 * math.cos(p), r2 * math.sin(p), z2)], c, s, var=.03)


b = Mesh(1)
spin(b, [(.62, -.62), (1.25, -.56), (1.3, -.44), (2.3, -.3), (2.36, -.2), (3.2, .0), (3.42, .12), (3.3, .26), (2.2, .52), (1.5, .72), (1.35, .74)], lambda k, i: ((PURPLE, "solid") if k in (1, 3) else (MAG, "solid") if k == 5 or (k == 2 and i % 7 == 0) else (STEEL if (i // 4) % 2 else STEEL2, "metal")))
b.cyl(.6, .6, .05, INK, at(0, 0, -.6), n=32); b.ring(.62, .07, YEL, at(0, 0, -.62), n=40, slot="metal")
for i in range(8): a = i * T / 8 + .2; b.box((.5, .16, .07), DARK, at(1.8 * math.cos(a), 1.8 * math.sin(a), -.39, rz=a, ry=.13), bev=.02); b.cyl(.1, .1, .05, RED if i % 2 else YEL, at(2.75 * math.cos(a), 2.75 * math.sin(a), -.14, ry=-.2 * math.cos(a), rx=.2 * math.sin(a)), n=14, slot="glow")
# the captain's bubble hangs from the front edge
b.cyl(.62, .55, .16, YEL, at(0, -2.75, -.24), n=28, slot="metal"); b.rock(.25, GREEN, at(0, -2.78, -.58, s=(1.2, .95, 1)), rough=0, sub=4, top=GREEN2); b.cyl(.13, .2, .22, RED, at(0, -2.75, -.86), n=16)
for s in (-1, 1): b.rock(.105, INK, at(s * .13, -2.97, -.56, s=(.8, .5, 1.25), ry=s * .45), rough=0, sub=3); b.rock(.026, W, at(s * .13 + .02, -3.03, -.51), rough=0)
b.box((.1, .02, .016), INK, at(0, -3.015, -.7), bev=0); b.cyl(.17, .16, .1, YEL, at(0, -2.76, -.33), n=18, slot="metal"); b.build("ship_hull", ao=.35, dist=.8)
g = Mesh(2); s2 = bmesh.new(); bmesh.ops.create_uvsphere(s2, u_segments=28, v_segments=16, radius=.6); bmesh.ops.delete(s2, geom=[v for v in s2.verts if v.co.z > .02], context="VERTS"); g.bm(s2, W, "glass", at(0, -2.75, -.3, s=(1, 1, 1.25)), var=0); g.build("ship_glass")
r = Mesh(3)
for i in range(28): a = i * T / 28; r.rock(.105, [MAG, CYAN, YEL][i % 3] if i % 2 else W, at(3.4 * math.cos(a), 3.4 * math.sin(a), .1), rough=0, sub=2, slot="glow")
r.build("ship_lights")
c = Mesh(4); c.rock(.3, STEEL, at(0, 0, 0), rough=0, sub=3, slot="metal"); c.cyl(.17, .15, 1.0, DARK, at(0, .55, 0, rx=math.pi / 2), n=20); [c.ring(.18, .035, YEL, at(0, y, 0, rx=math.pi / 2), n=22, slot="metal") for y in (.3, .65, 1.0)]; c.cyl(.12, .12, .02, ORANGE, at(0, 1.055, 0, rx=math.pi / 2), n=18, slot="glow"); c.build("ship_gun", ao=.2, dist=.3)
# level two: jets and fins
e = Mesh(5)
for i in range(3):
    a = i * T / 3 + .52; x, y = 2.9 * math.cos(a), 2.9 * math.sin(a); e.cyl(.34, .26, .5, STEEL2, at(x, y, -.32), n=22, slot="metal", bev=.03); e.cyl(.24, .24, .04, CYAN, at(x, y, -.575), n=20, slot="glow"); e.ring(.33, .05, RED, at(x, y, -.2), n=24); e.box((.8, .07, .5), RED, at(3.55 * math.cos(a), 3.55 * math.sin(a), .1, rz=a, ry=-.5), bev=.02)
e.build("ship_w2", ao=.2, dist=.3)
# level three: a disco ball, and gold where there was steel
d = Mesh(6); s3 = bmesh.new(); bmesh.ops.create_uvsphere(s3, u_segments=20, v_segments=12, radius=.42)
for i, f in enumerate(s3.faces): d.face([v.co + V((0, 0, -.42)) for v in f.verts], [CYAN, MAG, YEL, W][(i * 7) % 4], "glow" if i % 3 == 0 else "metal", var=.2)
d.cyl(.03, .03, .2, STEEL, at(0, 0, .05), n=8, slot="metal"); d.build("ship_disco")
# what is left of the ceiling round it
k = Mesh(7); rr = random.Random(4)
for i in range(40): a = i * T / 40 + rr.uniform(-.05, .05); q = 3.45 + rr.uniform(-.25, .35); k.box((rr.uniform(.4, .9), rr.uniform(.35, .7), rr.uniform(.08, .2)), WALL if i % 3 else WOOD, at(q * math.cos(a), q * math.sin(a), -rr.uniform(.0, .22), rz=a + rr.uniform(-.5, .5), rx=rr.uniform(-.5, .5), ry=rr.uniform(-.5, .5)), bev=.02)
k.build("ship_rubble", ao=.3, dist=.4)
i = Mesh(8); [i.join(m, xf) for m, xf in ((b, None), (g, None), (r, None), (c, at(0, .9, -.75)))]; i.build("mothership")
export("ship.glb")
