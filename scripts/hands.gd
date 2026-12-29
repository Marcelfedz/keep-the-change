class_name Hands extends Node3D
## Grabbing, carrying and throwing. Hold left click on the heap to grab, anywhere else to throw.

const REACH := 3.4
const TARGET := Vector3(0, 2.1, -3.6)
var game: Node3D
var wait := 0.0
var dip := 0.0
var flick := 0.0
var emptying := false
var grabbing := false  ## a press that began as a grab never turns into a throw
## Where each tool sits: tool, paws (mirrored), coins and how far they spread.
const POSE := [
	{"paw": Vector3(.1, 0, 0), "turn": Vector3(.35, .3, .35), "coins": Vector3(0, .05, -.05), "wide": .045, "n": 6},
	{"mesh": "sock", "at": Vector3(0, .1, -.06), "paw": Vector3(.145, .02, .0), "turn": Vector3(.5, -.35, -1.15), "coins": Vector3(0, .08, -.06), "wide": .05, "n": 12},
	{"mesh": "bucket", "at": Vector3(0, .12, -.12), "paw": Vector3(.215, -.02, -.04), "turn": Vector3(.45, -.3, -1.2), "coins": Vector3(0, .1, -.12), "wide": .1, "n": 30},
	{"mesh": "wheelbarrow", "at": Vector3(0, -.05, -.1), "paw": Vector3(.29, -.05, .02), "turn": Vector3(.1, 0, 2.6), "coins": Vector3(0, .0, -.76), "wide": .3, "n": 70},
]
var pose := {}
var paw: Array[MeshInstance3D] = []
var tool_mesh := MeshInstance3D.new()
var paws := Node3D.new()
var held := MultiMesh.new()
## Bots press this instead of the mouse.
var auto := false
var pressed_last := false

func _ready() -> void:
	add_child(paws); game.world.load_parts("res://models/things.glb")
	for s in [-1, 1]:
		var m := MeshInstance3D.new(); m.mesh = game.world.parts["paw_l" if s < 0 else "paw_r"]; paw.append(m); m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; paws.add_child(m)
	held.transform_format = MultiMesh.TRANSFORM_3D; held.mesh = Heap.coin_mesh(12); held.instance_count = 70
	tool_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; paws.add_child(tool_mesh); equip()
	var mm := MultiMeshInstance3D.new(); mm.multimesh = held; var mat := ShaderMaterial.new(); mat.shader = load("res://shaders/coin.gdshader"); mm.material_override = mat; mm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; paws.add_child(mm)

## Shows the tool you own now.
func equip() -> void:
	pose = POSE[game.state.tool]; tool_mesh.mesh = game.world.parts[pose.mesh] if pose.has("mesh") else null; tool_mesh.position = pose.get("at", Vector3.ZERO)
	for k in 2:
		var s := -1 if k == 0 else 1; var p: Vector3 = pose.paw; var r: Vector3 = pose.turn
		paw[k].position = Vector3(s * p.x, p.y, p.z); paw[k].rotation = Vector3(r.x, -s * r.y, -s * r.z)
	var w: float = pose.wide; var n: int = pose.n; var small: bool = game.state.tool == 0
	for i in 70:
		var a := i * 2.4; var r := w * sqrt((i + .5) / n) if not small else w; var rise := i * .013 if small else (1 - r / w) * w * .75 * (float(i) / n) + (i % 5) * .006
		held.set_instance_transform(i, Transform3D(Basis(Vector3(sin(i * 2.1), 0, cos(i * 2.1)), .3) * Basis.from_scale(Vector3.ONE * (.85 if small else .8)), pose.coins + Vector3(sin(a) * r, rise, cos(a) * r)))

func aim() -> Vector3: return game.hill.ray(game.player.cam.global_position, game.player.dir(), REACH)
func mouth() -> Vector3: return game.player.cam.global_transform * Vector3(0, -.22, -.5)

func at_bell() -> bool:
	var d: Vector3 = Gerald.BELL + Vector3(0, .1, 0) - game.player.cam.global_position
	return d.length() < 3.2 and d.normalized().angle_to(game.player.dir()) < .11

func hint() -> String:
	var s: State = game.state
	if at_bell(): return "Ring. Again. And again."
	if aim() != Vector3.INF: return "Full! Take them to Window 1" if s.carried >= s.cap() else ("Hold to grab" if s.carried == 0 else "")
	return "Hold to throw" if s.carried > 0 and assisted() else ""

func assisted() -> bool:
	var d: Vector3 = TARGET - game.player.cam.global_position
	return d.length() < 15 and d.normalized().angle_to(game.player.dir()) < .3

func _physics_process(dt: float) -> void:
	var s: State = game.state; wait -= dt
	var press := auto or (Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT))
	var throwing := Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT)
	if not press: emptying = false; grabbing = false
	if press and not emptying and at_bell():
		if game.gerald.ring(): dip = 1; game.rang.emit()
		return
	var at := aim() if press and not emptying else Vector3.INF
	if at != Vector3.INF and not throwing:
		grabbing = true
		if wait <= 0 and s.carried < s.cap():
			var n: int = game.hill.take(at, mini(s.grab(), s.cap() - s.carried)); s.carried += n; wait = .17; dip = 1; game.grabbed.emit(n)
			for i in mini(n, 8): game.coins.spawn(at + Vector3(randf() - .5, .3 * randf(), randf() - .5) * .4, Vector3.ZERO, 0, Coins.SHOW)
	elif (throwing or (press and not grabbing)) and s.carried > 0 and wait <= 0:
		emptying = true; wait = .05; flick = 1
		var n := mini(s.carried, ceili(s.cap() / 24.0)); s.carried -= n; game.coins.spawn(mouth(), throw_speed(), n); game.thrown.emit(n)
	var got: int = game.coins.gather(game.player.position, .95, s.cap() - s.carried)
	if got > 0 and not emptying: game.grabbed.emit(got)
	s.carried += got

func throw_speed() -> Vector3:
	var from := mouth(); var j := Vector3(randf() - .5, randf() - .5, randf() - .5)
	if not assisted(): return game.player.dir() * 9 + Vector3(0, 1.6, 0) + j * .8
	var d := TARGET - from; var t := maxf(.28, Vector2(d.x, d.z).length() / 10.5)
	return Vector3(d.x / t, d.y / t + 7 * t, d.z / t) + j * .9 + Vector3(randf_range(-1.6, 1.6), 0, 0)

func _process(dt: float) -> void:
	dip = maxf(0, dip - dt * 6); flick = maxf(0, flick - dt * 7); var p: Player = game.player
	var sway := sin(p.bob) * .012
	paws.position = Vector3(sway, -.3 - (.12 if game.state.tool == 3 else 0.0) + absf(sway) * .8 - dip * .05 + flick * .05, -.52 - sin(dip * PI) * .16 - flick * .1); paws.rotation.x = -sin(dip * PI) * .35 + flick * .4
	held.visible_instance_count = ceili(float(game.state.carried) / game.state.cap() * pose.n) if game.state.tool else mini(pose.n, game.state.carried)
