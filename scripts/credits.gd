class_name Credits extends Control
## What became of everybody, never the same twice, and who made this. Names roll on the left while whoever they talk about turns on a pile of money on the right. Click or space goes faster; ESC leaves.

signal finished
const SPEED := 74.0
## A person, what they are called, and the ways it may have ended for them.
const AFTER := {
	"g": ["GERALD", ["Retired to a beach. Counts waves. Is on nine.", "Opened a car park. One space. It is always full.", "Won Employee of the Year. There was a prize. It was a bucket of pennies.", "Married a parking meter. She is very punctual.", "Still finds pennies in his shell. He has stopped looking.", "Wrote a book called 'One.' The sequel, 'Two.', is late."]],
	"b": ["BRENDA", ["Went back to dancing. Lost a shoe. Filed a complaint. Approved it.", "Hosts a talk show with her head in the sand. Ratings are fine, she thinks.", "Ran a marathon by accident while looking for her keys.", "Knitted a scarf for a giraffe. They are engaged.", "Her cardigan is in a museum. She is still in it."]],
	"k": ["KEVIN", ["Returned to the sea. The sea asked for receipts.", "Plays the drums in eight bands. At the same time.", "Finally balanced the books. Then somebody sneezed.", "Hugged a whale. Took a whole afternoon. No regrets.", "Now stamps passports for fish. Fish do not have passports."]],
	"d": ["THE DIRECTOR", ["Promoted himself to Emperor. Nobody read the memo.", "Got his wheel. Has not been seen outside it. Is nearly in Portugal.", "Bought a bigger chair. Cannot get down. Rules from there.", "Ran for mayor against himself. Demanded a recount.", "Keeps one penny in his cheek. For emergencies."]],
	"pigeon": ["THE PIGEONS", ["Founded a union, an airline and a bakery. The bakery was the plan all along.", "Were awarded a statue. Sat on it.", "Took the hard hats home. Nobody has dared to ask."]],
	"grandma": ["THE GRANDMAS", ["Put it all on red. It was red.", "Are banned from four casinos and one petting zoo.", "Crossed the Atlantic on a mobility scooter. For the soup."]],
	"intern": ["THE INTERNS", ["Were finally paid. In exposure. It was sunny.", "Now run the Department. It took them eleven minutes.", "Added this to their CV under 'heavy lifting'."]],
	"robot": ["PENNY-9000", ["Read the terms and conditions of everything. Is suing the Moon.", "Learnt to blink. Regrets it. Regret was version 9001.", "Became a vending machine. Never gives the right change. On purpose."]],
	"alien": ["THE ALIENS", ["Reported back: 'No intelligent life. Excellent queues.'", "Are still waiting for their number. It is 48. We are on 3.", "Took one penny home. It is now their king."]],
	"mothership": ["THE MOTHER SHIP", ["Was clamped outside. Fine: ten thousand dollars.", "Phoned to say she got home safe. Asked if we were eating well.", "Could not find a parking space. Took the roof as a souvenir."]],
	"dumper": ["THE TRUCK", ["Passed its inspection. The inspector is still inside.", "Was adopted by the nephew. He is ten now. He has a licence. He drew it."]],
	"paw_r": ["YOU", ["Walked home. The car was towed while you were paying.", "Found a coupon: ten thousand dollars off. It expired today.", "Slept for three days. Dreamt of clinking. Smiled.", "Were offered a job at Window 5. There is no Window 5. You start on Monday."]],
}
const JOBS := [["DIRECTED BY", "A grudge"], ["ONE MILLION PENNIES", "Played by themselves"], ["MR GERALD'S STUNT DOUBLE", "A rock"], ["MS BRENDA'S NECK", "Appears courtesy of Ms Brenda"], ["COPPER WRANGLER", "Whoever is holding the magnet"], ["ROOF", "Killed in action"], ["CATERING", "One boiled sweet"], ["LEGAL ADVICE", "Please stop"], ["CHOREOGRAPHY OF THE PIGEONS", "The pigeons"], ["MATHS", "Kevin (arms three to six)"], ["PARKING", "Not validated"], ["HISTORICAL ADVISOR", "A receipt from 1987"], ["BEST BOY", "The nephew"], ["WORST BOY", "Also the nephew"]]
const REAL := [["A GAME BY", "Marcelfedz"], ["MADE WITH", "Claude"], ["ENGINE", "Godot"], ["LETTERS", "Bowlby One and Karla, under the Open Font License"]]
const ENDS := ["One penny was never found.\nIt is behind you.", "No tortoises were hurt.\nOne was mildly inconvenienced.", "If you laughed, please queue at Window 3.\nIf you did not, Window 5.", "The original fine was for the wrong car.", "Any resemblance to a real Department of Fines\nis their fault.", "Somewhere, a clerk just heard a coin drop.\nHe is not turning round.", "Total interest earned: none.\nTotal interest shown: also none."]
var game: Node3D
var roll := VBoxContainer.new()
var stand := Node3D.new()
var frame := SubViewportContainer.new()
var cast: Array[Dictionary] = []
var on := ""
var y := 0.0
var fast := false
var rain := CPUParticles3D.new()
var still := 0.0

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); mouse_filter = Control.MOUSE_FILTER_STOP
	var bg := ColorRect.new(); bg.color = Color("1c1830"); bg.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(bg); bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	frame.stretch = true; frame.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(frame); frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); frame.anchor_left = .48; frame.offset_left = 0
	var v := SubViewport.new(); v.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE; frame.add_child(v); game.shop._room(v, Vector3(0, 1.25, 4.6), -.16, 34); v.add_child(stand)
	var mat := ShaderMaterial.new(); mat.shader = load("res://shaders/coin.gdshader"); var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = Heap.coin_mesh(12); mm.instance_count = 420
	for i in 420: var r := 1.3 * sqrt((i + .5) / 420); mm.set_instance_transform(i, Transform3D(Basis(Vector3(sin(i * 2.1), 0, cos(i * 2.1)), .25) * Basis(Vector3.UP, i), Vector3(cos(i * 2.4) * r, -r * r * .2 + (i % 4) * .012, sin(i * 2.4) * r)))
	var heap := MultiMeshInstance3D.new(); heap.multimesh = mm; heap.material_override = mat; v.add_child(heap)
	rain.mesh = Heap.coin_mesh(10); rain.material_override = mat; rain.amount = 60; rain.lifetime = 3.2; rain.preprocess = 3; rain.position = Vector3(0, 4, -.4); rain.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX; rain.emission_box_extents = Vector3(2.6, .3, 1.2); rain.direction = Vector3.DOWN; rain.initial_velocity_min = .4; rain.initial_velocity_max = 1.2; rain.gravity = Vector3(0, -1.1, 0); rain.particle_flag_rotate_y = true; rain.angular_velocity_max = 400; v.add_child(rain)
	roll.add_theme_constant_override("separation", 0); roll.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(roll)
	var tip := Label.new(); game.hud.text(tip, 20, "body", Color(Hud.PAPER, .6)); tip.text = "Hold click to go faster   ESC to skip"; add_child(tip); tip.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT); tip.position -= Vector2(24, 14); visible = false

func _line(t: String, size: int, c: Color, gap: int, font := "title") -> Label:
	var l := Label.new(); game.hud.text(l, size, font, c); l.add_theme_constant_override("outline_size", 0); l.text = t; l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.custom_minimum_size.x = 660
	var m := MarginContainer.new(); m.add_theme_constant_override("margin_top", gap); m.mouse_filter = Control.MOUSE_FILTER_IGNORE; m.add_child(l); roll.add_child(m); return l

## Who is in it depends on whom you hired.
func who() -> Array: var lv: Dictionary = game.state.levels; return AFTER.keys().filter(func(k): return k.length() == 1 or k == "paw_r" or lv.get("truck" if k == "dumper" else k, 0) > 0)

func start() -> void:
	for c in roll.get_children(): roll.remove_child(c); c.queue_free()
	cast.clear(); on = ""; visible = true; still = 0; fast = false; var s: State = game.state; var gold := Color("ffcf4a"); var dim := Color("c9b8ee")
	_line("KEEP THE", 54, Hud.PAPER, 0); _line("CHANGE", 104, gold, -14); _line("One million pennies in %d minutes.\n%s meltdowns. %s pennies to the face." % [int(s.seconds / 60), State.commas(s.melts), State.commas(s.bonks)], 26, dim, 24, "body"); _line("WHERE ARE THEY NOW?", 44, Hud.PAPER, 190)
	for k in who(): var l := _line(AFTER[k][0], 46, gold, 150); _line(AFTER[k][1].pick_random(), 31, Hud.PAPER, 10, "body"); cast.append({"who": k, "at": l})
	var jobs := JOBS.duplicate(); jobs.shuffle(); _line("ALSO STARRING", 44, Hud.PAPER, 190)
	for q in jobs.slice(0, 7): _line(q[0], 22, dim, 56); _line(q[1], 34, Hud.PAPER, 2)
	for q in REAL: _line(q[0], 22, dim, 76); _line(q[1], 38, gold, 2)
	_line("THANK YOU FOR PAYING", 48, Hud.PAPER, 190); _line(ENDS.pick_random(), 31, dim, 70, "body"); roll.reset_size(); y = 780; roll.position = Vector2(90, y); _show("paw_r" if cast.is_empty() else cast[0].who)

func _show(k: String) -> void:
	if k == on: return
	on = k; for c in stand.get_children(): stand.remove_child(c); c.queue_free()
	var p: Dictionary = game.world.parts; var n: Node3D; var tall := 1.5
	if k.length() == 1: n = Gerald.statue(p, ["g", "b", "k", "d"].find(k)); tall = 1.75
	elif Crew.KINDS.has(k): n = Crew.model(p, k, game.state.levels[k])
	else: n = Node3D.new(); var m := MeshInstance3D.new(); m.mesh = p[k]; m.rotation.x = 1.25 if k == "paw_r" else 0.0; n.add_child(m)
	var a := AABB(); var first := true
	for c in n.find_children("*", "MeshInstance3D", true, false): var b: AABB = _place(c, n) * c.mesh.get_aabb(); a = b if first else a.merge(b); first = false
	var fit := minf(tall / a.size.y, 2.3 / maxf(a.size.x, a.size.z)); n.scale = Vector3.ONE * fit; n.position = Vector3(-a.get_center().x, -a.position.y, -a.get_center().z) * fit; stand.add_child(n); stand.scale = Vector3.ONE * .2; stand.create_tween().tween_property(stand, "scale", Vector3.ONE, .5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

static func _place(c: Node3D, top: Node3D) -> Transform3D:
	var t := Transform3D.IDENTITY
	while c != top: t = c.transform * t; c = c.get_parent()
	return t

func _process(dt: float) -> void:
	if not visible: return
	stand.rotation.y = sin(Time.get_ticks_msec() * .0009) * .85; var end := -roll.size.y + 430.0; var pace := 7.0 if fast or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) or Input.is_physical_key_pressed(KEY_SPACE) else 1.0; y = maxf(end, y - SPEED * pace * dt); roll.position.y = y; var best := ""
	for q in cast: if (q.at as Label).global_position.y < 560: best = q.who
	if best != "" and roll.size.y > 0: _show(best)
	if y <= end: still += dt; if still > 4.5: stop()

func stop() -> void:
	if visible: visible = false; finished.emit()
