extends ForeverGame
const TITLE = "Zit Squad"
const COMMAND = "POP!"
const VERB = "tap"
const BLURB = "It's picture day and the zits have arrived early. Tap each one before it pops by itself. Leave the freckles alone."
const THOUGHTS = ["Every zit thinks it's the main character.", "Picture day always knows.", "Freckles are just zits that made peace with you."]
const LENGTH = 5.0

var zits := []
var moles := []
var to_spawn := 4
var spawn_t := 0.0
var spawn_every := 0.7
var grow := 2.4
const FACE := Vector2(270, 500)


func _build(g) -> void:
	to_spawn = g.dial_int("Zits", 4, 7)
	grow = g.dial("Ripening", 2.6, 1.5)
	spawn_every = g.dial("Breakouts", 0.6, 0.38)
	var n: int = g.dial_int("Freckles", 0, 3)
	for i in n:
		moles.append(_spot(g))


func _spot(g) -> Vector2:
	for k in 30:
		var p: Vector2 = FACE + Vector2.from_angle(g.roll(0.0, TAU)) * g.roll(40.0, 190.0) * Vector2(1.0, 1.25)
		var ok := p.distance_to(FACE + Vector2(-70, -60)) > 50.0 and p.distance_to(FACE + Vector2(70, -60)) > 50.0 and p.distance_to(FACE + Vector2(0, 120)) > 60.0
		for z in zits:
			ok = ok and p.distance_to(z.p) > 70.0
		for m in moles:
			ok = ok and p.distance_to(m) > 70.0
		if ok:
			return p
	return FACE + Vector2(g.roll(-150.0, 150.0), g.roll(-100.0, 200.0))


func _tick(g, dt: float) -> void:
	spawn_t -= dt
	if to_spawn > 0 and spawn_t <= 0.0:
		spawn_t = spawn_every
		to_spawn -= 1
		zits.append({"p": _spot(g), "size": 0.15, "popped": false})
		g.sfx("blip", g.roll_int(0, 6), 0.3)
	for z in zits:
		if not z.popped:
			z.size += dt / grow
			if z.size >= 1.0:
				g.sfx("squelch", 0)
				g.burst(z.p, Color(1, 1, 0.75), 20, 320.0)
				g.flash(Color(1, 1, 0.8, 0.5))
				g.lose("it blew")
				return
	if g.pressed:
		for m in moles:
			if m.distance_to(g.pos) < 28.0:
				g.sfx("slap", 0)
				g.lose("that's a freckle")
				return
		var best = null
		var bd := 60.0
		for z in zits:
			if not z.popped and z.p.distance_to(g.pos) < bd:
				bd = z.p.distance_to(g.pos)
				best = z
		if best != null:
			best.popped = true
			g.sfx("pop", 3 + g.roll_int(0, 4))
			g.burst(best.p, Color(1, 1, 0.75), 10, 200.0)
	if to_spawn == 0:
		var all := true
		for z in zits:
			all = all and z.popped
		if all:
			g.win()


func _draw_game(g) -> void:
	var s = g.skin
	g.bg(s.bg)
	# the camera flash umbrella of picture day
	g.circle(Vector2(80, 120), 60.0, s.white, true)
	g.circle(Vector2(460, 120), 60.0, s.white, true)
	g.box(Rect2(160, 790, 220, 200), s.accent, 30.0)
	var face_col: Color = s.accent2.lightened(0.35)
	g.ellipse(FACE, 210.0, 260.0, face_col)
	g.ellipse(FACE + Vector2(0, -230), 200.0, 80.0, s.fill.darkened(0.3))
	g.eye(FACE + Vector2(-70, -60), 26.0, g.pos)
	g.eye(FACE + Vector2(70, -60), 26.0, g.pos)
	g.arc(FACE + Vector2(0, 40), 22.0, 0.3, PI - 0.3, s.outline, 4.0)
	g.arc(FACE + Vector2(0, 120), 50.0, 0.2, PI - 0.2, s.outline, 6.0)
	for m in moles:
		g.circle(m, 9.0, face_col.darkened(0.45), false)
	for z in zits:
		if z.popped:
			g.circle(z.p, 10.0, face_col.darkened(0.12), false)
			continue
		var r: float = 8.0 + 20.0 * z.size
		g.circle(z.p, r + 6.0, Color(1, 0.35, 0.35, 0.6), false)
		g.circle(z.p, r, Color(1, 0.55, 0.5))
		g.circle(z.p + Vector2(0, -r * 0.2), r * 0.5, Color(1, 1, 0.8), false)
		if z.size > 0.75:
			g.ring(z.p, r + 10.0 + g.wiggle(10.0, 3.0), s.white, 3.0)


func _autoplay(g) -> Variant:
	if g.down:
		return null
	var best = null
	for z in zits:
		if not z.popped and (best == null or z.size > best.size):
			best = z
	if best == null:
		return null
	return {"tap": best.p}
