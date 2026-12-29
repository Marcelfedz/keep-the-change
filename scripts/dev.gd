class_name Dev extends Node
## Tests and screenshots: godot --path . -- --test=walk   or   -- --views="0,1.5,3,0,0;..." (x,y,z,yaw,pitch in degrees)

var game: Node3D
var active := false
var args := {}
var fails := 0

func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		var kv := a.trim_prefix("--").split("=", true, 1); args[kv[0]] = kv[1] if kv.size() > 1 else "1"
	active = args.has("test") or args.has("views")
	if args.has("test"): call_deferred("_test")
	elif args.has("views"): call_deferred("_views")

func check(ok: bool, what: String) -> void:
	print("[test] ", "ok   " if ok else "FAIL ", what)
	if not ok: fails += 1

func frames(n: int) -> void:
	for i in n: await get_tree().physics_frame

func _test() -> void:
	for t in String(args.test).split(","): await call("test_" + t)
	print("[test] done, ", fails, " failed"); get_tree().quit(mini(fails, 1))

func _views() -> void:
	var i := 0
	game.player.set_physics_process(false)
	if args.has("paid"): game.office.add(Vector3(0, 0, -4.6), int(args.paid)); game.hill.take(Vector3(0, 0, 8), int(args.paid)); game.state.paid = int(args.paid)
	if args.has("anger"): game.gerald.anger = float(args.anger); game.gerald.speak(Lines.pick("furious" if game.gerald.anger > 75 else "calm"), true)
	if args.has("melt"): game.gerald.annoy(100)
	if args.has("carry"): game.state.carried = int(args.carry)
	for v in String(args.views).split(";"):
		var f := v.split_floats(","); var c: Camera3D = game.player.cam
		game.player.position = Vector3(f[0], f[1] - Player.EYE, f[2]); c.position.y = Player.EYE; game.player.look(deg_to_rad(f[3]), deg_to_rad(f[4]))
		for k in int(args.get("wait", "12")): await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("res://shots/%s%d.png" % [args.get("name", "view"), i]); i += 1
	if args.has("fps"):
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); var a := Time.get_ticks_usec()
		for k in 150: await get_tree().process_frame
		print("[fps] last view: %.1f" % (150e6 / (Time.get_ticks_usec() - a)))
	print("[views] ", i, " fps ", Engine.get_frames_per_second(), " draws ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), " tris ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)); get_tree().quit()

func count() -> int: return game.hill.total + game.state.carried + game.coins.loose() + game.state.paid

## Carries coins like a person would, checking that no penny is lost or invented.
func test_pay() -> void:
	var p: Player = game.player; var trips := int(args.get("trips", "4"))
	for t in trips:
		await go(Vector3(0, 0, 7)); p.look_to(game.hill.nearest(p.position)); game.hands.auto = true; await frames(80); game.hands.auto = false
		check(game.state.carried == game.state.cap(), "trip %d: full load, %d" % [t, game.state.carried]); check(count() == State.ALL, "count while carrying")
		await go(Vector3(0, 0, -.6)); p.look_to(Hands.TARGET); game.hands.auto = true; await frames(110); game.hands.auto = false
	await frames(120); check(game.state.paid == trips * game.state.cap(), "paid %d" % game.state.paid); check(count() == State.ALL, "count at the end"); check(game.office.total + game.coins.in_office_air() == game.state.paid, "Gerald has them")

func go(to: Vector3) -> void:
	var p: Player = game.player
	for i in 600:
		var d := to - p.position; d.y = 0
		if d.length() < .25: break
		p.look(atan2(-d.x, -d.z), 0); p.auto_move = Vector2(0, 1); await get_tree().physics_frame
	p.auto_move = Vector2.ZERO; await frames(6)

## Anger, meltdown, shutter, bell and coming back.
func test_gerald() -> void:
	var g: Gerald = game.gerald; var s: State = game.state; var before := s.petty
	game._paid(5, Hands.TARGET); check(g.anger > 20 and s.petty - before >= 5, "a full load annoys him, %.0f" % g.anger)
	for i in 40: g.bell_t = 0; g.ring()
	check(g.anger < 45, "the bell alone wears off, %.0f" % g.anger)
	for i in 5: game._paid(5, Hands.TARGET)
	check(g.away > 0 and g.melts == 1, "melts down"); before = s.petty; await frames(80); check(g.closed > .9, "shutter closed")
	game.coins.spawn(Vector3(0, 2, -1), Vector3(0, 1, -9), 1); game.hill.take(Vector3(0, 0, 9), 1); var paid := s.paid; await frames(50); check(s.paid == paid, "the shutter stops coins")
	game.coins.spawn(Vector3(5, 2, -1), Vector3(0, 1, -9), 1); game.hill.take(Vector3(0, 0, 9), 1); await frames(40); check(s.paid == paid + 1, "the side window does not")
	await frames(150); check(g.away <= 0 and g.anger < 30, "comes back calm"); await frames(60); check(g.closed == 0, "shutter open")
	for k in Lines.SAY: check(Lines.pick(k) != Lines.pick(k), "no repeats in " + k)

## Random digging and dropping of every size, down to the last coin.
func test_heap() -> void:
	var h: Heap = game.hill; seed(5); var carried := 0
	for i in 400:
		var c := Vector3(randf_range(-6, 6), 0, randf_range(7, 19))
		if i % 3: carried += h.take(c, int(pow(10, randf() * 4)))
		else: var n := randi() % (carried + 1); carried -= n; h.add(c, n)
	check(h.total + carried == State.ALL, "count after 400 moves"); var v := 0.0; var bad := false
	for q in h.h: v += q; bad = bad or q < -.0001 or is_nan(q)
	check(absf(v * Heap.CELL * Heap.CELL / h.vol / h.total - 1) < .01, "volume matches the count"); check(not bad, "no negative heights")
	while h.total > 0: h.take(h.nearest(Vector3.ZERO), 40000 if h.total > 500 else 7)
	check(h.total == 0 and h.nearest(Vector3.ZERO) == Vector3.INF, "the last coin can be taken")

## Throws at everything, from everywhere.
func test_throw() -> void:
	seed(3); var n := 0
	for i in 500:
		var c: int = game.hill.take(Vector3(0, 0, 13), 3); n += c
		game.coins.spawn(Vector3(randf_range(-8, 8), 1.4, randf_range(-1, 20)), Vector3(randf_range(-10, 10), randf_range(-3, 8), randf_range(-12, 12)), c); await get_tree().physics_frame
	await frames(400); check(count() == State.ALL, "count after 500 wild throws"); var out := 0
	for i in Coins.MAX: out += int(game.coins.state[i] == Coins.REST and (absf(game.coins.pos[i].x) > 9 or game.coins.pos[i].z < -3.1 or game.coins.pos[i].z > 22))
	check(out == 0, "none outside the hall"); check(game.state.paid > 0, "some went in anyway, %d" % game.state.paid)

## Walks into every wall and into the furniture, and jumps.
func test_walk() -> void:
	var p: Player = game.player
	for d in [[0, "counter"], [90, "left"], [-90, "right"], [180, "back"]]:
		p.position = Vector3(0, 0, 5); p.vel = Vector3.ZERO; p.look(deg_to_rad(d[0]), 0); p.auto_move = Vector2(0, 1); await frames(300)
		var q := p.position; check(absf(q.x) <= 8.7 and q.z >= -2.7 and q.z <= 21.7, "stays inside walking %s %s" % [d[1], q.snappedf(.01)])
	p.auto_move = Vector2.ZERO; p.position = Vector3(0, 0, 0); p.look(0, 0); p.auto_move = Vector2(0, 1); await frames(120)
	check(p.position.z > -2.0, "the counter is solid"); p.auto_move = Vector2.ZERO
	p.position = Vector3(5, 0, 5); p.vel = Vector3(0, 6.2, 0); p.on_floor = false; var top := 0.0
	for i in 80: await get_tree().physics_frame; top = maxf(top, p.position.y)
	check(top > .8 and p.position.y == 0 and p.on_floor, "jumps %.2f m and lands" % top)
