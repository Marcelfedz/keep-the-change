class_name State extends RefCounted
## The numbers of a game in progress.

const ALL := 1_000_000
const GOALS := [50_000, 200_000, 500_000, 1_000_000]  ## pennies paid when each window is done
const KEEP := ["paid", "carried", "petty", "tool", "levels", "window", "facing", "hole", "in_truck", "seconds", "melts", "bonks", "rings"]
var window := 0       ## windows finished
var facing := 0       ## window you are being served at
var hole := -1        ## wall the truck came through
var seconds := 0.0
var melts := 0
var bonks := 0
var rings := 0
var paid := 0
var carried := 0
var in_truck := 0
var petty := 0.0
var tool := 0
var levels := {}

## One after another. "win" is how many windows must be paid before it is on sale.
const TOOLS := [
	{"name": "Bare Paws", "mesh": "paw_r", "joke": "Free. Like your weekend.", "cap": 5, "grab": 1, "cost": 0},
	{"name": "Used Sock", "mesh": "sock", "joke": "Slightly damp.", "cap": 20, "grab": 3, "cost": 40},
	{"name": "Bucket", "mesh": "bucket", "joke": "Now it's a lifestyle.", "cap": 60, "grab": 9, "cost": 450},
	{"name": "Wheelbarrow", "mesh": "barrow", "joke": "Squeaks. On purpose.", "cap": 200, "grab": 28, "cost": 5000},
	{"name": "Supercart", "mesh": "supercart", "joke": "Electric. 0 to petty in 2 seconds.", "cap": 600, "grab": 80, "cost": 40000, "speed": 1.7},
	{"name": "Penny Vac", "mesh": "vac", "joke": "Sucks. Then blows.", "cap": 1300, "grab": 75, "cost": 240000, "speed": 1.15, "win": 2},
]
## Each level multiplies by "by"; the price grows by "up".
const ITEMS := {
	"pigeon": {"group": "crew", "name": "Pigeon", "mesh": "pigeon", "joke": "Works for crumbs. Has a union.", "does": "Fly pennies to the window", "cost": 60, "up": 1.75, "max": 8, "carry": 4, "pace": 4.5},
	"grandma": {"group": "crew", "name": "Grandma", "mesh": "grandma", "joke": "She has all day. And a handbag.", "does": "Carries pennies, slowly, with love", "cost": 600, "up": 1.8, "max": 6, "carry": 22, "pace": 1.7},
	"intern": {"group": "crew", "name": "Intern", "mesh": "intern", "joke": "Paid in experience.", "does": "Runs pennies around in a box", "cost": 3500, "up": 1.8, "max": 6, "carry": 60, "pace": 3.8},
	"robot": {"group": "crew", "name": "PENNY-9000", "mesh": "robot", "joke": "It has read the fine print. All of it.", "does": "Never stops. Never blinks.", "cost": 32000, "up": 1.8, "max": 5, "carry": 220, "pace": 4.0, "win": 1},
	"alien": {"group": "crew", "name": "Alien", "mesh": "alien", "joke": "Came for our leader. Got a queue number.", "does": "Beams pennies up. Beams them out.", "cost": 200000, "up": 1.9, "max": 4, "carry": 900, "pace": 5.0, "win": 2},
	"mothership": {"group": "crew", "name": "Mother Ship", "mesh": "mothership", "joke": "The roof was only a suggestion.", "does": "Drinks the heap. Shoots the Director.", "cost": 300000, "up": 1.7, "max": 3, "win": 3},
	"coffee": {"group": "crew", "name": "Free Coffee", "mesh": "i_coffee", "joke": "Decaf is a crime here.", "does": "Everyone moves faster", "cost": 2500, "up": 3.5, "by": 1.12, "max": 6},
	"truck": {"group": "truck", "name": "Dump Truck", "mesh": "dumper", "joke": "Indoors. Yes. Indoors.", "does": "Fill it, press E, enjoy", "cost": 9000, "up": 1.0, "by": 1.0, "max": 1},
	"bed": {"group": "truck", "needs": "truck", "name": "Bigger Bed", "mesh": "i_bed", "joke": "Suspension not included.", "does": "The truck holds more", "cost": 8000, "up": 3.0, "by": 1.7, "max": 6},
	"bulk": {"group": "truck", "needs": "truck", "name": "Bulk Discount", "mesh": "i_bulk", "joke": "You pay more. That's the discount.", "does": "Truck pennies give more points", "cost": 18000, "up": 3.2, "by": 1.12, "max": 6},
	"nephew": {"group": "truck", "needs": "truck", "name": "The Nephew", "mesh": "i_nephew", "joke": "He's nine. He's insured.", "does": "Sends the truck when it is full", "cost": 60000, "up": 1.0, "by": 1.0, "max": 1},
	"magnet": {"group": "truck", "needs": "truck", "name": "Giant Magnet", "mesh": "magnet", "joke": "Pennies aren't magnetic. Shh.", "does": "Feeds the truck on its own", "cost": 50000, "up": 2.7, "by": 1.45, "max": 6, "win": 1},
	"turbo": {"group": "truck", "needs": "truck", "name": "Nitro", "mesh": "i_turbo", "joke": "For a nine metre trip.", "does": "Faster truck and magnet", "cost": 30000, "up": 3.2, "by": 1.15, "max": 5},
	"paws": {"group": "you", "name": "Quick Paws", "mesh": "paw_r", "joke": "Raccoon hands. Raccoon rules.", "does": "Grab more at once", "cost": 30, "up": 4.2, "by": 1.18, "max": 7},
	"pockets": {"group": "you", "name": "Deep Pockets", "mesh": "i_pockets", "joke": "You jingle when you blink.", "does": "Carry more", "cost": 80, "up": 4.2, "by": 1.12, "max": 7},
	"shoes": {"group": "you", "name": "Comfy Shoes", "mesh": "i_shoes", "joke": "For the long walk to justice.", "does": "Walk faster", "cost": 60, "up": 5, "by": 1.07, "max": 6},
	"spite": {"group": "you", "name": "Pure Spite", "mesh": "i_spite", "joke": "Bottled fresh at the DMV.", "does": "More points per penny", "cost": 100, "up": 4.2, "by": 1.13, "max": 7},
	"bell": {"group": "you", "name": "Louder Bell", "mesh": "bell", "joke": "Ding. DING. DIIIING.", "does": "Ringing pays more", "cost": 150, "up": 6, "by": 2.0, "max": 6},
	"manners": {"group": "you", "name": "Bad Manners", "mesh": "stamp", "joke": "Per my last penny...", "does": "Bigger meltdown bonus", "cost": 400, "up": 5, "by": 1.2, "max": 6},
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

## Two of each at most. From the third level on nobody else comes: those two carry more, and dress better.
static func heads(level: int) -> int: return mini(level, 2)
## What each of them carries at a level, and what they carry between them.
static func load_of(k: String, level: int) -> int: return ceili(ITEMS[k].carry * level / float(maxi(1, heads(level))))
static func team(k: String, level: int) -> int: return load_of(k, level) * heads(level)

## What one more level changes, for the shop.
func stat(k: String) -> String:
	if k == "tool":
		var t: Dictionary = TOOLS[mini(tool + 1, TOOLS.size() - 1)]; return "Carries %s" % commas(int(t.cap * perk("pockets")))
	if ITEMS[k].has("carry"):
		if levels[k] == 0: return "Carries %s a trip" % commas(ITEMS[k].carry)
		return "%s > %s a trip" % [commas(team(k, levels[k])), commas(team(k, levels[k] + 1))] if price(k) > 0 else "%s a trip" % commas(team(k, levels[k]))
	if k == "bed": return "Holds %s%s" % [commas(int(1500 * perk(k))), "  >  %s" % commas(int(1500 * perk(k) * ITEMS[k].by)) if price(k) > 0 else ""]
	if k == "mothership": return "%s a gulp" % commas(MotherShip.LOADS[mini(levels[k], 2)])
	if ITEMS[k].max == 1: return "One is plenty"
	var now := perk(k); var arrow := "" if price(k) < 0 else "  >  x%s" % num(now * ITEMS[k].by); return "x%s%s" % [num(now), arrow]

static func num(v: float) -> String: return "%.1f" % v if v < 10 else commas(int(v))

## What this window still needs, and how much of it is done.
func need() -> int: return GOALS[facing] - (GOALS[facing - 1] if facing > 0 else 0)

## Pennies that have gone into the office you are paying at.
func here() -> int: return paid - (GOALS[facing - 1] if facing > 0 else 0)
func fine() -> int: return ALL - paid
func cap() -> int: return int(TOOLS[tool].cap * perk("pockets"))
func grab() -> int: return ceili(TOOLS[tool].grab * perk("paws"))

static func dollars(cents: int) -> String: return "$" + commas(int(cents / 100.0)) + ".%02d" % (cents % 100)

static func commas(n: int) -> String:
	var s := str(n); var i := s.length() - 3
	while i > 0: s = s.insert(i, ","); i -= 3
	return s
