class_name State extends RefCounted
## The numbers of a game in progress.

const ALL := 1_000_000
var paid := 0
var carried := 0
var petty := 0.0

func fine() -> int: return ALL - paid
func cap() -> int: return 5
func grab() -> int: return 1

static func dollars(cents: int) -> String: return "$" + commas(int(cents / 100.0)) + ".%02d" % (cents % 100)

static func commas(n: int) -> String:
	var s := str(n); var i := s.length() - 3
	while i > 0: s = s.insert(i, ","); i -= 3
	return s
