class_name Quality extends Node
## Keeps the game smooth: draws the room a little smaller when the computer cannot keep up, and goes back when it can. The words on the screen stay sharp.

const STEPS := [[1.0, Viewport.MSAA_2X], [.85, Viewport.MSAA_2X], [.8, Viewport.MSAA_DISABLED], [.66, Viewport.MSAA_DISABLED]]
const SLOW := 1 / 50.0
const FAST := 1 / 58.0
var at := 0
var mean := 1 / 60.0
var bad := 0.0
var good := 0.0
var wait := 15.0  ## how long it has to go well before trying something better; longer each time that fails

func _process(dt: float) -> void: judge(dt)

func judge(dt: float) -> void:
	if dt > .25: return  # loading, or somebody moved the window
	mean = lerpf(mean, dt, 1 - exp(-dt * 2)); bad = bad + dt if mean > SLOW else 0.0; good = good + dt if mean < FAST else 0.0
	if bad > 1.5 and at < STEPS.size() - 1: _go(at + 1); wait = minf(wait * 2, 240)
	elif good > wait and at > 0: _go(at - 1)

func _go(k: int) -> void:
	at = k; bad = 0; good = 0; mean = 1 / 55.0; var v := get_viewport()
	if v: v.scaling_3d_scale = STEPS[k][0]; v.msaa_3d = STEPS[k][1]
