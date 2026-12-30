class_name Hands extends Node3D
## Grabbing, carrying and throwing. Hold left click on the heap to grab, anywhere else to throw.

const TARGET := Vector3(0, 2.1, -3.6)
const MOST := 170
var game: Node3D
var wait := 0.0
var dip := 0.0
var flick := 0.0
var emptying := false
var grabbing := false  ## a press that began as a grab never turns into a throw
## Where each tool sits: tool, paws (mirrored), and the coins: middle, half width and depth, how high they rise when full, how many are drawn.
## "ride" tools stand on the floor in front of you: their coordinates start at your feet.
const POSE := [
	{"paw": Vector3(.115, 0, 0), "turn": Vector3(.35, .3, .35), "coins": Vector3(0, .05, -.05), "wide": Vector2(.05, .05), "rise": .05, "n": 9},
	{"mesh": "sock", "at": Vector3(0, .1, -.06), "paw": Vector3(.145, .02, .0), "turn": Vector3(.5, -.35, -1.15), "coins": Vector3(0, .04, -.06), "wide": Vector2(.06, .06), "rise": .08, "n": 16},
	{"mesh": "bucket", "at": Vector3(0, .12, -.12), "paw": Vector3(.215, -.02, -.04), "turn": Vector3(.45, -.3, -1.2), "coins": Vector3(0, .0, -.12), "wide": Vector2(.12, .12), "rise": .13, "n": 45},
	{"mesh": "barrow", "ride": true, "nose": 1.8, "wheel": "barrow_tyre", "wheels": [Vector3(0, .25, -2.12)], "paw": Vector3(.3, 1.1, -.5), "turn": Vector3(.5, .12, 2.9), "small": .72, "coins": Vector3(0, .6, -1.5), "wide": Vector2(.41, .42), "rise": .24, "n": 160},
	{"mesh": "supercart", "ride": true, "scoop": true, "nose": 2.3, "wheel": "supercart_tyre", "wheels": [Vector3(.72, .27, -1.0), Vector3(-.72, .27, -1.0), Vector3(.72, .27, -2.3), Vector3(-.72, .27, -2.3)], "paw": Vector3(.32, 1.1, -.44), "turn": Vector3(.5, .12, 2.9), "small": .72, "coins": Vector3(0, .64, -1.58), "wide": Vector2(.53, .47), "rise": .28, "n": 170},
	{"mesh": "vac", "at": Vector3(.05, .06, -.1), "turn": Vector3.ZERO, "hold": [Vector3(-.01, -.09, -.34), Vector3(.5, -.55, .25), Vector3(.17, .02, .04), Vector3(.45, .1, 1.35)], "small": .8, "coins": Vector3(.05, .185, -.32), "wide": Vector2(.075, .075), "rise": .13, "n": 40, "suck": true},
]
var pose := {}
var paw: Array[MeshInstance3D] = []
var tool_mesh := MeshInstance3D.new()
var paws := Node3D.new()
var held := MultiMesh.new()
var bed := MeshInstance3D.new()  ## the coins under the ones you see
var tank := Node3D.new()
var sleeves: Array[MeshInstance3D] = []
var wheels: Array[MeshInstance3D] = []
## Held coins jump when more arrive and lag behind when you move.
var seat := PackedVector3Array()
var lift := PackedFloat32Array()
var lift_v := PackedFloat32Array()
var slosh := Vector3.ZERO
var slosh_v := Vector3.ZERO
var last_vel := Vector3.ZERO
var level := 0.0
var cup := 0.0      ## paws apart (0) or together (1)
var yaw := 0.0      ## the cart follows your turn a little late
var tilt := 0.0
var rolled := 0.0
## Bots press this instead of the mouse.
var auto := false

func _ready() -> void:
	add_child(paws); game.world.load_parts("res://models/things.glb"); game.world.load_parts("res://models/rides.glb"); seat.resize(MOST); lift.resize(MOST); lift_v.resize(MOST)
	for s in [-1, 1]:
		var m := _shadowless(MeshInstance3D.new()); m.mesh = game.world.parts["paw_l" if s < 0 else "paw_r"]; paw.append(m)
		var sl := MeshInstance3D.new(); var c := CylinderMesh.new(); c.top_radius = .088; c.bottom_radius = .11; c.height = .8; c.radial_segments = 16; sl.mesh = c; sl.rotation.x = PI / 2; sl.position.z = .74; sl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var red := StandardMaterial3D.new(); red.albedo_color = Color("97231f"); red.roughness = .85; sl.material_override = red; m.add_child(sl); sleeves.append(sl)
	held.transform_format = MultiMesh.TRANSFORM_3D; held.mesh = Heap.coin_mesh(12); held.instance_count = MOST; _shadowless(tool_mesh)
	for i in 4: wheels.append(_shadowless(MeshInstance3D.new()))
	var box := BoxMesh.new(); box.size = Vector3(1, .02, 1); bed.mesh = box; var bm := StandardMaterial3D.new(); bm.albedo_color = Color("8a3f1c"); bm.roughness = .6; bed.material_override = bm; _shadowless(bed)
	var mm := MultiMeshInstance3D.new(); mm.multimesh = held; var mat := ShaderMaterial.new(); mat.shader = load("res://shaders/coin.gdshader"); mm.material_override = mat; mm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mm.custom_aabb = AABB(Vector3(-3, -3, -4), Vector3(6, 6, 6)); paws.add_child(mm)
	paws.add_child(tank); tank.position = Vector3(.05, .28, -.32)
	for q in ["vac_tank", "vac_caps"]: var tm := MeshInstance3D.new(); tm.mesh = game.world.parts[q]; tm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; tank.add_child(tm)
	game.coins.caught.connect(kick.bind(1.0)); equip()

func _shadowless(m: MeshInstance3D) -> MeshInstance3D: m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; paws.add_child(m); return m

func riding() -> bool: return pose.has("ride")
func sucks() -> bool: return pose.has("suck")
func reach() -> float: return 11.0 if sucks() else 4.4 if riding() else 3.4

## Shows the tool you own now.
func equip() -> void:
	pose = POSE[mini(game.state.tool, POSE.size() - 1)]; tool_mesh.mesh = game.world.parts[pose.mesh] if pose.has("mesh") else null; tool_mesh.position = pose.get("at", Vector3.ZERO)
	paws.top_level = riding(); game.player.nose = pose.get("nose", 0.0); yaw = game.player.yaw; tank.visible = sucks(); game.coins.swirl = sucks(); bed.visible = riding() or pose.get("mesh", "") == "bucket"
	for q in sleeves: q.visible = riding() or sucks()
	for i in 4:
		var w: Array = pose.get("wheels", []); wheels[i].visible = i < w.size()
		if i < w.size(): wheels[i].mesh = game.world.parts[pose.wheel]; wheels[i].position = w[i]
	var n: int = pose.n; var wide: Vector2 = pose.wide
	for i in n:  # evenly spread: over a rectangle for carts, over a circle for the rest
		var a := fmod(i * .7549, 1) * 2 - 1; var b := fmod(i * .5698, 1) * 2 - 1
		if not riding(): var r := sqrt((i + .5) / n); a = cos(i * 2.4) * r; b = sin(i * 2.4) * r
		seat[i] = Vector3(a * wide.x, maxf(0, 1 - (a * a + b * b) * (.5 if riding() else .9)) * wide.x * .5 + (i % 5) * .008, b * wide.y)

## Coins in your hold jump, some more than others.
func kick(k := 1.0) -> void:
	for q in 5: var i := randi() % int(pose.n); lift_v[i] = randf_range(.5, 1.3) * k

func aim() -> Vector3:
	var from: Vector3 = game.player.cam.global_position; var d: Vector3 = game.player.dir(); var at: Vector3 = game.hill.ray(from, d, reach())
	if at != Vector3.INF or not sucks() or d.y > -.03: return at
	var spot := from + d * minf(reach(), (from.y - .02) / -d.y); return game.hill.nearest(spot, 2.2) if game.hill.inside(spot) or spot.z > 3 else at  # it pulls from around the nozzle too
func hold_point() -> Vector3: return paws.global_transform * Vector3(.05, .06, -.72) if sucks() else paws.global_transform * (pose.coins + Vector3(0, pose.rise * level + .05, 0))
func mouth() -> Vector3: return hold_point() if riding() or sucks() else game.player.cam.global_transform * Vector3(0, -.22, -.5)

func at_bell() -> bool:
	var d: Vector3 = Gerald.BELL + Vector3(0, .1, 0) - game.player.cam.global_position
	return d.length() < 3.6 and d.normalized().angle_to(game.player.dir()) < .11

func hint() -> String:
	var s: State = game.state
	if game.lucky.aimed(): return "GRAB THE GOLDEN ONE!"
	if at_bell(): return "Ring. Again. And again."
	if aim() != Vector3.INF: return "Full! Go and pay" if s.carried >= s.cap() else ("Hold to grab" if s.carried == 0 else "")
	if s.carried > 0 and at_truck(): return "Hold to load the truck" if game.truck.room() > 0 else "Truck is full! Press E" if game.truck.state == Truck.LOAD else ""
	return "Hold to throw" if s.carried > 0 and assisted() else ""

func at_truck() -> bool:
	if not game.truck.owned(): return false
	var d: Vector3 = game.truck.target() - Vector3(0, .4, 0) - game.player.cam.global_position; return d.length() < (16.0 if sucks() else 9.0) and d.normalized().angle_to(game.player.dir()) < .24

func assisted() -> bool:
	var d: Vector3 = TARGET - game.player.cam.global_position
	return d.length() < (24.0 if sucks() else 15.0) and d.normalized().angle_to(game.player.dir()) < .3

func _physics_process(dt: float) -> void:
	var s: State = game.state; wait -= dt
	var press := auto or (Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT))
	var throwing := Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT)
	if not press: emptying = false; grabbing = false
	if press and not emptying and at_bell():
		if game.gerald.ring(): dip = 1; game.rang.emit()
		return
	if press and not emptying and not grabbing and game.lucky.aimed(): game.lucky.take(); grabbing = true; dip = 1; return
	var at := aim() if press and not emptying else Vector3.INF
	if at != Vector3.INF and not throwing:
		grabbing = true
		if wait <= 0 and s.carried < s.cap(): _grab(at)
	elif (throwing or (press and not grabbing)) and s.carried > 0 and wait <= 0:
		emptying = true; wait = .04 if sucks() else .05; flick = 1
		var n := mini(s.carried, ceili(s.cap() / (42.0 if sucks() else 26.0))); s.carried -= n; game.coins.burst(mouth(), throw_speed(), n, [1, 2, 3, 6, 7, 6][s.tool]); game.thrown.emit(n)
	if pose.has("scoop") and not emptying and wait <= 0 and s.carried < s.cap() and game.player.vel.length() > 1.5:
		var tip: Vector3 = game.player.position + game.player.vel.normalized() * 2.4; tip.y = game.hill.height_at(tip.x, tip.z)
		if tip.y > .08: _grab(tip)  # just drive into it
	var got: int = game.coins.gather(game.player.position, .95 if not riding() else 1.5, s.cap() - s.carried)
	if got > 0 and not emptying: game.grabbed.emit(got)
	s.carried += got

func _grab(at: Vector3) -> void:
	var s: State = game.state; var n: int = game.hill.take(at, mini(s.grab(), s.cap() - s.carried)); s.carried += n; wait = .07 if sucks() else .17; dip = 1; game.grabbed.emit(n)
	for i in mini(n, 6 if sucks() else 14): game.coins.spawn(at + Vector3(randf() - .5, .2 * randf(), randf() - .5) * .6, Vector3(randf_range(-.5, .5), randf_range(.5, 1.3), randf_range(-.4, .4)), 0, Coins.SHOW)
	for i in 4:  # the edge of the hole gives way
		var a := randf() * TAU; var p := at + Vector3(cos(a), 0, sin(a)) * randf_range(.3, .7); p.y = game.hill.height_at(p.x, p.z) + .1
		if p.y > .15: game.coins.spawn(p, Vector3(at.x - p.x, 1.6, at.z - p.z) * randf_range(.6, 1.6), 0)

func throw_speed() -> Vector3:
	var from := mouth(); var j := Vector3(randf() - .5, randf() - .5, randf() - .5); var hose := sucks()
	if at_truck() and game.truck.room() > 0:
		var b: Vector3 = game.truck.target() - from; var s := maxf(.75, Vector2(b.x, b.z).length() / (13.0 if hose else 8.0)); return Vector3(b.x / s, b.y / s + 7 * s, b.z / s) + j * .7
	if not assisted(): return game.player.dir() * (19 if hose else 9) + Vector3(0, 1.6, 0) + j * .8
	var d := TARGET - from; var t := maxf(.28, Vector2(d.x, d.z).length() / (17.0 if hose else 10.5))
	return Vector3(d.x / t, d.y / t + 7 * t, d.z / t) + j * .9 + Vector3(randf_range(-1.6, 1.6), 0, 0)

func _process(dt: float) -> void:
	dip = maxf(0, dip - dt * 5); flick = maxf(0, flick - dt * 7); var p: Player = game.player; var full: float = clampf(float(game.state.carried) / game.state.cap(), 0, 1); level = lerpf(level, full, 1 - exp(-dt * 14))
	cup = lerpf(cup, 1.0 if game.state.carried > 0 else 0.0, 1 - exp(-dt * 11))
	if riding(): _ride(dt, p)
	else:
		var sway := sin(p.bob) * .012; paws.position = Vector3(sway, -.3 + absf(sway) * .8 - dip * .05 + flick * .05, -.52 - sin(dip * PI) * .16 - flick * .1); paws.rotation = Vector3(-sin(dip * PI) * .35 + flick * .4, 0, 0)
	var scoop := sin(dip * PI)
	for k in 2:
		var s := -1 if k == 0 else 1; var at: Vector3 = pose.get("paw", Vector3.ZERO); var r: Vector3 = pose.turn
		if game.state.tool == 0:  # apart at rest, wide to scoop, together to hold
			var open := (1 - cup) * .2 + scoop * .13; at += Vector3(open, -(1 - cup) * .05, 0); r += Vector3(-.25 * (1 - cup), -.35 * (1 - cup) + scoop * .3, -.55 * (1 - cup) - scoop * .5)
		paw[k].position = Vector3(s * at.x, at.y + (sin(p.bob + k * PI) * .014 * (1 - cup) if game.state.tool == 0 else 0.0), at.z); paw[k].rotation = Vector3(r.x, -s * r.y, -s * r.z); paw[k].scale = Vector3.ONE * float(pose.get("small", 1.0))
		if pose.has("hold"): paw[k].position = pose.hold[k * 2]; paw[k].rotation = pose.hold[k * 2 + 1]
	if sucks(): var buzz := .004 if wait > -.1 and (grabbing or emptying) else 0.0; paws.position = Vector3(.26 + sin(p.bob) * .01 + randf_range(-buzz, buzz), -.36 + randf_range(-buzz, buzz), -.5 + flick * .03); paws.rotation = Vector3(.1, .2, 0)
	_hold(dt, p)

## The cart stands on the floor, or on the coins, and dips forward to tip its load out.
func _ride(dt: float, p: Player) -> void:
	yaw = lerp_angle(yaw, p.yaw, 1 - exp(-dt * 16)); var b := Basis(Vector3.UP, yaw); var sp := Vector2(p.vel.x, p.vel.z).length(); var nose: Vector3 = p.position + b * Vector3(0, 0, -2.1)
	var rise := clampf(game.hill.height_at(nose.x, nose.z) * .7 - p.position.y, -.6, .9); tilt = lerpf(tilt, atan2(rise, 2.1) - flick * .3 - scoop_push(), 1 - exp(-dt * 13))
	var shake := sin(p.bob * 4) * .006 * minf(1, sp / 4); b = b * Basis(Vector3.RIGHT, tilt) * Basis(Vector3.BACK, sin(p.bob * 2) * .012 * minf(1, sp / 4)); var hinge := Vector3(0, 0, -2.1) if flick > 0 else Vector3.ZERO
	paws.global_transform = Transform3D(b, p.position + Basis(Vector3.UP, yaw) * hinge - b * hinge + Basis(Vector3.UP, yaw) * Vector3(0, 0, -.3) + Vector3(0, shake, 0) + p.dir() * Vector3(1, 0, 1) * sin(dip * PI) * .1)
	rolled += p.vel.dot(p.dir() * Vector3(1, 0, 1)) * dt / .26
	for w in wheels: w.rotation.x = -rolled

func scoop_push() -> float: return sin(dip * PI) * .06

func _hold(dt: float, p: Player) -> void:
	var acc := (p.vel - last_vel).limit_length(3); last_vel = p.vel; slosh_v += -(Basis(Vector3.UP, -p.yaw) * acc) * .16 - slosh * 90 * dt; slosh_v *= exp(-dt * 9); slosh += slosh_v * dt; slosh = slosh.limit_length(.05)
	var n: int = pose.n; var small: bool = game.state.tool == 0; var count := mini(n, game.state.carried) if small else ceili(n * minf(1, level * 2.2)) if game.state.carried > 0 else 0
	var base: Vector3 = pose.coins + Vector3(0, pose.rise * level, 0); var low := lerpf(.72, 1.0, level) if riding() else 1.0; var size := 1.15 if riding() else .42 if sucks() else .85; held.visible_instance_count = count
	for i in count:
		lift_v[i] -= 14 * dt; lift[i] += lift_v[i] * dt
		if lift[i] < 0: lift[i] = 0; lift_v[i] = -lift_v[i] * .35 if lift_v[i] < -.4 else 0.0
		var at := base + seat[i] * Vector3(low, .25 + level, low) + slosh * (1 + (i % 7) * .25) + Vector3(0, lift[i] * (2.0 if riding() else 1.0), 0)
		if small: at = pose.coins + Vector3(cos(i * 2.4) * .045, i * .015 + lift[i], sin(i * 2.4) * .045) + slosh * (1 + i * .3)
		held.set_instance_transform(i, Transform3D(Basis(Vector3(sin(i * 2.1), 0, cos(i * 2.1)), .3 + lift[i] * 4) * Basis(Vector3.UP, i) * Basis.from_scale(Vector3.ONE * size), at))
	if bed.visible: bed.position = base; bed.scale = Vector3(pose.wide.x * 1.85 * low, 1, pose.wide.y * 1.85 * low) * (1.0 if game.state.carried > 0 else .001) if riding() else Vector3(.2, 1, .2) * (1.0 if game.state.carried > 0 else .001)
