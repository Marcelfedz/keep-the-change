class_name Menu extends CanvasLayer
## Title screen, pause, settings, the parking ticket that starts it all and the receipt at the end of a window.

const CFG := "user://settings.cfg"
var game: Node3D
var pages := {}
var dim := ColorRect.new()
var playing := false
var sure := false
var set_values := {"music": .8, "effects": .9, "mouse": .5}
var resume: Button
var fresh: Button
var receipt_text: Label
var receipt_title: Label
var receipt_note: Label
var end_text: Label
var view := Camera3D.new()
var credits := Credits.new()
var credits_button: Button

func _ready() -> void:
	layer = 5; dim.color = Color(.1, .09, .16, .5); dim.set_anchors_preset(Control.PRESET_FULL_RECT); add_child(dim)
	view.fov = 60; view.position = Vector3(-7.2, 3.6, 2.4); view.rotation_degrees = Vector3(-13, -146, 0); add_child(view)
	var c := ConfigFile.new()
	if c.load(CFG) == OK: for k in set_values: set_values[k] = c.get_value("s", k, set_values[k])
	var t := page("title"); words(t, "KEEP THE", 92, Rect2(-600, -330, 1200, 100)); words(t, "CHANGE", 170, Rect2(-600, -255, 1200, 180), Color("ffcf4a"))
	words(t, "$10,000 fine. One million pennies. One tortoise.", 28, Rect2(-600, -66, 1200, 40), Hud.PAPER, "body")
	resume = button(t, "PLAY", Rect2(-170, -10, 340, 78), _resume); fresh = button(t, "NEW GAME", Rect2(-170, 228, 340, 62), _fresh)
	button(t, "SETTINGS", Rect2(-170, 80, 340, 62), show_page.bind("settings")); button(t, "QUIT", Rect2(-170, 154, 340, 62), _quit)
	var s := page("settings"); words(s, "SETTINGS", 80, Rect2(-600, -300, 1200, 100)); var y := -160
	for k in set_values: slider(s, k, y); y += 90
	button(s, "BACK", Rect2(-170, 160, 340, 70), show_page.bind("title"))
	var k2 := paper("ticket", Vector2(620, 600)); ink(k2, "PARKING FINE", 54, 20); ink(k2, "City Department of Fines", 24, 92, "body"); ink(k2, "OFFENCE", 24, 160); ink(k2, "Parked a bit too well.", 28, 190, "body"); ink(k2, "AMOUNT DUE", 24, 260); ink(k2, "$10,000.00", 80, 290, "title", Color("c8453a")); ink(k2, "Payable at Window 1.\nAll legal currency accepted.", 26, 400, "body")
	button(pages.ticket, "ALL OF IT?", Rect2(-170, 200, 340, 74), _start)
	var r := paper("receipt", Vector2(560, 620)); receipt_title = ink(r, "WINDOW 1", 54, 20); ink(r, "PAID", 90, 78, "title", Color("3f9a6a")); receipt_text = ink(r, "", 26, 210, "body"); receipt_note = ink(r, "", 24, 424, "body", Color("8a5a30"))
	button(pages.receipt, "NEXT WINDOW", Rect2(-170, 210, 340, 74), _start)
	var e := paper("ending", Vector2(680, 720)); ink(e, "THE ORIGINAL FINE", 44, 22); ink(e, "It was at the bottom of the heap all along.", 23, 84, "body", Color("8a5a30")); ink(e, "OFFENCE", 22, 134); ink(e, "Parked in Gerald's spot.", 28, 160, "body"); ink(e, "SIGNED", 22, 212); ink(e, "Gerald", 58, 230, "title", Color("3f9a6a")); end_text = ink(e, "", 25, 330, "body")
	ink(e, "NEW FINE", 22, 482); ink(e, "$10,000.00", 60, 502, "title", Color("c8453a")); ink(e, "One (1) dump truck. Indoors.", 25, 584, "body")
	button(pages.ending, "PAY IT AGAIN", Rect2(-330, 282, 210, 58), func(): sure = true; _fresh()); button(pages.ending, "STAY HERE", Rect2(120, 282, 210, 58), _start); button(pages.ending, "CREDITS", Rect2(-105, 276, 210, 70), show_page.bind("credits"))
	credits.game = game; page("credits").add_child(credits); credits.finished.connect(func(): show_page("ending" if playing else "title"))
	credits_button = button(t, "CREDITS", Rect2(-170, 302, 340, 52), show_page.bind("credits"))

func page(n: String) -> Control:
	var c := Control.new(); c.set_anchors_preset(Control.PRESET_FULL_RECT); c.mouse_filter = Control.MOUSE_FILTER_IGNORE; c.visible = false; add_child(c); pages[n] = c; return c

func put(c: Control, to: Control, r: Rect2) -> void:
	to.add_child(c); c.set_anchors_preset(Control.PRESET_CENTER); c.offset_left = r.position.x; c.offset_top = r.position.y; c.offset_right = r.end.x; c.offset_bottom = r.end.y

func words(to: Control, t: String, size: int, r: Rect2, c := Hud.PAPER, font := "title") -> Label:
	var l := Label.new(); game.hud.text(l, size, font, c); l.text = t; put(l, to, r); return l

func paper(n: String, size: Vector2) -> Panel:
	var p := Panel.new(); var s := Hud.box(Color("fffaf0"), 6, 4); s.shadow_color = Color(0, 0, 0, .4); s.shadow_size = 24; p.add_theme_stylebox_override("panel", s); put(p, page(n), Rect2(-size / 2, size)); p.pivot_offset = size / 2; p.rotation = -.02; return p

func ink(p: Panel, t: String, size: int, y: int, font := "title", c := Hud.INK) -> Label:
	var l := Label.new(); game.hud.text(l, size, font, c); l.add_theme_constant_override("outline_size", 0); l.text = t; p.add_child(l); l.position = Vector2(0, y); l.size.x = p.offset_right - p.offset_left; return l

func button(to: Control, t: String, r: Rect2, f: Callable) -> Button:
	var b := Button.new(); b.text = t; b.focus_mode = Control.FOCUS_NONE; b.add_theme_font_override("font", load("res://ui/title.woff2")); b.add_theme_font_size_override("font_size", int(r.size.y * .44))
	for q in ["font_color", "font_hover_color", "font_pressed_color"]: b.add_theme_color_override(q, Hud.INK)
	b.add_theme_stylebox_override("normal", Hud.box(Hud.PAPER, 18, 5)); b.add_theme_stylebox_override("hover", Hud.box(Color("ffcf4a"), 18, 5)); b.add_theme_stylebox_override("pressed", Hud.box(Color("e08a48"), 18, 5)); put(b, to, r); b.pressed.connect(f); return b

func slider(to: Control, k: String, y: int) -> void:
	words(to, {"music": "Music", "effects": "Sounds", "mouse": "Mouse speed"}[k], 30, Rect2(-420, y, 380, 44)); var s := HSlider.new(); s.min_value = 0; s.max_value = 1; s.step = .05; s.value = set_values[k]; s.focus_mode = Control.FOCUS_NONE
	s.add_theme_stylebox_override("slider", Hud.box(Hud.INK, 8, 8)); s.add_theme_stylebox_override("grabber_area", Hud.box(Color("e08a48"), 8, 8, Color("e08a48"))); s.add_theme_stylebox_override("grabber_area_highlight", Hud.box(Color("ffcf4a"), 8, 8, Color("ffcf4a"))); put(s, to, Rect2(0, y, 380, 44))
	s.value_changed.connect(func(v: float): set_values[k] = v; apply())

func apply() -> void:
	for q in [["Music", "music"], ["Effects", "effects"]]: AudioServer.set_bus_volume_linear(AudioServer.get_bus_index(q[0]), set_values[q[1]] ** 2 * 1.4)
	game.player.sensitivity = .0008 + .0032 * set_values.mouse
	if not game.dev.active: var c := ConfigFile.new(); for k in set_values: c.set_value("s", k, set_values[k]); c.save(CFG)

func show_page(n: String) -> void:
	sure = false; visible = n != ""; for k in pages: pages[k].visible = k == n
	credits_button.visible = game.state.window > 3; credits.visible = false
	if n == "credits": credits.start()
	game.hud.visible = n == ""; game.player.frozen = visible; get_tree().paused = visible and n not in ["receipt", "ending", "credits"]
	if game.shop.visible and visible: game.shop.visible = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if visible else Input.MOUSE_MODE_CAPTURED
	var any: bool = game.state.paid > 0 or game.state.carried > 0; resume.text = "RESUME" if playing else ("CONTINUE" if any else "PLAY"); fresh.text = "NEW GAME"; fresh.visible = any or playing
	if visible and not playing: view.make_current()
	else: game.player.cam.make_current()
	game.hands.visible = not visible or playing
	dim.color.a = .5 if n != "receipt" else .25

func _resume() -> void:
	if playing or game.state.paid > 0 or game.state.carried > 0: _start()
	else: show_page("ticket")

func _fresh() -> void:
	if not sure: sure = true; fresh.text = "SURE? ALL OF IT?"; return
	game.saver.wipe(); playing = false; Engine.time_scale = 1; get_tree().paused = false; get_tree().reload_current_scene()

func _start() -> void:
	var first := not playing; playing = true; show_page("")
	if first: game.gerald.speak(Lines.pick("hello") if game.state.paid == 0 else Lines.say("back", game.state.facing), true)

func receipt() -> void:
	var s: State = game.state
	var sale: Array = State.TOOLS.filter(func(t): return t.get("win", 0) == s.window).map(func(t): return t.name) + State.ITEMS.values().filter(func(t): return t.get("win", 0) == s.window).map(func(t): return t.name)
	receipt_title.text = "WINDOW %d" % s.window; receipt_note.text = "The rest is payable at Window %d,\n%s. On your left.\n" % [s.window + 1, World.DEPT[mini(s.window, 3)].capitalize()] + "Now on sale: " + " · ".join(sale) if sale.size() else "One window left."
	receipt_text.text = "Time wasted: %d min %02d s\nPennies: %s\nMeltdowns: %d\nCoins to the face: %s\nBell rings: %s" % [int(s.seconds / 60), int(s.seconds) % 60, State.commas(s.paid), s.melts, State.commas(s.bonks), State.commas(s.rings)]; show_page("receipt")

func ending() -> void:
	var s: State = game.state; end_text.text = "One million pennies in %d min %02d s\n%s meltdowns · %s pennies to the face\n%s bell rings · %d on the payroll" % [int(s.seconds / 60), int(s.seconds) % 60, State.commas(s.melts), State.commas(s.bonks), State.commas(s.rings), game.crew.staff.size()]; show_page("ending")

func _quit() -> void: game.saver.save(); get_tree().quit()

func _unhandled_input(e: InputEvent) -> void:
	if not e.is_action_pressed("ui_cancel"): return
	if visible and pages.credits.visible: credits.stop()
	elif visible and pages.settings.visible: show_page("title")
	elif visible and playing: _start()
	elif not visible: game.saver.save(); show_page("title")
	get_viewport().set_input_as_handled()
