"""What you hold. python art/things.py   Forward is +Y in Blender, -Z in Godot; origin near the wrists."""
from kit import *
FUR, FUR2, DARK, PAD, CUFF, CUFF2 = map(rgb, ("8a8a99", "b9b8c4", "3d3a4a", "e59a9a", "c8453a", "f3e6c8"))
reset()
for s, name in ((-1, "paw_l"), (1, "paw_r")):
    m = Mesh(3 + s)
    m.cyl(.075, .058, .34, FUR, at(0, -.2, 0, rx=-math.pi / 2), n=16, bev=.01)
    for i in range(3): m.cyl(.09 - .002 * i, .088 - .002 * i, .05, CUFF if i % 2 else CUFF2, at(0, -.37 + .05 * i, 0, rx=-math.pi / 2), n=16, bev=.012)
    m.rock(.088, DARK, at(0, .02, 0, s=(1.08, 1.15, .62)), rough=.02, sub=3); m.rock(.055, PAD, at(0, .02, .03, s=(1.1, 1.0, .55)), rough=0, sub=3)
    for i in range(4):
        a = (i - 1.5) * .36; x, y = .098 * math.sin(a) * 1.15, .03 + .098 * math.cos(a); m.rock(.032, DARK, at(x, y, .022, s=(.9, 1.35, .95), rz=-a), rough=.02, sub=3); m.rock(.017, PAD, at(x * 1.02, y + .012, .044, s=(1, 1.2, .6)), rough=0, sub=2)
    m.rock(.032, DARK, at(-s * .085, .0, .03, s=(1.2, .9, .95)), rough=.02, sub=3)
    m.build(name, ao=.35, dist=.12)
INK, WOOD, BLUE, BLUE2, STEEL, W, PURPLE = map(rgb, ("2c2a3a", "9a5f38", "3f7fae", "e8e2d0", "8d97a6", "fbf6e8", "7a3f9a"))
m = Mesh(20)  # sock, open end up, origin at the rim
path = [(0, 0, 0, .1), (0, 0, -.07, .098), (0, 0, -.14, .09), (0, 0, -.21, .09), (0, .01, -.28, .1), (0, .05, -.35, .105), (0, .12, -.385, .095), (0, .2, -.39, .085), (0, .27, -.38, .06), (0, .3, -.375, .01)]
N = 18; rows = []
for k, (x, y, z, r) in enumerate(path):
    a = path[max(0, k - 1)]; b = path[min(len(path) - 1, k + 1)]; d = V((0, b[1] - a[1], b[2] - a[2])).normalized(); u = V((1, 0, 0)); v = d.cross(u)
    rows.append([V((x, y, z)) + (u * math.cos(t) + v * math.sin(t)) * r for t in [math.tau * i / N for i in range(N)]])
for k in range(len(rows) - 1):
    for i in range(N): m.face([rows[k][i], rows[k][(i + 1) % N], rows[k + 1][(i + 1) % N], rows[k + 1][i]], W if k == 0 or k > 6 else CUFF if k % 2 else W, var=.03)
    for i in range(N) if k == 0 else (): m.face([q * .93 + V((0, 0, -.02)) for q in (rows[0][(i + 1) % N], rows[0][i])] + [V((0, 0, -.1))], INK, var=0)
m.ring(.1, .014, W, at(), n=20); m.box((.05, .05, .01), WOOD, at(-.03, -.092, -.2, rx=math.pi / 2), bev=0); m.build("sock", ao=.2, dist=.1)
def bucket(m):
    m.cyl(.13, .175, .3, STEEL, at(0, 0, -.15), slot="metal", n=24); m.cyl(.155, .16, .02, INK, at(0, 0, -.02), n=24); m.ring(.176, .013, W, at(), slot="metal", n=26); m.ring(.15, .01, INK, at(0, 0, -.19), n=26)
m = Mesh(21); bucket(m); m.box((.13, .012, .1), CUFF, at(0, -.158, -.1, rx=-.15), bev=.008); m.build("bucket", ao=.25, dist=.12)
m = Mesh(22)  # wheelbarrow, origin between the handles
b = bmesh.new(); bmesh.ops.create_cube(b, size=1)
for q in b.verts: up = q.co.z > 0; q.co = V((q.co.x * (.72 if up else .46), .62 + q.co.y * (.86 if up else .5) + (.04 if up else 0), -.12 + q.co.z * .34))
top = [f for f in b.faces if f.normal.z > .5]; r = bmesh.ops.inset_region(b, faces=top, thickness=.035); bmesh.ops.translate(b, verts=list({q for f in top for q in f.verts}), vec=(0, 0, -.12)); m.bm(b, BLUE)
for s in (-1, 1): m.cyl(.022, .022, 1.35, WOOD, at(s * .25, .5, -.13, rx=-math.pi / 2 - .1, rz=s * .06), n=10); m.cyl(.03, .03, .16, CUFF, at(s * .285, -.08, -.03, rx=-math.pi / 2 - .1), n=10, bev=.006); m.box((.03, .04, .34), INK, at(s * .22, .38, -.42), bev=.008)
m.cyl(.17, .17, .08, INK, at(0, 1.18, -.38, ry=math.pi / 2), n=20, bev=.02); m.cyl(.08, .08, .09, BLUE2, at(0, 1.18, -.38, ry=math.pi / 2), n=12); m.build("wheelbarrow", ao=.35, dist=.25)
m = Mesh(23)  # icons: shoe, pocket, spite
m.rock(.11, BLUE, at(0, .1, .02, s=(.85, 1.45, .75)), rough=0, sub=3); m.cyl(.085, .075, .16, BLUE, at(0, -.02, .1), n=18, bev=.02); m.box((.19, .4, .045), W, at(0, .06, -.055), bev=.02); m.cyl(.06, .06, .02, INK, at(0, -.02, .18), n=16)
for i in range(3): m.box((.1, .02, .015), W, at(0, .08 + .045 * i, .1 - .012 * i, rx=-.25), bev=.005)
m.build("i_shoes", ao=.25, dist=.1)
m = Mesh(24); m.box((.34, .05, .32), BLUE, at(), bev=.03); m.box((.36, .07, .07), BLUE2, at(0, 0, .15), bev=.02); [m.cyl(.07, .07, .016, rgb("d9793a"), at(x, .0, .2 + z, rx=math.pi / 2, ry=x), n=18, bev=.004) for x, z in ((-.08, .03), (.07, .05))]; [m.rock(.014, W, at(x, -.035, z), rough=0) for x in (-.13, .13) for z in (.15, -.11)]; m.build("i_pockets", ao=.25, dist=.1)
m = Mesh(25); m.rock(.15, PURPLE, at(s=(1, .85, .95)), rough=0, sub=4, top=rgb("a85ac8"))
for s in (-1, 1): m.cyl(.04, .004, .13, CUFF, at(s * .09, 0, .16, ry=s * .35), n=12); m.rock(.036, W, at(s * .055, -.115, .03), rough=0, sub=3); m.rock(.016, INK, at(s * .05, -.148, .025), rough=0, sub=2); m.box((.085, .02, .02), INK, at(s * .058, -.142, .068, ry=s * .45), bev=.005)
m.box((.11, .02, .02), INK, at(0, -.13, -.05), bev=.006); m.build("i_spite", ao=.2, dist=.1)
export("things.glb")
