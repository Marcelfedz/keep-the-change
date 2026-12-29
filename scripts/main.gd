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
var hud := Hud.new()
var gerald := Gerald.new()
var shop := Shop.new()
var sound := Sound.new()
var player := Player.new()

func _ready() -> void:
	add_child(world)
	hill.setup(Rect2(-8.5, 5, 17, 16), 95, 1, 8.3); hill.fill_cone(State.ALL, Vector2(0, 13), 7.4); add_child(hill)
	office.vol = .0006  # they fluff up: at one million the room is full
	office.setup(Rect2(-9, -9.5, 18, 6), 80, 2); add_child(office)
	gerald.game = self; add_child(gerald); coins.gerald = gerald; coins.bonked.connect(func(_p): gerald.bonk())
	gerald.says.connect(hud.say); gerald.meltdown.connect(_meltdown); rang.connect(_rang)
	coins.world = world; coins.hill = hill; coins.office = office; coins.hand = hands.mouth; coins.paid.connect(_paid); add_child(coins)
	player.world = world; player.hill = hill; player.position = Vector3(0, 0, 3.2); add_child(player)
	hands.game = self; player.cam.add_child(hands); hud.game = self; add_child(hud); shop.game = self; add_child(shop); sound.game = self; add_child(sound)
	var dev := Dev.new(); dev.game = self; add_child(dev)
	if not dev.active: Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _paid(n: int, at: Vector3) -> void:
	state.paid += n; hud.kick = 1; earn(n * gerald.mult()); gerald.coins(n, at)

func earn(p: float) -> void:
	p *= state.perk("spite")
	state.petty += p; gerald.since += p

func _meltdown(bonus: int) -> void:
	state.petty += bonus; hud.pop("MELTDOWN!", 110, Color("ff5a3a")); hud.pop("+%s petty points" % State.commas(bonus), 48, Color("ffcf4a"), Vector2(800, 480), 1.3)

func buy(what: String) -> bool:
	if not state.buy(what): return false
	player.speed = 5.0 * state.perk("shoes"); hands.equip(); bought.emit(what); return true

## Ringing pays a little, and more while he is hiding.
func _rang() -> void:
	var p := maxf(1, state.cap() * (.05 if gerald.away > 0 else .01)); state.petty += p; hud.pop("+%d" % p, 30, Color("ffcf4a"), Vector2(randf_range(700, 900), 520), .1)

func _unhandled_input(e: InputEvent) -> void:
	if shop.visible: return
	if e.is_action_pressed("ui_cancel"): Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif e is InputEventMouseButton and e.pressed and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED: Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif e is InputEventKey and e.pressed and not e.echo and e.physical_keycode == KEY_F11:
		var full := DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if full else DisplayServer.WINDOW_MODE_FULLSCREEN)
