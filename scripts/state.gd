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
var levels := {"paws": 0, "pockets": 0, "shoes": 0, "spite": 0}

const TOOLS := [
	{"name": "Bare Paws", "joke": "Free. Like your weekend.", "cap": 5, "grab": 1, "cost": 0},
	{"name": "Used Sock", "joke": "Slightly damp.", "cap": 30, "grab": 4, "cost": 40},
	{"name": "Bucket", "joke": "Now it's a lifestyle.", "cap": 120, "grab": 14, "cost": 1200},
	{"name": "Wheelbarrow", "joke": "Squeaks. On purpose.", "cap": 500, "grab": 60, "cost": 12000},
]
## Each level multiplies by "by"; the price grows by "up".
const PERKS := {
	"paws": {"name": "Quick Paws", "does": "Grab faster", "cost": 30, "up": 3.6, "by": 1.3, "max": 6},
	"pockets": {"name": "Deep Pockets", "does": "Carry more", "cost": 80, "up": 3.6, "by": 1.2, "max": 6},
	"shoes": {"name": "Comfy Shoes", "does": "Walk faster", "cost": 60, "up": 4.0, "by": 1.1, "max": 5},
	"spite": {"name": "Pure Spite", "does": "More points", "cost": 100, "up": 3.8, "by": 1.25, "max": 6},
}

func perk(k: String) -> float: return pow(PERKS[k].by, levels[k])

## Price of the next step, or -1 when there is nothing left to buy.
func price(k: String) -> int:
	if k == "tool": return TOOLS[tool + 1].cost if tool + 1 < TOOLS.size() else -1
	return int(PERKS[k].cost * pow(PERKS[k].up, levels[k])) if levels[k] < PERKS[k].max else -1

func can(k: String) -> bool: return price(k) >= 0 and petty >= price(k)

func buy(k: String) -> bool:
	if not can(k): return false
	petty -= price(k)
	if k == "tool": tool += 1
	else: levels[k] += 1
	return true

func fine() -> int: return ALL - paid
func cap() -> int: return int(TOOLS[tool].cap * perk("pockets"))
func grab() -> int: return ceili(TOOLS[tool].grab * perk("paws"))

static func dollars(cents: int) -> String: return "$" + commas(int(cents / 100.0)) + ".%02d" % (cents % 100)

static func commas(n: int) -> String:
	var s := str(n); var i := s.length() - 3
	while i > 0: s = s.insert(i, ","); i -= 3
	return s
