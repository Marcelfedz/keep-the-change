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
	for v in String(args.views).split(";"):
		var f := v.split_floats(","); var c: Camera3D = game.player.cam
		game.player.position = Vector3(f[0], f[1] - Player.EYE, f[2]); c.position.y = Player.EYE; game.player.look(deg_to_rad(f[3]), deg_to_rad(f[4]))
		for k in 12: await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("res://shots/%s%d.png" % [args.get("name", "view"), i]); i += 1
	print("[views] ", i, " fps ", Engine.get_frames_per_second(), " draws ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), " tris ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)); get_tree().quit()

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
