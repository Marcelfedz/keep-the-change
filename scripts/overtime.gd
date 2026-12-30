class_name Overtime extends Node3D
## Every so many pennies there is a flash and the whole crew works twice as fast for a while.

signal started
const LAST := 20.0
const FIRST := [500, 1500, 3000, 5000]
const STEP := [[20_000, 2500], [50_000, 5000], [200_000, 10_000], [500_000, 20_000], [99_000_000, 40_000]]  ## up to so many paid: every so many
var game: Node3D
var left := 0.0
var times := 0
var goal := 500
var since := 0      ## where this stretch began
var wave := MeshInstance3D.new()
var wave_t := 9.0
var glow := StandardMaterial3D.new()
var tags := {}

func _ready() -> void:
	var c := CylinderMesh.new(); c.top_radius = 1; c.bottom_radius = 1; c.height = 1; c.radial_segments = 48; c.cap_top = false; c.cap_bottom = false; wave.mesh = c; var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; m.cull_mode = BaseMaterial3D.CULL_DISABLED; wave.material_override = m; wave.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; wave.position = World.MID; wave.visible = false; add_child(wave)
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; glow.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; glow.blend_mode = BaseMaterial3D.BLEND_MODE_ADD

## The first round number after n.
static func after(n: int) -> int:
	for f in FIRST: if n < f: return f
	for s in STEP: if n < s[0]: return (int(n / float(s[1])) + 1) * int(s[1])
	return State.ALL

func aim() -> void: goal = after(game.state.paid); since = game.state.paid
func on() -> bool: return left > 0
## Nought to one: how close the next one is.
func part() -> float: return clampf((game.state.paid - since) / maxf(1, goal - since), 0, 1)

func paid() -> void:
	if game.state.paid < goal or game.state.window > 3: return
	aim(); times += 1; wave.visible = true; wave_t = 0; game.hud.flash(); game.shake = maxf(game.shake, .6); started.emit()
	if game.crew.staff.is_empty():
		var p := maxf(25, game.income * 12); game.state.petty += p; game.hud.pop("+%s  NOW HIRE SOMEBODY" % State.commas(int(p)), 56, Color("ffcf4a"), Vector2(800, 560), 1.3); return
	left = LAST; game.hud.pop("OVERTIME!  CREW x2", 100, Color("6fe0ff"), Vector2(800, 560), 1.3); game.gerald.speak(Lines.pick("overtime"), true)
	for h in game.crew.staff: for i in 8: game.coins.spawn(h.node.position + Vector3(0, 1, 0), Vector3(randf_range(-2.5, 2.5), randf_range(3, 6), randf_range(-2.5, 2.5)), 0)

func _physics_process(dt: float) -> void:
	left = maxf(0, left - dt)

func _process(dt: float) -> void:
	if wave.visible:
		wave_t += dt; var k := wave_t / 1.1; wave.scale = Vector3(1 + 22 * k, 2.6 * (1 - k) + .05, 1 + 22 * k); wave.position.y = wave.scale.y / 2; (wave.material_override as StandardMaterial3D).albedo_color = Color(.45, .85, 1, .55 * (1 - k)); wave.visible = k < 1
	var t := Time.get_ticks_msec() * .001; glow.albedo_color = Color(.25, .75, 1, (.28 + .2 * sin(t * 14)) * minf(1, left))
	for h in game.crew.staff:
		var had: bool = tags.has(h)
		if on() and not had:
			var l := Label3D.new(); l.text = "x2"; l.font = load("res://ui/title.woff2"); l.font_size = 80; l.pixel_size = .0034; l.modulate = Color("6fe0ff"); l.outline_modulate = Hud.INK; l.outline_size = 26; l.billboard = BaseMaterial3D.BILLBOARD_ENABLED; h.node.add_child(l); tags[h] = l; _shine(h, glow)
		if had: tags[h].position.y = (1.5 if h.kind != "alien" else .9) + .08 * sin(t * 9 + h.phase); if not on(): tags[h].queue_free(); tags.erase(h); _shine(h, null)

func _shine(h: Crew.Helper, m: Material) -> void:
	for c in h.body.find_children("*", "MeshInstance3D", true, false): if c != h.beam: c.material_overlay = m
