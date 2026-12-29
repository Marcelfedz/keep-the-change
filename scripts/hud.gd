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
	load_bar.show_percentage = false; load_bar.add_theme_stylebox_override("background", box(Color(INK, .75), 14, 4)); load_bar.add_theme_stylebox_override("fill", box(Color("e08a48"), 12, 4, Color(0, 0, 0, 0)))
	place(load_bar, Control.PRESET_CENTER_BOTTOM, Rect2(-150, -64, 300, 36)); place(text(load_text, 26), Control.PRESET_CENTER_BOTTOM, Rect2(-150, -66, 300, 38))
	place(text(hint, 26, "body"), Control.PRESET_CENTER, Rect2(-400, 44, 800, 40))
	dot.add_theme_stylebox_override("panel", box(PAPER, 6, 2)); dot.mouse_filter = Control.MOUSE_FILTER_IGNORE; place(dot, Control.PRESET_CENTER, Rect2(-5, -5, 10, 10))

func _process(dt: float) -> void:
	var s: State = game.state
	shown = lerpf(shown, s.fine(), 1 - exp(-dt * 14))
	if absf(shown - s.fine()) < 1: shown = s.fine()
	fine.text = State.dollars(int(round(shown))); kick = maxf(0, kick - dt * 5); fine.scale = Vector2.ONE * (1 + kick * .12)
	load_bar.max_value = s.cap(); load_bar.value = s.carried; load_text.text = "%s / %s" % [State.commas(s.carried), State.commas(s.cap())]
	hint.text = game.hands.hint()
