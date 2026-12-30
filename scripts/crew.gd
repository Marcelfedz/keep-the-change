class_name Crew extends Node3D
## Everyone you hired. Each one walks (or flies) to the heap, fills up, goes to a side window and throws.

enum { GO, GRAB, CARRY, THROW }
const KINDS := {
	"pigeon": {"fly": 2.3, "grab": .3, "chunks": 1, "show": 3, "limbs": [["pigeon_wing", Vector3(.09, .29, -.02), 1], ["pigeon_wing", Vector3(-.09, .29, -.02), -1]], "load": Vector3(0, .02, .1), "size": .5, "scale": 1.25},
	"grandma": {"grab": 1.0, "chunks": 3, "show": 4, "step": .55, "limbs": [["grandma_leg", Vector3(.1, .2, 0), 1], ["grandma_leg", Vector3(-.1, .2, 0), -1], ["grandma_arm", Vector3(.24, .72, .02), 2], ["grandma_arm", Vector3(-.24, .72, .02), 3]], "bag": ["grandma_bag", Vector3(.4, .42, .1)], "load": Vector3(.4, .44, .1), "size": .8, "scale": 1.1},
	"intern": {"grab": .6, "chunks": 3, "show": 5, "step": .75, "limbs": [["intern_leg", Vector3(.085, .28, 0), 1], ["intern_leg", Vector3(-.085, .28, 0), -1], ["intern_arm", Vector3(.2, .62, .03), 4], ["intern_arm", Vector3(-.2, .62, .03), 4]], "bag": ["intern_bag", Vector3(0, .56, .36)], "load": Vector3(0, .58, .36), "size": 1.25, "scale": 1.15},
	"robot": {"grab": .5, "chunks": 3, "show": 6, "limbs": [["robot_arm", Vector3(.36, .7, .02), 4], ["robot_arm", Vector3(-.36, .7, .02), 4]], "bag": ["robot_bag", Vector3(0, .6, .52)], "load": Vector3(0, .66, .52), "size": 2.0, "scale": 1.15},
	"alien": {"fly": 3.35, "grab": 1.4, "chunks": 5, "show": 9, "limbs": [["alien_dome", Vector3.ZERO, 0]], "load": Vector3(0, -.25, 0), "size": 1.4, "scale": 1.0},
}
## What they put on at levels three, four, five... The last one is always solid gold.
const WEAR := {
	"pigeon": ["Flying goggles", "A dashing scarf", "A jetpack. It has wings.", "A penny on a chain", "A crown", "Solid gold"],
	"grandma": ["Star sunglasses", "A feather boa", "A rocket. For her hip.", "Solid gold"],
	"intern": ["A headset nobody answers", "A cape", "Employee of the Month", "Solid gold"],
	"robot": ["Top hat and bow tie", "Penny launchers", "Solid gold"],
	"alien": ["A cowboy hat", "Solid gold"],
}
var game: Node3D
var staff: Array[Helper] = []
var pile := MultiMesh.new()
var coin_mat := ShaderMaterial.new()
var delivered := 0
var ship := MotherShip.new()

class Helper:
	var kind: String
	var info: Dictionary
	var node := Node3D.new()
	var body := Node3D.new()
	var limbs: Array[MeshInstance3D] = []
	var beam: MeshInstance3D
	var heap: MultiMeshInstance3D
	var state := 0
	var t := 0.0
	var has := 0
	var chunk := 0
	var lane := 0.0
	var spot := Vector3.INF
	var phase := 0.0
	var speed := 0.0
	var worn: Array[MeshInstance3D] = []
	var gold := false

func _ready() -> void:
	game.world.load_parts("res://models/crew.glb"); ship.game = game; add_child(ship); coin_mat.shader = load("res://shaders/coin.gdshader")
	pile.transform_format = MultiMesh.TRANSFORM_3D; pile.mesh = Heap.coin_mesh(10); pile.instance_count = 18
	for i in 18: var r := .13 * sqrt(i / 18.0); pile.set_instance_transform(i, Transform3D(Basis(Vector3(sin(i * 2.1), 0, cos(i * 2.1)), .35) * Basis.from_scale(Vector3.ONE * .8), Vector3(cos(i * 2.4) * r, .06 - r * .4 + (i % 4) * .012, sin(i * 2.4) * r)))

func carrying() -> int:
	var n := ship.has
	for h in staff: n += h.has
	return n

## Hires or fires until the numbers match what was bought.
func refit() -> void:
	for k in KINDS:
		var mine := staff.filter(func(h: Helper): return h.kind == k); var level: int = game.state.levels.get(k, 0); var want := State.heads(level)
		for i in range(mine.size(), want): _hire(k, i)
		for i in range(want, mine.size()): var h: Helper = mine[i]; game.overtime.tags.erase(h); game.hill.add(Vector3(0, 0, 13), h.has); h.node.queue_free(); staff.erase(h)
	for h in staff: _dress(h)
	ship.refit()

## Pennies on their way to a window.
func note(n: int) -> void: _count += n; delivered += n

## The outfit for their level. New pieces land with a hop.
func _dress(h: Helper) -> void:
	var level: int = game.state.levels[h.kind]; var gold: bool = level >= State.ITEMS[h.kind].max; var n := clampi(level - 2, 0, WEAR[h.kind].size() - 1)
	if n == h.worn.size() and gold == h.gold: return
	while h.worn.size() > n: h.worn.pop_back().queue_free()
	while h.worn.size() < n: h.worn.append(_mesh("%s_w%d" % [h.kind, h.worn.size() + 3], h.body))
	h.gold = gold; shine(h, null); var big: float = h.info.scale * (1 + .035 * clampi(level - 2, 0, 6)); h.body.scale = Vector3.ONE * big * 1.45
	create_tween().tween_property(h.body, "scale", Vector3.ONE * big, .6).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	for i in 14: game.coins.spawn(h.node.position + Vector3(0, .9, 0), Vector3(randf_range(-2, 2), randf_range(3, 5.5), randf_range(-2, 2)), 0)

## A glow over all of them, or their own gold when there is none.
func shine(h: Helper, m: Material) -> void:
	var dome: Mesh = game.world.parts.alien_dome
	for c in h.body.find_children("*", "MeshInstance3D", true, false): if c != h.beam and c not in h.worn: c.material_overlay = m if m else gold() if h.gold and c.mesh != dome else null

## Bright enough to tell a face under it.
static var _gold: StandardMaterial3D
static func gold() -> StandardMaterial3D:
	if not _gold: _gold = Truck.gold().duplicate(); _gold.albedo_color = Color(1, .72, .1, .72); _gold.emission = Color("ffb020"); _gold.emission_energy_multiplier = .34; _gold.roughness = .16
	return _gold

## One of them standing still, dressed for a level, for the catalogue and the credits.
static func model(parts: Dictionary, k: String, level: int) -> Node3D:
	var n := Node3D.new(); var all := [k] if k != "alien" else ["alien_body", "alien_dome"]; var bare := all.size() - 1 if k == "alien" else 1; for i in clampi(level - 2, 0, WEAR[k].size() - 1): all.append("%s_w%d" % [k, i + 3])
	for q in all: var m := MeshInstance3D.new(); m.mesh = parts[q]; n.add_child(m); if n.get_child_count() <= bare and level >= State.ITEMS[k].max: m.material_overlay = gold()
	return n

## The building turned: they walk to the new window from where they were.
func turn() -> void:
	for h in staff: h.node.position = World.turned(h.node.position); h.node.rotation.y -= PI / 2; h.spot = Vector3.INF; h.t = 0; if h.beam: h.beam.visible = false
	for h in staff: if h.state != GO: h.state = CARRY if h.has > 0 else GO

func _mesh(part: String, to: Node3D, p := Vector3.ZERO) -> MeshInstance3D:
	var m := MeshInstance3D.new(); m.mesh = game.world.parts[part]; m.position = p; to.add_child(m); return m

func _hire(k: String, i: int) -> void:
	var h := Helper.new(); h.kind = k; h.info = KINDS[k]; add_child(h.node); h.node.add_child(h.body); h.body.scale = Vector3.ONE * h.info.scale; _mesh(k + "_body", h.body)
	for l in h.info.limbs: h.limbs.append(_mesh(l[0], h.body, l[1]))
	if h.info.has("bag"): _mesh(h.info.bag[0], h.body, h.info.bag[1])
	if k == "alien": h.beam = _mesh("beam", h.body, Vector3(0, -.14, 0)); h.beam.visible = false; h.beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	h.heap = MultiMeshInstance3D.new(); h.heap.multimesh = pile; h.heap.material_override = coin_mat; h.heap.position = h.info.load; h.heap.scale = Vector3.ONE * h.info.size; h.heap.visible = false; h.heap.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; h.body.add_child(h.heap)
	var n: int = staff.size(); h.lane = (3.5 + fmod(n * 1.37, 3.3)) * (-1 if n % 3 else 1); h.phase = n * 1.9
	h.node.position = Vector3(h.lane, h.info.get("fly", 0.0), 1.5 + i * .4); staff.append(h)

func pace(h: Helper) -> float: return State.ITEMS[h.kind].pace * game.state.perk("coffee")
func load_of(k: String) -> int: return State.load_of(k, game.state.levels[k])

## Pennies per second they manage between them, measured over the last while.
var rate := 0.0
var _count := 0
var _clock := 0.0

func _physics_process(dt: float) -> void:
	_clock += dt
	if _clock > 1: rate = lerpf(rate, _count / _clock, .25); _count = 0; _clock = 0
	for i in (2 if game.overtime.on() and ship.state != MotherShip.COMING else 1): ship.work(dt)
	for h in staff:
		if h.lane > 3.9 and h.lane < 6.6 and game.truck.owned() and not h.info.has("fly"): h.lane = 7.0
		for i in (2 if game.overtime.on() else 1): _work(h, dt)

func _work(h: Helper, dt: float) -> void:
	h.t += dt; var p := h.node.position; var goal := p; var flies: bool = h.info.has("fly")
	match h.state:
		GO:
			if h.spot == Vector3.INF or (h.t > .5 and game.hill.height_at(h.spot.x, h.spot.z) < .001): h.t = 0; h.spot = _find(h)
			if h.spot == Vector3.INF: goal = Vector3(h.lane, 0, 1); h.speed = 0.0; return  # nothing left: a well earned rest
			goal = h.spot
			if flies and h.kind == "alien": goal.y = maxf(3.2, h.spot.y + 1.3)
			if not flies and p.z < 3.4: _step(h, Vector3(h.lane, 0, 4), dt, .1)  # around the ropes, not through them
			elif _step(h, goal, dt, .35 if flies else .95): h.state = GRAB; h.t = 0; h.chunk = 0
		GRAB:
			h.speed = 0; var n: int = h.info.chunks
			if h.beam: h.beam.visible = true; h.beam.scale = Vector3(1, maxf(.3, p.y - h.spot.y), 1); h.node.rotation.y += dt * 2
			if h.t > h.info.grab * (h.chunk + 1) / n: _chunk(h, n)
			if h.chunk >= n:
				h.state = CARRY if h.has > 0 else GO; h.t = 0; h.spot = Vector3.INF
				if h.beam: h.beam.visible = false
		CARRY:
			goal = Vector3(h.lane, h.info.get("fly", 0.0) * .95, -1.0 if not flies else -.6)
			if not flies and p.z > 3.7 and absf(p.x - h.lane) > .3: _step(h, Vector3(h.lane, 0, 3.7 if p.z < 5 else p.z - 1), dt, .05)
			elif _step(h, goal, dt, .25): h.state = THROW; h.t = 0
		THROW:
			h.speed = 0; h.node.rotation.y = lerp_angle(h.node.rotation.y, PI, 1 - exp(-dt * 14))
			if h.t > .22 and game.world.side < .5: _throw(h); h.state = GO; h.t = 0; h.spot = Vector3.INF
	_pose(h, dt)

func _find(h: Helper) -> Vector3:
	var hill: Heap = game.hill
	if h.kind == "alien":
		var best := Vector3.INF; var top := .02
		for i in 14: var q := Vector3(randf_range(-7, 7), 0, randf_range(6, 20)); q.y = hill.height_at(q.x, q.z) * randf_range(.7, 1); if q.y > top: top = q.y; best = q
		if best != Vector3.INF: return best
	var from := Vector3(h.lane * randf_range(.2, 1.1), 0, 5); var at := hill.nearest(from, 99, .12); return at if at != Vector3.INF else hill.nearest(from)

func _chunk(h: Helper, n: int) -> void:
	h.chunk += 1; var want := load_of(h.kind); var part := want - h.has if h.chunk == n else int(want / float(n)); var got: int = game.hill.take(h.spot, part); h.has += got; h.heap.visible = h.has > 0
	for i in mini(got, h.info.show): game.coins.spawn(h.spot + Vector3(randf() - .5, .1, randf() - .5) * .7, Vector3(randf_range(-.4, .4), randf_range(.4, 1), randf_range(-.4, .4)), 0, Coins.SHOW, h.heap)

func _throw(h: Helper) -> void:
	var from := h.heap.global_position; var d := Vector3(h.lane, 2.1, -4.2) - from; var t := maxf(.3, absf(d.z) / 8.0); game.coins.burst(from, Vector3(d.x / t, d.y / t + 7 * t, d.z / t), h.has, h.info.show + 1, .7); note(h.has); h.has = 0; h.heap.visible = false

## Moves towards a point; true when close enough.
func _step(h: Helper, goal: Vector3, dt: float, near: float) -> bool:
	var p := h.node.position; var d := goal - p; var flat := Vector3(d.x, 0, d.z); var far := flat.length(); var v := pace(h); h.speed = v
	if far < near and (not h.info.has("fly") or absf(d.y) < .4): return true
	if far > .01: p += flat / far * minf(far, v * dt); h.node.rotation.y = lerp_angle(h.node.rotation.y, atan2(d.x, d.z), 1 - exp(-dt * 9))
	if h.info.has("fly"):
		var cruise := goal.y if far < 2.5 else maxf(h.info.fly, game.hill.height_at(p.x, p.z) + .9); p.y = lerpf(p.y, cruise, 1 - exp(-dt * 5))
	else: p = game.world.push_out(p, .3); p.y = lerpf(p.y, game.hill.height_at(p.x, p.z), 1 - exp(-dt * 14))
	h.node.position = p; return false

func _pose(h: Helper, dt: float) -> void:
	h.phase += dt * (h.speed / h.info.step * PI if h.info.has("step") else 3.0); var s := sin(h.phase); var move := minf(1, h.speed)
	if h.kind == "pigeon":
		var f := sin(h.t * 26 + h.phase); h.limbs[0].rotation.z = f * .9 + .2; h.limbs[1].rotation.z = PI - f * .9 - .2; h.limbs[1].rotation.x = 0; h.body.position.y = -f * .03
	elif h.kind == "alien": h.body.position.y = s * .08; h.body.rotation = Vector3(.12 * move, h.body.rotation.y, sin(h.phase * .7) * .06)
	elif h.kind == "robot": h.body.position.y = absf(sin(h.phase * 6)) * .008 * move; h.body.rotation.x = -.05 * move; for l in h.limbs: l.rotation.x = -1.15 - (sin(h.t * 14) * .3 if h.state == GRAB else 0.0)
	else:
		h.body.position.y = absf(s) * .045 * move; h.body.rotation = Vector3(.06 * move + (.45 * absf(sin(h.t * 7)) if h.state == GRAB else 0.0) - (.3 if h.state == THROW else 0.0), 0, s * .05 * move)
		for i in h.limbs.size():
			var how: int = h.info.limbs[i][2]; var l := h.limbs[i]
			if how == 1 or how == -1: l.rotation.x = s * how * .75 * move
			elif how == 4: l.rotation.x = -1.2
			else: l.rotation = Vector3(-.25 if how == 2 else -s * .6 * move, 0, .55 if how == 2 else -.3)
