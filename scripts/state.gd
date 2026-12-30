class_name State extends RefCounted
## The numbers of a game in progress.

const ALL := 1_000_000
const GOALS := [50_000, 200_000, 500_000, 1_000_000]  ## pennies paid when each window is done
const KEEP := ["paid", "carried", "petty", "tool", "levels", "window", "seconds", "melts", "bonks", "rings"]
var window := 0       ## windows finished
var seconds := 0.0
var melts := 0
var bonks := 0
var rings := 0
var paid := 0
var carried := 0
var petty := 0.0
var tool := 0
var levels := {}

## One after another. "win" is how many windows must be paid before it is on sale.
const TOOLS := [
	{"name": "Bare Paws", "mesh": "paw_r", "joke": "Free. Like your weekend.", "cap": 5, "grab": 1, "cost": 0},
	{"name": "Used Sock", "mesh": "sock", "joke": "Slightly damp.", "cap": 30, "grab": 4, "cost": 40},
	{"name": "Bucket", "mesh": "bucket", "joke": "Now it's a lifestyle.", "cap": 120, "grab": 14, "cost": 1200},
	{"name": "Wheelbarrow", "mesh": "barrow", "joke": "Squeaks. On purpose.", "cap": 500, "grab": 60, "cost": 12000},
]
## Each level multiplies by "by"; the price grows by "up".
const ITEMS := {
	"paws": {"group": "you", "name": "Quick Paws", "mesh": "paw_r", "joke": "Raccoon hands. Raccoon rules.", "does": "Grab more at once", "cost": 30, "up": 3.6, "by": 1.3, "max": 6},
	"pockets": {"group": "you", "name": "Deep Pockets", "mesh": "i_pockets", "joke": "You jingle when you blink.", "does": "Carry more", "cost": 80, "up": 3.6, "by": 1.2, "max": 6},
	"shoes": {"group": "you", "name": "Comfy Shoes", "mesh": "i_shoes", "joke": "For the long walk to justice.", "does": "Walk faster", "cost": 60, "up": 4.0, "by": 1.1, "max": 5},
	"spite": {"group": "you", "name": "Pure Spite", "mesh": "i_spite", "joke": "Bottled fresh at the DMV.", "does": "More points per penny", "cost": 100, "up": 3.8, "by": 1.25, "max": 8},
	"bell": {"group": "you", "name": "Louder Bell", "mesh": "bell", "joke": "Ding. DING. DIIIING.", "does": "Ringing pays more", "cost": 150, "up": 4.5, "by": 2.0, "max": 6},
	"manners": {"group": "you", "name": "Bad Manners", "mesh": "stamp", "joke": "Per my last penny...", "does": "Bigger meltdown bonus", "cost": 400, "up": 4.0, "by": 1.3, "max": 6},
}
const GROUPS := {"tools": "TOOLS", "crew": "CREW", "truck": "TRUCK", "you": "YOU"}

func _init() -> void:
	for k in ITEMS: levels[k] = 0

static func keys(group: String) -> Array: return ITEMS.keys().filter(func(k): return ITEMS[k].group == group)

func perk(k: String) -> float: return pow(ITEMS[k].by, levels[k])
func gate(k: String) -> int: return (TOOLS[mini(tool + 1, TOOLS.size() - 1)] if k == "tool" else ITEMS[k]).get("win", 0)
func open(k: String) -> bool: return window >= gate(k) and (k == "tool" or not ITEMS[k].has("needs") or levels[ITEMS[k].needs] > 0)

## Price of the next step, or -1 when there is nothing left to buy.
func price(k: String) -> int:
	if k == "tool": return TOOLS[tool + 1].cost if tool + 1 < TOOLS.size() else -1
	return int(ITEMS[k].cost * pow(ITEMS[k].up, levels[k])) if levels[k] < ITEMS[k].max else -1

func can(k: String) -> bool: return price(k) >= 0 and open(k) and petty >= price(k)

func buy(k: String) -> bool:
	if not can(k): return false
	petty -= price(k)
	if k == "tool": tool += 1
	else: levels[k] += 1
	return true

## What one more level changes, for the shop.
func stat(k: String) -> String:
	if k == "tool":
		var t: Dictionary = TOOLS[mini(tool + 1, TOOLS.size() - 1)]; return "Carries %s" % commas(int(t.cap * perk("pockets")))
	var now := perk(k); var arrow := "" if price(k) < 0 else "  >  x%s" % num(now * ITEMS[k].by); return "x%s%s" % [num(now), arrow]

static func num(v: float) -> String: return "%.1f" % v if v < 10 else commas(int(v))

func fine() -> int: return ALL - paid
func cap() -> int: return int(TOOLS[tool].cap * perk("pockets"))
func grab() -> int: return ceili(TOOLS[tool].grab * perk("paws"))

static func dollars(cents: int) -> String: return "$" + commas(int(cents / 100.0)) + ".%02d" % (cents % 100)

static func commas(n: int) -> String:
	var s := str(n); var i := s.length() - 3
	while i > 0: s = s.insert(i, ","); i -= 3
	return s
