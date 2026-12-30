class_name Coins extends Node3D
## Coins in the air and on the floor. Each one can stand for several pennies ("worth"); worth 0 is only for show.

signal paid(worth: int, at: Vector3)
signal landed(at: Vector3, speed: float)
signal caught(share: float)  ## a grabbed coin landed in your hold, with the pennies it stands for
signal loaded(worth: int, at: Vector3)  ## fell into the truck
const MAX := 900
enum { FREE, AIR, REST, PAID, SHOW, ROLL, SPIN }
var world: World
var hill: Heap
var office: Heap
signal bonked(at: Vector3)
var gerald: Gerald
var truck: Node3D
var swirl := false  ## the vacuum makes them spiral
var hand: Callable  ## where coin number i lands in your hold
var pos := PackedVector3Array()
var vel := PackedVector3Array()   ## for SHOW: the top of the arc
var org := PackedVector3Array()   ## for SHOW: where it started
var state := PackedByteArray()
var worth := PackedInt32Array()
var age := PackedFloat32Array()
var hits := PackedByteArray()
var dur := PackedFloat32Array()
var share := PackedFloat32Array()
var dest: Array[Node3D] = []      ## for SHOW: who catches it; nobody means you
var free: PackedInt32Array = []
var last := 0
var mm := MultiMesh.new()

func _ready() -> void:
	pos.resize(MAX); vel.resize(MAX); org.resize(MAX); state.resize(MAX); worth.resize(MAX); age.resize(MAX); hits.resize(MAX); dur.resize(MAX); share.resize(MAX); dest.resize(MAX)
	mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = Heap.coin_mesh(12); mm.instance_count = MAX
	var m := ShaderMaterial.new(); m.shader = load("res://shaders/coin.gdshader")
	var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; mi.material_override = m; mi.custom_aabb = AABB(Vector3(-20, -2, -20), Vector3(40, 20, 50)); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(mi)
	for i in MAX: _hide(i); free.append(MAX - 1 - i)

func _hide(i: int) -> void: mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ZERO), Vector3.ZERO))

func spawn(p: Vector3, v: Vector3, n: int, st := AIR, to: Node3D = null) -> void:
	var k := -1
	if free.is_empty():  # full: sweep the oldest coin back to where it came from
		if n == 0: return
		k = 0
		for i in MAX:
			if age[i] > age[k]: k = i
		_settle(k)
	k = free[-1]; last = k; free.resize(free.size() - 1)
	pos[k] = p; vel[k] = v; worth[k] = n; state[k] = st; age[k] = 0; hits[k] = 0; dur[k] = randf_range(.2, .42)
	dest[k] = to; share[k] = 0
	if st == SHOW: org[k] = p; vel[k] = p + v

## Coins on their way into your hold: from a point, up over the rim, down to their own place.
func pour(p: Vector3, n: int, k: int, spread := .12, high := .35, time := .3) -> void:
	k = clampi(k, 1, maxi(1, n))
	for i in k:
		if free.is_empty(): return
		var j := Vector3(randf() - .5, randf() - .5, randf() - .5) * spread * 2; spawn(p + j, Vector3(randf_range(-.2, .2), high * randf_range(.6, 1.4), randf_range(-.2, .2)), 0, SHOW)
		var q := last; share[q] = n / float(k); dur[q] = time * randf_range(.75, 1.35)

## Several coins sharing n pennies.
func burst(p: Vector3, v: Vector3, n: int, k: int, spread := .5) -> void:
	k = clampi(k, 1, maxi(1, n))
	for i in k:
		var part := int(n / float(k)) + (1 if i < n % k else 0); var j := Vector3(randf() - .5, randf() - .5, randf() - .5)
		spawn(p + j * .12, v + j * 2 * spread, part)

func _done(i: int) -> void: state[i] = FREE; worth[i] = 0; free.append(i); _hide(i)

func clear() -> void:
	for i in MAX: if state[i] != FREE: _done(i)

## The building turns: what is already in the office stays there, the rest comes along.
func turn() -> void:
	for i in MAX:
		if state[i] == FREE: continue
		if state[i] == SHOW: _done(i)
		elif state[i] == PAID: _settle(i)
		else:
			pos[i] = World.turned(pos[i]); vel[i] = Vector3(-vel[i].z, vel[i].y, vel[i].x)
			if state[i] == REST: mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, i * 1.7), pos[i]))

## Unpaid pennies that are neither in a heap nor in your paws.
func loose() -> int:
	var n := 0
	for i in MAX: if state[i] != FREE and state[i] != PAID and state[i] != SHOW: n += worth[i]
	return n

func in_office_air() -> int:
	var n := 0
	for i in MAX: n += worth[i] if state[i] == PAID else 0
	return n

func _settle(i: int) -> void:
	if state[i] == PAID: office.add(pos[i], worth[i])
	elif worth[i] > 0 and state[i] != SHOW: hill.add(pos[i] if hill.inside(pos[i]) else Vector3(0, 0, 13), worth[i])
	_done(i)

## Picks up coins on the floor near p, up to "room" pennies.
func gather(p: Vector3, r: float, room: int) -> int:
	var got := 0
	for i in MAX:
		var s := state[i]
		if (s == REST or s == ROLL or s == SPIN) and worth[i] > 0 and worth[i] <= room - got and Vector2(pos[i].x - p.x, pos[i].z - p.z).length() < r and absf(pos[i].y - p.y) < 1.5:
			got += worth[i]; share[i] = worth[i]; state[i] = SHOW; dest[i] = null; worth[i] = 0; age[i] = 0; org[i] = pos[i]; vel[i] = pos[i] + Vector3(0, .8, 0); dur[i] = randf_range(.18, .3)
	return got

func _physics_process(dt: float) -> void:
	for i in MAX:
		var s := state[i]
		if s == FREE: continue
		age[i] += dt
		if s == REST:
			if worth[i] == 0 and age[i] > 2.5: _done(i)
			elif age[i] > (40.0 if hill.total > 3000 else 5.0): _settle(i)  # somebody sweeps it back
		elif s == SHOW: _show(i)
		elif s == ROLL: _roll(i, dt)
		elif s == SPIN: _spin(i)
		else: _fly(i, dt)

## A grabbed coin arcs into your paws.
func _show(i: int) -> void:
	var t := age[i] / dur[i]
	var mine := dest[i] == null
	if t >= 1 or not (mine or is_instance_valid(dest[i])):
		var part := share[i]; _done(i)
		if mine: caught.emit(part)
		return
	t *= t * (1.6 - .6 * t); var whirl := Vector3.ZERO
	if swirl and mine: var a := t * 14 + i; whirl = Vector3(cos(a), sin(a), 0) * .5 * t * (1 - t) * (1 + i % 3); whirl = whirl.rotated(Vector3.UP, i)
	var to: Vector3 = hand.call(i) if mine else dest[i].global_position; var p := org[i].lerp(vel[i], t).lerp(vel[i].lerp(to, t), t) + whirl; pos[i] = p
	mm.set_instance_transform(i, Transform3D(_tumble(i).scaled(Vector3.ONE * (1 - t * .35)), p))

func _tumble(i: int) -> Basis: return Basis(Vector3(sin(i), .3, cos(i)).normalized(), age[i] * (9 + i % 5) + i)

func _fly(i: int, dt: float) -> void:
	var p := pos[i]; var v := vel[i]; v.y -= 14 * dt; var q := p + v * dt; var paid_in := state[i] == PAID
	if not paid_in:
		if truck and worth[i] > 0 and truck.catches(p, q): loaded.emit(worth[i], q); _done(i); return
		q = _walls(i, p, q, v)
		if q == p: v = vel[i]
		paid_in = state[i] == PAID
	if paid_in:
		q.x = clampf(q.x, -8.7, 8.7); q.z = clampf(q.z, -9.3, -3.5)
		if gerald.away <= 0:
			var c := gerald.position + Vector3(0, 2.8, .1); var o := q - c
			if o.length() < Gerald.HEAD and v.dot(o) < 0: v = v.bounce(o.normalized()) * .4 + Vector3(0, 1.5, 0); q = c + o.normalized() * Gerald.HEAD; bonked.emit(q)
	var pile := office if paid_in else hill; var hh := pile.height_at(q.x, q.z) if pile.inside(q) else 0.0; var g := world.floor_at(p)
	if hh > .02 and q.y < hh:  # bounce off the pile and slide down it before becoming part of it
		var n := pile.normal_at(q.x, q.z); var into := v.dot(n); hits[i] += 1
		if into < 0:
			if hits[i] == 1: landed.emit(q, -into)
			v = (v - n * into) * .8 - n * into * .3
		q.y = hh + .012
		if hits[i] > (3 if paid_in else 9) or v.length() < .75: pos[i] = q; _settle(i); return
	elif q.y < g + .012:
		landed.emit(q, absf(v.y)); q.y = g + .012; v = Vector3(v.x * .7, -v.y * .38, v.z * .7); var flat := Vector2(v.x, v.z).length()
		if v.y < .9:
			if paid_in: pos[i] = q; _settle(i); return
			v.y = 0; age[i] = 0
			if flat > .9 and i % 3: state[i] = ROLL
			else: state[i] = SPIN; dur[i] = randf_range(.35, .9); v = Vector3.ZERO
	pos[i] = q; vel[i] = v; mm.set_instance_transform(i, Transform3D(_tumble(i), q))

## On its edge, curving a little, until it runs out of speed.
func _roll(i: int, dt: float) -> void:
	var v := vel[i]; var sp := v.length(); var d := v / maxf(sp, .001)
	v = (d * maxf(0, sp - 1.7 * dt)).rotated(Vector3.UP, (.9 if i % 2 else -.9) * dt / maxf(.35, sp * .4)); var q := pos[i] + v * dt; var g := world.floor_at(q + Vector3(0, .02, 0))
	if absf(q.x) > World.X - .1: v.x = -v.x * .5; q.x = signf(q.x) * (World.X - .1)
	if q.z < -2.9 or q.z > World.Z1 - .2: v.z = -v.z * .5; q.z = clampf(q.z, -2.9, World.Z1 - .2)
	if world.blocked(q): v = -v * .5; q = pos[i]
	if hill.inside(q) and hill.height_at(q.x, q.z) > .02: pos[i] = q; _settle(i); return
	q.y = lerpf(q.y, g + .078, .4); pos[i] = q; vel[i] = v
	if sp < .45: state[i] = SPIN; age[i] = 0; dur[i] = randf_range(.5, 1.1); return
	var side := d.cross(Vector3.UP); mm.set_instance_transform(i, Transform3D(Basis(side, -age[i] * sp / .078) * Basis(d.cross(side), side, d), q))

## Falls over like a real coin: the flatter it gets, the faster it rattles.
func _spin(i: int) -> void:
	var t := age[i] / dur[i]; var g := world.floor_at(pos[i] + Vector3(0, .02, 0))
	if t >= 1: state[i] = REST; age[i] = 0; pos[i].y = g + .012; mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, i * 1.7), pos[i])); return
	var lean := 1.15 * (1 - t) * (1 - t); var a := i + 26 * t * t + 8 * t; pos[i].y = g + .012 + sin(lean) * .07
	mm.set_instance_transform(i, Transform3D(Basis(Vector3(cos(a), 0, sin(a)), lean), pos[i]))

## Hall walls, and the holes in the wall that lead to Gerald.
func _walls(i: int, p: Vector3, q: Vector3, v: Vector3) -> Vector3:
	if q.z < -3 and p.z >= -3:
		if World.opening(q) and (gerald.closed < .5 if absf(q.x) < 1.9 else world.side < .5): state[i] = PAID; hits[i] = 0; paid.emit(worth[i], q); return q
		vel[i] = Vector3(v.x * .5, v.y * .5, -v.z * .35); landed.emit(p, v.length()); return p
	if absf(q.x) > World.X - .1: vel[i] = Vector3(-v.x * .4, v.y, v.z); return p
	if q.z > World.Z1 - .2: vel[i] = Vector3(v.x, v.y, -v.z * .4); return p
	return q
