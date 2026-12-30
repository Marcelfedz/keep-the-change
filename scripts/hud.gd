class_name Hud extends CanvasLayer
## Fine on top, load at the bottom, a dot in the middle.

var game: Node3D
var fine := Label.new()
var load_text := Label.new()
var load_bar := ProgressBar.new()
var hint := Label.new()
var dot := Panel.new()
var shown := 1_000_000.0
var kick := 0.0
var points := Label.new()
var points_shown := 0.0
var mood := Label.new()
var mult := Label.new()
var meter := ProgressBar.new()
var fill: StyleBoxFlat
var bubble := PanelContainer.new()
var speech := Label.new()
var said := 9.0
var tab := Label.new()
var goal := Label.new()
var goal_left := Label.new()
var goal_bar := ProgressBar.new()
var goal_fill: StyleBoxFlat
var goal_shown := 0.0
var told := {}
var frenzy := Label.new()
var cargo := ProgressBar.new()
var cargo_text := Label.new()
var rate := Label.new()
var way := Label.new()
var extra := ProgressBar.new()
var extra_text := Label.new()
var extra_fill: StyleBoxFlat
var white := ColorRect.new()
var ring := Ring.new()
var gain := 0.0
var gain_t := 0.0
const INK := Color("2c2a3a")
const PAPER := Color("fff3d6")

func text(l: Label, size: int, font := "title", c := PAPER) -> Label:
	l.add_theme_font_override("font", load("res://ui/%s.woff2" % font)); l.add_theme_font_size_override("font_size", size); l.add_theme_color_override("font_color", c)
	l.add_theme_color_override("font_outline_color", INK); l.add_theme_constant_override("outline_size", int(size * .28)); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; l.mouse_filter = Control.MOUSE_FILTER_IGNORE; return l

static func box(c: Color, r := 12, border := 0, bc := INK) -> StyleBoxFlat:
	var s := StyleBoxFlat.new(); s.bg_color = c; s.set_corner_radius_all(r); s.set_border_width_all(border); s.border_color = bc; return s

func place(c: Control, preset: int, r: Rect2) -> void:
	add_child(c); c.set_anchors_preset(preset); c.offset_left = r.position.x; c.offset_top = r.position.y; c.offset_right = r.end.x; c.offset_bottom = r.end.y

func _ready() -> void:
	var plate := Panel.new(); plate.add_theme_stylebox_override("panel", box(Color(INK, .82), 22, 5, PAPER)); plate.mouse_filter = Control.MOUSE_FILTER_IGNORE; place(plate, Control.PRESET_CENTER_TOP, Rect2(-225, 14, 450, 88))
	place(text(fine, 64), Control.PRESET_CENTER_TOP, Rect2(-400, 18, 800, 80)); fine.pivot_offset = Vector2(400, 40)
	goal_fill = box(Color("45b36b"), 14, 5, Color(0, 0, 0, 0)); goal_bar.show_percentage = false; goal_bar.max_value = 1; goal_bar.step = 0; goal_bar.add_theme_stylebox_override("background", box(Color(INK, .88), 18, 5, PAPER)); goal_bar.add_theme_stylebox_override("fill", goal_fill); place(goal_bar, Control.PRESET_CENTER_TOP, Rect2(-330, 108, 660, 52)); goal_bar.pivot_offset = Vector2(330, 26)
	place(text(goal, 27), Control.PRESET_CENTER_TOP, Rect2(-308, 114, 330, 40)); goal.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT; place(text(goal_left, 27, "title", Color("ffcf4a")), Control.PRESET_CENTER_TOP, Rect2(-90, 114, 398, 40)); goal_left.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var a := Panel.new(); a.add_theme_stylebox_override("panel", box(Color(INK, .82), 18, 4)); a.mouse_filter = Control.MOUSE_FILTER_IGNORE; place(a, Control.PRESET_TOP_LEFT, Rect2(24, 18, 270, 86))
	place(text(points, 40, "title", Color("ffcf4a")), Control.PRESET_TOP_LEFT, Rect2(24, 18, 270, 54)); var pl := text(Label.new(), 18, "body"); pl.text = "PETTY POINTS"; place(pl, Control.PRESET_TOP_LEFT, Rect2(24, 68, 270, 28))
	var b := Panel.new(); b.add_theme_stylebox_override("panel", box(Color(INK, .82), 18, 4)); b.mouse_filter = Control.MOUSE_FILTER_IGNORE; place(b, Control.PRESET_TOP_RIGHT, Rect2(-354, 18, 330, 86))
	place(text(mood, 17), Control.PRESET_TOP_RIGHT, Rect2(-340, 22, 220, 34)); place(text(mult, 34, "title", Color("ffcf4a")), Control.PRESET_TOP_RIGHT, Rect2(-124, 18, 96, 48))
	place(text(tab, 24, "title", Color("ffcf4a")), Control.PRESET_TOP_LEFT, Rect2(24, 110, 270, 40))
	place(text(frenzy, 44, "title", Color("ffcf4a")), Control.PRESET_CENTER_TOP, Rect2(-300, 236, 600, 60)); frenzy.pivot_offset = Vector2(300, 30)
	white.color = Color(.85, .97, 1, 0); white.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(white); white.set_anchors_preset(Control.PRESET_FULL_RECT)
	extra_fill = box(Color("3a9fd0"), 9, 3, Color(0, 0, 0, 0)); extra.show_percentage = false; extra.max_value = 1; extra.step = 0; extra.add_theme_stylebox_override("background", box(Color(INK, .82), 12, 3)); extra.add_theme_stylebox_override("fill", extra_fill); place(extra, Control.PRESET_CENTER_TOP, Rect2(-150, 198, 300, 30)); extra.pivot_offset = Vector2(150, 15); place(text(extra_text, 16), Control.PRESET_CENTER_TOP, Rect2(-150, 200, 300, 26))
	cargo.show_percentage = false; cargo.add_theme_stylebox_override("background", box(Color(INK, .82), 14, 4)); cargo.add_theme_stylebox_override("fill", box(Color("c8453a"), 12, 4, Color(0, 0, 0, 0))); place(cargo, Control.PRESET_TOP_RIGHT, Rect2(-354, 114, 330, 40)); place(text(cargo_text, 19), Control.PRESET_TOP_RIGHT, Rect2(-354, 114, 330, 40))
	place(text(rate, 20, "body"), Control.PRESET_CENTER_TOP, Rect2(-300, 166, 600, 28))
	fill = box(PAPER, 9); meter.show_percentage = false; meter.add_theme_stylebox_override("background", box(Color(0, 0, 0, .45), 9)); meter.add_theme_stylebox_override("fill", fill); place(meter, Control.PRESET_TOP_RIGHT, Rect2(-338, 66, 298, 22))
	var sb := box(PAPER, 18, 4); sb.set_content_margin_all(16); bubble.add_theme_stylebox_override("panel", sb); bubble.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(bubble)
	speech.add_theme_font_override("font", load("res://ui/body.woff2")); speech.add_theme_font_size_override("font_size", 28); speech.add_theme_color_override("font_color", INK); speech.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; speech.custom_minimum_size.x = 380; speech.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; bubble.add_child(speech)
	load_bar.show_percentage = false; load_bar.add_theme_stylebox_override("background", box(Color(INK, .75), 14, 4)); load_bar.add_theme_stylebox_override("fill", box(Color("e08a48"), 12, 4, Color(0, 0, 0, 0)))
	place(load_bar, Control.PRESET_CENTER_BOTTOM, Rect2(-150, -64, 300, 36)); place(text(load_text, 26), Control.PRESET_CENTER_BOTTOM, Rect2(-150, -66, 300, 38))
	place(text(hint, 26, "body"), Control.PRESET_CENTER, Rect2(-400, 44, 800, 40))
	place(text(way, 40, "title", Color("ffcf4a")), Control.PRESET_TOP_LEFT, Rect2(0, 0, 420, 60)); way.pivot_offset = Vector2(210, 30)
	ring.mouse_filter = Control.MOUSE_FILTER_IGNORE; place(ring, Control.PRESET_CENTER, Rect2(-40, -40, 80, 80))
	dot.add_theme_stylebox_override("panel", box(PAPER, 6, 2)); dot.mouse_filter = Control.MOUSE_FILTER_IGNORE; place(dot, Control.PRESET_CENTER, Rect2(-5, -5, 10, 10))

## Words that jump out of the screen and fade.
func pop(words: String, size: int, c: Color, at := Vector2(800, 380), stay := .9) -> void:
	var l := text(Label.new(), size, "title", c); l.text = words; add_child(l); l.reset_size(); l.pivot_offset = l.size / 2; l.position = at - l.size / 2; l.rotation = randf_range(-.06, .06); l.scale = Vector2.ONE * .3
	var tw := l.create_tween(); tw.tween_property(l, "scale", Vector2.ONE, .22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); tw.tween_interval(stay); tw.set_parallel(); tw.tween_property(l, "position:y", l.position.y - 60, .35); tw.tween_property(l, "modulate:a", 0.0, .35); tw.chain().tween_callback(l.queue_free)

## +n, floating up from the ring, a few times a second at most.
func _gains(dt: float) -> void:
	gain_t -= dt; ring.kick = maxf(0, ring.kick - dt * 6); ring.level = game.hands.level; ring.visible = game.state.carried > 0; ring.queue_redraw()
	if gain < 1 or gain_t > 0: return
	var l := text(Label.new(), 26, "title", Color("ffcf4a")); l.text = "+%s" % State.commas(int(round(gain))); add_child(l); l.reset_size(); var v := get_viewport().get_visible_rect().size; l.position = v / 2 + Vector2(randf_range(34, 60), randf_range(-30, 0)); gain = 0; gain_t = .16
	var tw := l.create_tween().set_parallel(); tw.tween_property(l, "position:y", l.position.y - 56, .55).set_ease(Tween.EASE_OUT); tw.tween_property(l, "modulate:a", 0.0, .55).set_ease(Tween.EASE_IN); tw.chain().tween_callback(l.queue_free)

## The whole screen, for a blink.
func flash() -> void: white.color.a = .7; create_tween().tween_property(white, "color:a", 0.0, .5).set_ease(Tween.EASE_OUT)

func say(words: String) -> void:
	speech.text = words; said = 0; speech.visible_characters = 0; bubble.reset_size()

func _speech(dt: float) -> void:
	said += dt; speech.visible_characters = int(said * 45); var cam: Camera3D = game.player.cam; var at: Vector3 = game.gerald.global_position + Vector3(.62, 2.75, 0)
	bubble.visible = said < 1.6 + speech.text.length() * .045 and not cam.is_position_behind(at)
	if bubble.visible: var v := get_viewport().get_visible_rect().size; bubble.position = (cam.unproject_position(at) - Vector2(0, bubble.size.y * .8)).clamp(Vector2(20, 240), v - bubble.size - Vector2(20, 120))

## Points at the next window, from wherever you are looking.
func _way() -> void:
	way.visible = game.arrived >= 0
	if not way.visible: return
	var cam: Camera3D = game.player.cam; var at := cam.to_local(Vector3(0, 3.2, -3)); var v := get_viewport().get_visible_rect().size; var ahead := at.z < -.5 and absf(at.x / at.z) < 1.1
	var x := cam.unproject_position(Vector3(0, 3.2, -3)).x if ahead else (v.x - 250.0 if at.x > 0 else 250.0)
	way.text = "WINDOW %d" % (game.state.facing + 1) if ahead else "WINDOW %d  >>" % (game.state.facing + 1) if at.x > 0 else "<<  WINDOW %d" % (game.state.facing + 1); way.position = Vector2(clampf(x, 250, v.x - 250) - 210, 250 + 10 * sin(Time.get_ticks_msec() * .008))

## How much of this window is paid, large enough to be read while you throw.
func _goal(dt: float, s: State) -> void:
	var moving: bool = game.arrived >= 0 and game.world.shut; var k: float = 1.0 if s.window > 3 or s.window > s.facing else s.here() / float(s.need()); goal_shown = k if k < goal_shown - .2 else lerpf(goal_shown, k, 1 - exp(-dt * 8)); goal_bar.value = goal_shown
	goal.text = "PAID IN FULL" if s.window > 3 else "GO TO WINDOW %d" % (s.facing + 1) if moving else "WINDOW %d" % (s.facing + 1); goal_left.text = "" if s.window > 3 or moving else "PAID!" if s.window > s.facing else "%s TO GO" % State.commas(State.GOALS[s.facing] - s.paid)
	goal_fill.bg_color = Color("45b36b").lerp(Color("ffb52e"), smoothstep(.8, 1, k)); goal_bar.scale = Vector2.ONE * (1 + kick * .025); var key := s.facing * 2 + (1 if k >= .9 else 0)
	if k >= .5 and k < 1 and not told.has(key):
		told[key] = true; if said_first: pop("NEARLY THERE!" if k >= .9 else "HALFWAY THROUGH WINDOW %d" % (s.facing + 1), 62, Color("6fd28a"), Vector2(800, 330), 1.1)
	said_first = true
var said_first := false  ## not when a saved game starts past the middle

func _process(dt: float) -> void:
	_way(); _gains(dt)
	var s: State = game.state; var g: Gerald = game.gerald
	_speech(dt); points_shown = lerpf(points_shown, s.petty, 1 - exp(-dt * 12)); points.text = State.commas(int(round(points_shown)))
	var ready_now: bool = game.shop.anything(); tab.visible = not game.shop.visible and (ready_now or s.petty > 0); tab.text = "[TAB] Buy something!" if ready_now else "[TAB] Upgrades"; tab.modulate.a = .8 + .2 * sin(Time.get_ticks_msec() * .008) if ready_now else .55
	var tr: Truck = game.truck; cargo.visible = tr.owned(); cargo_text.visible = cargo.visible; cargo.max_value = tr.cap(); cargo.value = s.in_truck
	if cargo.visible: cargo_text.text = "CHANGING WINDOWS..." if tr.state == Truck.MOVE else "COMING THROUGH!" if tr.state == Truck.CRASH else "DELIVERING..." if tr.state != Truck.LOAD else "[E] SEND THE TRUCK!" if s.in_truck >= tr.cap() else "TRUCK %s / %s" % [State.commas(s.in_truck), State.commas(tr.cap())]; cargo.modulate = Color.WHITE.lerp(Color(1.5, 1.3, .8), .5 + .5 * sin(Time.get_ticks_msec() * .01)) if s.in_truck >= tr.cap() else Color.WHITE
	rate.text = "Crew: %s a second" % State.num(game.crew.rate) if game.crew.staff.size() else ""
	_goal(dt, s)
	var ov: Overtime = game.overtime; extra.value = ov.left / Overtime.LAST if ov.on() else ov.part(); extra_text.text = "CREW x2!  %d" % ceili(ov.left) if ov.on() else "OVERTIME IN %s" % State.commas(maxi(0, ov.goal - s.paid)); extra_fill.bg_color = Color("6fe0ff") if ov.on() else Color("3a9fd0"); extra.scale = Vector2.ONE * (1 + .04 * sin(Time.get_ticks_msec() * .02) if ov.on() else 1.0); extra.visible = s.window < 4; extra_text.visible = extra.visible
	var fr: float = game.lucky.frenzy; frenzy.text = "FRENZY x3   %d" % ceili(fr) if fr > 0 else ""; frenzy.scale = Vector2.ONE * (1 + .05 * sin(Time.get_ticks_msec() * .02))
	meter.value = g.anger; mood.text = "%s: %s" % [g.rig.name.trim_prefix("THE "), g.mood()]; mult.text = "" if g.away > 0 else "x%.1f" % g.mult(); fill.bg_color = Color("6fb27a").lerp(Color("f0b03c"), minf(1, g.anger / 50)).lerp(Color("e0402f"), maxf(0, g.anger / 50 - 1))
	shown = lerpf(shown, s.fine(), 1 - exp(-dt * 14))
	if absf(shown - s.fine()) < 1: shown = s.fine()
	fine.text = State.dollars(int(round(shown))); kick = maxf(0, kick - dt * 5); fine.scale = Vector2.ONE * (1 + kick * .12)
	load_bar.max_value = s.cap(); load_bar.value = s.carried; load_text.text = "%s / %s" % [State.commas(s.carried), State.commas(s.cap())]
	hint.text = game.hands.hint()
