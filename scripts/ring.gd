class_name Ring extends Control
## How full you are, round the dot in the middle.

var level := 0.0
var kick := 0.0

func _draw() -> void:
	if level <= .001: return
	var c := size / 2; var r := 25 + kick * 6; var col := Color("e08a48").lerp(Color("ffcf4a"), level); draw_arc(c, r, 0, TAU, 40, Color(Hud.INK, .55), 9, true); draw_arc(c, r, -PI / 2, -PI / 2 + TAU * minf(1, level), 40, col if level < 1 else Color("6fd28a"), 5, true)
