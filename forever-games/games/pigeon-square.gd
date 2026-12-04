extends ForeverGame
const TITLE = "Pigeon Square"
const COMMAND = "DODGE!"
const VERB = "drag"
const BLURB = "A bald man, a sunny square, and a flock of pigeons with excellent aim. Drag him out of the way until the bus comes."
const THOUGHTS = ["They say it's good luck. They say that to make you feel better.", "A pigeon never misses on purpose.", "Wear a hat. Every day. Just in case."]
const LENGTH = 5.0
const SURVIVE = true

var man_x := 270.0
var drops := []
var birds := []
var every := 0.5
var fall := 420.0
var aim := 0.3
var timer := 0.3
const HEAD_Y := 780.0
const HEAD_R := 46.0


func _build(g) -> void:
	every = g.dial("Drops", 0.62, 0.26)
	fall = g.dial("Fall", 380.0, 640.0)
	aim = g.dial("Aim", 0.25, 0.7)
	for i in 4:
		birds.append({"x": g.roll(0.0, 540.0), "y": g.roll(120.0, 230.0), "v": g.roll(90.0, 200.0) * g.sign1(), "flap": g.roll(0.0, 6.0)})


func _tick(g, dt: float) -> void:
	if g.down:
		man_x = move_toward(man_x, clampf(g.pos.x, 50.0, 490.0), 1500.0 * dt)
	for b in birds:
		b.x += b.v * dt
		b.flap += dt * 14.0
		if b.x < -40.0:
			b.x = 580.0
		elif b.x > 580.0:
			b.x = -40.0
	timer -= dt
	if timer <= 0.0:
		timer = every * g.roll(0.7, 1.3)
		var x: float = man_x + g.roll(-30.0, 30.0) if g.chance(aim) else g.roll(30.0, 510.0)
		drops.append({"p": Vector2(x, 210.0), "vx": g.roll(-30.0, 30.0)})
		g.sfx("blip", 7, 0.3)
	for d in drops:
		d.p += Vector2(d.vx, fall) * dt
		if d.p.y > HEAD_Y - 60.0 and d.p.distance_to(Vector2(man_x, HEAD_Y)) < HEAD_R + 14.0:
			g.sfx("splat", 2)
			g.burst(d.p, g.skin.white, 16, 260.0)
			g.lose("splat")
			return
	drops = drops.filter(func(d): return d.p.y < 1000.0)


func _draw_game(g) -> void:
	var s = g.skin
	g.bg(s.bg)
	g.circle(Vector2(450, 90), 50.0, s.alt)
	g.rect(Rect2(0, 860, 540, 100), s.dim)
	# the statue every pigeon has already ruined
	g.box(Rect2(20, 600, 90, 260), s.fill, 6.0)
	g.blob(Vector2(65, 570), 40.0, s.fill, 0.02)
	g.circle(Vector2(70, 545), 14.0, s.white, false)
	for b in birds:
		var dir := 1.0 if b.v > 0.0 else -1.0
		var body := Vector2(b.x, b.y)
		g.ellipse(body, 30.0, 18.0, s.fill)
		g.circle(body + Vector2(26.0 * dir, -10.0), 13.0, s.fill)
		g.circle(body + Vector2(30.0 * dir, -13.0), 3.0, s.outline, false)
		var wing := sin(b.flap) * 22.0
		g.poly(PackedVector2Array([body + Vector2(-10, -4), body + Vector2(10, -4), body + Vector2(0, -10 - wing)]), s.fill)
	for d in drops:
		g.blob(d.p, 13.0, s.white, 0.15)
	# the man: body, then the shiny head
	g.box(Rect2(man_x - 60, HEAD_Y + 30, 120, 140), s.accent, 20.0)
	g.circle(Vector2(man_x, HEAD_Y), HEAD_R, s.accent2.lightened(0.3))
	g.circle(Vector2(man_x - 15, HEAD_Y - 22), 10.0, Color(s.white, 0.8), false)
	var nearest := Vector2(man_x, 0)
	for d in drops:
		if d.p.y < HEAD_Y and absf(d.p.x - man_x) < absf(nearest.x - man_x) + 200.0:
			nearest = d.p
	g.eye(Vector2(man_x - 16, HEAD_Y + 4), 11.0, nearest)
	g.eye(Vector2(man_x + 16, HEAD_Y + 4), 11.0, nearest)


func _autoplay(g) -> Variant:
	var best := man_x
	var best_cost := 1e9
	for i in 16:
		var x := 50.0 + i * 29.3
		var cost := absf(x - man_x) * 0.002
		for d in drops:
			var tt: float = (HEAD_Y - d.p.y) / fall
			if tt < -0.1:
				continue
			var reach := absf(x - man_x) / 1500.0
			var gap: float = absf(d.p.x + d.vx * tt - x)
			if gap < HEAD_R + 40.0:
				cost += (HEAD_R + 40.0 - gap) * (3.0 if reach > tt else 1.0) / (0.2 + tt)
		if cost < best_cost:
			best_cost = cost
			best = x
	return {"down": true, "pos": Vector2(best, HEAD_Y)}
