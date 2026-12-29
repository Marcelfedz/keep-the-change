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
export("things.glb")
