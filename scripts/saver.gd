class_name Saver extends Node
## Saves every ten seconds, on every purchase and on closing. Coins on the floor go back to the heap.

var game: Node3D
var path := "user://keep_the_change.json"
var t := 0.0

func _process(dt: float) -> void:
	t += dt
	if t > 10: t = 0; save()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST: save()

func save() -> void:
	if game.dev.active and not path.contains("test"): return
	var s: State = game.state; var d := {"v": 1, "hill": pack(game.hill), "office": pack(game.office)}
	for k in State.KEEP: d[k] = s.get(k)
	var f := FileAccess.open(path + ".tmp", FileAccess.WRITE)
	if f == null: push_warning("cannot save"); return
	f.store_string(JSON.stringify(d)); f.close()
	DirAccess.rename_absolute(path + ".tmp", path)

func pack(h: Heap) -> String: return Marshalls.raw_to_base64(h.h.to_byte_array().compress(FileAccess.COMPRESSION_ZSTD))

## Returns false, leaving a new game, when there is nothing usable to load.
func restore() -> bool:
	if not FileAccess.file_exists(path): return false
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not (d is Dictionary and d.has_all(["paid", "carried", "hill", "office"])): push_warning("save not readable, starting over"); DirAccess.copy_absolute(path, path + ".broken"); return false
	var s: State = game.state
	for k in State.KEEP:
		if not d.has(k): continue
		if k == "levels": for q in s.levels: s.levels[q] = clampi(int(d.levels.get(q, 0)), 0, State.ITEMS[q].max)
		else: s.set(k, d[k])
	s.tool = clampi(s.tool, 0, State.TOOLS.size() - 1); s.paid = clampi(s.paid, 0, State.ALL); s.carried = clampi(s.carried, 0, State.ALL - s.paid); s.in_truck = clampi(s.in_truck, 0, State.ALL - s.paid - s.carried)
	unpack(game.hill, d.hill, State.ALL - s.paid - s.carried - s.in_truck); unpack(game.office, d.office, s.paid); return true

## The count is what matters: heights are scaled to match it.
func unpack(h: Heap, b64: String, n: int) -> void:
	var size := h.h.size() * 4; var a := Marshalls.base64_to_raw(b64).decompress(size, FileAccess.COMPRESSION_ZSTD).to_float32_array(); var sum := 0.0
	for q in a: sum += q
	if a.size() != h.h.size() or sum <= 0 or is_nan(sum): h.h.fill(0); h.total = 0; h.add(Vector3(h.origin.x + h.nx * Heap.CELL / 2, 0, h.origin.y + h.nz * Heap.CELL / 2), n); return
	h.total = n; var k := n * h.vol / (Heap.CELL * Heap.CELL) / sum
	for i in a.size(): a[i] *= k
	h.h = a; h.dirty = true

func wipe() -> void:
	if FileAccess.file_exists(path): DirAccess.remove_absolute(path)
