class_name Dev extends Node
## Tests and screenshots: godot --path . -- --test=walk   or   -- --views="0,1.5,3,0,0;..." (x,y,z,yaw,pitch in degrees)

var game: Node3D
var t0 := 0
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
	if args.has("paid"): _pay_all(int(args.paid)); game.hill.take(Vector3(0, 0, 8), int(args.paid)); game.state.paid = int(args.paid)
	if args.has("anger"): game.gerald.anger = float(args.anger); game.gerald.speak(Lines.pick("furious" if game.gerald.anger > 75 else "calm"), true)
	
	if args.has("tool"): game.state.tool = int(args.tool); game.hands.equip(); game.state.carried = game.state.cap()
	if args.has("petty"): game.state.petty = float(args.petty)
	if args.get("page", "") == "receipt": game.state.seconds = 640; game.state.melts = 17; game.state.window = 1; game.menu.playing = true; game.menu.receipt()
	if args.has("crew"):
		for q in Crew.KINDS: game.state.levels[q] = mini(int(args.crew), State.ITEMS[q].max)
		game.refit(); for q in int(args.get("work", "400")): await get_tree().physics_frame
	if args.has("ship"): game.state.levels.mothership = int(args.ship)
	if args.has("truck"): for q in State.keys("truck"): game.state.levels[q] = mini(int(args.truck), State.ITEMS[q].max)
	if args.has("truck"): game.state.in_truck = game.truck.cap() / 2; game.refit(); await frames(int(args.get("work", "400")))
	if args.get("page", "") == "ending": game.state.seconds = 2900; game.state.window = 4; game.menu.playing = true; game.menu.ending()
	if args.has("window"): game.state.window = int(args.window); game.state.facing = mini(3, int(args.window)); game.fit_office(); game.refit(); game.world.side = 0; game.gerald.closed = 0
	if args.has("lucky"): seed(3); game.lucky.pop()
	if args.has("shop"): game.shop.toggle(); if args.has("pick"): game.shop._choose(args.pick)
	if args.has("carry"): game.state.carried = int(args.carry)
	if args.has("melt"): game.gerald.annoy(100)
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

func count() -> int: return game.hill.total + game.crew.carrying() + game.state.in_truck + game.truck.grip + game.state.carried + game.coins.loose() + game.state.paid

## Carries coins like a person would, checking that no penny is lost or invented.
func test_pay() -> void:
	var p: Player = game.player; var trips := int(args.get("trips", "4"))
	for t in trips:
		await reach_hill(); game.hands.auto = true; await frames(80); game.hands.auto = false
		check(game.state.carried == game.state.cap(), "trip %d: full load, %d" % [t, game.state.carried]); check(count() == State.ALL, "count while carrying")
		await go(Vector3(0, 0, .6)); p.look_to(Hands.TARGET); game.hands.auto = true; await frames(110); game.hands.auto = false
	await frames(120); check(game.state.paid == trips * game.state.cap(), "paid %d" % game.state.paid); check(count() == State.ALL, "count at the end"); check(game.office.total + game.coins.in_office_air() == game.state.paid, "Gerald has them")

## Walks up to the closest coins and looks at them.
func reach_hill() -> void:
	var p: Player = game.player; var c: Vector3 = game.hill.nearest(p.position); var d := p.position - c; d.y = 0
	if d.length() > 1.8: await go(c + d.normalized() * 1.5)
	p.look_to(game.hill.nearest(p.position))

func go(to: Vector3) -> void:
	var p: Player = game.player
	for i in 600:
		var d := to - p.position; d.y = 0
		if d.length() < .25: break
		p.look(atan2(-d.x, -d.z), 0); p.auto_move = Vector2(0, 1); await get_tree().physics_frame
	p.auto_move = Vector2.ZERO; await frames(6)

## A held click that slips off the heap must not throw the load away.
func test_slip() -> void:
	var p: Player = game.player; await reach_hill(); game.hands.auto = true; await frames(40); var had: int = game.state.carried
	p.look(0, 0); await frames(60); check(game.state.carried == had and had > 0, "still holding %d after slipping off" % had)
	game.hands.auto = false; await frames(3); game.hands.auto = true; await frames(90); check(game.state.carried < had, "a new click throws"); game.hands.auto = false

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
	for k in Lines.SAY: if not k.begins_with("win") : check(Lines.pick(k) != Lines.pick(k), "no repeats in " + k)

## Plays like a person who always buys the cheapest thing, and prints how long each step takes. --goal=1000000 plays the whole fine.
func test_economy() -> void:
	var s: State = game.state; var t0 := Engine.get_physics_frames(); var bought: Array[String] = []; var trips := 0; var goal := int(args.get("goal", "8000")); var longest := 0; var last := t0; var p: Player = game.player; var wall := Time.get_ticks_msec(); seed(1)
	game.bought.connect(func(w): bought.append(w))
	while s.paid < goal and trips < 3000:
		if game.hill.total > 0:
			await reach_hill(); game.hands.auto = true
			for i in 400:
				await get_tree().physics_frame
				if s.carried >= s.cap() or game.hill.total == 0: break
				if i % 40 == 39: await reach_hill()
			game.hands.auto = false; await frames(10)
		var tr: Truck = game.truck; var by_truck: bool = tr.owned() and tr.state == Truck.LOAD and tr.room() >= s.carried
		if s.carried > 0:
			await go(Vector3(1.4, 0, 3.3) if by_truck else Vector3(0, 0, .6)); p.look_to(tr.target() if by_truck else Hands.TARGET)
			while (game.gerald.away > 0 or game.world.shut) and not by_truck: await get_tree().physics_frame
			await frames(8); game.hands.auto = true
			for i in 200:
				await get_tree().physics_frame
				if s.carried == 0: break
			game.hands.auto = false
		await frames(15); trips += 1
		if tr.owned() and s.in_truck > tr.cap() * .7: tr.send()
		while true:
			var best := ""; var least := 1e12
			for k in ["tool"] + State.ITEMS.keys(): if s.price(k) >= 0 and s.open(k) and s.price(k) * (.5 if k == "tool" else 1.0) < least: least = s.price(k) * (.5 if k == "tool" else 1.0); best = k
			if best == "" or not game.buy(best): break
			var now := Engine.get_physics_frames(); longest = maxi(longest, now - last); last = now
			if best == "tool" or s.levels[best] == 1 and State.ITEMS[best].group != "you": print("[eco] %5.1f min  %s, paid %d, crew %.0f a second" % [(now - t0) / 3600.0, State.TOOLS[s.tool].name if best == "tool" else State.ITEMS[best].name, s.paid, game.crew.rate])
		if count() != State.ALL: check(false, "count broke at trip %d: %d" % [trips, count()]); break
		if args.has("max") and Time.get_ticks_msec() - wall > int(args.max) * 1000: break
	print("[eco] %5.1f min  end, paid %d, window %d, %d trips, %d meltdowns, %d things bought, longest wait %d s, %d points left, %d s real" % [(Engine.get_physics_frames() - t0) / 3600.0, s.paid, s.window, trips, game.gerald.melts, bought.size(), longest / 60, s.petty, (Time.get_ticks_msec() - wall) / 1000])
	check(s.paid >= goal, "goal paid"); check(count() == State.ALL, "count"); check(s.tool >= 3 and bought.size() > 25, "wheelbarrow and plenty to buy"); check(longest < 150 * 60, "never two and a half minutes without buying")

## The last stretch with everything bought: the very last penny has to arrive, whatever it was doing.
func test_finish() -> void:
	var s: State = game.state; seed(int(args.get("seed", "1"))); var left := 60000; var n: int = game.hill.take(Vector3(0, 0, 13), State.ALL - left); game.office.add(Vector3(0, 0, -5), n); s.paid = n; s.window = 3; s.facing = 3; game.fit_office(); s.tool = 5
	for k in State.ITEMS: s.levels[k] = State.ITEMS[k].max if not args.has("alone") or State.ITEMS[k].group == "you" else 0
	game.refit(); await frames(200); var p: Player = game.player; var i := 0
	while s.window < 4 and i < 60:
		i += 1
		if game.hill.total > 0: await reach_hill(); game.hands.auto = true; await frames(120); game.hands.auto = false
		if s.carried > 0: await go(Vector3(0, 0, .6)); p.look_to(Hands.TARGET); await frames(5); game.hands.auto = true; await frames(150); game.hands.auto = false
		await frames(60)
	check(s.window == 4 and s.fine() == 0, "paid in full after %d rounds, %d left (hill %d, held %d, crew %d, truck %d, magnet %d, loose %d)" % [i, s.fine(), game.hill.total, s.carried, game.crew.carrying(), s.in_truck, game.truck.grip, game.coins.loose()]); check(count() == State.ALL, "count")

## The golden penny, the four windows and the end.
func test_windows() -> void:
	var l: Lucky = game.lucky; var s: State = game.state; seed(2); l.pop(); check(l.visible, "golden penny out"); game.player.position = Vector3(0, 0, 3); await frames(3); game.player.look_to(l.position); check(l.aimed(), "can be aimed at"); game.hands.auto = true; await frames(3); game.hands.auto = false; check(not l.visible and (l.frenzy > 0 or s.petty > 20), "grabbed"); check(s.carried == 0, "and nothing else")
	l.frenzy = 5; var before := s.petty; game.earn(10); check(is_equal_approx(s.petty - before, 30), "triple points"); await frames(320); check(l.frenzy == 0, "frenzy ends")
	args["receipt"] = "1"; game.menu.playing = true
	for w in 4:
		var n: int = State.GOALS[w] - s.paid; game.hill.take(Vector3(0, 0, 13), n); game.office.add(Vector3(0, 0, -5), n); game._paid(n, Hands.TARGET); check(s.window == w + 1, "window %d" % (w + 1)); await frames(200); check(game.menu.pages["receipt" if w < 3 else "ending"].visible, "its paper"); game.menu._start()
	check(s.fine() == 0 and count() == State.ALL, "all paid"); await frames(120)

## From one window to the next with everybody at work: nothing is lost and everyone finds the way.
func test_turn() -> void:
	var s: State = game.state; seed(int(args.get("seed", "1"))); for k in Crew.KINDS: s.levels[k] = 2
	s.levels.truck = 1; s.levels.magnet = 3; s.levels.nephew = 1; game.refit(); await frames(500); var p: Player = game.player; p.position = Vector3(0, 0, 4)
	for w in 3:
		var n: int = game.hill.take(Vector3(0, 0, 13), State.GOALS[w] - s.paid - 40); game.office.add(Vector3(0, 0, -5), n); s.paid += n; for i in 900: await get_tree().physics_frame; if s.window > w: break
		check(s.window == w + 1 and game.world.shut, "window %d done and shut" % (w + 1)); var top: float = game.hill.h[34 * 68 + 20]; var had := p.position; await frames(175); check(s.facing == w + 1 and game.gerald.who == w + 1, "%s is next" % game.gerald.rig.name); check(absf(game.hill.h[20 * 68 + 33] - top) < .3, "the heap came along"); check(p.position.distance_to(World.turned(had)) < .3 or p.position.y > 0, "so did you"); check(count() == State.ALL, "count")
		check(game.office.total + game.coins.in_office_air() == s.here(), "her office has %d" % s.here()); await go(Vector3(8, 0, 1.5)); await go(Vector3(0, 0, 1.5)); await frames(80); check(not game.world.shut and game.world.side < .1, "opens when you get there"); var before := s.paid; await frames(600); check(s.paid > before, "and people pay there, %d" % (s.paid - before)); check(game.truck.state != Truck.MOVE and absf(game.truck.position.x - Truck.X) < .1, "the truck too"); check(count() == State.ALL, "count again")
		for h in game.crew.staff: if absf(h.node.position.x) > 16 or h.node.position.z < -3 or h.node.position.z > 29: check(false, h.kind + " got lost")

## What you had is what you get back, even from a damaged file.
func test_save() -> void:
	var s: State = game.state; var v: Saver = game.saver; v.path = "user://test_save.json"; v.wipe(); check(not v.restore(), "nothing to load at first")
	game.hill.take(Vector3(1, 0, 8), 7010); game._paid(7000, Hands.TARGET); game.office.add(Vector3(0, 0, -5), 7000); s.carried = 10; s.petty = 5000; for k in ["tool", "tool", "paws", "spite", "shoes"]: game.buy(k)
	game.hill.take(Vector3(-2, 0, 9), 30); game.coins.spawn(Vector3(4, 2, 3), Vector3.ZERO, 30); var want := [s.paid, s.carried, int(s.petty), s.tool, s.levels.duplicate()]; var dug: float = game.hill.height_at(1, 8); v.save()
	game.state = State.new(); game.hill.fill_cone(State.ALL, Vector2(0, 13), 7.4); game.office.h.fill(0); game.office.total = 0; game.coins.clear()
	check(v.restore(), "loads"); s = game.state; game.refit(); check([s.paid, s.carried, int(s.petty), s.tool, s.levels] == want, "same numbers %s" % [want]); check(count() == State.ALL and game.office.total == s.paid, "count"); check(absf(game.hill.height_at(1, 8) - dug) < .02, "same hole"); check(game.player.speed > 5, "shoes still on")
	for junk in ["", "{", "[]", "{\"paid\": 5}", JSON.stringify({"paid": 99, "carried": 1, "hill": "AAAA", "office": ""})]:
		var f := FileAccess.open(v.path, FileAccess.WRITE); f.store_string(junk); f.close(); v.restore(); check(game.hill.total + game.state.paid + game.state.carried == State.ALL, "survives a damaged file: " + junk.left(20))
	v.wipe(); check(not FileAccess.file_exists("user://test_save.json"), "wiped")

## Menu flow and the end of the window.
func test_menu() -> void:
	var m: Menu = game.menu; m.playing = false; m.process_mode = Node.PROCESS_MODE_ALWAYS; process_mode = Node.PROCESS_MODE_ALWAYS; m.show_page("title"); check(get_tree().paused and not game.hud.visible, "title pauses"); check(m.resume.text == "PLAY" and not m.fresh.visible, "first time says play")
	m._resume(); check(m.pages.ticket.visible, "then the ticket"); m._start(); check(not get_tree().paused and game.hud.visible and not game.player.frozen, "then the game")
	game.shop.toggle(); m.show_page("title"); check(not game.shop.visible and m.resume.text == "RESUME", "pause closes the shop"); m._start(); args["receipt"] = "1"; game._paid(State.GOALS[0], Hands.TARGET); check(game.state.window == 1, "window 1 done"); await frames(200); check(m.pages.receipt.visible, "receipt"); m._start(); check(not m.visible, "keep paying")

## Every event makes its noise.
func test_sound() -> void:
	var p: Player = game.player; await reach_hill(); game.hands.auto = true; await frames(80); game.hands.auto = false; await go(Vector3(0, 0, .6)); p.look_to(Hands.TARGET); game.hands.auto = true; await frames(110); game.hands.auto = false
	await frames(4); p.look_to(Gerald.BELL + Vector3(0, .1, 0)); game.hands.auto = true; await frames(10); game.hands.auto = false; game.state.petty = 45; game.buy("tool"); game.shop._buy("tool"); game.gerald.annoy(100); await frames(400)
	for k in ["grab", "throw", "pay", "coin", "step", "bell", "buy", "nope", "talk", "meltdown", "shutter"]: check(game.sound.played.get(k, 0) > 0, "%s x%d" % [k, game.sound.played.get(k, 0)])
	check(game.sound.music.playing, "music plays")

## Where the milliseconds go.
func test_speed() -> void:
	var cost := func(what: String, n: int, f: Callable) -> void:
		var a := Time.get_ticks_usec()
		for i in n: f.call()
		print("[speed] %-22s %.3f ms" % [what, (Time.get_ticks_usec() - a) / 1000.0 / n])
	cost.call("coins, none flying", 60, game.coins._physics_process.bind(.016)); cost.call("hud", 60, game.hud._process.bind(.016)); cost.call("shop.anything", 60, game.shop.anything)
	cost.call("gerald", 60, game.gerald._process.bind(.016)); cost.call("hands", 60, game.hands._physics_process.bind(.016)); cost.call("nearest", 5, game.hill.nearest.bind(Vector3.ZERO))
	for n in [1, 30, 200]: cost.call("take %d" % n, 10, game.hill.take.bind(Vector3(0, 0, 8), n))
	cost.call("texture", 10, func(): game.hill.tex.update(game.hill._image())); var a := Time.get_ticks_usec(); await frames(120); print("[speed] whole idle frame       %.3f ms" % ((Time.get_ticks_usec() - a) / 120000.0))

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
	var o: Heap = game.office; v = 0; o.vol = .0006
	for i in 300: o.add(Vector3(randf_range(-1, 1), 0, -4.6), 1000)
	for q in o.h: v += q
	check(o.height_at(0, -4.6) < 2.2, "300,000 pennies leave Gerald's head out, %.2f m" % o.height_at(0, -4.6)); check(absf(v * Heap.CELL * Heap.CELL / o.vol / o.total - 1) < .01, "and none vanish")
	while h.total > 0: h.take(h.nearest(Vector3.ZERO), 40000 if h.total > 500 else 7)
	check(h.total == 0 and h.nearest(Vector3.ZERO) == Vector3.INF, "the last coin can be taken")

## Throws at everything, from everywhere.
func test_throw() -> void:
	seed(3); var n := 0
	for i in 500:
		var c: int = game.hill.take(Vector3(0, 0, 13), 3); n += c
		game.coins.spawn(Vector3(randf_range(-8, 8), 1.4, randf_range(-1, 20)), Vector3(randf_range(-10, 10), randf_range(-3, 8), randf_range(-12, 12)), c); await get_tree().physics_frame
	await frames(400); check(count() == State.ALL, "count after 500 wild throws"); var out := 0
	for i in Coins.MAX: out += int(game.coins.state[i] == Coins.REST and (absf(game.coins.pos[i].x) > 16 or game.coins.pos[i].z < -3.1 or game.coins.pos[i].z > 29))
	check(out == 0, "none outside the hall"); check(game.state.paid > 0, "some went in anyway, %d" % game.state.paid)

## Walks into every wall and into the furniture, and jumps.
func test_walk() -> void:
	var p: Player = game.player
	for d in [[0, "counter"], [90, "left"], [-90, "right"], [180, "back"]]:
		p.position = Vector3(0, 0, 5); p.vel = Vector3.ZERO; p.look(deg_to_rad(d[0]), 0); p.auto_move = Vector2(0, 1); await frames(300)
		var q := p.position; check(absf(q.x) <= 15.7 and q.z >= -2.7 and q.z <= 28.7, "stays inside walking %s %s" % [d[1], q.snappedf(.01)])
	p.auto_move = Vector2.ZERO; p.position = Vector3(0, 0, 0); p.look(0, 0); p.auto_move = Vector2(0, 1); await frames(120)
	check(p.position.z > -2.0, "the counter is solid"); p.auto_move = Vector2.ZERO
	p.position = Vector3(5, 0, 5); p.vel = Vector3(0, 6.2, 0); p.on_floor = false; var top := 0.0
	for i in 80: await get_tree().physics_frame; top = maxf(top, p.position.y)
	check(top > .8 and p.position.y == 0 and p.on_floor, "jumps %.2f m and lands" % top)

## Everyone works, nobody loses a penny, and they can empty the whole heap.
func test_crew() -> void:
	var s: State = game.state
	for k in Crew.KINDS: s.levels[k] = 1
	game.refit(); check(game.crew.staff.size() == 5, "five hired"); var busy := {}; seed(int(args.get("seed", "1")))
	for i in 1500:
		await get_tree().physics_frame
		for h in game.crew.staff: if h.state == Crew.THROW: busy[h.kind] = true
	check(busy.size() == 5, "all of them deliver: %s" % [busy.keys()]); check(count() == State.ALL, "count while they work"); check(s.paid > 1500, "paid %d" % s.paid)
	for h in game.crew.staff: check(absf(h.node.position.x) < 16 and h.node.position.z > -3 and h.node.position.z < 29, h.kind + " is indoors")
	s.window = 3; s.facing = 3; game.refit(); await frames(90); var left := 9000; game.office.add(Vector3(0, 0, -5), game.hill.take(Vector3(0, 0, 13), game.hill.total - left)); s.paid = State.ALL - left - s.carried - game.crew.carrying() - game.coins.loose()
	for i in 3600: await get_tree().physics_frame; if game.hill.total == 0 and game.crew.carrying() == 0 and i % 60 == 0: break
	check(game.hill.total == 0, "heap emptied, %d left" % game.hill.total); check(count() == State.ALL, "count at the end")
	s.levels.pigeon = 0; game.refit(); check(game.crew.staff.size() == 4, "one gone")

## Load by hand, send, come back; then nephew and magnet do it alone. Tools 4 and 5 too.
func test_truck() -> void:
	var s: State = game.state; var tr: Truck = game.truck; seed(4); s.tool = 3; s.levels.truck = 1; game.refit(); await frames(300); check(tr.state == Truck.LOAD, "parks inside")
	var p: Player = game.player; await reach_hill(); game.hands.auto = true; await frames(140); game.hands.auto = false; await go(Vector3(1.6, 0, 3.2)); p.look_to(tr.target()); check(game.hands.at_truck(), "aiming at the truck"); await frames(4); game.hands.auto = true; await frames(130); game.hands.auto = false; await frames(60)
	check(s.in_truck > s.cap() * .8, "loaded %d of %d" % [s.in_truck, s.cap()]); check(count() == State.ALL, "count loaded"); var before := s.paid; var had := s.in_truck; check(tr.send(), "sent"); await frames(700)
	check(s.in_truck == 0 and s.paid - before == had, "tipped %d of %d" % [s.paid - before, had]); check(tr.state == Truck.LOAD, "back home"); check(count() == State.ALL, "count after")
	s.levels.nephew = 1; s.levels.magnet = 4; s.levels.turbo = 3; game.refit(); before = s.paid; await frames(2400); check(s.paid - before >= tr.cap(), "nephew and magnet paid %d" % (s.paid - before)); check(count() == State.ALL, "count with magnet")

func test_tools() -> void:
	var s: State = game.state; var p: Player = game.player
	s.tool = 4; game.refit(); p.position = Vector3(0, 0, 3); p.look(PI, 0); p.auto_move = Vector2(0, 1); await frames(120); p.auto_move = Vector2.ZERO; check(s.carried > 500, "the supercart scoops by driving, %d" % s.carried)
	s.tool = 5; game.refit(); game.hill.add(Vector3(0, 0, 13), s.carried); s.carried = 0; p.position = Vector3(0, 0, 1); await frames(5); p.look_to(game.hill.nearest(p.position) + Vector3(0, .3, 1)); game.hands.auto = true; await frames(200); game.hands.auto = false; check(s.carried == s.cap(), "the vacuum fills from afar, %d" % s.carried)
	await frames(10); p.position = Vector3(0, 0, 9); p.look_to(Hands.TARGET); await frames(4); game.hands.auto = true; await frames(200); game.hands.auto = false; await frames(100); check(s.carried == 0 and s.paid > s.cap() * .8, "and empties from afar, %d paid" % s.paid); check(count() == State.ALL, "count")

func _pay_all(n: int) -> void:
	for i in 50: game.office.add(Vector3(randf_range(-1, 1), 0, -4.6), n / 50)

## Photographs a grab and a throw as they happen: --test=film --tool=3 (needs WIN=1).
func test_film() -> void:
	var s: State = game.state; s.tool = int(args.get("tool", "0")); game.refit(); await frames(20); var p: Player = game.player; await reach_hill(); p.look_to(Vector3(p.position.x, .9, p.position.z + 2.9)); await frames(10); game.hands.auto = true; await _film("grab", 6, 4); await frames(150); game.hands.auto = false
	await go(Vector3(0, 0, 1)); p.look_to(Hands.TARGET); await frames(10); game.hands.auto = true; await _film("throw", 4, 14); game.hands.auto = false

func _film(what: String, n: int, gap: int) -> void:
	if DisplayServer.get_name() == "headless": await frames(n * gap); return
	var sheet := Image.create(1600, 450 * ceili(n / 2.0), false, Image.FORMAT_RGB8)
	for i in n:
		await frames(gap); await RenderingServer.frame_post_draw; var im := get_viewport().get_texture().get_image(); im.convert(Image.FORMAT_RGB8); im.resize(800, 450); sheet.blit_rect(im, Rect2i(0, 0, 800, 450), Vector2i(800 * (i % 2), 450 * int(i / 2.0)))
	sheet.save_png("res://shots/%s_%d.png" % [what, game.state.tool])

## Photographs the truck leaving.
func test_dump() -> void:
	var s: State = game.state; s.levels.truck = 1; s.levels.bed = 3; s.levels.magnet = 2; game.refit(); await frames(300); s.in_truck = game.truck.cap(); game.hill.take(Vector3(0, 0, 13), s.in_truck); game.player.set_physics_process(false); game.player.position = Vector3(-1.5, 0, 3); game.player.look_to(Vector3(4.6, 1.6, -1.5)); await frames(10); game.truck.send(); await frames(60); await _film("dump", 4, 45)

## Photographs the walk to the next window.
func test_next() -> void:
	var s: State = game.state; s.levels.truck = 1; s.levels.grandma = 3; s.levels.pigeon = 3; game.refit(); await frames(300); var n: int = game.hill.take(Vector3(0, 0, 13), State.GOALS[0]); game.office.add(Vector3(0, 0, -5), n); game._paid(n, Hands.TARGET); game.player.position = Vector3(1, 0, 2.5); game.player.look(-.2, .05)
	await frames(100); await _film("next", 1, 5); await frames(110); await _film("nextb", 2, 100); await go(Vector3(8, 0, 0)); await _film("nextc", 1, 5); await go(Vector3(2, 0, 1.5)); game.player.look_to(Hands.TARGET); await _film("nextd", 2, 60)

## Photographs the truck coming through the wall.
func test_crash() -> void:
	args["watch"] = "1"; var s: State = game.state; s.petty = 20000; game.player.position = Vector3(1, 0, 2); await frames(20); game.shop.toggle(); await frames(5); game.buy("truck"); await frames(62); await _film("crash", 6, 14); await frames(170); await _film("parked", 2, 20)
	check(game.truck.state == Truck.LOAD and not game.world.plugs[3].visible, "parked, wall gone"); check(count() == State.ALL, "count")

## Every truck level, from outside.
func test_dressed() -> void:
	var s: State = game.state; game.player.set_physics_process(false); game.hands.visible = false; game.player.position = Vector3(1.6, 0, 5.6); game.player.look_to(Vector3(5, 1.4, 1.8)); var n := 0; s.levels.truck = 1; game.refit()
	for k in [[0, 0, 0, 0], [1, 1, 1, 0], [2, 2, 2, 1], [3, 3, 3, 1], [4, 4, 4, 1], [6, 6, 5, 1]]:
		s.levels.bed = k[0]; s.levels.bulk = k[1]; s.levels.turbo = k[2]; s.levels.nephew = k[3]; s.levels.magnet = k[0]; game.refit(); await frames(70); s.in_truck = game.truck.cap(); await frames(20); await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("res://shots/dress%d.png" % n); n += 1

## Every so many pennies: a flash, twice the crew, and back to normal.
func test_overtime() -> void:
	var o: Overtime = game.overtime; var s: State = game.state; seed(6); var seen := 0; var n := 0; var top := 0
	while n < State.ALL: var g := Overtime.after(n); check(g > n, "goes up") if g <= n else null; top = maxi(top, g - n); n = g; seen += 1
	check(seen > 50 and top <= 40000, "%d in the whole fine, never more than %d apart" % [seen, top])
	for k in Crew.KINDS: s.levels[k] = 3
	s.window = 3; s.facing = 3; game.refit(); await frames(300); o.left = 0; o.goal = 99999999; await frames(500); var a: int = game.crew.delivered; await frames(1100); var plain: int = game.crew.delivered - a; a = o.times; o.aim()
	n = o.goal - s.paid; game.hill.take(Vector3(0, 0, 13), n); game.office.add(Vector3(0, 0, -5), n); game._paid(n, Hands.TARGET); check(o.on() and o.times == a + 1 , "on"); await _film("over", 6, 16)
	o.left = 25; o.goal = 99999999; a = game.crew.delivered; await frames(1100); var fast: int = game.crew.delivered - a; check(fast > plain * 1.6, "twice the work: %d against %d" % [fast, plain]); o.left = .1; await frames(20); check(not o.on() and o.tags.is_empty(), "and it ends"); check(count() == State.ALL, "count")

## A save from before 0.12 (copy it to user://test_old.json first): same numbers, heap where it was, truck parked by its hole.
func test_old() -> void:
	var v: Saver = game.saver; v.path = "user://test_old.json"; check(v.restore(), "loads"); game.refit(); var s: State = game.state
	check(count() == State.ALL, "count"); check(s.facing == s.window, "at window %d" % (s.facing + 1)); check(game.gerald.who == s.facing and game.world.facing == s.facing, "with %s" % game.gerald.rig.name); check(game.office.total == s.here(), "%d in the office" % game.office.total); check(not game.truck.owned() or game.truck.state == Truck.LOAD, "truck parked"); print("[test] paid %d, tool %s, highest %.2f m" % [s.paid, State.TOOLS[s.tool].name, Array(game.hill.h).max()]); await frames(300); check(count() == State.ALL, "count later")

## Frame cost of the crew and the truck, turn about in the same minute, so that a busy laptop does not decide: --test=load (needs WIN=1).
func test_load() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); game.player.set_physics_process(false); game.player.position = Vector3(0, 0, .5); game.player.look(PI, -.14); var s: State = game.state; s.window = 3; s.facing = 3; s.tool = 3; var sets := {"nobody": [0, 0], "two each": [2, 0], "full crew": [9, 0], "crew + truck": [9, 9]}; var ms := {}; var cpu := {}
	for k in sets: ms[k] = []; cpu[k] = []
	for round in 5:
		for k in sets:
			for q in State.ITEMS: s.levels[q] = mini(sets[k][0] if State.ITEMS[q].group == "crew" else sets[k][1] if State.ITEMS[q].group == "truck" else 0, State.ITEMS[q].max)
			game.refit(); game.overtime.left = 0; game.overtime.goal = 99999999; for i in 40: await get_tree().process_frame
			var a := Time.get_ticks_usec(); var c := 0.0
			for i in 70: await get_tree().process_frame; c += Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) + Performance.get_monitor(Performance.TIME_PROCESS)
			ms[k].append((Time.get_ticks_usec() - a) / 70000.0); cpu[k].append(c / 70 * 1000)
	for k in sets: ms[k].sort(); cpu[k].sort(); print("[load] %-13s %5.1f ms a frame (%.0f fps), scripts %.1f ms, %d draws" % [k, ms[k][2], 1000 / ms[k][2], cpu[k][2], RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)])

## What each thing in the room costs, by hiding it: --test=cost (needs WIN=1).
func test_cost() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); game.player.set_physics_process(false); game.player.position = Vector3(0, 0, .5); game.player.look(PI, -.14); var vp := get_viewport(); await frames(60)
	var flip := {"all": func(_v): pass, "heap": func(v): game.hill.visible = v, "office": func(v): game.office.visible = v, "shadows": func(v): game.world.sun.shadow_enabled = v, "msaa": func(v): vp.msaa_3d = Viewport.MSAA_2X if v else Viewport.MSAA_DISABLED, "hall": func(v): game.world.shell.visible = v, "hud": func(v): game.hud.visible = v, "scripts": func(v): get_tree().paused = not v, "size": func(v): vp.scaling_3d_scale = 1.0 if v else .7}
	process_mode = Node.PROCESS_MODE_ALWAYS; var ms := {}
	for k in flip: ms[k] = []
	for round in 5:
		for k in flip:
			flip[k].call(false); for i in 8: await get_tree().process_frame
			var a := Time.get_ticks_usec(); for i in 50: await get_tree().process_frame
			ms[k].append((Time.get_ticks_usec() - a) / 50000.0); flip[k].call(true)
	for k in flip: ms[k].sort(); print("[cost] without %-8s %5.1f ms" % [k if k != "all" else "nothing", ms[k][2]])

## It draws less when the computer cannot keep up, and goes back when it can.
func test_quality() -> void:
	var q := Quality.new(); for i in 60: q.judge(1 / 60.0)
	check(q.at == 0, "full size at 60"); for i in 120: q.judge(1 / 30.0)
	check(q.at > 0, "smaller at 30, step %d" % q.at); for i in 400: q.judge(1 / 30.0)
	check(q.at == Quality.STEPS.size() - 1, "as small as it goes"); for i in 5: q.judge(3)
	check(q.at == Quality.STEPS.size() - 1, "a pause says nothing"); for i in 60 * 260: q.judge(1 / 60.0)
	check(q.at < Quality.STEPS.size() - 1, "and back up when it goes well, step %d" % q.at); q.free()

## Two of each at most, and going up a level is worth what one more used to be.
func test_levels() -> void:
	var s: State = game.state; for k in Crew.KINDS:
		check(Crew.WEAR[k].size() == State.ITEMS[k].max - 2, k + " has something new for every level")
		for l in range(1, State.ITEMS[k].max + 1): if absi(State.team(k, l) - State.ITEMS[k].carry * l) > 1: check(false, "%s level %d carries %d" % [k, l, State.team(k, l)])
	for l in [1, 2, 3, 9, 2]:
		for k in Crew.KINDS: s.levels[k] = mini(l, State.ITEMS[k].max)
		game.refit(); check(game.crew.staff.size() == 5 * mini(l, 2), "level %d: %d of them" % [l, game.crew.staff.size()])
		for h in game.crew.staff: if h.worn.size() != clampi(mini(l, State.ITEMS[h.kind].max) - 2, 0, Crew.WEAR[h.kind].size() - 1) or h.gold != (l == 9): check(false, "%s dressed wrong at %d" % [h.kind, l])
	for k in Crew.KINDS: s.levels[k] = State.ITEMS[k].max
	game.refit(); var before := s.paid; await frames(1500); check(s.paid - before > 15000, "all gold, paid %d in 25 s" % (s.paid - before)); check(count() == State.ALL, "count")

## Photographs every outfit: --test=wear (needs WIN=1).
func test_wear() -> void:
	game.player.set_physics_process(false); game.hands.visible = false; game.hud.visible = false; game.player.position = Vector3(0, 0, -1.2); game.player.look(PI, -.05); var row := 0
	for k in Crew.KINDS:
		var all: Array[Node3D] = []; var top: int = State.ITEMS[k].max
		for l in range(2, top + 1): var m := Crew.model(game.world.parts, k, l); game.add_child(m); m.scale = Vector3.ONE * (2.4 if k == "pigeon" else .8 if k == "alien" else 1.0); m.position = Vector3((l - 2 - (top - 2) / 2.0) * -1.15 * (1.35 if k == "alien" else 1.0), .75, 1.6); m.rotation.y = PI + .45; all.append(m)
		await frames(6); await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("res://shots/wear%d.png" % row); row += 1
		for m in all: m.queue_free()

## Window 4 only: she arrives, drinks, fires, lifts you, and nothing gets lost.
func test_ship() -> void:
	var s: State = game.state; s.petty = 9e6; check(not s.open("mothership"), "not before Window 4"); var n: int = game.hill.take(Vector3(0, 0, 13), State.GOALS[2]); s.paid = n; s.window = 3; s.facing = 3; game.fit_office(); game.office.add(Vector3(0, 0, -5), n); s.paid = n; game.refit(); await frames(120); check(game.buy("mothership"), "bought"); var sh: MotherShip = game.crew.ship; check(sh.state == MotherShip.COMING, "on her way")
	if args.has("film"): game.player.set_physics_process(false); game.player.position = Vector3(1.5, 0, .5); game.player.look(PI + .1, .1); await frames(50); await _film("ship", 6, 24); await frames(60); await _film("shipb", 6, 26)
	await frames(200); check(sh.state != MotherShip.COMING and is_equal_approx(sh.position.y, MotherShip.HIGH), "in"); check(count() == State.ALL, "count on arrival")
	for i in 900: await get_tree().physics_frame; if sh.state == MotherShip.BEAM: break
	game.player.position = Vector3(sh.position.x, game.hill.height_at(sh.position.x, sh.position.z), sh.position.z); var top := 0.0; for i in 120: await get_tree().physics_frame; top = maxf(top, game.player.position.y)
	check(top > 2, "the beam lifts you, %.1f m" % top); var before := s.paid; await frames(2400); check(s.paid - before > MotherShip.LOADS[0] * 2, "paid %d in 40 s" % (s.paid - before)); check(count() == State.ALL, "count")
	s.levels.mothership = 3; game.refit(); check(sh.worn == 3, "dressed up"); before = s.paid; await frames(2400); check(s.paid - before > MotherShip.LOADS[2] * 2, "and %d at level 3" % (s.paid - before)); check(count() == State.ALL, "count again")

## The credits: only those you hired, never the same, and a way out. With WIN=1 it takes pictures.
func test_credits() -> void:
	var s: State = game.state; var m: Menu = game.menu; var c: Credits = m.credits; m.playing = true; s.window = 4; s.facing = 3; s.seconds = 2900; s.melts = 41; for k in ["pigeon", "robot", "truck", "mothership"]: s.levels[k] = 1
	s.levels.robot = 4; game.refit(); m.ending(); check(m.pages.ending.visible, "the original fine first"); await _still("creditz"); m.show_page("credits"); check(c.visible and not c.who().has("grandma") and c.who().has("robot"), "only those you hired"); var seen := {}
	for i in 12: c.start(); seen[str(c.roll.get_children().map(func(q): return q.get_child(0).text))] = true
	check(seen.size() == 12, "twelve times, twelve stories"); c.start(); await frames(4); var i := 0
	for want in [560.0, -330.0, -1260.0, -2100.0]: c.y = want; await frames(50); await _still("credits%d" % i); i += 1
	c.y = -99999; await frames(30); await _still("credits%d" % i); await frames(300); check(not c.visible and m.pages.ending.visible, "ends by itself"); m.show_page("credits"); await frames(5); c.stop(); check(m.pages.ending.visible, "ESC leaves"); m._start(); check(not m.visible, "and you can stay"); m.playing = false; m.show_page("title"); check(m.credits_button.visible, "also from the title")

func _still(n: String) -> void:
	if DisplayServer.get_name() == "headless": return
	await frames(4); await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("res://shots/%s.png" % n)
