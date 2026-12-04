extends ForeverGame
const TITLE = "Picnic Flies"
const COMMAND = "SWAT!"
const VERB = "swipe"
const BLURB = "The flies have found your burger and they've brought friends. Swipe through every fly. Swipe through the burger and it's on the grass."
const THOUGHTS = ["A fly has no plans, only appetites.", "The burger was never just yours.", "Picnics are a polite word for outdoor fly buffets."]
const LENGTH = 5.0

var flies := []
var buzz := 220.0
const BURGER := Vector2(270, 620)
const BURGER_R := 80.0
const FLY_R := 34.0


func _build(g) -> void:
	var n: int = g.dial_int("Flies", 3, 6)
	buzz = g.dial("Buzz", 160.0, 300.0)
	for i in n:
		flies.append({"p": BURGER + Vector2.from_angle(g.roll(0.0, TAU)) * g.roll(150.0, 220.0), "a": g.roll(0.0, TAU), "dead": false, "turn": 0.0})


func _tick(g, dt: float) -> void:
	for f in flies:
		if f.dead:
			continue
		f.turn -= dt
		if f.turn <= 0.0:
			f.turn = g.roll(0.15, 0.5)
			var to: Vector2 = BURGER - f.p
			# they circle the burger, never quite landing
			f.a = to.angle() + PI / 2.0 * (1.0 if g.chance(0.5) else -1.0) + g.roll(-0.6, 0.6)
			if to.length() > 260.0:
				f.a = to.angle()
			elif to.length() < 130.0:
				f.a = to.angle() + PI
		f.p += Vector2.from_angle(f.a) * buzz * dt
		f.p = f.p.clamp(Vector2(30, 160), Vector2(510, 900))
	if g.swipe != Vector2.ZERO:
		var a: Vector2 = g.press_pos
		var b: Vector2 = g.pos
		if Geometry2D.get_closest_point_to_segment(BURGER, a, b).distance_to(BURGER) < BURGER_R:
			g.sfx("splat", 0)
			g.shake(12.0)
			g.lose("burger on the grass")
			return
		var hit := 0
		for f in flies:
			if not f.dead and Geometry2D.get_closest_point_to_segment(f.p, a, b).distance_to(f.p) < FLY_R:
				f.dead = true
				hit += 1
				g.burst(f.p, g.skin.outline, 6, 160.0)
		if hit > 0:
			g.sfx("slap", 0, 1.0 + 0.2 * hit)
		else:
			g.sfx("zap", 2, 0.4)
	var left := 0
	for f in flies:
		if not f.dead:
			left += 1
	if left == 0:
		g.win()


func _draw_game(g) -> void:
	var s = g.skin
	g.bg(s.accent2.lightened(0.25))
	# the checked blanket
	for y in range(400, 960, 50):
		for x in range(0, 540, 50):
			if (x / 50 + y / 50) % 2 == 0:
				g.rect(Rect2(x, y, 50, 50), Color(s.accent, 0.8))
	g.ellipse(BURGER + Vector2(0, 40), 120.0, 30.0, s.white)
	# the burger, stacked
	g.ellipse(BURGER + Vector2(0, 30), 80.0, 26.0, s.alt.darkened(0.2))
	g.ellipse(BURGER + Vector2(0, 8), 88.0, 22.0, Color(0.45, 0.25, 0.15))
	g.ellipse(BURGER + Vector2(0, -6), 90.0, 12.0, Color(0.4, 0.85, 0.3), false)
	g.ellipse(BURGER + Vector2(0, -30), 80.0, 44.0, s.alt)
	for k in 5:
		g.circle(BURGER + Vector2(-50 + k * 25, -50 + (k % 2) * 10), 3.0, s.white, false)
	for f in flies:
		if f.dead:
			g.text(f.p, "x", 22, s.outline, false)
			continue
		var flap := sin(g.t * 70.0 + f.p.x) * 6.0
		g.ellipse(f.p + Vector2(-8, -10 - flap), 10.0, 6.0, Color(s.white, 0.8), false)
		g.ellipse(f.p + Vector2(8, -10 - flap), 10.0, 6.0, Color(s.white, 0.8), false)
		g.circle(f.p, 9.0, s.outline, false)
		g.circle(f.p + Vector2(4, -3), 3.0, Color(0.9, 0.1, 0.1), false)
	if g.down:
		g.line(g.press_pos, g.pos, Color(s.white, 0.6), 10.0)


func _autoplay(g) -> Variant:
	if g.down:
		return null
	var lead: float = 6.0 / 60.0 * g.speed
	for f in flies:
		if f.dead:
			continue
		var p: Vector2 = f.p + Vector2.from_angle(f.a) * buzz * lead
		# swipe across the fly, along the burger's edge, never through it
		var out_dir := (p - BURGER).normalized()
		for dir in [out_dir.orthogonal(), -out_dir.orthogonal(), out_dir]:
			var from: Vector2 = p - dir * 50.0
			var to: Vector2 = from + dir * 1400.0 * 5.0 / 60.0
			if Geometry2D.get_closest_point_to_segment(BURGER, from, to).distance_to(BURGER) > BURGER_R + 20.0:
				return {"swipe_from": from, "swipe_vel": dir * 1400.0}
	return null
