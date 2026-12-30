class_name World extends Node3D
## The Department of Fines: a square hall with a window on every side. Loads the models and answers "can I stand here?".
## The window in use is always the one at z = -3: when it is time for the next one the whole building turns a quarter, with everything in it, and nobody notices.

const X := 16.0
const Z0 := -3.0
const Z1 := 29.0
const MID := Vector3(0, 0, 13)
const DEPT := ["FINES", "COMPLAINTS", "ACCOUNTS", "THE DIRECTOR"]
const SIGN := [["PLEASE HAVE EXACT CHANGE", "NOW SERVING: YOU\nWAIT TIME: YES"], ["COMPLAINTS ABOUT COMPLAINTS:\nWINDOW 5", "THERE IS NO WINDOW 5"], ["WE COUNT\nSO YOU DON'T HAVE TO", "8 ARMS. 0 PATIENCE."], ["BY APPOINTMENT ONLY", "NO APPOINTMENTS"]]
## Boxes in front of each window, and the ones that count now, as [min x, min z, max x, max z, height]. A sixth number marks the truck: it moves, and coins ignore it.
const FURNITURE := [[-2.1, -3.4, 2.1, -2.3, 1.24], [-2.82, -1.8, -2.58, 3.1, 1.0], [2.58, -1.8, 2.82, 3.1, 1.0], [8.9, -3, 10.9, -2.0, 1.9], [11.5, -3, 14.1, -2.0, .5], [-9.0, -2.8, -8.4, -2.2, .6], [14.5, -2.8, 15.1, -2.2, .6]]
var solids: Array[PackedFloat32Array] = []
var facing := 0       ## window in use
var side := 0.0       ## how closed its side shutters are
var shut := false     ## not serving: moving to the next one
var shell := Node3D.new()
var walls: Array[Node3D] = []
var plugs: Array[MeshInstance3D] = []
var mids: Array[Node3D] = []
var sides: Array[Array] = []
var notes: Array[Label3D] = []
var env := Environment.new()
var sun := DirectionalLight3D.new()
var bulb := OmniLight3D.new()  ## over the clerk
var parts := {}
var mats := {}

func _ready() -> void:
	load_parts("res://models/office.glb"); load_parts("res://models/gerald.glb"); add_child(shell); shell.position = MID; put("hall", Vector3.ZERO, 0, shell)
	for k in 4: _wall(k)
	for z in [-10.5, -3.5, 3.5, 10.5]:
		for x in [-10.5, -3.5, 3.5, 10.5]: put("lamp", Vector3(x, 5.0, z), 0, shell)
	for x in [-5.0, 0.0, 5.0]: put("lamp", Vector3(x, 5.0, -6.4))
	put("desk", Vector3(-5, 0, -6.6)); put("desk", Vector3(5, 0, -6.6)); _lights(); face(0)

## Wall k with its counter, its shutters and its furniture, drawn as the front one and turned into place.
func _wall(k: int) -> void:
	var n := Node3D.new(); shell.add_child(n); n.rotation.y = k * PI / 2; walls.append(n); var at := func(x: float, y: float, z: float) -> Vector3: return Vector3(x, y, z) - MID
	put("wall%d" % k, Vector3.ZERO, 0, n); plugs.append(put("plug%d" % k, Vector3.ZERO, 0, n)); put("counter", at.call(0, 0, 0), 0, n)
	for x in [-2.7, 2.7]: put("queue", at.call(x, 0, -1.6), 0, n)
	put("cabinet", at.call(9.4, 0, -2.5), 0, n); put("cabinet", at.call(10.35, 0, -2.5), 0, n); put("bench", at.call(12.8, 0, -2.5), -PI / 2, n); put("plant", at.call(-8.7, 0, -2.5), 0, n); put("plant", at.call(14.8, 0, -2.5), 0, n); put("clock", at.call(7.9 if k % 2 else -8.7, 4.9, -2.9), 0, n)
	mids.append(put("shutter", at.call(0, 3.42, -3.2), 0, n)); sides.append([put("shutter_side", at.call(-5.05, 3.42, -3.2), 0, n), put("shutter_side", at.call(5.05, 3.42, -3.2), 0, n)])
	var note := sign_at("", Vector3(0, -1.17, .1), 60, Color("c8453a"), 0, mids[k]); note.pixel_size = .0036; note.rotation.z = -.04; notes.append(note)
	sign_at(DEPT[k], at.call(0, 3.9, -2.47), 150 if DEPT[k].length() < 7 else 104, Color("fff3d6"), 0, n); sign_at("WINDOW %d" % (k + 1), at.call(0, 4.75, -2.95), 100, Color("3a3550") if k < 3 else Color("ffe0a0"), 0, n)
	for s in 2: sign_at(SIGN[k][s], at.call(5.05 - 10.1 * s, 4.0, -2.95), 50, Color("3a3550") if k < 3 else Color("ffe0a0"), 0, n)

## Where a point goes when the building turns to put the next window in front.
static func turned(p: Vector3) -> Vector3: return Vector3(13 - p.z, p.y, 13 + p.x)

## Makes wall k the front one.
func face(k: int) -> void:
	facing = k; shell.rotation.y = -k * PI / 2; solids = solids.filter(func(s): return s.size() == 6)
	for w in 4:
		for f in FURNITURE:
			var a := Vector3(f[0], 0, f[1]) - MID; var b := Vector3(f[2], 0, f[3]) - MID; var r := Basis(Vector3.UP, (w - k) * PI / 2); a = r * a + MID; b = r * b + MID
			solid(minf(a.x, b.x), minf(a.z, b.z), maxf(a.x, b.x), maxf(a.z, b.z), f[4])
		notes[w].text = "BACK IN\n5 MINUTES" if w == k else "PAID.\nGO AWAY." if w < k else "PAY %d\nFIRST" % w
		mids[w].position.y = 3.42; mids[w].visible = true
		for s in sides[w]: s.position.y = 3.42; s.visible = true
	side = 1.0

## Something large came through wall k.
var yard: MeshInstance3D
func hole(k: int) -> void:
	for w in 4: plugs[w].visible = w != k
	if not yard: yard = put("yard", Vector3.ZERO, 0, walls[0])
	yard.visible = k >= 0
	if k >= 0 and yard.get_parent() != walls[k]: yard.reparent(walls[k], false)

func _process(dt: float) -> void:
	side = move_toward(side, 1.0 if shut else 0.0, dt * 1.6)
	for s in sides[facing]: s.position.y = lerpf(5.75, 3.42, side); s.visible = side > .02

func load_parts(path: String) -> void:
	var s: Node = (load(path) as PackedScene).instantiate()
	for c in s.find_children("*", "MeshInstance3D", true, false):
		var m: Mesh = (c as MeshInstance3D).mesh
		for i in m.get_surface_count(): m.surface_set_material(i, material(m.surface_get_material(i).resource_name))
		parts[String(c.name)] = m
	s.free()

func material(slot: String) -> StandardMaterial3D:
	if mats.has(slot): return mats[slot]
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true; m.roughness = .85; m.metallic_specular = .3
	match slot:
		"metal": m.metallic = .55; m.roughness = .35; m.metallic_specular = .6
		"floor": m.roughness = .4; m.metallic_specular = .45
		"beam": m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.albedo_color = Color(1, 1, 1, .35)
		"glass": m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.albedo_color = Color(1, 1, 1, .28); m.roughness = .1
		"glow": m.emission_enabled = true; m.emission = Color("ffe2a0"); m.emission_energy_multiplier = .45
	mats[slot] = m; return m

func put(part: String, p := Vector3.ZERO, yaw := 0.0, to: Node3D = self) -> MeshInstance3D:
	var n := MeshInstance3D.new(); n.mesh = parts[part]; n.position = p; n.rotation.y = yaw; to.add_child(n); return n

func sign_at(t: String, p: Vector3, size: int, c: Color, yaw := 0.0, to: Node3D = self) -> Label3D:
	var l := Label3D.new(); l.text = t; l.font = load("res://ui/title.woff2"); l.font_size = size; l.pixel_size = .004; l.modulate = c; l.outline_size = 0
	l.position = p; l.rotation.y = yaw; l.double_sided = false; to.add_child(l); return l

func solid(x0: float, z0: float, x1: float, z1: float, h: float) -> void:
	solids.append(PackedFloat32Array([x0, z0, x1, z1, h]))

## Pushes a circle out of the walls and of anything taller than its feet.
func push_out(p: Vector3, r: float) -> Vector3:
	p.x = clampf(p.x, -X + r, X - r); p.z = clampf(p.z, Z0 + r, Z1 - r)
	for s in solids:
		if p.y > s[4] - .25: continue
		var a := p.x - (s[0] - r); var b := (s[2] + r) - p.x; var c := p.z - (s[1] - r); var d := (s[3] + r) - p.z
		if minf(minf(a, b), minf(c, d)) <= 0: continue
		var k := minf(minf(a, b), minf(c, d))
		if k == a: p.x -= a
		elif k == b: p.x += b
		elif k == c: p.z -= c
		else: p.z += d
	return p

## Is this point in one of the holes in the wall of the window in use?
static func opening(p: Vector3) -> bool:
	return p.y > 1.15 and p.y < 3.4 and (absf(p.x) < 1.8 or (absf(p.x) > 2.6 and absf(p.x) < 7.5))

## Is this point inside a piece of furniture?
func blocked(p: Vector3) -> bool:
	for s in solids: if s.size() == 5 and p.x > s[0] and p.x < s[2] and p.z > s[1] and p.z < s[3] and p.y < s[4] - .1: return true
	return false

## Height of the furniture under a point.
func floor_at(p: Vector3) -> float:
	var y := 0.0
	for s in solids:
		if s.size() == 5 and p.x > s[0] and p.x < s[2] and p.z > s[1] and p.z < s[3] and p.y > s[4] - .25: y = maxf(y, s[4])
	return y

## You have been here for hours: morning, afternoon, sunset, night. Sun, sun strength, room, outside.
const DAY := [["ffe6bd", .62, "cfd8f0", "bfe3f0"], ["ffd08a", .68, "e2d2cc", "ffd9a0"], ["ff9258", .66, "d2b0d4", "ff9e7a"], ["93a8ff", .42, "9a9ce0", "1c2050"], ["ffe6bd", .7, "dfe0f0", "bfe3f0"]]
func mood(w: int, secs := 4.0) -> void:
	var d: Array = DAY[clampi(w, 0, 4)]; bulb.light_energy = [.35, .35, .5, 1.1, .5][clampi(w, 0, 4)]
	if secs <= 0: sun.light_color = Color(d[0]); sun.light_energy = d[1]; env.ambient_light_color = Color(d[2]); env.background_color = Color(d[3]); return
	var t := create_tween().set_parallel(); t.tween_property(sun, "light_color", Color(d[0]), secs); t.tween_property(sun, "light_energy", d[1], secs); t.tween_property(env, "ambient_light_color", Color(d[2]), secs); t.tween_property(env, "background_color", Color(d[3]), secs)

func _lights() -> void:
	var e := env
	e.background_mode = Environment.BG_COLOR; e.background_color = Color("bfe3f0")
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color("cfd8f0"); e.ambient_light_energy = .6
	e.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	var w := WorldEnvironment.new(); w.environment = e; add_child(w)
	var s := sun; s.rotation_degrees = Vector3(-58, -28, 0); s.light_color = Color("ffe6bd"); s.light_energy = .62
	s.shadow_enabled = true; s.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL; s.directional_shadow_max_distance = 38; s.shadow_blur = 1.6; s.shadow_opacity = .7; shell.add_child(s)
	var big := []
	for k in 4: big += [parts["wall%d" % k], parts["plug%d" % k]]
	for c in shell.find_children("*", "MeshInstance3D", true, false):  # ceiling and walls would block the sun
		if c.mesh == parts["hall"] or c.mesh == parts["lamp"] or c.mesh in big: c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var o := bulb; o.position = Vector3(0, 4.2, -6); o.omni_range = 9; o.light_color = Color("ffe0a8"); o.light_energy = .35; add_child(o)
