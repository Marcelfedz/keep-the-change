class_name Truck extends Node3D
## The dump truck: fill it, press E, and it backs up to the side window and tips everything in. Also the magnet that feeds it.

signal sent
signal tipped(worth: int)
signal beeped
signal clanked(at: Vector3)
signal crashed(at: Vector3)
signal fitted(at: Vector3)
enum { AWAY, LOAD, BACK, TIP, HOME, MOVE, CRASH }
const X := 5.1
const PARK := 2.2
const DOCK := -1.25
const RIM := 1.44   ## of the bare bed
const STOREY := .2  ## what each Bigger Bed adds
const BOOM := 1.15  ## seconds of rumble before the wall goes
const HOLE := Vector3(16, 1.8, 1.5)
var game: Node3D
var state := AWAY
var t := 0.0
var bed := Node3D.new()
var tyres: Array[MeshInstance3D] = []
var coins := MultiMesh.new()
var seat := PackedVector3Array()
var floor_mesh := MeshInstance3D.new()
var level := 0.0
var bounce := 0.0
var tip := 0.0
var z := 14.0
var solid: PackedFloat32Array
var beep := 0.0
var pouring := 0
var lost := 0.0
var extras := Node3D.new()      ## bolted to the chassis
var boards := Node3D.new()      ## stacked on the bed
var flames: Array[MeshInstance3D] = []
var worn := {}                  ## what is already bolted on
var fresh: Array[Node3D] = []   ## new parts waiting for you to look
var fit_t := 0.0
var debris: Array[Dictionary] = []
var dust := CPUParticles3D.new()
## Magnet
var trolley := Node3D.new()
var plate := Node3D.new()
var chain := MeshInstance3D.new()
var clump := MultiMeshInstance3D.new()
var grip := 0
var m_state := 0
var m_t := 0.0
var spot := Vector3.INF

func _ready() -> void:
	var w: World = game.world; w.load_parts("res://models/truck.glb"); visible = false; _dust(w); position = Vector3(X, 0, z); add_child(bed); _part("dumper_body", self); _part("dumper_bed", bed)
	for p in [Vector3(.84, .42, 1.95), Vector3(-.84, .42, 1.95), Vector3(.84, .42, -.75), Vector3(-.84, .42, -.75)]: tyres.append(_part("dumper_tyre", self, p))
	var mat := ShaderMaterial.new(); mat.shader = load("res://shaders/coin.gdshader"); coins.transform_format = MultiMesh.TRANSFORM_3D; coins.mesh = Heap.coin_mesh(10); coins.instance_count = 240
	var mi := MultiMeshInstance3D.new(); mi.multimesh = coins; mi.material_override = mat; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.custom_aabb = AABB(Vector3(-2, -1, -1), Vector3(4, 4, 5)); bed.add_child(mi)
	for i in 240: var a := fmod(i * .7549, 1) * 2 - 1; var b := fmod(i * .5698, 1) * 2 - 1; seat.append(Vector3(a * .92, (1 - a * a) * (1 - b * b) * .5 + (i % 5) * .012, 1.24 + b * 1.14))
	var box := BoxMesh.new(); box.size = Vector3(1.8, .02, 2.3); floor_mesh.mesh = box; var bm := StandardMaterial3D.new(); bm.albedo_color = Color("8a3f1c"); floor_mesh.material_override = bm; bed.add_child(floor_mesh)
	for s in [-1, 1]:
		var l := Label3D.new(); l.text = "TOTALLY LEGAL TENDER"; l.font = load("res://ui/title.woff2"); l.font_size = 40; l.pixel_size = .0042; l.modulate = Color("fff3d6"); l.outline_size = 0; l.position = Vector3(s * 1.075, .4, 1.24); l.rotation = Vector3(-.14, s * PI / 2, 0); l.double_sided = false; bed.add_child(l)
	add_child(extras); bed.add_child(boards)
	solid = PackedFloat32Array([0, 0, 0, 0, 3, 1]); _magnet(w, mat)

func _part(n: String, to: Node3D, p := Vector3.ZERO) -> MeshInstance3D:
	var m := MeshInstance3D.new(); m.mesh = game.world.parts[n]; m.position = p; to.add_child(m); return m

func owned() -> bool: return game.state.levels.truck > 0
func cap() -> int: return int(1500 * game.state.perk("bed"))
func room() -> int: return cap() - game.state.in_truck if state == LOAD else 0
func bonus() -> float: return 1.5 * game.state.perk("bulk")
func pace() -> float: return game.state.perk("turbo")
func top() -> float: return RIM + STOREY * game.state.levels.bed
func target() -> Vector3: return Vector3(X, top() + .3, z + .1)

## Bolts on everything bought so far. The shop uses it too, to show what you would get.
static func dress(parts: Dictionary, body_to: Node3D, bed_to: Node3D, lv: Dictionary) -> Dictionary:
	var out := {}; var add := func(n: String, to: Node3D, p := Vector3.ZERO, s := 1.0) -> MeshInstance3D:
		var m := MeshInstance3D.new(); m.mesh = parts[n]; m.position = p; m.scale = Vector3.ONE * s; to.add_child(m); out[n if not out.has(n) else n + str(out.size())] = m; return m
	for i in lv.bed: add.call("up_bed%d" % (i + 1), bed_to, Vector3(0, .72 + STOREY * i, 0))
	for i in mini(5, lv.bulk): add.call("up_bulk%d" % (i + 1), body_to)
	for i in lv.turbo: add.call("up_turbo%d" % (i + 1), body_to)
	if lv.bulk >= 3: var l := Label3D.new(); l.text = "BUY MORE\nPAY MORE"; l.font = load("res://ui/title.woff2"); l.font_size = 40; l.line_spacing = -8; l.pixel_size = .0052; l.modulate = Color("fff3d6"); l.outline_size = 0; l.position = Vector3(0, 2.72, 1.56); l.double_sided = false; body_to.add_child(l)
	if lv.nephew: add.call("i_nephew", body_to, Vector3(0, 1.84, 1.88), .95)
	if lv.bed >= 3: for s in [-1, 1]: add.call("dumper_tyre", body_to, Vector3(s * .84, .42, .3))
	if lv.bed >= 5: for s in [-1, 1]: add.call("dumper_tyre", body_to, Vector3(s * .84, .42, 1.1), .9)
	return out

static var _gold: StandardMaterial3D
static func gold() -> StandardMaterial3D:
	if not _gold: _gold = StandardMaterial3D.new(); _gold.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; _gold.albedo_color = Color(1, .74, .16, .9); _gold.metallic = .6; _gold.roughness = .22; _gold.metallic_specular = .8; _gold.emission_enabled = true; _gold.emission = Color("ffb020"); _gold.emission_energy_multiplier = .12
	return _gold

func _dress() -> void:
	var lv: Dictionary = game.state.levels; var now := {}; for k in ["bed", "bulk", "turbo", "nephew", "magnet"]: now[k] = lv[k]
	if now == worn: return
	var first := worn.is_empty(); var had := {}; for c in extras.get_children() + boards.get_children(): had[c.get_meta("part", "")] = true; c.get_parent().remove_child(c); c.queue_free()
	var got := dress(game.world.parts, extras, boards, lv); fresh.clear(); flames.clear()
	for k in got: got[k].set_meta("part", k); if not first and not had.has(k): fresh.append(got[k]); got[k].scale *= .001
	if lv.turbo > 0: for s in [-1, 1]: _flame(Vector3(s * 1.15, 2.66, 1.17), Vector3(PI - .55, 0, 0))
	if lv.turbo > 4: for s in [-1, 1]: _flame(Vector3(s * 1.2, 1.75, 1.24), Vector3(PI / 2, 0, 0))
	var g: Material = gold() if lv.bulk > 5 else null; for m in find_children("*", "MeshInstance3D", true, false): if m.mesh in [game.world.parts.dumper_body, game.world.parts.dumper_bed]: m.material_overlay = g
	plate.scale = Vector3.ONE * (.85 + .11 * lv.magnet); for c in plate.find_children("ring*", "", false, false): plate.remove_child(c); c.queue_free()
	for i in int(lv.magnet / 2.0): var r := _part("up_magnet", plate, Vector3(0, .11 * i, 0)); r.name = "ring%d" % i
	worn = now; fit_t = 0

func _flame(p: Vector3, r: Vector3) -> void:
	var f := _part("flame", extras, p); f.rotation = r; f.set_meta("part", "flame"); f.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; f.visible = false; flames.append(f)

## New parts drop into place, one clank each, once you have closed the catalogue.
func _fit(dt: float) -> void:
	if fresh.is_empty() or game.shop.visible or state == CRASH: return
	if fit_t == 0: fitted.emit(global_position + Vector3(0, 1.8, 0)); dust.position = position + Vector3(0, 1.6, 0); dust.amount = 24; dust.restart(); dust.emitting = true
	fit_t += dt; var k := clampf(fit_t / .55, 0, 1); var s := 1 + 2.7 * pow(k - 1, 3) + 1.7 * pow(k - 1, 2)
	for f in fresh: f.scale = Vector3.ONE * maxf(.001, s) * (.95 if f.get_meta("part") == "i_nephew" else 1.0)
	if k >= 1: fresh.clear(); fit_t = 0; bounce = 1; clanked.emit(global_position)

func _dust(w: World) -> void:
	var ball := SphereMesh.new(); ball.radius = .5; ball.height = 1; ball.radial_segments = 8; ball.rings = 4; var m := StandardMaterial3D.new(); m.albedo_color = Color("efe2c8"); m.roughness = 1; ball.material = m
	dust.mesh = ball; dust.emitting = false; dust.one_shot = true; dust.explosiveness = .9; dust.lifetime = 1.5; dust.direction = Vector3(-1, .5, 0); dust.spread = 75; dust.initial_velocity_min = 1.5; dust.initial_velocity_max = 7; dust.damping_min = 3; dust.damping_max = 6; dust.gravity = Vector3(0, .8, 0); dust.scale_amount_min = .3; dust.scale_amount_max = 1.5; dust.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var c := Curve.new(); c.add_point(Vector2(0, .3)); c.add_point(Vector2(.2, 1)); c.add_point(Vector2(1, 0)); dust.scale_amount_curve = c; w.add_child.call_deferred(dust)

## Bought: it does not use the door. A rumble, the wall, a skid, and it is parked.
func crash() -> void:
	state = CRASH; t = 0; visible = false; game.state.hole = (game.state.facing + 3) % 4; sent.emit()

func _crash(dt: float) -> void:
	var before := t - dt
	if t < BOOM: game.shake = maxf(game.shake, .75 * t / BOOM); position = Vector3(26, 0, HOLE.z); return
	if before < BOOM:
		visible = true; game.world.hole(game.state.hole); game.shake = 1.5; crashed.emit(HOLE); dust.position = HOLE; dust.amount = 90; dust.restart(); dust.emitting = true; _burst()
	var k := clampf((t - BOOM) / 1.5, 0, 1); var e := 1 - pow(1 - k, 2.6); var skid := smoothstep(.25, .8, k); rotation.y = -PI / 2 * (1 - skid) + sin(skid * PI) * .35; z = PARK; tip = 0
	position = Vector3(lerpf(19.5, X, e), absf(sin(k * PI * 3)) * .16 * (1 - k), lerpf(HOLE.z, PARK, e) + sin(e * PI) * .9); for w in tyres: w.rotation.x += dt * 16 * (1 - k); bed.rotation.z = sin(k * 14) * .08 * (1 - k)
	if k >= 1: state = LOAD; t = 0; rotation.y = 0; bed.rotation.z = 0; bounce = 1; clanked.emit(position); game.shake = maxf(game.shake, .5)

func _burst() -> void:
	for i in 64:
		var m := _part("chunk" if i % 3 else "brick", game.world); m.scale = Vector3.ONE * randf_range(.18, .75) * (1.0 if i % 3 else .6); m.position = HOLE + Vector3(-.2, randf_range(-1.6, 1.6), randf_range(-1.5, 1.5))
		debris.append({"m": m, "v": Vector3(randf_range(-13, -3), randf_range(1, 8), randf_range(-5, 5)), "w": Vector3(randf_range(-9, 9), randf_range(-9, 9), randf_range(-9, 9)), "t": 0.0})
	for i in 40: game.coins.spawn(HOLE + Vector3(-1, randf() * 1.5, randf_range(-1, 1)), Vector3(randf_range(-9, -2), randf_range(2, 8), randf_range(-4, 4)), 0)

func _rubble(dt: float) -> void:
	for d in debris:
		d.t += dt; var m: MeshInstance3D = d.m; d.v.y -= 16 * dt; m.position += d.v * dt; m.rotation += d.w * dt; var low: float = m.scale.x * .3 + maxf(0, game.hill.height_at(m.position.x, m.position.z))
		if m.position.y < low and d.v.y < 0: m.position.y = low; d.v = Vector3(d.v.x * .55, -d.v.y * .32 if d.v.y < -1.5 else 0.0, d.v.z * .55); d.w *= .45
		if d.t > 7: m.scale *= exp(-dt * 5)
		if d.t > 8: m.queue_free()
	debris = debris.filter(func(d): return d.t <= 8)

## After a purchase or a load.
func refit() -> void:
	if owned() and game.state.hole < 0: game.state.hole = (game.state.facing + 3) % 4
	if owned() and state != CRASH: game.world.hole(game.state.hole)
	_dress()
	if owned() and state == AWAY: state = LOAD; z = PARK; visible = true
	if not owned(): state = AWAY; visible = false
	trolley.visible = owned() and game.state.levels.magnet > 0

## The building turned: from its old place it drives round the heap to the new window. The load stays on.
func turn() -> void:
	trolley.position = World.turned(trolley.position); spot = Vector3.INF; if m_state == 1: m_state = 0
	if state != AWAY: state = MOVE; t = 0; beep = 0; bed.rotation.z = 0; visible = true; sent.emit()

## Along a circle round the heap, sliding into place at the end.
func _drive(dt: float) -> void:
	tip = maxf(0, tip - dt * 2.2); var k := clampf(t / 5.0, 0, 1); var e := k * k * (3 - 2 * k); var r := Vector3(X, 0, PARK) - World.MID; var a := (e - 1) * PI / 2; var p := Basis(Vector3.UP, a) * r; var along := p.cross(Vector3.UP); var in_out := smoothstep(0, .18, k) * (1 - smoothstep(.8, 1, k))
	z = PARK; rotation.y = lerp_angle(a * (1 - smoothstep(.5, 1, k)), atan2(along.x, along.z), in_out); position = World.MID + p; for w in tyres: w.rotation.x += dt * 9 * sin(k * PI)
	if k >= 1: state = LOAD; t = 0; rotation.y = 0; clanked.emit(position); bounce = 1

## Does a coin moving from p to q fall into the bed?
func catches(p: Vector3, q: Vector3) -> bool:
	return state == LOAD and q.y < p.y and q.y < top() + .1 and q.y > .7 and absf(q.x - X) < 1.0 and q.z > z - 1.3 and q.z < z + 1.25 and game.state.in_truck < cap()

func put(n: int) -> void:
	var take := mini(n, cap() - game.state.in_truck); game.state.in_truck += take; bounce = 1
	if n > take: game.hill.add(Vector3(X, 0, 6.5), n - take)
	if game.state.in_truck >= cap() and game.state.levels.nephew > 0: send()

func send() -> bool:
	if state != LOAD or game.state.in_truck == 0: return false
	state = BACK; t = 0; sent.emit(); return true

func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo and e.physical_keycode == KEY_E and owned() and not game.menu.visible: send()

func _physics_process(dt: float) -> void:
	_rubble(dt)
	if not owned(): return
	if state == LOAD and game.state.in_truck > 0 and game.hill.total == 0 and grip == 0 and t > 6: send()  # the last load goes by itself
	t += dt; var before := z; var v := pace(); beep -= dt
	match state:
		HOME:
			z = move_toward(z, PARK, dt * 5 * v * clampf(absf(z - PARK) + .2, .2, 1)); tip = maxf(0, tip - dt * 2.2 * v)
			if absf(z - PARK) < .03 and tip == 0: z = PARK; state = LOAD
		BACK:
			if t > .35 / v:
				z = move_toward(z, DOCK, dt * 3.4 * v * clampf(absf(z - DOCK) + .25, .25, 1))
				if beep <= 0: beep = .42 / v; beeped.emit()
			if absf(z - DOCK) < .03: state = TIP; t = 0; lost = 0; pouring = game.state.in_truck; clanked.emit(global_position); bounce = 1
		MOVE: _drive(dt)
		CRASH: _crash(dt)
		TIP:
			tip = minf(1, tip + dt * 1.6 * v)
			if tip > .55 and not game.world.shut: _pour(dt, v)
			if game.state.in_truck == 0 and tip >= 1: tipped.emit(pouring); state = HOME; t = 0
	if absf(z - before) > 0: for w in tyres: w.rotation.x += (z - before) / .42
	if state >= MOVE: solid[0] = position.x - 1.7; solid[1] = position.z - 1.7; solid[2] = position.x + 1.7; solid[3] = position.z + 1.7
	else: position = Vector3(X, 0, z); solid[0] = X - 1.05; solid[1] = z - 1.6; solid[2] = X + 1.05; solid[3] = z + 2.75
	if not game.world.solids.has(solid): game.world.solids = game.world.solids.filter(func(s): return s.size() < 6) + ([solid.duplicate()] as Array[PackedFloat32Array])
	_fit(dt); if trolley.visible: _swing(dt)

func _pour(dt: float, v: float) -> void:
	lost += maxf(pouring / 2.2, 30.0) * v * dt; var n := mini(int(lost), game.state.in_truck)
	if n <= 0: return
	lost -= n; game.state.in_truck -= n
	for i in mini(5, n):
		var part := int(n / float(mini(5, n))) + (1 if i < n % mini(5, n) else 0); game.coins.spawn(Vector3(X + randf_range(-.85, .85), 1.85 + randf() * .3 + .09 * game.state.levels.bed, -2.75), Vector3(randf_range(-.6, .6), randf_range(.2, 1.6), randf_range(-5, -3)), part)
	game.earn(n * (bonus() - 1) * game.gerald.mult())

func _process(dt: float) -> void:
	if not visible: return
	bounce = maxf(0, bounce - dt * 5); var full: float = clampf(float(game.state.in_truck) / cap(), 0, 1); level = lerpf(level, full, 1 - exp(-dt * 10)); var ease_tip := smoothstep(0.0, 1.0, tip); var hum := sin(t * 60) * .006 if state != LOAD else 0.0
	bed.position = Vector3(0, .72 + ease_tip * .62 - bounce * .02 + hum, -1.3); bed.rotation.x = -ease_tip * .85
	var y: float = .07 + level * (.62 + STOREY * game.state.levels.bed); floor_mesh.position = Vector3(0, y, 1.24); floor_mesh.visible = game.state.in_truck > 0; coins.visible_instance_count = ceili(240 * minf(1, level * 3)) if game.state.in_truck > 0 else 0
	var going := state in [BACK, TIP, HOME, MOVE, CRASH]
	for f in flames: f.visible = going or fmod(t, 3.0) < .12; f.scale = Vector3(1, randf_range(.6, 1.3) * (.6 + .16 * game.state.levels.turbo), 1)
	var k := lerpf(.9, 1.0, level); var slide := -ease_tip * (1 - level) * .8
	for i in coins.visible_instance_count: var s := seat[i]; coins.set_instance_transform(i, Transform3D(Basis(Vector3(sin(i * 2.1), 0, cos(i * 2.1)), .3) * Basis(Vector3.UP, i) * Basis.from_scale(Vector3.ONE * 1.1), Vector3(s.x * k, y + s.y * (.2 + level) + absf(sin(bounce * PI + i)) * bounce * .06, maxf(.1, s.z + slide))))

func _magnet(w: World, mat: Material) -> void:
	game.world.add_child.call_deferred(trolley); trolley.position = Vector3(X, 4.95, 2.3); trolley.visible = false; _part("trolley", trolley); trolley.add_child(plate); _part("magnet", plate); trolley.add_child(chain)
	var c := CylinderMesh.new(); c.top_radius = .025; c.bottom_radius = .025; c.height = 1; c.radial_segments = 6; chain.mesh = c; chain.material_override = w.material("metal")
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = Heap.coin_mesh(10); mm.instance_count = 90; clump.multimesh = mm; clump.material_override = mat; clump.visible = false; plate.add_child(clump); plate.position.y = -1.2
	for i in 90: var r := .72 * sqrt(i / 90.0); mm.set_instance_transform(i, Transform3D(Basis(Vector3(sin(i * 2.1), 0, cos(i * 2.1)), .5 + fmod(i * .37, 1)) * Basis(Vector3.UP, i), Vector3(cos(i * 2.4) * r, -.08 - (1 - r) * .42 * fmod(i * .61, 1), sin(i * 2.4) * r)))

func grip_cap() -> int: return int(120 * game.state.perk("magnet"))

## Heap, up, truck, drop. Pennies are not magnetic. Nobody has told it.
func _swing(dt: float) -> void:
	m_t += dt; var v := 3.2 * pace(); var at := trolley.position; var low := -1.3
	match m_state:
		0:
			if spot == Vector3.INF:
				var top := .02
				for i in 10: var q := Vector3(randf_range(-6, 6), 0, randf_range(6.5, 18)); q.y = game.hill.height_at(q.x, q.z); if q.y > top: top = q.y; spot = q
				if spot == Vector3.INF: spot = game.hill.nearest(Vector3(0, 0, 13))
				if spot == Vector3.INF: return
			at = at.move_toward(Vector3(spot.x, 4.95, spot.z), v * dt)
			if Vector2(at.x - spot.x, at.z - spot.z).length() < .05: m_state = 1; m_t = 0
		1:
			low = minf(-.75, game.hill.height_at(spot.x, spot.z) + .12 - 4.95)
			if absf(plate.position.y - low) < .06:
				grip = game.hill.take(spot, grip_cap()); clump.visible = grip > 0; clanked.emit(trolley.position + plate.position); spot = Vector3.INF; m_state = 2 if grip > 0 else 0; m_t = 0
				for i in 6: game.coins.spawn(trolley.position + plate.position, Vector3(randf_range(-2, 2), randf_range(1, 3), randf_range(-2, 2)), 0)
		2:
			if m_t > .5: at = at.move_toward(Vector3(X, 4.95, PARK + .1), v * dt)
			if at.distance_to(Vector3(X, 4.95, PARK + .1)) < .05 and state == LOAD and room() > 0: m_state = 3; m_t = 0
		3:
			low = -2.1
			if m_t > .4 and room() <= 0: m_state = 2
			elif m_t > .4:
				var n := mini(grip, mini(room(), ceili(grip_cap() / 12.0))); grip -= n; game.coins.burst(trolley.position + plate.position + Vector3(0, -.2, 0), Vector3(0, -1, 0), n, 5, 1.0); clump.visible = grip > 0
				if grip <= 0: m_state = 0; m_t = 0
	trolley.position = at; plate.position.y = lerpf(plate.position.y, low, 1 - exp(-dt * 6)); plate.rotation.y += dt * .4; chain.scale.y = absf(plate.position.y) - .45; chain.position.y = -chain.scale.y / 2
