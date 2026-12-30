class_name Lucky extends Node3D
## Every minute or so a golden penny pops out of the heap. Grab it for a frenzy or a pile of points.

signal popped(at: Vector3)
signal taken(what: String)
const FRENZY := 15.0
const STAY := 22.0
var game: Node3D
var next := 50.0
var left := 0.0       ## seconds before it sinks back
var frenzy := 0.0     ## seconds of triple points left
var coin := MeshInstance3D.new()
var shaft := MeshInstance3D.new()

func _ready() -> void:
	visible = false; coin.mesh = Heap.coin_mesh(24); coin.scale = Vector3(4, 5, 4); var m := StandardMaterial3D.new(); m.albedo_color = Color("ffcf3a"); m.metallic = .5; m.roughness = .25; m.emission_enabled = true; m.emission = Color("ffb400"); m.emission_energy_multiplier = .8; coin.material_override = m; add_child(coin)
	var c := CylinderMesh.new(); c.top_radius = .55; c.bottom_radius = .22; c.height = 5; c.cap_top = false; c.cap_bottom = false; shaft.mesh = c; shaft.position.y = 2.2; var b := StandardMaterial3D.new(); b.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; b.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; b.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; b.cull_mode = BaseMaterial3D.CULL_DISABLED; b.albedo_color = Color(1, .75, .2, .22); shaft.material_override = b; shaft.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(shaft)

func pop() -> void:
	if game.hill.total < 2000: return
	var at: Vector3 = Vector3.INF
	for i in 20:
		var q := Vector3(randf_range(-6, 6), 0, randf_range(6.5, 15)); q.y = game.hill.height_at(q.x, q.z)
		if q.y > .15: at = q; break
	if at == Vector3.INF: at = game.hill.nearest(Vector3(0, 0, 6))
	position = at + Vector3(0, .5, 0); visible = true; left = STAY; popped.emit(position)

func aimed() -> bool:
	if not visible: return false
	var d: Vector3 = position - game.player.cam.global_position; return d.length() < 14 and d.normalized().angle_to(game.player.dir()) < maxf(.05, .5 / d.length())

func take() -> void:
	visible = false; next = randf_range(50, 85)
	for i in 24: game.coins.spawn(position, Vector3(randf_range(-3, 3), randf_range(2, 6), randf_range(-3, 3)), 0)
	if frenzy <= 0 and randf() < .6: frenzy = FRENZY; game.hud.pop("FRENZY!  x3", 100, Color("ffcf4a"), Vector2(800, 330), 1.4); taken.emit("frenzy")
	else:
		var p := maxf(25, game.income * 30); game.state.petty += p; game.hud.pop("LUCKY PENNY!", 90, Color("ffcf4a"), Vector2(800, 320), 1.2); game.hud.pop("+%s" % State.commas(int(p)), 60, Color("6fd28a"), Vector2(800, 410), 1.2); taken.emit("jackpot")

func _physics_process(dt: float) -> void:
	frenzy = maxf(0, frenzy - dt)
	if visible:
		left -= dt
		if left <= 0: visible = false; next = randf_range(25, 45)
	elif frenzy <= 0:
		next -= dt
		if next <= 0: next = 50; pop()

func _process(_dt: float) -> void:
	if not visible: return
	var t := Time.get_ticks_msec() * .001; coin.basis = Basis(Vector3.UP, t * 3) * Basis(Vector3.RIGHT, PI / 2) * Basis.from_scale(Vector3(4, 5, 4) * minf(1, minf(left, STAY - left + .15) * 3)); coin.position.y = sin(t * 2.5) * .08; shaft.scale.x = 1 + sin(t * 5) * .1; shaft.scale.z = shaft.scale.x
