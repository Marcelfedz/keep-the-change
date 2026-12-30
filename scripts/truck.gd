class_name Truck extends Node3D
## The dump truck: fill it, press E, and it backs up to the side window and tips everything in. Also the magnet that feeds it.

signal sent
signal tipped(worth: int)
signal beeped
signal clanked(at: Vector3)
enum { AWAY, LOAD, BACK, TIP, HOME, MOVE }
const X := 5.1
const PARK := 2.2
const DOCK := -1.25
const TOP := 1.44  ## rim of the bed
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
	var w: World = game.world; visible = false; position = Vector3(X, 0, z); add_child(bed); _part("dumper_body", self); _part("dumper_bed", bed)
	for p in [Vector3(.84, .42, 1.95), Vector3(-.84, .42, 1.95), Vector3(.84, .42, -.75), Vector3(-.84, .42, -.75)]: tyres.append(_part("dumper_tyre", self, p))
	var mat := ShaderMaterial.new(); mat.shader = load("res://shaders/coin.gdshader"); coins.transform_format = MultiMesh.TRANSFORM_3D; coins.mesh = Heap.coin_mesh(10); coins.instance_count = 240
	var mi := MultiMeshInstance3D.new(); mi.multimesh = coins; mi.material_override = mat; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.custom_aabb = AABB(Vector3(-2, -1, -1), Vector3(4, 4, 5)); bed.add_child(mi)
	for i in 240: var a := fmod(i * .7549, 1) * 2 - 1; var b := fmod(i * .5698, 1) * 2 - 1; seat.append(Vector3(a * .92, (1 - a * a) * (1 - b * b) * .5 + (i % 5) * .012, 1.24 + b * 1.14))
	var box := BoxMesh.new(); box.size = Vector3(1.8, .02, 2.3); floor_mesh.mesh = box; var bm := StandardMaterial3D.new(); bm.albedo_color = Color("8a3f1c"); floor_mesh.material_override = bm; bed.add_child(floor_mesh)
	for s in [-1, 1]:
		var l := Label3D.new(); l.text = "TOTALLY LEGAL TENDER"; l.font = load("res://ui/title.woff2"); l.font_size = 40; l.pixel_size = .0042; l.modulate = Color("fff3d6"); l.outline_size = 0; l.position = Vector3(s * 1.075, .4, 1.24); l.rotation = Vector3(-.14, s * PI / 2, 0); l.double_sided = false; bed.add_child(l)
	solid = PackedFloat32Array([0, 0, 0, 0, 3, 1]); _magnet(w, mat)

func _part(n: String, to: Node3D, p := Vector3.ZERO) -> MeshInstance3D:
	var m := MeshInstance3D.new(); m.mesh = game.world.parts[n]; m.position = p; to.add_child(m); return m

func owned() -> bool: return game.state.levels.truck > 0
func cap() -> int: return int(1500 * game.state.perk("bed"))
func room() -> int: return cap() - game.state.in_truck if state == LOAD else 0
func bonus() -> float: return 1.5 * game.state.perk("bulk")
func pace() -> float: return game.state.perk("turbo")
func target() -> Vector3: return Vector3(X, TOP + .3, z + .1)

## After a purchase or a load.
func refit() -> void:
	if owned() and state == AWAY: state = HOME; visible = true
	if not owned(): state = AWAY; visible = false
	trolley.visible = owned() and game.state.levels.magnet > 0

## The building turned: from its old place it drives round the heap to the new window. The load stays on.
func turn() -> void:
	trolley.position = World.turned(trolley.position); spot = Vector3.INF; if m_state == 1: m_state = 0
	if state != AWAY: state = MOVE; t = 0; beep = 0; sent.emit()

## Along a circle round the heap, sliding into place at the end.
func _drive(dt: float) -> void:
	tip = maxf(0, tip - dt * 2.2); var k := clampf(t / 5.0, 0, 1); var e := k * k * (3 - 2 * k); var r := Vector3(X, 0, PARK) - World.MID; var a := (e - 1) * PI / 2; var p := Basis(Vector3.UP, a) * r; var along := p.cross(Vector3.UP); var in_out := smoothstep(0, .18, k) * (1 - smoothstep(.8, 1, k))
	z = PARK; rotation.y = lerp_angle(a * (1 - smoothstep(.5, 1, k)), atan2(along.x, along.z), in_out); position = World.MID + p; for w in tyres: w.rotation.x += dt * 9 * sin(k * PI)
	if k >= 1: state = LOAD; t = 0; rotation.y = 0; clanked.emit(position); bounce = 1

## Does a coin moving from p to q fall into the bed?
func catches(p: Vector3, q: Vector3) -> bool:
	return state == LOAD and q.y < p.y and q.y < TOP + .1 and q.y > .7 and absf(q.x - X) < 1.0 and q.z > z - 1.3 and q.z < z + 1.25 and game.state.in_truck < cap()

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
		TIP:
			tip = minf(1, tip + dt * 1.6 * v)
			if tip > .55 and not game.world.shut: _pour(dt, v)
			if game.state.in_truck == 0 and tip >= 1: tipped.emit(pouring); state = HOME; t = 0
	if absf(z - before) > 0: for w in tyres: w.rotation.x += (z - before) / .42
	if state == MOVE: solid[0] = position.x - 1.7; solid[1] = position.z - 1.7; solid[2] = position.x + 1.7; solid[3] = position.z + 1.7
	else: position = Vector3(X, 0, z); solid[0] = X - 1.05; solid[1] = z - 1.6; solid[2] = X + 1.05; solid[3] = z + 2.75
	if not game.world.solids.has(solid): game.world.solids = game.world.solids.filter(func(s): return s.size() < 6) + ([solid.duplicate()] as Array[PackedFloat32Array])
	if trolley.visible: _swing(dt)

func _pour(dt: float, v: float) -> void:
	lost += maxf(pouring / 2.2, 30.0) * v * dt; var n := mini(int(lost), game.state.in_truck)
	if n <= 0: return
	lost -= n; game.state.in_truck -= n
	for i in mini(5, n):
		var part := int(n / float(mini(5, n))) + (1 if i < n % mini(5, n) else 0); game.coins.spawn(Vector3(X + randf_range(-.85, .85), 1.85 + randf() * .3, -2.75), Vector3(randf_range(-.6, .6), randf_range(.2, 1.6), randf_range(-5, -3)), part)
	game.earn(n * (bonus() - 1) * game.gerald.mult())

func _process(dt: float) -> void:
	if not visible: return
	bounce = maxf(0, bounce - dt * 5); var full: float = clampf(float(game.state.in_truck) / cap(), 0, 1); level = lerpf(level, full, 1 - exp(-dt * 10)); var ease_tip := smoothstep(0.0, 1.0, tip); var hum := sin(t * 60) * .006 if state != LOAD else 0.0
	bed.position = Vector3(0, .72 + ease_tip * .62 - bounce * .02 + hum, -1.3); bed.rotation.x = -ease_tip * .85
	var y := .07 + level * .62; floor_mesh.position = Vector3(0, y, 1.24); floor_mesh.visible = game.state.in_truck > 0; coins.visible_instance_count = ceili(240 * minf(1, level * 3)) if game.state.in_truck > 0 else 0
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
