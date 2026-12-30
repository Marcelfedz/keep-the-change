class_name World extends Node3D
## The Department of Fines. Loads the models, places them and answers "can I stand here?".

const X := 9.0
const Z0 := -3.0
const Z1 := 22.0
## Solid boxes on the ground, as [min x, min z, max x, max z, height]. A sixth number marks the truck: it moves, and coins ignore it.
var solids: Array[PackedFloat32Array] = []
var env := Environment.new()
var sun := DirectionalLight3D.new()
var window_sign: Label3D
var parts := {}
var mats := {}

func _ready() -> void:
	load_parts("res://models/office.glb")
	put("hall"); put("counter"); put("truck")
	solid(-2.1, -3.4, 2.1, -2.3, 1.24)
	solid(-2.2, 20.6, 2.2, 23, 3.5)
	for x in [-2.7, 2.7]:
		put("queue", Vector3(x, 0, -1.6)); solid(x - .12, -1.8, x + .12, 3.1, 1.0)
	for z in [-.6, 2.4]:
		put("bench", Vector3(-8.4, 0, z)); solid(-9, z - 1.2, -8.0, z + 1.2, .5)
		put("cabinet", Vector3(8.5, 0, z - .8), -PI / 2); put("cabinet", Vector3(8.5, 0, z + .1), -PI / 2); solid(8.0, z - 1.3, 9, z + .6, 1.9)
	for p in [Vector3(-8.4, 0, 4.6), Vector3(8.4, 0, 4.2), Vector3(-7.4, 0, -2.5)]:
		put("plant", p); solid(p.x - .3, p.z - .3, p.x + .3, p.z + .3, .6)
	for z in [0.0, 5.0, 11.0, 17.0]:
		for x in [-4.5, 4.5]: put("lamp", Vector3(x, 5.0, z))
	for x in [-5.0, 0.0, 5.0]: put("lamp", Vector3(x, 5.0, -6.4))
	put("clock", Vector3(-7.4, 4.6, -2.9)); put("desk", Vector3(-5, 0, -6.6)); put("desk", Vector3(5, 0, -6.6))
	for x in [-7.5, -6.6, 6.6, 7.5]: put("cabinet", Vector3(x, 0, -9.0))
	_lights()
	sign_at("FINES", Vector3(0, 3.9, -2.47), 150, Color("fff3d6"))
	window_sign = sign_at("WINDOW 1", Vector3(0, 4.65, -2.95), 90, Color("3a3550"))
	sign_at("PLEASE HAVE EXACT CHANGE", Vector3(5.05, 4.0, -2.95), 58, Color("3a3550"))
	sign_at("NOW SERVING: YOU\nWAIT TIME: YES", Vector3(-5.05, 4.0, -2.95), 58, Color("3a3550"))
	sign_at("HOW AM I DRIVING?", Vector3(0, 1.02, 20.9), 14, Color("c8453a"), PI)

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

func put(part: String, p := Vector3.ZERO, yaw := 0.0) -> MeshInstance3D:
	var n := MeshInstance3D.new(); n.mesh = parts[part]; n.position = p; n.rotation.y = yaw; add_child(n); return n

func sign_at(t: String, p: Vector3, size: int, c: Color, yaw := 0.0) -> Label3D:
	var l := Label3D.new(); l.text = t; l.font = load("res://ui/title.woff2"); l.font_size = size; l.pixel_size = .004; l.modulate = c; l.outline_size = 0
	l.position = p; l.rotation.y = yaw; l.double_sided = false; add_child(l); return l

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

## Is this point in one of the holes in the wall of Window 1?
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
	window_sign.text = "WINDOW %d" % mini(4, w + 1); var d: Array = DAY[clampi(w, 0, 4)]
	if secs <= 0: sun.light_color = Color(d[0]); sun.light_energy = d[1]; env.ambient_light_color = Color(d[2]); env.background_color = Color(d[3]); return
	var t := create_tween().set_parallel(); t.tween_property(sun, "light_color", Color(d[0]), secs); t.tween_property(sun, "light_energy", d[1], secs); t.tween_property(env, "ambient_light_color", Color(d[2]), secs); t.tween_property(env, "background_color", Color(d[3]), secs)

func _lights() -> void:
	var e := env
	e.background_mode = Environment.BG_COLOR; e.background_color = Color("bfe3f0")
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color("cfd8f0"); e.ambient_light_energy = .6
	e.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	var w := WorldEnvironment.new(); w.environment = e; add_child(w)
	var s := sun; s.rotation_degrees = Vector3(-58, -28, 0); s.light_color = Color("ffe6bd"); s.light_energy = .62
	s.shadow_enabled = true; s.directional_shadow_max_distance = 34; s.shadow_blur = 1.6; s.shadow_opacity = .7; add_child(s)
	(parts["hall"] as Mesh).custom_aabb = AABB()
	for c in get_children():  # the ceiling would block the sun
		if c is MeshInstance3D and c.mesh in [parts["hall"], parts["lamp"]]: c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var o := OmniLight3D.new(); o.position = Vector3(0, 4.2, -6); o.omni_range = 9; o.light_color = Color("ffe0a8"); o.light_energy = .35; add_child(o)
