class_name Heap extends Node3D
## A pile of pennies. "total" is the exact count; the height map only says where they are.

var vol := .0002  ## cubic metres per penny
const CELL := .25
const SLOPE := .72  ## steepest rise per metre before it slides
var total := 0
var tallest := 99.0  ## piles spread sideways above this, until the room is full
var origin: Vector2
var nx: int
var nz: int
var h := PackedFloat32Array()
var tex: ImageTexture
var dirty := false
var coins: Array[MultiMesh] = []  ## in patches, so that what is behind you is not drawn
const PATCH := 4.5

static func coin_mesh(sides := 10, bottom := true) -> ArrayMesh:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var r := .078; var t := .009
	var v := func(a: float, y: float, n: Vector3, top: float) -> void:
		st.set_normal(n); st.set_color(Color(top, 0, 0)); st.set_uv(Vector2(cos(a), sin(a)) * .5 + Vector2(.5, .5)); st.add_vertex(Vector3(cos(a) * r, y, sin(a) * r))
	for y in ([t, -t] if bottom else [t]):
		for i in range(1, sides - 1):
			var q := [0, i, i + 1] if y > 0 else [0, i + 1, i]
			for k in q: v.call(TAU * k / sides, y, Vector3(0, signf(y), 0), 1.0)
	for i in sides:
		var a := TAU * i / sides; var b := TAU * (i + 1) / sides; var na := Vector3(cos(a), 0, sin(a)); var nb := Vector3(cos(b), 0, sin(b))
		v.call(a, -t, na, 0.0); v.call(b, t, nb, 0.0); v.call(a, t, na, 0.0); v.call(a, -t, na, 0.0); v.call(b, -t, nb, 0.0); v.call(b, t, nb, 0.0)
	st.index(); return st.commit()

## Coins are only drawn within "reach" of the middle.
func setup(area: Rect2, density: float, rng_seed: int, reach := 99.0) -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS  # so it is there behind the menu
	origin = area.position; nx = int(area.size.x / CELL); nz = int(area.size.y / CELL); h.resize(nx * nz)
	tex = ImageTexture.create_from_image(_image())
	var g := PlaneMesh.new(); g.size = area.size; g.subdivide_width = nx - 1; g.subdivide_depth = nz - 1
	var box := AABB(Vector3(-area.size.x / 2, -1, -area.size.y / 2), Vector3(area.size.x, 7, area.size.y))
	var gm := MeshInstance3D.new(); gm.mesh = g; gm.position = Vector3(area.get_center().x, 0, area.get_center().y); gm.custom_aabb = box; gm.material_override = _mat("ground"); add_child(gm)
	var rng := RandomNumberGenerator.new(); rng.seed = rng_seed
	# One coin per jittered grid square, so there are no bald spots.
	var k := sqrt(1.0 / density); var all := {}
	for i in int(area.size.x / k):
		for j in int(area.size.y / k):
			var p := origin + Vector2(i + rng.randf_range(-.2, 1.2), j + rng.randf_range(-.2, 1.2)) * k
			if p.distance_to(area.get_center()) > reach: continue
			var b := Basis(Vector3(rng.randf() - .5, 0, rng.randf() - .5).normalized(), rng.randf() * .55) * Basis(Vector3.UP, rng.randf() * TAU)
			var at := Vector3(clampf(p.x, origin.x, area.end.x), rng.randf() * .06, clampf(p.y, origin.y, area.end.y)); var c := Vector2i(((Vector2(at.x, at.z) - origin) / PATCH).floor())
			if not all.has(c): all[c] = []
			all[c].append(Transform3D(b, at))
	var mesh := coin_mesh(8, false); var mat := _mat("coin")
	for c in all:
		var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = mesh; mm.instance_count = all[c].size(); coins.append(mm)
		for i in all[c].size(): mm.set_instance_transform(i, all[c][i])
		var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; mi.material_override = mat; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(mi); patches.append(mi)
	_frame()

## Where each patch can be seen, with room for the pile to grow.
var patches: Array[MultiMeshInstance3D] = []
func _frame() -> void:
	for p in patches:
		var a := AABB(p.multimesh.get_instance_transform(0).origin, Vector3.ZERO)
		for i in p.multimesh.instance_count: a = a.expand(p.multimesh.get_instance_transform(i).origin)
		p.custom_aabb = AABB(a.position - Vector3(.2, 1, .2), Vector3(a.size.x + .4, 8, a.size.z + .4))

func _mat(s: String) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = load("res://shaders/%s.gdshader" % s)
	m.set_shader_parameter("heap", true); m.set_shader_parameter("heights", tex); m.set_shader_parameter("origin", origin); m.set_shader_parameter("extent", Vector2(nx, nz) * CELL); return m

func _image() -> Image:
	var i := Image.create_from_data(nx, nz, false, Image.FORMAT_RF, h.to_byte_array()); i.convert(Image.FORMAT_RH); return i

func _process(_dt: float) -> void:
	if dirty: dirty = false; tex.update(_image())

## A quarter turn, with the building (see World.turned). Only for square piles.
func turn() -> void:
	var o := h.duplicate(); var mid := Vector3(origin.x + nx * CELL / 2, 0, origin.y + nz * CELL / 2); var r := Basis(Vector3.UP, -PI / 2)
	for z in nz: for x in nx: h[x * nx + nx - 1 - z] = o[z * nx + x]
	for m in coins: for i in m.instance_count: var t := m.get_instance_transform(i); m.set_instance_transform(i, Transform3D(r * t.basis, r * (t.origin - mid) + mid))
	_frame()
	dirty = true

## A cone holding exactly n coins.
func fill_cone(n: int, c: Vector2, r: float) -> void:
	total = n; var sum := 0.0
	for z in nz:
		for x in nx:
			var d := (origin + Vector2(x + .5, z + .5) * CELL).distance_to(c) / r
			var v := maxf(0, 1 - d); v = v * (1 - .18 * v) * (1 + .1 * sin(x * .9 + z * .4) * sin(z * .7)); h[z * nx + x] = v; sum += v
	var k := n * vol / (sum * CELL * CELL)
	for i in h.size(): h[i] *= k
	dirty = true

func height_at(x: float, z: float) -> float:
	var u := (x - origin.x) / CELL - .5; var v := (z - origin.y) / CELL - .5
	if u < -.5 or v < -.5 or u > nx - .5 or v > nz - .5: return 0.0
	var i := clampi(floori(u), 0, nx - 2); var j := clampi(floori(v), 0, nz - 2); var a := clampf(u - i, 0, 1); var b := clampf(v - j, 0, 1); var q := j * nx + i
	return lerpf(lerpf(h[q], h[q + 1], a), lerpf(h[q + nx], h[q + nx + 1], a), b)

func normal_at(x: float, z: float) -> Vector3:
	return Vector3(height_at(x - .15, z) - height_at(x + .15, z), .3, height_at(x, z - .15) - height_at(x, z + .15)).normalized()

func inside(p: Vector3) -> bool: return p.x > origin.x and p.z > origin.y and p.x < origin.x + nx * CELL and p.z < origin.y + nz * CELL

## First point of a ray that touches the pile, or Vector3.INF. Near the floor it forgives half a metre, so the last coins are easy to get.
func ray(from: Vector3, dir: Vector3, reach: float) -> Vector3:
	var t := 0.0
	while t < reach:
		var p := from + dir * t; var y := height_at(p.x, p.z)
		if y > .004 and p.y <= y + .05: return p
		if p.y < .05:
			var c := nearest(p, .5)
			return c
		t += .08
	return Vector3.INF

## Closest cell with coins piled higher than "least".
func nearest(p: Vector3, within := 99.0, least := .0005) -> Vector3:
	var best := within * within; var out := Vector3.INF; var cx := (p.x - origin.x) / CELL; var cz := (p.z - origin.y) / CELL; var g := within / CELL + 1
	for z in range(maxi(0, int(cz - g)), mini(nz, int(cz + g) + 1)):
		for x in range(maxi(0, int(cx - g)), mini(nx, int(cx + g) + 1)):
			if h[z * nx + x] <= least: continue
			var c := origin + Vector2(x + .5, z + .5) * CELL; var d := c.distance_squared_to(Vector2(p.x, p.z))
			if d < best: best = d; out = Vector3(c.x, h[z * nx + x], c.y)
	return out

func take(p: Vector3, n: int) -> int:
	n = mini(n, total); total -= n
	if total == 0: h.fill(0); dirty = true
	elif n > 0: _move(p, n * vol / (CELL * CELL), -1)
	return n

func add(p: Vector3, n: int) -> void:
	if n <= 0: return
	total += n; _move(p, n * vol / (CELL * CELL), 1)

## Digs (sign -1) or drops (sign 1) a volume around p, widening until it is all placed, then lets the slope slide.
func _move(p: Vector3, amount: float, s: int) -> void:
	var r := maxf(.45, pow(amount * CELL * CELL, 1 / 3.0) * 1.1); var left := amount
	var cx := clampf((p.x - origin.x) / CELL - .5, 0, nx - 1); var cz := clampf((p.z - origin.y) / CELL - .5, 0, nz - 1)
	var top := maxf(tallest, total * vol / (nx * nz * CELL * CELL) * 1.2)
	for guard in 14:
		var g := r / CELL; var cells: Array[Vector2] = []; var sum := 0.0
		for z in range(maxi(0, floori(cz - g)), mini(nz, ceili(cz + g) + 1)):
			for x in range(maxi(0, floori(cx - g)), mini(nx, ceili(cx + g) + 1)):
				var w := 1 - ((x - cx) ** 2 + (z - cz) ** 2) / (g * g)
				if w > 0 and (s > 0 or h[z * nx + x] > 0): cells.append(Vector2(z * nx + x, w)); sum += w
		var todo := left
		for c in cells:
			var i := int(c.x); var d := todo * c.y / sum
			d = minf(d, h[i] if s < 0 else maxf(0, top - h[i]))
			h[i] += d * s; left -= d
		if left < amount * .001 + 1e-6: break
		r *= 1.5
	_slide(cx, cz, r / CELL + 3); dirty = true

func _slide(cx: float, cz: float, g: float) -> void:
	var lim := SLOPE * CELL; var x0 := maxi(0, floori(cx - g)); var x1 := mini(nx - 1, ceili(cx + g)); var z0 := maxi(0, floori(cz - g)); var z1 := mini(nz - 1, ceili(cz + g))
	for pass_n in 5:
		for z in range(z0, z1 + 1):
			for x in range(x0, x1 + 1):
				var i := z * nx + x
				if x < x1: _level(i, i + 1, lim)
				if z < z1: _level(i, i + nx, lim)

func _level(a: int, b: int, lim: float) -> void:
	var d := h[a] - h[b]
	if d > lim: d = (d - lim) * .4; h[a] -= d; h[b] += d
	elif d < -lim: d = (-d - lim) * .4; h[a] += d; h[b] -= d
