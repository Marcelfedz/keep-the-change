class_name Gerald extends Node3D
## The clerk. Anger goes up with coins, the bell and coins to the face. At 100 he hides in his shell and you get a bonus.

signal says(text: String)
signal meltdown(bonus: int)
signal reopened
const HOME := Vector3(0, -.12, -4.6)
const SIZE := 1.4
const BELL := Vector3(1.35, 1.24, -2.75)
const HEAD := .5
const BREAK := 4.2
var game: Node3D
var anger := 0.0
var calm := 0.0       ## seconds since the last annoyance
var away := 0.0       ## seconds of break left
var since := 0.0      ## points earned since the last break
var counted := 0
var bell_left := 14.0 ## anger the bell can still add before he gets used to it
var count_t := 0.0    ## he cannot count faster than this
var quiet := 0.0      ## seconds until he may speak again
var melts := 0
var flinch := 0.0
var bell_t := 0.0
var t := 0.0
var closed := 0.0
var body: Node3D
var head := Node3D.new()
var arms: Array[Node3D] = []
var lids: Array[Node3D] = []
var brows: Array[Node3D] = []
var pupils: Array[Node3D] = []
var mouth: Node3D
var shutter: Node3D
var button: Node3D
var papers := CPUParticles3D.new()

func _ready() -> void:
	var w: World = game.world; w.load_parts("res://models/gerald.glb"); position = HOME; scale = Vector3.ONE * SIZE
	body = part("g_body", self); add_child(head); head.position = Vector3(0, 1.5, .05); part("g_head", head)
	mouth = part("g_mouth", head, Vector3(0, .33, .44))
	for s in [-1, 1]:
		pupils.append(part("g_pupil", head, Vector3(s * .125, .6, .365))); lids.append(part("g_lid", head, Vector3(s * .125, .6, .28))); brows.append(part("g_brow", head, Vector3(s * .14, .74, .38)))
		arms.append(part("g_arm", self, Vector3(s * .66, 1.42, .18)))
	var st := part("stamp", arms[1], Vector3(0, -.62, .02)); st.rotation.x = 0
	shutter = w.put("shutter", Vector3(0, 5.6, -3.2)); w.put("bell", BELL); button = w.put("bell_button", BELL + Vector3(0, .19, 0))
	var note := Label3D.new(); note.text = "BACK IN\n5 MINUTES"; note.font = load("res://ui/title.woff2"); note.font_size = 60; note.pixel_size = .0036; note.modulate = Color("c8453a"); note.outline_size = 0; note.position = Vector3(0, -1.17, .1); note.rotation.z = -.04; shutter.add_child(note)
	papers.mesh = w.parts["sheet"]; papers.emitting = false; papers.one_shot = true; papers.amount = 60; papers.lifetime = 2.6; papers.explosiveness = .9; papers.position = Vector3(0, 1.7, .3)
	papers.direction = Vector3(0, 1, .6); papers.spread = 60; papers.initial_velocity_min = 3; papers.initial_velocity_max = 8; papers.gravity = Vector3(0, -5, 0); papers.damping_min = 1.5; papers.damping_max = 3
	papers.angular_velocity_min = -300; papers.angular_velocity_max = 300; papers.angle_max = 360; papers.particle_flag_rotate_y = true; add_child(papers)

func part(n: String, to: Node3D, p := Vector3.ZERO) -> MeshInstance3D:
	var m := MeshInstance3D.new(); m.mesh = game.world.parts[n]; m.position = p; to.add_child(m); return m

func mult() -> float: return 1 + 2 * anger / 100
func level() -> int: return mini(3, int(anger / 25))
func mood() -> String: return "ON BREAK" if away > 0 else ["BORED", "BOTHERED", "CROSS", "FURIOUS"][level()]

func speak(text: String, force := false) -> void:
	if quiet > 0 and not force: return
	quiet = 2.2 + text.length() * .035; says.emit(text)

func annoy(a: float) -> void:
	if away > 0: return
	anger = minf(100, anger + a); calm = 0
	if anger >= 100: _melt()

## Coins paid through the window.
func coins(n: int, at: Vector3) -> void:
	bell_left = minf(14, bell_left + 1)
	if absf(at.x) > 2 and randf() < .2: speak(Lines.pick("side"))
	elif counted < Lines.NUMBERS.size() and away <= 0:
		if count_t <= 0: counted += 1; count_t = .4; speak(Lines.NUMBERS[counted - 1], true)
	elif randf() < .12: speak(Lines.pick(["calm", "bothered", "cross", "furious"][level()]))
	annoy(22.0 * n / game.state.cap() + .1)

func bonk() -> void:
	if flinch < .3 and randf() < .1: speak(Lines.pick("bonk"))
	flinch = 1

func ring() -> bool:
	if bell_t > .4: return false
	bell_t = 1; var a := minf(1.6, bell_left); bell_left -= a; annoy(a)
	if randf() < .35: speak(Lines.pick("bell"))
	return true

func _melt() -> void:
	melts += 1; away = BREAK; papers.restart(); papers.emitting = true
	speak(Lines.pick("meltdown"), true); var b := int(since * .25) + 10; since = 0; meltdown.emit(b)

func _physics_process(dt: float) -> void:
	t += dt; count_t -= dt; calm += dt; quiet -= dt; flinch = maxf(0, flinch - dt * 4); bell_t = maxf(0, bell_t - dt * 4)
	if away > 0:
		away -= dt; anger = maxf(0, anger - dt * 100 / BREAK)
		if away <= 0: anger = 0; calm = 0; bell_left = 14; speak(Lines.pick("back"), true); reopened.emit()
	elif calm > 4: anger = maxf(0, anger - dt); bell_left = minf(14, bell_left + dt)
	closed = move_toward(closed, 1.0 if away > .5 and away < BREAK - .7 else 0.0, dt * 4.5)
	# He climbs with the pile instead of drowning in it.
	position.y = lerpf(position.y, clampf(game.office.height_at(0, HOME.z) - 1.25, HOME.y, .25), 1 - exp(-dt * 3))

func _process(dt: float) -> void:
	var k := anger / 100; var hide := clampf(away * 3, 0, 1) if away < BREAK - .5 else 0.0; var rant := 1.0 if away > BREAK - .5 else 0.0
	var shake := (k * k * .03 + rant * .06); var j := Vector3(sin(t * 47), sin(t * 39 + 1), 0) * shake
	head.position = Vector3(0, 1.5 - hide * .72, .05 - hide * .1) + j + Vector3(0, sin(t * 1.6) * .012, -flinch * .1); body.position = j * .5; body.scale.y = 1 + sin(t * 1.6) * .006
	var eye: Vector3 = head.to_local(game.player.cam.global_position) - Vector3(0, .6, .3); var d := eye.normalized()
	head.rotation = head.rotation.lerp(Vector3(-flinch * .5 + rant * -.3, clampf(atan2(d.x, d.z) + head.rotation.y, -.6, .6) if hide == 0 else 0.0, sin(t * 30) * rant * .15), 1 - exp(-dt * 7))
	for i in 2:
		var s := -1 if i == 0 else 1
		pupils[i].position = Vector3(s * .125 + clampf(d.x, -.5, .5) * .06, .6 + clampf(d.y, -.6, .6) * .06, .37)
		lids[i].rotation.x = lerpf(.55, -.75, minf(1, k * 1.6 + rant)) + flinch * 1.2 + (1.2 if fmod(t, 3.7) < .12 else 0.0)
		brows[i].rotation.z = s * lerpf(-.12, .55, k); brows[i].position.y = .76 - k * .03 + rant * .05
		arms[i].rotation = Vector3(-.75 - rant * 1.7, 0, s * (.12 + rant * .5)) if i == 0 else Vector3(-.95 + maxf(0, sin(t * (3 + 9 * k))) * -.5 - rant * 1.5, 0, .12 + rant * .5)
	mouth.scale = Vector3(1 - k * .3, 1 + k * 1.2 + (absf(sin(t * 18)) * 2.6 if quiet > 1.2 else 0.0), 1)
	shutter.position.y = lerpf(5.72, 3.42, closed); shutter.visible = closed > 0; button.position.y = BELL.y + .19 - (.025 if bell_t > .5 else 0.0)
