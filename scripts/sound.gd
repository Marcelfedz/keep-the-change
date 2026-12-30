class_name Sound extends Node
## Listens to the game and plays things. Nobody else touches audio.

var game: Node3D
var streams := {}
var flat: Array[AudioStreamPlayer] = []
var spots: Array[AudioStreamPlayer3D] = []
var music := AudioStreamPlayer.new()
var last := {}
var streak := 0
var streak_t := 0.0
var step := 0
var stride := 0.0
var talk := 0.0
var talk_t := 0.0
var played := {}  ## counts, for the tests

func _ready() -> void:
	for f in ResourceLoader.list_directory("res://audio"):
		var stem := f.get_basename(); var kind := stem.rstrip("0123456789")
		if stem == "music": continue
		if not streams.has(kind): streams[kind] = []
		streams[kind].append(load("res://audio/" + f))
	for b in ["Music", "Effects"]: AudioServer.add_bus(); AudioServer.set_bus_name(AudioServer.bus_count - 1, b)
	for i in 14: var p := AudioStreamPlayer.new(); p.bus = "Effects"; add_child(p); flat.append(p)
	for i in 14: var p := AudioStreamPlayer3D.new(); p.bus = "Effects"; p.unit_size = 6; p.max_distance = 45; add_child(p); spots.append(p)
	var m: AudioStreamOggVorbis = load("res://audio/music.ogg"); m.loop = true; music.stream = m; music.bus = "Music"; music.volume_db = -13; add_child(music); music.play()
	game.grabbed.connect(func(_n): if game.hands.sucks(): play("suck", -7, randf_range(.95, 1.05), .16) else: play("grab", -5))
	game.hands.clinked.connect(func(l: float): play("clink", -15, .85 + .75 * l, .035))
	game.hands.filled.connect(func(): play("full", -5))
	game.thrown.connect(func(_n): if game.hands.sucks(): play("blow", -7, 1.0, .14) else: play("throw", -11, 1.0, .06))
	game.lucky.popped.connect(func(at: Vector3): spot("lucky", at, -8, 1.3))
	game.lucky.taken.connect(func(w: String): play("lucky", 0); if w == "frenzy": game.gerald.speak(Lines.pick("frenzy"), true))
	game.truck.sent.connect(func(): spot("horn", game.truck.position, 2); spot("engine", game.truck.position, 2))
	game.overtime.started.connect(func(): play("overtime", -1))
	game.truck.crashed.connect(func(at: Vector3): spot("crash", at, 6); play("crash", -9, .8))
	game.truck.fitted.connect(func(at: Vector3): spot("fit", at, 2))
	game.crew.ship.landed.connect(func(): play("crash", 2, .7); play("horn", -3, .5))
	game.crew.ship.beamed.connect(func(at: Vector3): spot("beam", at, 3, .55))
	game.crew.ship.fired.connect(func(at: Vector3): spot("blow", at, 1, randf_range(.7, .8)))
	game.truck.beeped.connect(func(): spot("reverse", game.truck.position, -4))
	game.truck.clanked.connect(func(at: Vector3): spot("clank", at, -4, randf_range(.9, 1.1), .1))
	game.truck.tipped.connect(func(_n): spot("engine", game.truck.position, 0, 1.1))
	game.coins.loaded.connect(func(_n, at: Vector3): spot("coin", at, -10, randf_range(.7, .9), .04))
	game.rang.connect(func(): spot("bell", Gerald.BELL, 0, randf_range(.98, 1.03)))
	game.bought.connect(func(_w): play("buy", -4))
	game.shop.refused.connect(func(): play("nope", -8))
	game.coins.paid.connect(_paid)
	game.coins.landed.connect(func(at: Vector3, v: float): if v > 1.2: spot("coin", at, clampf(-18 + v * 1.6, -18, -5), randf_range(.9, 1.12), .035))
	game.coins.bonked.connect(func(at: Vector3): spot("bonk", at, -3, randf_range(.9, 1.15), .07))
	game.gerald.says.connect(func(t: String): talk = minf(2.2, t.length() * .045))
	game.gerald.meltdown.connect(func(_b): play("meltdown", -2); get_tree().create_timer(.75, false).timeout.connect(func(): spot("shutter", Vector3(0, 3, -3), 0)))
	game.gerald.reopened.connect(func(): spot("shutter", Vector3(0, 3, -3), -5, 1.25))

func _pick(k: String, gap: float) -> AudioStream:
	var now := Time.get_ticks_msec() * .001
	if now - last.get(k, -9.0) < gap: return null
	last[k] = now; played[k] = played.get(k, 0) + 1; return (streams[k] as Array).pick_random()

func play(k: String, db := 0.0, pitch := 1.0, gap := 0.0) -> void:
	var s := _pick(k, gap)
	if s: for p in flat: if not p.playing: p.stream = s; p.volume_db = db; p.pitch_scale = pitch; p.play(); return

func spot(k: String, at: Vector3, db := 0.0, pitch := 1.0, gap := 0.0) -> void:
	var s := _pick(k, gap)
	if s: for p in spots: if not p.playing: p.stream = s; p.position = at; p.volume_db = db; p.pitch_scale = pitch; p.play(); return

## Paying without a pause climbs a scale.
func _paid(_n: int, _at: Vector3) -> void:
	streak = mini(streak + 1, 23) if streak_t > 0 else 0; streak_t = .6
	var note: int = [0, 2, 4, 7, 9][streak % 5] + 12 * int(streak / 5.0); play("pay", -8, .8 * pow(2, minf(note, 26) / 12.0), .045)

func _process(dt: float) -> void:
	streak_t -= dt; talk -= dt; talk_t -= dt; var g: Gerald = game.gerald; var p: Player = game.player
	if talk > 0 and talk_t <= 0: talk_t = randf_range(.08, .13); spot("talk", g.position + Vector3(0, 3, 0), -2 + g.anger * .05, g.rig.voice * (1 + g.anger * .0045 + randf_range(-.06, .06)))
	if p.on_floor: stride += Vector2(p.vel.x, p.vel.z).length() * dt
	if stride > 1.9: stride = 0; play("crunch" if game.hill.height_at(p.position.x, p.position.z) > .05 else "step", -9, randf_range(.92, 1.08))
	if game.truck.state == Truck.TIP and game.state.in_truck > 0: spot("pour", Vector3(5, 2, -3), 0, randf_range(.9, 1.1), .35)
	for h in game.crew.staff:
		if h.kind == "alien" and h.state == Crew.GRAB and h.t < .1: spot("beam", h.node.position, -6, randf_range(.9, 1.1), .3)
		elif h.kind == "pigeon" and randf() < dt * .04: spot("coo", h.node.position, -8, randf_range(.9, 1.2), .5)
	music.pitch_scale = lerpf(music.pitch_scale, 1 + g.anger * .0014 + (.18 if game.lucky.frenzy > 0 else 0.0) + (.1 if game.overtime.on() else 0.0), dt * 2)
