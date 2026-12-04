class_name FGRng
extends RefCounted
## mulberry32 and FNV-1a hash32, bit for bit the same as Forever Machines' catalog.js, on 32-bit unsigned ints.

const M := 0xFFFFFFFF

var a: int


func _init(s: int = 1) -> void:
	a = s & M


## Math.imul: the low 32 bits of x * y, without overflowing 64-bit ints.
static func imul(x: int, y: int) -> int:
	x &= M
	y &= M
	var lo := (x & 0xFFFF) * y
	var hi := ((x >> 16) * y) & 0xFFFF
	return (lo + (hi << 16)) & M


static func hash32(s: String) -> int:
	var h := 2166136261
	for i in s.length():
		h ^= s.unicode_at(i)
		h = imul(h, 16777619)
	return h & M


## The next number in [0, 1).
func next() -> float:
	a = (a + 0x6d2b79f5) & M
	var t := imul(a ^ (a >> 15), 1 | a)
	t = ((t + imul(t ^ (t >> 7), 61 | t)) & M) ^ t
	return float((t ^ (t >> 14)) & M) / 4294967296.0


func between(lo: float, hi: float) -> float:
	return lo + (hi - lo) * next()


## An int in [lo, hi], both included.
func int_between(lo: int, hi: int) -> int:
	return lo + int(floor(next() * float(hi - lo + 1)))


func chance(p: float) -> bool:
	return next() < p


func pick(arr: Array) -> Variant:
	if arr.is_empty():
		return null
	return arr[int(floor(next() * arr.size()))]


func sign1() -> float:
	return -1.0 if next() < 0.5 else 1.0
