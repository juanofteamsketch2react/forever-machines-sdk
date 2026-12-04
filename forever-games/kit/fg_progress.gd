class_name FGProgress
extends RefCounted
## What this player has done: cleared levels with their stars and points, fails (for Assist), a best Forever run,
## a silly nickname and an anonymous player id. Kept in user:// (IndexedDB in the web export).

const PATH := "user://progress.json"

var data := {"cleared": {}, "fails": {}, "best_forever": 0, "nick": "", "player": "", "nick_rolls": 0}


static func open() -> FGProgress:
	var p := FGProgress.new()
	if FileAccess.file_exists(PATH):
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		if parsed is Dictionary:
			for k in parsed:
				p.data[k] = parsed[k]
	if String(p.data.player) == "":
		var c := Crypto.new()
		p.data.player = c.generate_random_bytes(16).hex_encode()
	if String(p.data.nick) == "":
		p.reroll_nick()
	p.save()
	return p


func save() -> void:
	var f := FileAccess.open(PATH, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(data))


func reroll_nick() -> void:
	data.nick_rolls = int(data.get("nick_rolls", 0)) + 1
	var r := FGRng.new(FGRng.hash32(String(data.player) + ":" + str(data.nick_rolls)))
	data.nick = FGNames.nickname(r)
	save()


func nick() -> String:
	return String(data.nick)


func player() -> String:
	return String(data.player)


func cleared(number: int) -> bool:
	return data.cleared.has(str(number))


func stars(number: int) -> int:
	return int(data.cleared.get(str(number), {}).get("stars", 0))


func points(number: int) -> int:
	return int(data.cleared.get(str(number), {}).get("points", 0))


func fails(number: int) -> int:
	return int(data.fails.get(str(number), 0))


## Level 1 is always open; Level N opens when N-1 is cleared; a secret level opens when the level before it is.
func unlocked(level: Dictionary) -> bool:
	if bool(level.get("secret", false)):
		return cleared(int(level.after))
	var n := int(level.number)
	return n == 1 or cleared(n - 1)


func record_clear(number: int, st: int, pts: int) -> void:
	var key := str(number)
	var old: Dictionary = data.cleared.get(key, {})
	data.cleared[key] = {"stars": maxi(st, int(old.get("stars", 0))), "points": maxi(pts, int(old.get("points", 0)))}
	data.fails.erase(key)
	save()


func record_fail(number: int) -> int:
	var key := str(number)
	data.fails[key] = int(data.fails.get(key, 0)) + 1
	save()
	return int(data.fails[key])


func record_forever(score: int) -> bool:
	var better := score > int(data.best_forever)
	if better:
		data.best_forever = score
		save()
	return better


## The highest level number this player can play (the glowing one on the road).
func frontier(levels: Array) -> int:
	var n := 1
	for l in levels:
		if unlocked(l):
			n = maxi(n, int(l.number))
	return n
