class_name Shop extends CanvasLayer
## The Spite Catalogue. TAB opens it anywhere. Point at something to see it on the stand, click to buy it. The world keeps going.

signal refused
const GOLD := Color("ffcf4a")
const NIGHT := Color("2a2440")
const RUST := Color("a04a20")
const SIZE := Vector2(1480, 820)
var game: Node3D
var root := Control.new()
var book := Control.new()
var tiles := {}      ## item, or "tool0".."tool5" -> its parts
var chosen := "tool"
var stand := Node3D.new()
var shown := MeshInstance3D.new()
var whole := Node3D.new()   ## your truck, with the next part on
var news: Array = []
var shine: CPUParticles3D
var spin := 0.0
var pop := 0.0
var big := {}
var purse: Label

func _ready() -> void:
	layer = 3; visible = false; root.set_anchors_preset(Control.PRESET_FULL_RECT); add_child(root)
	var dim := ColorRect.new(); dim.color = Color(.07, .05, .13, .72); dim.set_anchors_preset(Control.PRESET_FULL_RECT); dim.mouse_filter = Control.MOUSE_FILTER_IGNORE; root.add_child(dim)
	root.add_child(book); book.set_anchors_preset(Control.PRESET_CENTER); book.offset_left = -SIZE.x / 2; book.offset_top = -SIZE.y / 2; book.offset_right = SIZE.x / 2; book.offset_bottom = SIZE.y / 2; book.pivot_offset = SIZE / 2
	_panel(Rect2(0, 0, SIZE.x, SIZE.y), Hud.box(Color("f6e7c4"), 30, 7)); _panel(Rect2(18, 18, 500, SIZE.y - 36), Hud.box(NIGHT, 20, 0)); _showroom(); _page()

func _panel(r: Rect2, s: StyleBox) -> Panel:
	var p := Panel.new(); p.add_theme_stylebox_override("panel", s); p.position = r.position; p.size = r.size; p.mouse_filter = Control.MOUSE_FILTER_IGNORE; book.add_child(p); return p

func _label(to: Control, t: String, size: int, c: Color, r: Rect2, font := "title", side := HORIZONTAL_ALIGNMENT_CENTER) -> Label:
	var l := Label.new(); game.hud.text(l, size, font, c); l.add_theme_constant_override("outline_size", 0); l.text = t; l.horizontal_alignment = side; l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; to.add_child(l); l.position = r.position; l.size = r.size; return l

func _room(v: SubViewport, cam_at: Vector3, tilt: float, fov: float) -> void:
	v.own_world_3d = true; v.transparent_bg = true; v.msaa_3d = Viewport.MSAA_4X
	var cam := Camera3D.new(); cam.fov = fov; cam.position = cam_at; cam.rotation.x = tilt; v.add_child(cam)
	var env := Environment.new(); env.background_mode = Environment.BG_CLEAR_COLOR; env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.ambient_light_color = Color("dfe4ff"); env.ambient_light_energy = .75; cam.environment = env
	var sun := DirectionalLight3D.new(); sun.rotation_degrees = Vector3(-45, -35, 0); sun.light_energy = .9; v.add_child(sun)

## Left page: what you are looking at, turning on a stand made of money.
func _showroom() -> void:
	var glow := TextureRect.new(); var g := GradientTexture2D.new(); g.fill = GradientTexture2D.FILL_RADIAL; g.fill_from = Vector2(.5, .5); g.fill_to = Vector2(1, .5); g.gradient = Gradient.new(); g.gradient.colors = PackedColorArray([Color("8a5ac8"), Color(NIGHT, 0)]); g.width = 256; g.height = 256
	glow.texture = g; glow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; glow.position = Vector2(18, 20); glow.size = Vector2(500, 460); glow.mouse_filter = Control.MOUSE_FILTER_IGNORE; book.add_child(glow)
	var vc := SubViewportContainer.new(); vc.stretch = true; vc.position = Vector2(18, 24); vc.size = Vector2(500, 440); vc.mouse_filter = Control.MOUSE_FILTER_IGNORE; book.add_child(vc)
	var v := SubViewport.new(); v.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE; vc.add_child(v); _room(v, Vector3(0, .95, 3.6), -.2, 32); v.add_child(stand); stand.position.y = -.62
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = Heap.coin_mesh(12); mm.instance_count = 260; var mat := ShaderMaterial.new(); mat.shader = load("res://shaders/coin.gdshader")
	for i in 260:
		var r := .86 * sqrt((i + .5) / 260); mm.set_instance_transform(i, Transform3D(Basis(Vector3(sin(i * 2.1), 0, cos(i * 2.1)), .25) * Basis(Vector3.UP, i), Vector3(cos(i * 2.4) * r, -r * r * .22 + (i % 4) * .012, sin(i * 2.4) * r)))
	var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; mi.material_override = mat; stand.add_child(mi); stand.add_child(shown); stand.add_child(whole)
	shine = CPUParticles3D.new(); shine.mesh = Heap.coin_mesh(10); shine.material_override = mat; shine.emitting = false; shine.one_shot = true; shine.explosiveness = .95; shine.amount = 46; shine.lifetime = 1.3; shine.direction = Vector3.UP; shine.spread = 42; shine.initial_velocity_min = 2.6; shine.initial_velocity_max = 4.6; shine.gravity = Vector3(0, -8, 0); shine.particle_flag_rotate_y = true; shine.angular_velocity_max = 500; stand.add_child(shine)
	big["name"] = _label(book, "", 42, Hud.PAPER, Rect2(28, 462, 480, 56)); big["joke"] = _label(book, "", 23, Color("c9b8ee"), Rect2(38, 516, 460, 34), "body"); big["does"] = _label(book, "", 25, Hud.PAPER, Rect2(38, 560, 460, 36), "body"); big["stat"] = _label(book, "", 30, GOLD, Rect2(38, 594, 460, 46))
	var b := Button.new(); b.focus_mode = Control.FOCUS_NONE; b.position = Vector2(88, 668); b.size = Vector2(360, 92); b.pivot_offset = b.size / 2; book.add_child(b); b.pressed.connect(func(): _buy(chosen)); big["buy"] = b; big["price"] = _label(b, "", 38, Hud.INK, Rect2(0, 0, 360, 86))

## Right page: everything for sale, a row per kind.
func _page() -> void:
	_label(book, "THE SPITE CATALOGUE", 40, Hud.INK, Rect2(552, 24, 620, 56), "title", HORIZONTAL_ALIGNMENT_LEFT); purse = _label(book, "", 36, RUST, Rect2(1130, 24, 316, 56), "title", HORIZONTAL_ALIGNMENT_RIGHT)
	var y := 90.0; var rows: Array = State.GROUPS.keys().filter(func(g): return g == "tools" or not State.keys(g).is_empty()); var step := minf(205, 700.0 / rows.size())
	for g in rows:
		_label(book, State.GROUPS[g], 19, RUST, Rect2(554, y, 300, 26), "title", HORIZONTAL_ALIGNMENT_LEFT); var x := 552.0
		var ks: Array = range(State.TOOLS.size()).map(func(i): return "tool%d" % i) if g == "tools" else State.keys(g)
		var pitch := minf(150, 898.0 / ks.size()); for k in ks: _tile(k, Rect2(x, y + 27, pitch - 8, step - 38)); x += pitch
		y += step
	_label(book, "TAB to close", 20, Color(Hud.INK, .55), Rect2(552, SIZE.y - 40, 894, 26), "body")

func _info(k: String) -> Dictionary: return State.TOOLS[int(k.right(1))] if k.begins_with("tool") and k.length() > 4 else State.TOOLS[mini(game.state.tool + 1, State.TOOLS.size() - 1)] if k == "tool" else State.ITEMS[k]

func _tile(k: String, r: Rect2) -> void:
	var b := Button.new(); b.focus_mode = Control.FOCUS_NONE; b.position = r.position; b.size = r.size; b.pivot_offset = r.size / 2; book.add_child(b); var w := r.size.x; var h := r.size.y
	var v := SubViewport.new(); v.size = Vector2i(220, 170); v.render_target_update_mode = SubViewport.UPDATE_ONCE; b.add_child(v); _room(v, Vector3(0, .5, 2.6), -.19, 27); var m := MeshInstance3D.new(); v.add_child(m); _fit(m, _info(k).mesh, 1.0); m.basis = _pose(_info(k).mesh, .6) * Basis.from_scale(m.scale); m.position = -(m.basis.orthonormalized() * (m.get_meta("mid") as Vector3))
	var t := TextureRect.new(); t.texture = v.get_texture(); t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; t.position = Vector2(6, 6); t.size = Vector2(w - 12, h - 58); t.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.add_child(t)
	var bar := ColorRect.new(); bar.mouse_filter = Control.MOUSE_FILTER_IGNORE; bar.position = Vector2(8, h - 11); bar.size = Vector2(0, 5); bar.color = Color("e08a48"); b.add_child(bar)
	tiles[k] = {"b": b, "pic": t, "bar": bar, "w": w, "name": _label(b, _info(k).name, 15, Hud.INK, Rect2(2, h - 55, w - 4, 20)), "price": _label(b, "", 19, RUST, Rect2(2, h - 36, w - 4, 25)), "count": _label(b, "", 18, RUST, Rect2(w - 64, 6, 56, 24), "title", HORIZONTAL_ALIGNMENT_RIGHT)}
	b.mouse_entered.connect(func(): _choose(k); b.create_tween().tween_property(b, "scale", Vector2.ONE * 1.06, .08)); b.mouse_exited.connect(func(): b.create_tween().tween_property(b, "scale", Vector2.ONE, .1)); b.pressed.connect(func(): _buy(k))

func _fit(m: MeshInstance3D, part: String, size: float) -> void:
	m.mesh = game.world.parts[part]; var a := m.mesh.get_aabb(); var s := size / maxf(a.size.y * 1.15, Vector2(a.size.x, a.size.z).length() * .86); m.scale = Vector3.ONE * s; m.set_meta("mid", a.get_center() * s); m.set_meta("foot", a.position.y * s)

func _pose(part: String, turn: float) -> Basis: return Basis(Vector3.UP, sin(turn) * .7 if part == "paw_r" else turn) * Basis(Vector3.RIGHT, 1.25 if part == "paw_r" else 0.0)

func _choose(k: String) -> void:
	if k != chosen: pop = 1
	chosen = k; refresh()

## The next tool answers to "tool"; the others are only to look at.
func _item(k: String) -> String: return "tool" if k == "tool%d" % (game.state.tool + 1) else k

func anything() -> bool: return game.state.can("tool") or State.ITEMS.keys().any(game.state.can)

func toggle() -> void:
	visible = not visible; game.player.frozen = visible; Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if visible else Input.MOUSE_MODE_CAPTURED
	if visible: chosen = _best(); refresh(); book.scale = Vector2.ONE * .9; book.rotation = -.02; var t := book.create_tween().set_parallel().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); t.tween_property(book, "scale", Vector2.ONE, .28); t.tween_property(book, "rotation", 0.0, .28)

## Opens on the dearest thing you can afford, or on the next tool.
func _best() -> String:
	var s: State = game.state; var out := "tool%d" % mini(s.tool + 1, State.TOOLS.size() - 1)
	if s.can("tool"): return out
	var most := 0
	for k in State.ITEMS: if s.can(k) and s.price(k) > most: most = s.price(k); out = k
	return out

func refresh() -> void:
	var s: State = game.state; purse.text = "%s pts" % State.commas(int(s.petty))
	for k in tiles:
		var c: Dictionary = tiles[k]; var it := _item(k); var tool: bool = k.begins_with("tool"); var owned: bool = tool and int(k.right(1)) <= s.tool; var far: bool = tool and not owned and it != "tool"
		var locked: bool = far or (not owned and not s.open(it)); var p: int = -1 if owned or far else s.price(it); var ok: bool = not locked and p >= 0 and s.petty >= p
		c.pic.modulate = Color(.12, .08, .2, .85) if locked else Color.WHITE; c.name.text = "???" if locked and tool else _info(k).name
		c.price.text = "YOURS" if owned else "LATER" if far else ("WINDOW %d" % (s.gate(it) + 1) if s.window < s.gate(it) else "NO TRUCK") if locked else "SOLD OUT" if p < 0 else State.commas(p)
		c.count.text = "" if tool or s.levels[k] == 0 else ("LV %d" if s.ITEMS[k].has("carry") or k == "mothership" else "x%d") % s.levels[k]
		c.bar.size.x = (c.w - 16) * clampf(s.petty / p, 0, 1) if p > 0 and not locked and not ok else 0.0
		c.price.add_theme_color_override("font_color", Color("fffaf0") if ok else Color(Hud.INK, .5) if locked or p < 0 else RUST); c.name.add_theme_color_override("font_color", Color("fffaf0") if ok else Color(Hud.INK, .5) if locked else Hud.INK); c.count.add_theme_color_override("font_color", Color("fffaf0") if ok else RUST)
		var fill := Color("d9622b") if ok else Color("e4d3aa") if locked or p < 0 else Color("fffaf0")
		for st in ["normal", "hover", "pressed"]: c.b.add_theme_stylebox_override(st, Hud.box(fill, 16, 5 if k == chosen else 3, Hud.INK if k == chosen else Color(Hud.INK, .35) if not ok else Color("8a2f12")))
	_stand()

func _stand() -> void:
	var s: State = game.state
	if not tiles.has(chosen): chosen = "tool%d" % mini(s.tool + 1, State.TOOLS.size() - 1)
	var i := _info(chosen); var it := _item(chosen); var tool := chosen.begins_with("tool"); var owned := tool and int(chosen.right(1)) <= s.tool; var far := tool and not owned and it != "tool"; var gone := not owned and not far and s.price(it) < 0; var locked: bool = far or (not owned and not s.open(it))
	if shown.get_meta("part", "") != i.mesh: shown.set_meta("part", i.mesh); _fit(shown, i.mesh, 1.35); shown.basis = Basis.from_scale(shown.scale)
	shown.material_override = _dark() if locked else null
	_truck(chosen if not tool and i.group == "truck" and chosen != "magnet" and not locked else "", gone)
	if not tool and Crew.KINDS.has(chosen) and not locked: _person(chosen, gone)
	big.name.text = "???" if locked and tool else i.name; big.joke.text = "Something bigger. Something worse." if locked and tool else i.joke; big.does.text = "Carry more pennies" if tool else i.does; if not tool and Crew.KINDS.has(chosen) and s.levels[chosen] > 0: big.does.text = "As good as they get" if gone else "One more joins in" if s.levels[chosen] == 1 else "New: " + Crew.WEAR[chosen][s.levels[chosen] - 2]
	big.stat.text = "" if locked and tool else "Carries %s" % State.commas(int(i.cap * s.perk("pockets"))) if tool else s.stat(chosen)
	var ok := not owned and not far and s.can(it); big.price.text = "YOURS" if owned else "SOLD OUT" if gone else ("PAY WINDOW %d FIRST" % s.gate(it) if s.window < s.gate(it) else "ONE AT A TIME" if far else "BUY THE TRUCK FIRST") if locked else "BUY  %s" % State.commas(s.price(it)) if ok else "%s MORE" % State.commas(ceili(s.price(it) - s.petty))
	big.price.add_theme_font_size_override("font_size", 38 if big.price.text.length() < 13 else 25); big.price.add_theme_color_override("font_color", Hud.INK if ok else Color("c9b8ee")); 
	for st in ["normal", "hover", "pressed"]: big.buy.add_theme_stylebox_override(st, Hud.box((GOLD if st != "hover" else Color("ffe08a")) if ok else Color("40365e"), 24, 6 if ok else 0, Hud.PAPER))

## Your crew, wearing what they get next.
func _person(k: String, gone: bool) -> void:
	whole.visible = true; shown.visible = false; var key := k + str(game.state.levels[k]); if whole.get_meta("key", "") == key: return
	whole.set_meta("key", key); for c in whole.get_children(): whole.remove_child(c); c.queue_free()
	var level: int = game.state.levels[k] + (0 if gone else 1); var m := Crew.model(game.world.parts, k, level); whole.add_child(m); var a: AABB = game.world.parts[k].get_aabb(); whole.set_meta("fit", 1.12 / maxf(a.size.y, a.size.x * .8)); m.position.y = -a.position.y; news.clear(); if level > 2 and m.get_child_count() > 1: news.append(m.get_child(-1))

## Truck things are shown on the truck itself.
func _truck(k: String, gone: bool) -> void:
	var on := k != ""; whole.visible = on; shown.visible = not on; var key := k + str(game.state.levels.values()); if not on or whole.get_meta("key", "") == key: return
	whole.set_meta("key", key); whole.set_meta("fit", .3); for c in whole.get_children(): whole.remove_child(c); c.queue_free()
	var lv: Dictionary = game.state.levels.duplicate(); var parts: Dictionary = game.world.parts; var had := Truck.dress(parts, whole, whole, lv).keys(); for c in whole.get_children(): whole.remove_child(c); c.queue_free()
	if not gone: lv[k] += 1
	var bed := Node3D.new(); whole.add_child(bed); bed.position = Vector3(0, .72, -1.3); news.clear()
	for q in [["dumper_body", whole, Vector3.ZERO], ["dumper_bed", bed, Vector3.ZERO], ["dumper_tyre", whole, Vector3(.84, .42, 1.95)], ["dumper_tyre", whole, Vector3(-.84, .42, 1.95)], ["dumper_tyre", whole, Vector3(.84, .42, -.75)], ["dumper_tyre", whole, Vector3(-.84, .42, -.75)]]:
		var m := MeshInstance3D.new(); m.mesh = parts[q[0]]; m.position = q[2]; q[1].add_child(m); if lv.bulk > 5 and q[0] != "dumper_tyre": m.material_overlay = Truck.gold()
	var got := Truck.dress(parts, whole, bed, lv); for q in got: if not had.has(q): news.append(got[q])

var _black: StandardMaterial3D
func _dark() -> StandardMaterial3D:
	if not _black: _black = StandardMaterial3D.new(); _black.albedo_color = Color("16102a"); _black.roughness = .6; _black.rim_enabled = true; _black.rim = .6
	return _black

func _buy(k: String) -> void:
	var it := _item(k)
	if it.begins_with("tool") and it != "tool" or not game.buy(it): refused.emit(); refresh(); return
	shine.restart(); shine.emitting = true; pop = 1.6; var c: Dictionary = tiles.get(k, tiles.values()[0]); var b: Button = c.b; b.scale = Vector2.ONE * 1.2; b.create_tween().tween_property(b, "scale", Vector2.ONE, .35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	big.buy.scale = Vector2.ONE * 1.12; big.buy.create_tween().tween_property(big.buy, "scale", Vector2.ONE, .3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); _stamp()
	if it == "tool": chosen = "tool%d" % mini(game.state.tool + 1, State.TOOLS.size() - 1)
	refresh()

## A rubber stamp lands on the page.
func _stamp() -> void:
	var l := _label(book, ["APPROVED", "PETTY!", "HOW DARE YOU", "NOTED", "REGRETTABLE"].pick_random(), 58, Color("e0402f"), Rect2(48, 210, 440, 90)); l.pivot_offset = Vector2(220, 45); l.rotation = randf_range(-.28, -.12); l.scale = Vector2.ONE * 2.4; l.modulate.a = 0; l.add_theme_constant_override("outline_size", 14); l.add_theme_color_override("font_outline_color", Color("fff3d6"))
	var t := l.create_tween(); t.set_parallel(); t.tween_property(l, "scale", Vector2.ONE, .14).set_ease(Tween.EASE_IN); t.tween_property(l, "modulate:a", 1.0, .1); t.chain().tween_interval(.55); t.chain().tween_property(l, "modulate:a", 0.0, .3); t.chain().tween_callback(l.queue_free)

var _seen := -1.0
func _process(dt: float) -> void:
	if not visible: return
	spin += dt * .9; pop = maxf(0, pop - dt * 4); var part: String = shown.get_meta("part", ""); var k := 1 + sin(pop * PI) * .16
	if shown.mesh: var s := shown.scale.x; shown.basis = _pose(part, spin) * Basis.from_scale(Vector3.ONE * s); shown.position = -(shown.basis.orthonormalized() * (shown.get_meta("mid") as Vector3)); shown.position.y = (.52 if part == "paw_r" else -float(shown.get_meta("foot")) + .05) + sin(spin * 1.7) * .02; stand.scale = Vector3.ONE * k
	if whole.visible: whole.basis = Basis(Vector3.UP, spin) * Basis.from_scale(Vector3.ONE * float(whole.get_meta("fit", .3))); whole.position = whole.basis * Vector3(0, 0, -.2 if whole.get_meta("fit", .3) == .3 else 0.0) + Vector3(0, .04, 0); for n in news: n.scale = Vector3.ONE * (1 + (.05 if whole.get_meta("fit", .3) == .3 else .02) * sin(spin * 7))
	if absf(game.state.petty - _seen) >= 1: _seen = game.state.petty; refresh()

func _input(e: InputEvent) -> void:
	if not (e is InputEventKey and e.pressed and not e.echo) or game.menu.visible: return
	if e.physical_keycode == KEY_TAB or (visible and e.physical_keycode == KEY_ESCAPE): toggle(); get_viewport().set_input_as_handled()
