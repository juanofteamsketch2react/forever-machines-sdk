extends ForeverGame
const TITLE = "Spaghetti Slurp"
const COMMAND = "SLURP!"
const VERB = "drag"
const BLURB = "One noodle, as long as a garden hose, from the plate to his lips. Trace it all the way without slipping off. Slurp responsibly."
const THOUGHTS = ["Every noodle is one noodle if you believe.", "The sauce on the shirt is a medal.", "Good manners end where a long noodle begins."]
const LENGTH = 5.5

var path := PackedVector2Array()
var prog := 0.0
var tol := 40.0
var off_t := 0.0
var on := false
const MOUTH := Vector2(270, 150)


func _build(g) -> void:
	tol = g.dial("Noodle width", 44.0, 24.0)
	var wig: float = g.dial("Wiggles", 70.0, 150.0)
	var turns: float = g.dial("Twists", 2.0, 4.0)
	var phase: float = g.roll(0.0, TAU)
	var start := Vector2(270, 850)
	for i in 61:
		var k := i / 60.0
		var y := lerpf(start.y, MOUTH.y + 30.0, k)
		var x := 270.0 + sin(k * TAU * turns * 0.5 + phase) * wig * sin(k * PI) + sin(k * 17.0 + phase) * 14.0
		path.append(Vector2(clampf(x, 60.0, 480.0), y))


func _nearest(p: Vector2, lo: int, hi: int) -> Array:
	var best := -1
	var bd := 1e9
	for i in range(maxi(0, lo), mini(path.size(), hi)):
		var d := path[i].distance_to(p)
		if d < bd:
			bd = d
			best = i
	return [best, bd]


func _tick(g, dt: float) -> void:
	if not g.down:
		on = false
		off_t = 0.0
		return
	var i := int(prog)
	var n := _nearest(g.pos, i - 2, i + 5)
	if n[1] < tol:
		if not on and g.pressed:
			g.sfx("pluck", 0, 0.4)
		on = true
		off_t = 0.0
		if n[0] > prog:
			if int(n[0] / 6) != int(prog / 6):
				g.sfx("blip", int(n[0] / 6), 0.35)
			prog = n[0]
	elif on:
		off_t += dt
		if off_t > 0.18:
			g.sfx("boing", -5)
			g.shake(8.0)
			g.lose("noodle snapped")
			return
	if prog >= path.size() - 1:
		g.sfx("burp", 3, 1.2)
		g.win()


func _draw_game(g) -> void:
	var s = g.skin
	g.bg(s.bg)
	# the plate
	g.ellipse(Vector2(270, 870), 200.0, 70.0, s.white)
	g.ellipse(Vector2(270, 870), 150.0, 48.0, s.white.darkened(0.08), false)
	g.blob(Vector2(250, 860), 40.0, s.accent, 0.2)
	# the face at the top, mouth puckered
	g.blob(Vector2(270, 80), 150.0, s.accent2.lightened(0.35), 0.02)
	g.eye(Vector2(220, 40), 20.0, path[int(prog)])
	g.eye(Vector2(320, 40), 20.0, path[int(prog)])
	g.ellipse(MOUTH, 30.0, 22.0, s.outline)
	# the noodle: eaten part gone, the rest still waiting
	var rest := path.slice(int(prog))
	if rest.size() >= 2:
		g.line(rest[0], rest[0], s.alt, 1.0)
		for k in rest.size() - 1:
			g.line(rest[k], rest[k + 1], s.outline, tol * 0.55 + 6.0)
		for k in rest.size() - 1:
			g.line(rest[k], rest[k + 1], s.alt, tol * 0.55)
	g.circle(path[int(prog)], 16.0, s.accent2 if on else s.white)


func _autoplay(g) -> Variant:
	var i := mini(int(prog) + 2, path.size() - 1)
	return {"down": true, "pos": g.pos.move_toward(path[i], 1100.0 / 60.0) if g.down else path[int(prog)]}
