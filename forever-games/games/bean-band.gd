extends ForeverGame
const TITLE = "Bean Band"
const COMMAND = "TOOT!"
const VERB = "tap"
const BLURB = "The marching band lost its tuba player, so you're filling in with what you had for lunch. Tap each bean as it hits the line."
const THOUGHTS = ["Rhythm is just a fart with good timing.", "Every band needs a low end.", "The conductor pretends not to notice. The conductor notices."]
const LENGTH = 5.5

var notes := []
var window := 0.12
var strict := false
var travel := 300.0
var hits := 0
var bounce := 0.0
const LINE_X := 120.0
const LANE_Y := 560.0


func _build(g) -> void:
	window = g.dial("Window", 0.14, 0.07)
	strict = g.dial("Strict", 0.0, 1.0) > 0.45
	travel = g.dial("Tempo", 280.0, 420.0)
	var n: int = g.dial_int("Beats", 4, 6)
	var beat: float = g.variant([0.5, 0.6, 0.45])
	var at := 1.1
	for i in n:
		if at > LENGTH - 0.5:
			break
		notes.append({"at": at, "hit": false})
		at += beat * (2.0 if g.chance(0.25) else 1.0)


func _x(note: Dictionary, tt: float) -> float:
	return LINE_X + (float(note.at) - tt) * travel


func _tick(g, dt: float) -> void:
	bounce = maxf(0.0, bounce - dt * 4.0)
	if g.pressed:
		var best = null
		var bd := window
		for n in notes:
			var off := absf(float(n.at) - g.t)
			if not n.hit and off <= bd:
				bd = off
				best = n
		if best != null:
			best.hit = true
			hits += 1
			bounce = 1.0
			g.sfx("fart", hits % 5, 1.1)
			g.burst(Vector2(LINE_X, LANE_Y), Color(0.6, 0.75, 0.3), 8, 200.0)
		elif strict:
			g.sfx("honk", 0)
			g.lose("off the beat")
			return
		else:
			g.sfx("blip", 0, 0.3)
	for n in notes:
		if not n.hit and g.t - float(n.at) > window:
			g.sfx("honk", -3)
			g.lose("missed a toot")
			return
	if hits == notes.size():
		g.win()


func _draw_game(g) -> void:
	var s = g.skin
	g.bg(s.bg)
	# the parade crowd
	for i in 9:
		g.circle(Vector2(30 + i * 60, 200 + (i % 2) * 20 + g.wiggle(2.0, 6.0, i)), 34.0, s.dim.lightened(0.15), false)
	# the lane and the line
	g.box(Rect2(-20, LANE_Y - 50, 600, 100), s.fill, 50.0)
	g.ring(Vector2(LINE_X, LANE_Y), 46.0, s.accent, 8.0)
	for n in notes:
		if n.hit:
			continue
		var x := _x(n, g.t)
		if x < 600.0:
			g.ellipse(Vector2(x, LANE_Y), 30.0, 20.0, Color(0.6, 0.35, 0.2), true, 0.4)
			g.circle(Vector2(x - 8, LANE_Y - 6), 5.0, Color(1, 1, 1, 0.5), false)
	# you, the tuba-less tuba player, from behind, bouncing with each toot
	var y := 780.0 - bounce * 20.0
	g.box(Rect2(60, y, 140, 200), s.accent2, 40.0)
	g.circle(Vector2(100, y + 160), 50.0, s.accent2.darkened(0.15))
	g.circle(Vector2(160, y + 160), 50.0, s.accent2.darkened(0.15))
	g.circle(Vector2(130, y - 40), 50.0, s.accent.lightened(0.4))
	g.box(Rect2(80, y - 100, 100, 30), s.alt, 8.0)
	if bounce > 0.3:
		g.blob(Vector2(130, y + 240), 40.0 * bounce, Color(0.6, 0.75, 0.3, 0.7), 0.3, false)


func _autoplay(g) -> Variant:
	if g.down:
		return null
	for n in notes:
		var ahead: float = float(n.at) - g.t
		if not n.hit and ahead <= window * 0.4 and ahead >= -window * 0.5:
			return {"tap": Vector2(270, 700)}
	return null
