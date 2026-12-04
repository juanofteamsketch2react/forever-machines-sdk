extends ForeverGame
const TITLE = "Roach Rodeo"
const COMMAND = "STOMP!"
const VERB = "tap"
const BLURB = "Cockroaches are throwing a party on the kitchen floor. You were not invited. Tap every last one."
const THOUGHTS = ["They were here before us. They will be here after the dishes.", "A roach never runs in a straight line. It has a lot on its mind.", "The kitchen is theirs after midnight. You're just visiting."]
const LENGTH = 5.0

var roaches := []
var spd := 180.0
var hit_r := 46.0


func _build(g) -> void:
	spd = g.dial("Scurry", 150.0, 320.0)
	var n: int = g.dial_int("Roaches", 3, 5)
	hit_r = g.dial("Squash zone", 52.0, 38.0)
	for i in n:
		var a: float = g.roll(0.0, TAU)
		roaches.append({"p": Vector2(g.roll(90.0, 450.0), g.roll(260.0, 820.0)), "a": a, "turn": g.roll(0.2, 0.7), "alive": true, "leg": g.roll(0.0, 6.0)})


func _tick(g, dt: float) -> void:
	for r in roaches:
		if not r.alive:
			continue
		r.turn -= dt
		if r.turn <= 0.0:
			r.turn = g.roll(0.25, 0.8)
			r.a += g.roll(-1.6, 1.6)
		var v := Vector2.from_angle(r.a) * spd
		r.p += v * dt
		if r.p.x < 40.0 or r.p.x > 500.0:
			r.a = PI - r.a
			r.p.x = clampf(r.p.x, 40.0, 500.0)
		if r.p.y < 220.0 or r.p.y > 880.0:
			r.a = -r.a
			r.p.y = clampf(r.p.y, 220.0, 880.0)
		r.leg += dt * 30.0
	if g.pressed:
		var best = null
		var bd := hit_r
		for r in roaches:
			if r.alive and r.p.distance_to(g.pos) < bd:
				bd = r.p.distance_to(g.pos)
				best = r
		if best != null:
			best.alive = false
			g.sfx("splat", 0)
			g.burst(best.p, g.skin.accent2, 14, 240.0)
			g.shake(6.0)
		else:
			g.sfx("thud", 0, 0.6)
	var left := 0
	for r in roaches:
		if r.alive:
			left += 1
	if left == 0:
		g.win()


func _draw_game(g) -> void:
	var s = g.skin
	g.bg(s.bg)
	# checkerboard lino
	for y in range(200, 960, 60):
		for x in range(0, 540, 60):
			if (x / 60 + y / 60) % 2 == 0:
				g.rect(Rect2(x, y, 60, 60), s.dim)
	# the cupboard and the crumbs that started it all
	g.box(Rect2(-20, 60, 580, 150), s.fill, 8.0)
	for i in 4:
		g.circle(Vector2(70 + i * 130, 135), 10.0, s.accent)
	for r in roaches:
		var dir := Vector2.from_angle(r.a)
		if r.alive:
			for k in 3:
				var side := dir.orthogonal()
				var base: Vector2 = r.p + dir * (k - 1) * 12.0
				var sw := sin(r.leg + k) * 8.0
				g.line(base, base + side * 22.0 + dir * sw, s.outline, 3.0)
				g.line(base, base - side * 22.0 - dir * sw, s.outline, 3.0)
			g.ellipse(r.p, 26.0, 15.0, s.accent, true, r.a)
			g.line(r.p + dir * 24.0, r.p + dir * 44.0 + dir.orthogonal() * 10.0, s.outline, 2.0)
			g.line(r.p + dir * 24.0, r.p + dir * 44.0 - dir.orthogonal() * 10.0, s.outline, 2.0)
		else:
			g.blob(r.p, 30.0, s.accent2, 0.25)
			g.text(r.p, "x_x", 18, s.outline, false)
	if g.down:
		g.ellipse(g.pos + Vector2(0, -30), 34.0, 56.0, Color(s.outline, 0.25), false)


func _autoplay(g) -> Variant:
	var best = null
	var bd := 1e9
	for r in roaches:
		if r.alive and r.p.distance_to(g.pos) < bd:
			bd = r.p.distance_to(g.pos)
			best = r
	if best == null or g.down:
		return null
	return {"tap": best.p + Vector2.from_angle(best.a) * spd * 0.03}
