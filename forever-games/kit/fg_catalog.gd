class_name FGCatalog
extends RefCounted
## The catalog: which microgame is Level N, with its name, skin, difficulty and speed. A pure function of the registry
## and the date, ported from Forever Machines' catalog.js, so every player meets the same Level N forever.
##
## One birth every Monday at registry.birth.time UTC (no time zones in Godot: UTC keeps it identical in every export).
## A species debuts at its `debut` index; every other week brings back an older species as a seeded variation,
## harder each time it returns. Bonus drops become secret levels beside the road.

const WEEK_MS := 7 * 86400000
const BONUS_BASE := 500
const HALVES := ["½", "¾", "⅞"]


static func epoch_ms(reg: Dictionary) -> int:
	var b: Dictionary = reg.get("birth", {})
	var parts := String(b.get("time", "05:00")).split(":")
	var hh := int(parts[0]) if parts.size() > 0 else 0
	var mm := int(parts[1]) if parts.size() > 1 else 0
	var day := int(Time.get_unix_time_from_datetime_string(String(reg.get("epoch", "2026-12-07")) + "T00:00:00"))
	return day * 1000 + (hh * 60 + mm) * 60000


## births since genesis at instant ms
static func weeks_at(reg: Dictionary, ms: int) -> int:
	return maxi(0, int(floor(float(ms - epoch_ms(reg)) / WEEK_MS)))


## when birth k happens (k = 1 is the first after genesis)
static func born_at(reg: Dictionary, k: int) -> int:
	return epoch_ms(reg) + k * WEEK_MS


## How hard the k-th appearance of a species is: a debut teaches (0.1); each return is harder, never past 0.85.
static func difficulty_for(appearance: int) -> float:
	if appearance <= 0:
		return 0.1
	return 0.85 - 0.75 * pow(0.68, appearance)


## The stage's base speed: a returning species also comes back faster.
static func speed_for(appearance: int) -> float:
	return 1.0 + 0.1 * mini(appearance, 5)


static func now_ms() -> int:
	return int(Time.get_unix_time_from_system() * 1000.0)


static func build(reg: Dictionary, now: int) -> Dictionary:
	var weeks := weeks_at(reg, now)
	var genesis := int(reg.get("genesis", 1))
	var count := genesis + weeks
	var species: Array = reg.get("archetypes", []).duplicate()
	species.sort_custom(func(x, y): return int(x.debut) < int(y.debut) or (int(x.debut) == int(y.debut) and String(x.id) < String(y.id)))
	var levels := []
	var recent := []
	var seen := {}
	var prev_skin := ""
	for i in count:
		var lseed := FGRng.hash32("forever-games:%d" % i)
		var r := FGRng.new(lseed)
		var arch: Dictionary = {}
		for a in species:
			if int(a.debut) == i:
				arch = a
				break
		var original := not arch.is_empty()
		if not original:
			var older := species.filter(func(a): return int(a.debut) < i)
			if older.is_empty():
				older = species.slice(0, 1)
			var pool := older.filter(func(a): return not recent.has(a.id))
			if pool.is_empty():
				pool = older
			# the species seen least so far comes back first, so every one returns before any returns twice
			var least := 1 << 30
			for a in pool:
				least = mini(least, int(seen.get(a.id, 0)))
			var fewest := pool.filter(func(a): return int(seen.get(a.id, 0)) == least)
			arch = fewest[int(floor(r.next() * fewest.size()))]
		recent.append(arch.id)
		if recent.size() > mini(4, species.size() - 1):
			recent.pop_front()
		var appearance := int(seen.get(arch.id, 0))
		seen[arch.id] = appearance + 1

		var title := String(arch.get("title", arch.id))
		var lname := title if original else FGNames.variation(title, appearance, r)
		var skin: FGSkins.Skin = null
		if original and arch.has("theme") and FGSkins.by_name(String(arch.theme)) != null:
			skin = FGSkins.by_name(String(arch.theme))
		elif r.next() < 0.3:
			skin = FGSkins.mutant(r)
		else:
			var opts := FGSkins.curated_names().filter(func(n): return n != prev_skin)
			skin = FGSkins.by_name(opts[int(floor(r.next() * opts.size()))])
		prev_skin = skin.name
		var thoughts: Array = arch.get("thoughts", [""])
		if thoughts.is_empty():
			thoughts = [""]
		var thought: String = thoughts[0] if original else thoughts[int(floor(r.next() * thoughts.size()))]
		var d := difficulty_for(appearance)
		if not original:
			d = clampf(d + (r.next() - 0.5) * 0.06, 0.05, 0.9)
		var born := epoch_ms(reg) if i < genesis else born_at(reg, i - genesis + 1)
		levels.append({"i": i, "number": i + 1, "no": "%03d" % (i + 1), "seed": lseed, "species": arch, "original": original,
			"name": lname, "skin": skin, "thought": thought, "born": born, "appearance": appearance,
			"difficulty": d, "speed": speed_for(appearance), "secret": false})

	var next := {"at": born_at(reg, weeks + 1), "kind": "birth", "number": count + 1}
	var secrets := []
	var per := {}
	var bonus: Array = reg.get("bonus", [])
	for k in bonus.size():
		var b: Dictionary = bonus[k]
		var at := int(Time.get_unix_time_from_datetime_string(String(b.get("dropped", "2999-01-01T00:00:00")).substr(0, 19))) * 1000
		if at > now and at < int(next.at) and b.has("file"):
			next = {"at": at, "kind": "bonus", "number": -1}
		if at > now or not b.has("file"):
			continue
		var after := genesis + weeks_at(reg, at)
		var m := int(per.get(after, 0)) + 1
		per[after] = m
		var bseed := FGRng.hash32("bonus:" + String(b.id))
		var bskin := FGSkins.by_name(String(b.get("theme", "")))
		if bskin == null:
			bskin = FGSkins.by_name(FGSkins.ORDER[bseed % FGSkins.ORDER.size()])
		var bthoughts: Array = b.get("thoughts", [""])
		secrets.append({"i": BONUS_BASE + k, "number": BONUS_BASE + k + 1,
			"no": "%03d%s" % [after, HALVES[m - 1] if m <= HALVES.size() else "+%d" % m],
			"seed": bseed, "species": b, "original": true, "name": String(b.get("title", b.id)), "skin": bskin,
			"thought": String(bthoughts[0]) if not bthoughts.is_empty() else "", "born": at, "appearance": 0,
			"difficulty": 0.35, "speed": 1.1, "secret": true, "after": after})
	return {"levels": levels, "secrets": secrets, "count": count, "weeks": weeks, "next": next}


## Every species file the catalog needs.
static func species_files(reg: Dictionary) -> Array:
	var out := []
	for a in reg.get("archetypes", []):
		out.append(String(a.file))
	for b in reg.get("bonus", []):
		if b.has("file"):
			out.append(String(b.file))
	return out
