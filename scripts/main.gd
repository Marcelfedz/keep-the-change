extends Node3D
## Builds the game. Arguments after "--" drive tests and screenshots (see dev.gd).

signal grabbed(n: int)
signal rang
signal bought(what: String)
signal thrown(n: int)
var state := State.new()
var world := World.new()
var hill := Heap.new()
var office := Heap.new()
var coins := Coins.new()
var hands := Hands.new()
var crew := Crew.new()
var truck := Truck.new()
var lucky := Lucky.new()
var overtime := Overtime.new()
var income := 0.0  ## points a second, lately
var shake := 0.0
var _earned := 0.0
var hud := Hud.new()
var gerald := Gerald.new()
var shop := Shop.new()
var sound := Sound.new()
var menu := Menu.new()
var saver := Saver.new()
var dev := Dev.new()
var player := Player.new()

func _ready() -> void:
	add_child(world)
	hill.setup(Rect2(-8.5, 4.5, 17, 17), 95, 1, 8.3); hill.fill_cone(State.ALL, Vector2(0, 13), 7.4); add_child(hill)
	office.tallest = 1.95; fit_office()
	office.setup(Rect2(-9, -9.5, 18, 6), 80, 2); add_child(office)
	gerald.game = self; add_child(gerald); coins.gerald = gerald; coins.bonked.connect(func(_p): state.bonks += 1; gerald.bonk())
	gerald.says.connect(hud.say); gerald.meltdown.connect(_meltdown); rang.connect(_rang)
	coins.world = world; coins.hill = hill; coins.office = office; coins.hand = hands.seat_of; coins.paid.connect(_paid); add_child(coins)
	player.world = world; player.hill = hill; player.position = Vector3(0, 0, 3.2); add_child(player)
	hands.game = self; player.cam.add_child(hands); crew.game = self; add_child(crew); lucky.game = self; add_child(lucky); overtime.game = self; add_child(overtime); truck.game = self; add_child(truck); coins.truck = truck; coins.loaded.connect(func(n, _p): truck.put(n)); truck.tipped.connect(_tipped); hud.game = self; add_child(hud); shop.game = self; add_child(shop); sound.game = self; add_child(sound)
	saver.game = self; coins.caught.connect(func(n: float): hud.gain += n; hud.ring.kick = 1); dev.game = self; add_child(dev); menu.game = self; menu.process_mode = Node.PROCESS_MODE_ALWAYS; sound.process_mode = Node.PROCESS_MODE_ALWAYS; add_child(menu); menu.apply()
	if dev.active: menu.playing = not dev.args.has("page"); menu.show_page(str(dev.args.get("page", "")))
	else:
		if saver.restore(): refit()
		add_child(saver); add_child(Quality.new()); menu.show_page("title")

func _paid(n: int, at: Vector3) -> void:
	state.paid += n; hud.kick = 1; earn(n * gerald.mult()); gerald.coins(n, at); overtime.paid()
	while state.window < State.GOALS.size() and state.paid >= State.GOALS[state.window]: _window_done()

func _window_done() -> void:
	state.window += 1; var w := state.window; hud.pop("WINDOW %d PAID!" % w, 130, Color("6fd28a"), Vector2(800, 400), 1.8); sound.play("fanfare"); shake = 1; gerald.speak(Lines.SAY["win%d" % w][0], true); world.mood(w)
	world.shut = true; sound.spot("shutter", Vector3(0, 3, -3), 2, .8); get_tree().create_timer(2.8).timeout.connect(_closed.bind(w))

func _closed(w: int) -> void:
	while state.facing < mini(3, w): turn()
	if w == 4: world.shut = false
	if not dev.active or dev.args.has("receipt"): menu.receipt() if w < 4 else menu.ending()

## They fluff up, so every office is nearly full when its window is paid.
func fit_office() -> void: office.vol = 210.0 / (State.GOALS[state.facing] - (State.GOALS[state.facing - 1] if state.facing > 0 else 0))

## The next window is on the wall to your left. The building turns under everything so that it becomes the front one; from the inside nothing moves.
func turn() -> void:
	coins.turn(); hill.turn(); state.facing += 1; office.h.fill(0); office.total = 0; office.dirty = true; fit_office(); office.add(Vector3(0, 0, -5), state.here())
	player.position = World.turned(player.position); player.vel = Vector3(-player.vel.z, player.vel.y, player.vel.x); player.look(player.yaw - PI / 2, player.pitch); hands.yaw -= PI / 2
	crew.turn(); truck.turn(); lucky.position = World.turned(lucky.position); world.face(state.facing); gerald.become(state.facing); arrived = 0

## A new window opens when you walk up to it, or when it gets tired of waiting.
var arrived := -1.0
func _arrive(dt: float) -> void:
	if arrived < 0: return
	arrived += dt
	if world.shut and (arrived > 9 or player.position.z < 5 and absf(player.position.x) < 9): world.shut = false; sound.spot("shutter", Vector3(0, 3, -3), 0, 1.2); gerald.speak(Lines.say("hello", state.facing), true)
	if not world.shut and (player.position.z < 4 or arrived > 25): arrived = -1

## After a purchase or a load.
func refit() -> void:
	if world.facing != state.facing: world.face(state.facing)
	if gerald.who != state.facing: gerald.become(state.facing)
	player.speed = 5.0 * state.perk("shoes") * State.TOOLS[state.tool].get("speed", 1.0); hands.equip(); world.mood(state.window, 0.0); truck.refit(); crew.refit()
	if overtime.goal <= state.paid or overtime.since == 0: overtime.aim()

func _process(dt: float) -> void:
	if state.window < 4: state.seconds += dt
	_arrive(dt); income = lerpf(income, _earned / maxf(dt, .001), 1 - exp(-dt * .25)); _earned = 0; shake = maxf(0, shake - dt * 1.8); player.cam.h_offset = randf_range(-.05, .05) * shake * shake; player.cam.v_offset = randf_range(-.05, .05) * shake * shake

func earn(p: float) -> void:
	p *= state.perk("spite") * (3 if lucky.frenzy > 0 else 1)
	_earned += p; state.petty += p; gerald.since += p

func _meltdown(bonus: int) -> void:
	bonus = int(bonus * state.perk("manners"))
	state.petty += bonus; state.melts += 1; shake = .8; hud.pop("MELTDOWN!", 110, Color("ff5a3a")); hud.pop("+%s petty points" % State.commas(bonus), 48, Color("ffcf4a"), Vector2(800, 480), 1.3)

func _tipped(n: int) -> void: shake = .7; hud.pop("DELIVERED %s" % State.commas(n), 64, Color("6fd28a"), Vector2(800, 330), 1.2)

func buy(what: String) -> bool:
	if not state.buy(what): return false
	if what == "truck": truck.crash(); _watch()
	if what == "mothership" and state.levels.mothership == 1: crew.ship.arrive(); _roof()
	refit(); bought.emit(what)
	if Crew.KINDS.has(what) and state.levels[what] > 2: hud.pop("%s  LEVEL %d" % [State.ITEMS[what].name.to_upper(), state.levels[what]], 64, Color("ffcf4a"), Vector2(800, 250), 1.2); hud.pop(Crew.WEAR[what][state.levels[what] - 3], 38, Hud.PAPER, Vector2(800, 312), 1.4)
	if what != "truck" and Lines.SAY.has(what) and state.levels[what] == 1: gerald.speak(Lines.pick(what), true)
	saver.save(); return true

## Everybody stops to look at the wall.
func _watch() -> void:
	truck.crashed.connect(func(_at): hud.pop("THE WALL WAS OPTIONAL", 76, Color("ffcf4a"), Vector2(800, 690), 1.6); gerald.speak(Lines.pick("truck"), true), CONNECT_ONE_SHOT)
	if dev.active and not dev.args.has("watch"): return
	if shop.visible: shop.toggle()
	player.frozen = true; var from := Quaternion.from_euler(Vector3(player.pitch, player.yaw, 0)); var d := Truck.HOLE - player.cam.global_position; var to := Quaternion.from_euler(Vector3(atan2(d.y, Vector2(d.x, d.z).length()), atan2(-d.x, -d.z), 0))
	var zoom := clampf(rad_to_deg(2 * atan(4.2 / d.length())), 34, 75)
	var tw := create_tween(); tw.tween_method(func(k: float): var e := from.slerp(to, k).get_euler(); player.look(e.y, e.x); player.cam.fov = lerpf(75, zoom, k), 0.0, 1.0, .7).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT); tw.tween_interval(.42)
	tw.tween_callback(func(): Engine.time_scale = .35); tw.tween_interval(.32); tw.tween_callback(func(): Engine.time_scale = 1); tw.tween_property(player.cam, "fov", 75.0, 1.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT); tw.tween_callback(func(): player.frozen = false)

## Everybody stops to look at the roof.
func _roof() -> void:
	crew.ship.landed.connect(func(): hud.pop("TAKE ME TO YOUR DIRECTOR", 76, Color("ff8fe4"), Vector2(800, 640), 1.8); gerald.speak(Lines.pick("mothership"), true), CONNECT_ONE_SHOT)
	if dev.active and not dev.args.has("watch"): return
	if shop.visible: shop.toggle()
	player.frozen = true; var from := Quaternion.from_euler(Vector3(player.pitch, player.yaw, 0)); var d := Vector3(-1.5, 5, 14) - player.cam.global_position; var to := Quaternion.from_euler(Vector3(atan2(d.y, Vector2(d.x, d.z).length()), atan2(-d.x, -d.z), 0))
	var tw := create_tween(); tw.tween_method(func(k: float): var e := from.slerp(to, k).get_euler(); player.look(e.y, e.x), 0.0, 1.0, .8).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT); tw.tween_interval(MotherShip.FALL + .8); tw.tween_callback(func(): player.frozen = false)

## Ringing pays a little, and more while he is hiding.
func _rang() -> void:
	var p := maxf(1, state.cap() * (.05 if gerald.away > 0 else .01)) * state.perk("bell"); state.petty += p; state.rings += 1; hud.pop("+%d" % p, 30, Color("ffcf4a"), Vector2(randf_range(700, 900), 520), .1)

func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo and e.physical_keycode == KEY_F11:
		var full := DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if full else DisplayServer.WINDOW_MODE_FULLSCREEN)
	elif e is InputEventMouseButton and e.pressed and not menu.visible and not shop.visible and not dev.active: Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and menu.playing and not menu.visible and not dev.active: saver.save(); menu.show_page("title")
