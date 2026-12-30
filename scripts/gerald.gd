class_name Gerald extends Node3D
## The clerk, one per window. Anger goes up with coins, the bell and coins to the face. At 100 they hide and you get a bonus.

signal says(text: String)
signal meltdown(bonus: int)
signal reopened
const HOME := Vector3(0, -.12, -4.6)
const SIZE := 1.4
const BELL := Vector3(1.35, 1.24, -2.75)
const HEAD := .5
## Same bones, different animal. "hide" is where the head goes on a break; "spin" turns the chair round instead.
const CLERKS := [
	{"name": "GERALD", "pre": "g", "head": Vector3(0, 1.5, .05), "eye": Vector3(.125, .6, .365), "lid": .28, "brow": Vector3(.14, .76, .38), "mouth": Vector3(0, .33, .44), "arms": [Vector3(-.66, 1.42, .18), Vector3(.66, 1.42, .18)], "hide": Vector3(0, -.72, -.1), "voice": 1.0},
	{"name": "BRENDA", "pre": "b", "head": Vector3(0, 1.2, .08), "eye": Vector3(.13, .92, .295), "lid": .2, "brow": Vector3(.14, 1.12, .27), "mouth": Vector3(0, .745, .5), "arms": [Vector3(-.5, 1.08, .1), Vector3(.5, 1.08, .1)], "hide": Vector3(0, -1.5, .1), "voice": 1.5, "sway": .16},
	{"name": "KEVIN", "pre": "k", "head": Vector3(0, 1.3, .02), "eye": Vector3(.16, .6, .39), "lid": .29, "brow": Vector3(.17, .8, .37), "mouth": Vector3(0, .32, .375), "arms": [Vector3(-.34, 1.12, .24), Vector3(.34, 1.12, .24), Vector3(-.4, 1.05, .08), Vector3(.4, 1.05, .08), Vector3(-.36, 1.12, -.12), Vector3(.36, 1.12, -.12)], "lift": .75, "hide": Vector3(0, -.85, -.1), "voice": .72},
	{"name": "THE DIRECTOR", "pre": "d", "head": Vector3(0, 1.8, .1), "eye": Vector3(.105, .3, .275), "lid": .215, "brow": Vector3(.11, .42, .27), "mouth": Vector3(0, .125, .3), "arms": [Vector3(-.25, 1.74, .12), Vector3(.25, 1.74, .12)], "hide": Vector3(0, -.12, 0), "spin": true, "voice": 2.0},
]
var who := -1
var rig: Dictionary = CLERKS[0]
var bones := Node3D.new()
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
var head: Node3D
var arms: Array[Node3D] = []
var lids: Array[Node3D] = []
var brows: Array[Node3D] = []
var pupils: Array[Node3D] = []
var mouth: Node3D
var shutter: Node3D
var button: Node3D
var papers := CPUParticles3D.new()

func _ready() -> void:
	var w: World = game.world; position = HOME; scale = Vector3.ONE * SIZE; add_child(bones); w.put("bell", BELL); button = w.put("bell_button", BELL + Vector3(0, .19, 0)); become(0)
	papers.mesh = w.parts["sheet"]; papers.emitting = false; papers.one_shot = true; papers.amount = 60; papers.lifetime = 2.6; papers.explosiveness = .9; papers.position = Vector3(0, 1.7, .3)
	papers.direction = Vector3(0, 1, .6); papers.spread = 60; papers.initial_velocity_min = 3; papers.initial_velocity_max = 8; papers.gravity = Vector3(0, -5, 0); papers.damping_min = 1.5; papers.damping_max = 3
	papers.angular_velocity_min = -300; papers.angular_velocity_max = 300; papers.angle_max = 360; papers.particle_flag_rotate_y = true; add_child(papers)

## Someone else sits down.
func become(k: int) -> void:
	who = k; rig = CLERKS[k]; var pre: String = rig.pre; anger = 0; away = 0; closed = 1; since = 0; counted = 0 if k == 0 else 99; bell_left = 14
	for c in bones.get_children(): bones.remove_child(c); c.queue_free()
	arms.clear(); lids.clear(); brows.clear(); pupils.clear(); body = part(pre + "_body", bones); head = Node3D.new(); bones.add_child(head); head.position = rig.head; part(pre + "_head", head); mouth = part(pre + "_mouth", head, rig.mouth)
	for s in [-1, 1]:
		var side := Vector3(s, 1, 1); pupils.append(part("g_pupil", head, rig.eye * side)); lids.append(part(pre + "_lid", head, Vector3(s * rig.eye.x, rig.eye.y, rig.lid))); brows.append(part(pre + "_brow", head, rig.brow * side))
	for i in rig.arms.size():
		arms.append(part(pre + "_arm", bones, rig.arms[i])); if i % 2 or i > 1: part("stamp", arms[i], Vector3(0, -.62 if k != 3 else -.33, .02)).scale = Vector3.ONE * (1.0 if k != 3 else .6)
	shutter = game.world.mids[k]

func part(n: String, to: Node3D, p := Vector3.ZERO) -> MeshInstance3D:
	var m := MeshInstance3D.new(); m.mesh = game.world.parts[n]; m.position = p; to.add_child(m); return m

## A clerk standing still, for the credits.
static func statue(parts: Dictionary, k: int) -> Node3D:
	var r: Dictionary = CLERKS[k]; var n := Node3D.new(); var h := Node3D.new(); h.position = r.head
	var add := func(q: String, to: Node3D, p: Vector3) -> MeshInstance3D: var m := MeshInstance3D.new(); m.mesh = parts[q]; m.position = p; to.add_child(m); return m
	add.call(r.pre + "_body", n, Vector3.ZERO); n.add_child(h); add.call(r.pre + "_head", h, Vector3.ZERO); add.call(r.pre + "_mouth", h, r.mouth)
	for s in [-1, 1]: add.call("g_pupil", h, r.eye * Vector3(s, 1, 1)); add.call(r.pre + "_lid", h, Vector3(s * r.eye.x, r.eye.y, r.lid)).rotation.x = -.35; add.call(r.pre + "_brow", h, r.brow * Vector3(s, 1, 1))
	for i in r.arms.size(): add.call(r.pre + "_arm", n, r.arms[i]).rotation = Vector3(-.75 - r.get("lift", 0.0), 0, (-1 if i % 2 == 0 else 1) * (.12 + int(i / 2.0) * .55))
	return n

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
	if absf(at.x) > 2 and randf() < .2: speak(Lines.say("side", who))
	elif counted < Lines.NUMBERS.size() and away <= 0:
		if count_t <= 0: counted += 1; count_t = .4; speak(Lines.NUMBERS[counted - 1], true)
	elif randf() < .12: speak(Lines.say(["calm", "bothered", "cross", "furious"][level()], who))
	annoy(22.0 * n / game.state.cap() + .1)

func bonk() -> void:
	if flinch < .3 and randf() < .1: speak(Lines.say("bonk", who))
	flinch = 1

func ring() -> bool:
	if bell_t > .4: return false
	bell_t = 1; var a := minf(1.6, bell_left); bell_left -= a; annoy(a)
	if randf() < .35: speak(Lines.say("bell", who))
	return true

func _melt() -> void:
	melts += 1; away = BREAK; papers.restart(); papers.emitting = true
	speak(Lines.say("meltdown", who), true); var b := int(since * .25) + 10; since = 0; meltdown.emit(b)

func _physics_process(dt: float) -> void:
	t += dt; count_t -= dt; calm += dt; quiet -= dt; flinch = maxf(0, flinch - dt * 4); bell_t = maxf(0, bell_t - dt * 4)
	if away > 0:
		away -= dt; anger = maxf(0, anger - dt * 100 / BREAK)
		if away <= 0: anger = 0; calm = 0; bell_left = 14; speak(Lines.say("back", who), true); reopened.emit()
	elif calm > 4: anger = maxf(0, anger - dt); bell_left = minf(14, bell_left + dt)
	closed = move_toward(closed, 1.0 if game.world.shut or (away > .5 and away < BREAK - .7) else 0.0, dt * (4.5 if away > 0 else 2.0))
	# He climbs with the pile instead of drowning in it.
	position.y = lerpf(position.y, clampf(game.office.height_at(0, HOME.z) - 1.25, HOME.y, .25), 1 - exp(-dt * 3))

func _process(dt: float) -> void:
	var k := anger / 100; var hide := clampf(away * 3, 0, 1) if away < BREAK - .5 else 0.0; var rant := 1.0 if away > BREAK - .5 else 0.0
	var shake := (k * k * .03 + rant * .06); var j := Vector3(sin(t * 47), sin(t * 39 + 1), 0) * shake
	head.position = rig.head + rig.hide * hide + j + Vector3(sin(t * 1.1) * rig.get("sway", 0.0) * .3 * (1 + k), sin(t * 1.6) * .012, -flinch * .1); body.position = j * .5; body.scale.y = 1 + sin(t * 1.6) * .006
	bones.rotation.y = hide * PI * (1 if rig.has("spin") else 0) + (sin(t * 9) * .12 * rant if rig.has("spin") else 0.0)
	var eye: Vector3 = head.to_local(game.player.cam.global_position) - Vector3(0, rig.eye.y, .3); var d := eye.normalized()
	head.rotation = head.rotation.lerp(Vector3(-flinch * .5 + rant * -.3, clampf(atan2(d.x, d.z) + head.rotation.y, -.6, .6) if hide == 0 else 0.0, sin(t * 30) * rant * .15 + sin(t * 1.3) * rig.get("sway", 0.0)), 1 - exp(-dt * 7))
	for i in 2:
		var s := -1 if i == 0 else 1
		pupils[i].position = Vector3(s * rig.eye.x + clampf(d.x, -.5, .5) * .06, rig.eye.y + clampf(d.y, -.6, .6) * .06, rig.eye.z + .005)
		lids[i].rotation.x = lerpf(.55, -.75, minf(1, k * 1.6 + rant)) + flinch * 1.2 + (1.2 if fmod(t, 3.7) < .12 else 0.0)
		brows[i].rotation.z = s * lerpf(-.12, .55, k); brows[i].position.y = rig.brow.y - k * .03 + rant * .05
	for i in arms.size():
		var s := -1 if i % 2 == 0 else 1; var work := maxf(0, sin(t * (3 + 9 * k) + i * 1.3)) * -.5
		var up: float = rig.get("lift", 0.0) * (1 + int(i / 2.0) * .35); arms[i].rotation = Vector3(-.75 - up - rant * 1.7, 0, s * (.12 + rant * .5)) if i == 0 else Vector3(-.95 - up + work - rant * 1.5, 0, s * (.12 + int(i / 2.0) * .55 + rant * .5))
	mouth.scale = Vector3(1 - k * .3, 1 + k * 1.2 + (absf(sin(t * 18)) * 2.6 if quiet > 1.2 else 0.0), 1)
	shutter.position.y = lerpf(5.72, 3.42, closed); shutter.visible = closed > 0; button.position.y = BELL.y + .19 - (.025 if bell_t > .5 else 0.0)
