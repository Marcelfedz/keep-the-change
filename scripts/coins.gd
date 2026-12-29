class_name Coins extends Node3D
## Coins in the air and on the floor. Each one can stand for several pennies ("worth").

signal paid(worth: int, at: Vector3)
signal landed(at: Vector3, speed: float)
const MAX := 420
enum { FREE, AIR, REST, PAID, SHOW }
var world: World
var hill: Heap
var office: Heap
signal bonked(at: Vector3)
var gerald: Gerald
var hand: Callable  ## where "just for show" coins fly to
var pos := PackedVector3Array()
var vel := PackedVector3Array()
var state := PackedByteArray()
var worth := PackedInt32Array()
var age := PackedFloat32Array()
var mm := MultiMesh.new()

func _ready() -> void:
	pos.resize(MAX); vel.resize(MAX); state.resize(MAX); worth.resize(MAX); age.resize(MAX)
	mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = Heap.coin_mesh(12); mm.instance_count = MAX
	var m := ShaderMaterial.new(); m.shader = load("res://shaders/coin.gdshader")
	var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; mi.material_override = m; mi.custom_aabb = AABB(Vector3(-20, -2, -20), Vector3(40, 20, 50)); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(mi)
	for i in MAX: mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ZERO), Vector3.ZERO))

func spawn(p: Vector3, v: Vector3, n: int, st := AIR) -> void:
	var k := state.find(FREE)
	if k < 0:  # full: sweep the oldest coin back to where it came from
		if st == SHOW: return
		k = 0
		for i in MAX:
			if age[i] > age[k]: k = i
		_settle(k)
	pos[k] = p; vel[k] = v; worth[k] = n; state[k] = st; age[k] = 0

## Unpaid pennies that are neither in a heap nor in your paws.
func loose() -> int:
	var n := 0
	for i in MAX:
		if state[i] == AIR or state[i] == REST: n += worth[i]
	return n

func in_office_air() -> int:
	var n := 0
	for i in MAX: n += worth[i] if state[i] == PAID else 0
	return n

func _settle(i: int) -> void:
	if state[i] == PAID: office.add(pos[i], worth[i])
	elif state[i] == AIR or state[i] == REST: hill.add(pos[i] if hill.inside(pos[i]) else Vector3(0, 0, 13), worth[i])
	state[i] = FREE

## Picks up resting coins near p, up to "room" pennies.
func gather(p: Vector3, r: float, room: int) -> int:
	var got := 0
	for i in MAX:
		if state[i] == REST and worth[i] <= room - got and Vector2(pos[i].x - p.x, pos[i].z - p.z).length() < r and absf(pos[i].y - p.y) < 1.5:
			got += worth[i]; state[i] = SHOW; worth[i] = 0; age[i] = 0
	return got

func _physics_process(dt: float) -> void:
	for i in MAX:
		if state[i] == FREE:
			if age[i] >= 0: age[i] = -1; mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ZERO), Vector3.ZERO))
			continue
		age[i] += dt
		if state[i] == REST: continue
		var p := pos[i]; var v := vel[i]
		if state[i] == SHOW:
			var to: Vector3 = hand.call(); var t := minf(1, age[i] / .2); p = p.lerp(to, t * t)
			if t >= 1: state[i] = FREE; continue
		else:
			v.y -= 14 * dt; var q := p + v * dt
			if state[i] == AIR: q = _walls(i, p, q, v); v = vel[i] if q == p else v
			if state[i] == PAID: q.x = clampf(q.x, -8.7, 8.7); q.z = clampf(q.z, -9.3, -3.5)
			if state[i] == PAID and gerald.away <= 0:
				var c := gerald.position + Vector3(0, 2.8, .1); var o := q - c
				if o.length() < Gerald.HEAD and v.dot(o) < 0: v = v.bounce(o.normalized()) * .4 + Vector3(0, 1.5, 0); q = c + o.normalized() * Gerald.HEAD; bonked.emit(q)
			var pile := office if state[i] == PAID else hill
			var hh := pile.height_at(q.x, q.z) if pile.inside(q) else 0.0; var g := world.floor_at(p)
			if hh > .02 and q.y < hh: pos[i] = q; landed.emit(q, v.length()); _settle(i); continue
			if q.y < g + .012:
				landed.emit(q, absf(v.y)); q.y = g + .012; v = Vector3(v.x * .55, -v.y * .32, v.z * .55)
				if absf(v.y) < .7:
					if state[i] == PAID: pos[i] = q; _settle(i); continue
					state[i] = REST; v = Vector3.ZERO
			p = q; vel[i] = v
		pos[i] = p
		var b := Basis(Vector3.UP, i * 1.7) if state[i] == REST else Basis(Vector3(sin(i), .3, cos(i)).normalized(), age[i] * (9 + i % 5) + i)
		mm.set_instance_transform(i, Transform3D(b, p))

## Hall walls, and the holes in the wall that lead to Gerald.
func _walls(i: int, p: Vector3, q: Vector3, v: Vector3) -> Vector3:
	if q.z < -3 and p.z >= -3:
		if World.opening(q) and (gerald.closed < .5 or absf(q.x) > 1.9): state[i] = PAID; paid.emit(worth[i], q); return q
		vel[i] = Vector3(v.x * .5, v.y * .5, -v.z * .35); landed.emit(p, v.length()); return p
	if absf(q.x) > 8.9: vel[i] = Vector3(-v.x * .4, v.y, v.z); return p
	if q.z > 21.8: vel[i] = Vector3(v.x, v.y, -v.z * .4); return p
	return q
