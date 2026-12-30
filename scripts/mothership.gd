class_name MotherShip extends Node3D
## Only for Window 4. She comes through the roof, drinks from the heap with a beam and fires the pennies through the side window. Stand in the beam and you go up too.

signal landed
signal beamed(at: Vector3)
signal fired(at: Vector3)
enum { GONE, COMING, SEEK, BEAM, AIM, FIRE }
const HIGH := 5.15
const LOADS := [4000, 7000, 11000]
const SHOTS := 18
const FALL := 2.2      ## seconds of rumble and coming down
var game: Node3D
var state := GONE
var t := 0.0
var has := 0
var part := 0
var worn := 0
var spot := Vector3.INF
var body := Node3D.new()
var lights: MeshInstance3D
var gun: MeshInstance3D
var beam: MeshInstance3D
var rubble: MeshInstance3D
var mouth := Node3D.new()
var disco: MeshInstance3D
var glow := OmniLight3D.new()
var kick := 0.0

func _ready() -> void:
	game.world.load_parts("res://models/ship.glb"); visible = false; add_child(body); body.rotation.y = PI
	_put("ship_hull", body); _put("ship_glass", body); lights = _put("ship_lights", body); gun = _put("ship_gun", body, Vector3(0, -.75, -.9)); beam = _put("beam", self); beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; beam.visible = false; add_child(mouth); mouth.position.y = -.7
	glow.omni_range = 9; glow.light_color = Color("ff70dc"); glow.light_energy = .85; glow.position.y = -2.1; add_child(glow)

func _put(n: String, to: Node3D, p := Vector3.ZERO) -> MeshInstance3D:
	var m := MeshInstance3D.new(); m.mesh = game.world.parts[n]; m.position = p; to.add_child(m); return m

func level() -> int: return game.state.levels.mothership
func cap() -> int: return LOADS[clampi(level() - 1, 0, LOADS.size() - 1)]

func refit() -> void:
	if level() == 0:
		if state != GONE: game.hill.add(Vector3(0, 0, 13), has); has = 0; state = GONE; visible = false; beam.visible = false
		return
	if state == GONE: position = Vector3(-1.5, HIGH, 14); visible = true; state = SEEK; t = 0; _hole()
	if worn < 2 and level() > 1: _put("ship_w2", body); worn = 2
	if worn < 3 and level() > 2: disco = _put("ship_disco", body, Vector3(0, -.7, 1.5)); worn = 3; for c in body.get_children(): if c.mesh == game.world.parts.ship_hull: c.material_overlay = Crew.gold()

func _hole() -> void:
	if rubble: return
	rubble = _put("ship_rubble", game, Vector3(position.x, 6.45, position.z)); rubble.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

## Just bought: the lights shake, the ceiling gives, and there she is.
func arrive() -> void: refit(); state = COMING; t = 0; position.y = 13; if rubble: rubble.visible = false

func work(dt: float) -> void:
	if state == GONE or state == COMING and dt == 0: return
	t += dt
	match state:
		COMING:
			game.shake = maxf(game.shake, .35 + .3 * minf(1, t)); var k := clampf((t - 1.1) / (FALL - 1.1), 0, 1); position.y = lerpf(13, HIGH, k * k)
			if k >= 1:
				position.y = HIGH
				state = SEEK; t = 0; rubble.visible = true; game.shake = 1.4; landed.emit()
				for i in 60: var a := randf() * TAU; game.coins.spawn(Vector3(position.x + cos(a) * 3.3, 6, position.z + sin(a) * 3.3), Vector3(cos(a) * 3, randf_range(0, 3), sin(a) * 3), 0)
		SEEK:
			if game.hill.total == 0: return
			if spot == Vector3.INF: spot = game.hill.nearest(Vector3(randf_range(-3, 1.5), 0, randf_range(11.5, 16)))
			var d := Vector3(spot.x - position.x, 0, spot.z - position.z); position += d.limit_length(dt * 3.2)
			if d.length() < .15 and t > 3.4: state = BEAM; t = 0; part = 0; beamed.emit(position)
		BEAM:
			if t > .16 * (part + 1): _drink()
			if part >= 14: state = AIM if has > 0 else SEEK; t = 0; spot = Vector3.INF
		AIM: if t > .5 and game.world.side < .5 and not game.world.shut: state = FIRE; t = 0; part = 0
		FIRE:
			if t > .085 * (part + 1): _fire()
			if part >= SHOTS: state = SEEK; t = 0

func _drink() -> void:
	part += 1; var want := cap() - has if part == 14 else int(cap() / 14.0); var got: int = game.hill.take(spot, want); has += got
	for i in mini(got, 7): var a := randf() * TAU; var o := Vector3(cos(a), 0, sin(a)) * randf_range(.2, .9); game.coins.spawn(spot + o + Vector3(0, .1, 0), Vector3(-o.z, 1.6, o.x) * 1.3, 0, Coins.SHOW, mouth); if not game.coins.free.is_empty() and got > 0: game.coins.dur[game.coins.last] = randf_range(.5, .9)

func muzzle() -> Vector3: return gun.to_global(Vector3(0, 0, -1.05))
func _aim() -> Vector3: return Vector3(-4.9, 2.35, -3.6)

func _fire() -> void:
	part += 1; var n := has if part >= SHOTS else int(ceil(has / float(SHOTS - part + 1))); n = mini(n, has); has -= n; if n <= 0: return
	var from := muzzle(); var d := _aim() - from; var time := maxf(.45, Vector2(d.x, d.z).length() / 17.0); game.coins.burst(from, Vector3(d.x / time, d.y / time + 7 * time, d.z / time), n, 4, .45); game.crew.note(n); kick = 1; if part % 3 == 1: fired.emit(from)

## Whoever stands under the beam finds out what it is like.
func _physics_process(_dt: float) -> void:
	if state != BEAM: return
	var p: Player = game.player; if p.frozen or Vector2(p.position.x - position.x, p.position.z - position.z).length() > 1.5 or p.position.y > 2.9: return
	p.on_floor = false; p.vel.y = lerpf(p.vel.y, 3.4, .25)

func _process(dt: float) -> void:
	if state == GONE: return
	var s := Time.get_ticks_msec() * .001; kick = maxf(0, kick - dt * 9); body.position.y = sin(s * 1.3) * .07; body.rotation.z = sin(s * .9) * .025; body.rotation.x = sin(s * .7) * .02 + kick * .03; lights.rotation.y = s * (2.4 if state == BEAM or game.overtime.on() else .6)
	var to := to_local(_aim() if state in [AIM, FIRE] else Vector3(position.x, position.y - 1.2, position.z - 4)); var g := to - Vector3(0, -.75, .9); gun.rotation = Vector3(lerp_angle(gun.rotation.x, atan2(g.y, Vector2(g.x, g.z).length()) + .25, minf(1, dt * 7)), lerp_angle(gun.rotation.y, atan2(-g.x, -g.z) - PI, minf(1, dt * 7)), 0)
	beam.visible = state == BEAM; glow.light_energy = lerpf(glow.light_energy, 2.0 if beam.visible else .85, minf(1, dt * 8))
	if beam.visible: var h := maxf(.5, position.y - .6 - game.hill.height_at(position.x, position.z)); var w := 2.4 + .15 * sin(s * 21); beam.position.y = -.6; beam.scale = Vector3(w, h, w)
	if disco: disco.rotation.y = s * 1.6
	if rubble and state != COMING: rubble.position.x = position.x; rubble.position.z = position.z
