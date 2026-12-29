class_name Shop extends CanvasLayer
## Upgrades. TAB opens it anywhere; click a card or press 1 to 5. The world keeps going.

signal refused
const KEYS := ["tool", "paws", "pockets", "shoes", "spite"]
const ICON := {"paws": "paw_r", "pockets": "i_pockets", "shoes": "i_shoes", "spite": "i_spite"}
var game: Node3D
var cards := {}
var root := Control.new()

func _ready() -> void:
	layer = 3; visible = false; root.set_anchors_preset(Control.PRESET_FULL_RECT); add_child(root)
	var dim := ColorRect.new(); dim.color = Color(.1, .09, .16, .55); dim.set_anchors_preset(Control.PRESET_FULL_RECT); dim.mouse_filter = Control.MOUSE_FILTER_IGNORE; root.add_child(dim)
	_label(root, "BE WORSE", 64, Hud.PAPER, Rect2(-400, -352, 800, 80)); _card("tool", Rect2(-500, -240, 380, 480))
	for i in 4: _card(KEYS[i + 1], Rect2(-90 + 300 * (i % 2), -240 + 250 * int(i / 2.0), 290, 230))
	_label(root, "TAB to close", 24, Hud.PAPER, Rect2(-300, 262, 600, 36))

func _center(c: Control, r: Rect2) -> void:
	c.set_anchors_preset(Control.PRESET_CENTER); c.offset_left = r.position.x; c.offset_top = r.position.y; c.offset_right = r.end.x; c.offset_bottom = r.end.y

func _label(to: Control, t: String, size: int, c: Color, r: Rect2, font := "title") -> Label:
	var l := Label.new(); game.hud.text(l, size, font, c); l.text = t; l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; to.add_child(l)
	if to == root: _center(l, r)
	else: l.position = r.position; l.size = r.size
	if c == Hud.INK: l.add_theme_constant_override("outline_size", 0)
	return l

func _card(k: String, r: Rect2) -> void:
	var big := k == "tool"; var b := Button.new(); root.add_child(b); _center(b, r); b.focus_mode = Control.FOCUS_NONE; b.pivot_offset = r.size / 2; b.pressed.connect(_buy.bind(k))
	b.mouse_entered.connect(func(): b.create_tween().tween_property(b, "scale", Vector2.ONE * 1.03, .08)); b.mouse_exited.connect(func(): b.create_tween().tween_property(b, "scale", Vector2.ONE, .08))
	var w := r.size.x; var h := r.size.y; var pic := h * (.5 if big else .47)
	var vc := SubViewportContainer.new(); vc.stretch = true; vc.position = Vector2(10, 12); vc.size = Vector2(w - 20, pic); vc.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.add_child(vc)
	var v := SubViewport.new(); v.own_world_3d = true; v.transparent_bg = true; v.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE; v.msaa_3d = Viewport.MSAA_2X; vc.add_child(v)
	var cam := Camera3D.new(); cam.fov = 30; cam.position = Vector3(0, .45, 2.3); cam.rotation.x = -.19; v.add_child(cam)
	var env := Environment.new(); env.background_mode = Environment.BG_CLEAR_COLOR; env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.ambient_light_color = Color("dfe4ff"); env.ambient_light_energy = .7; cam.environment = env
	var sun := DirectionalLight3D.new(); sun.rotation_degrees = Vector3(-45, -35, 0); sun.light_energy = .8; v.add_child(sun)
	var m := MeshInstance3D.new(); v.add_child(m)
	var c := {"b": b, "mesh": m, "name": _label(b, "", 34 if big else 25, Hud.INK, Rect2(8, pic + 10, w - 16, 44 if big else 32)), "sub": _label(b, "", 22 if big else 19, Hud.INK, Rect2(10, pic + (56 if big else 40), w - 20, 30), "body")}
	if big: c["stat"] = _label(b, "", 24, Color("a04a20"), Rect2(10, pic + 92, w - 20, 34)); c.stat.add_theme_constant_override("outline_size", 0)
	c["price"] = _label(b, "", 34 if big else 26, Hud.PAPER, Rect2(w * .2, h - (68 if big else 50), w * .6, 52 if big else 40)); cards[k] = c

func _show_mesh(m: MeshInstance3D, part: String) -> void:
	m.mesh = game.world.parts[part]; var a := m.mesh.get_aabb(); var s := 1.0 / a.get_longest_axis_size(); m.scale = Vector3.ONE * s; m.set_meta("mid", a.get_center() * s)

func anything() -> bool: return KEYS.any(game.state.can)

func toggle() -> void:
	visible = not visible; game.player.frozen = visible; Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if visible else Input.MOUSE_MODE_CAPTURED
	if visible: refresh()

func refresh() -> void:
	var s: State = game.state
	for k in KEYS:
		var c: Dictionary = cards[k]; var p := s.price(k); var ok := s.can(k)
		if k == "tool":
			var t: Dictionary = State.TOOLS[mini(s.tool + 1, State.TOOLS.size() - 1)]
			_show_mesh(c.mesh, ["paw_r", "sock", "bucket", "wheelbarrow"][mini(s.tool + 1, 3)]); c.name.text = t.name; c.sub.text = t.joke; c.stat.text = "Carries %s" % State.commas(int(t.cap * s.perk("pockets"))) if p >= 0 else "The best one. For now."
		else:
			_show_mesh(c.mesh, ICON[k]); c.name.text = State.PERKS[k].name; c.sub.text = "%s  ·  %d/%d" % [State.PERKS[k].does, s.levels[k], State.PERKS[k].max]
		c.price.text = State.commas(p) if p >= 0 else "MAX"; c.price.add_theme_color_override("font_color", Color("ffcf4a") if ok else Color("d8d2c4"))
		for st in ["normal", "hover", "pressed"]: c.b.add_theme_stylebox_override(st, Hud.box(Hud.PAPER if ok or p < 0 else Color("b9b2a6"), 22, 6, Color("e08a48") if ok else Hud.INK))

func _buy(k: String) -> void:
	if not game.buy(k): refused.emit()
	else:
		var b: Button = cards[k].b; b.scale = Vector2.ONE * 1.14; b.create_tween().tween_property(b, "scale", Vector2.ONE, .3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	refresh()

func _process(_dt: float) -> void:
	if not visible: return
	for k in KEYS:
		var m: MeshInstance3D = cards[k].mesh; var turn := Time.get_ticks_msec() * .0008; var paw: bool = k == "paws"; m.basis = Basis(Vector3.UP, sin(turn) * .7 if paw else turn) * Basis(Vector3.RIGHT, 1.25 if paw else 0.0) * Basis.from_scale(m.scale); m.position = -(m.basis.orthonormalized() * (m.get_meta("mid") as Vector3))
	refresh_if_changed()

var _seen := -1.0
func refresh_if_changed() -> void:
	if absf(game.state.petty - _seen) >= 1: _seen = game.state.petty; refresh()

func _input(e: InputEvent) -> void:
	if not (e is InputEventKey and e.pressed and not e.echo): return
	var n: int = e.physical_keycode - KEY_1
	if game.menu.visible: return
	if e.physical_keycode == KEY_TAB or (visible and e.physical_keycode == KEY_ESCAPE): toggle(); get_viewport().set_input_as_handled()
	elif visible and n >= 0 and n < 5: _buy(KEYS[n])
