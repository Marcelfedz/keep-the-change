class_name Player extends Node3D
## First-person walking, jumping and looking. Collisions are simple shapes answered by the world.

const EYE := 1.55
const R := .35
var world: World
var hill: Heap
var speed := 5.0
var vel := Vector3.ZERO
var yaw := 0.0
var pitch := 0.0
var on_floor := true
var bob := 0.0
var cam := Camera3D.new()
## Set by bots and tests instead of the keyboard.
var sensitivity := .0024
var auto_move := Vector2.ZERO
var frozen := false
var nose := 0.0  ## how far the cart you push sticks out

func _ready() -> void:
	cam.fov = 75; cam.near = .03; cam.far = 80; cam.position.y = EYE; add_child(cam)

func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		look(yaw - e.relative.x * sensitivity, pitch - e.relative.y * sensitivity)

func look(y: float, p: float) -> void:
	yaw = wrapf(y, -PI, PI); pitch = clampf(p, -1.5, 1.5); rotation.y = yaw; cam.rotation.x = pitch

func look_to(p: Vector3) -> void:
	var d := p - cam.global_position; look(atan2(-d.x, -d.z), atan2(d.y, Vector2(d.x, d.z).length()))

func dir() -> Vector3: return -cam.global_transform.basis.z

func ground(p: Vector3) -> float: return maxf(world.floor_at(p), hill.height_at(p.x, p.z) - .12)

func _physics_process(dt: float) -> void:
	var i := auto_move
	if i == Vector2.ZERO and not frozen:
		i.x = float(Input.is_physical_key_pressed(KEY_D)) - float(Input.is_physical_key_pressed(KEY_A))
		i.y = float(Input.is_physical_key_pressed(KEY_W)) - float(Input.is_physical_key_pressed(KEY_S))
	i = i.limit_length()
	var want := (Basis(Vector3.UP, yaw) * Vector3(i.x, 0, -i.y)) * speed
	var k := 1.0 - exp(-dt * (14.0 if on_floor else 4.0))
	vel.x = lerpf(vel.x, want.x, k); vel.z = lerpf(vel.z, want.z, k); vel.y -= 18.0 * dt
	if on_floor and not frozen and Input.is_physical_key_pressed(KEY_SPACE): vel.y = 6.2; on_floor = false
	var p := world.push_out(position + Vector3(vel.x, 0, vel.z) * dt, R); p.y += vel.y * dt
	if nose > 0:
		var tip := p + Basis(Vector3.UP, yaw) * Vector3(0, 0, -nose); var out := world.push_out(tip, .45) - tip; p.x += out.x; p.z += out.z
	var g := ground(p)
	if p.y <= g or (on_floor and vel.y <= 0 and p.y < g + .3): p.y = lerpf(p.y, g, .5) if g > p.y + .02 and g < p.y + .5 else g; vel.y = 0; on_floor = true
	else: on_floor = false
	position = p
	var s := Vector2(vel.x, vel.z).length()
	bob += s * dt * 1.9; cam.position.y = EYE + (sin(bob * 2) * .035 * minf(1, s / 5) if on_floor else 0.0)
