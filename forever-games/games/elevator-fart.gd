extends ForeverGame
const TITLE = "Elevator Fart"
const COMMAND = "HOLD IT!"
const VERB = "hold"
const BLURB = "Someone in the lift had eggs for breakfast. Hold your breath while the green clouds drift past your nose. You do need to breathe sometimes."
const THOUGHTS = ["Nobody in the lift will ever admit it.", "Seven floors is a long time to be brave.", "The doors open, and everyone pretends it never happened."]
const LENGTH = 5.5
const SURVIVE = true

var clouds := []
var air := 1.0
var hold_max := 1.4
var nose := Vector2(360, 440)
var floor_n := 1
const CLOUD_R := 46.0


func _build(g) -> void:
	hold_max = g.dial("Lungs", 1.5, 0.95)
	var n: int = g.dial_int("Clouds", 2, 4)
	var spd: float = g.dial("Drift", 150.0, 260.0)
	var at: float = g.roll(0.5, 0.9)
	for i in n:
		# every cloud is aimed to cross the nose at time `at`
		var from_left: bool = g.chance(0.5)
		var y: float = nose.y + g.roll(-20.0, 20.0)
		var x0: float = nose.x - spd * at if from_left else nose.x + spd * at
		clouds.append({"p": Vector2(x0, y), "v": Vector2(spd if from_left else -spd, g.roll(-10.0, 10.0)), "wob": g.roll(0.0, 6.0)})
		at += g.roll(1.3, 1.8)


func _tick(g, dt: float) -> void:
	floor_n = 1 + int(g.t / LENGTH * 7.0)
	for c in clouds:
		c.p += c.v * dt
		c.wob += dt * 3.0
	if g.down:
		air -= dt / hold_max
		if air <= 0.0:
			g.sfx("hiss", 0)
			g.lose("passed out")
			return
		if g.pressed:
			g.sfx("pop", 0, 0.4)
	else:
		air = minf(1.0, air + dt / 0.6)
		for c in clouds:
			if c.p.distance_to(nose) < CLOUD_R + 18.0:
				g.sfx("fart", 1, 1.2)
				g.flash(Color(0.45, 0.85, 0.25, 0.5))
				g.lose("you smelled it")
				return


func _draw_game(g) -> void:
	var s = g.skin
	g.bg(s.fill.darkened(0.1))
	# the lift: doors, buttons, a floor counter
	g.rect(Rect2(0, 0, 540, 90), s.dim.darkened(0.3))
	g.text(Vector2(270, 50), "FLOOR %d" % floor_n, 34, s.alt)
	g.line(Vector2(270, 90), Vector2(270, 960), s.outline, 4.0)
	# the suspect, whistling innocently
	g.box(Rect2(20, 520, 140, 400), s.accent, 40.0)
	g.circle(Vector2(90, 470), 60.0, s.accent2.lightened(0.3))
	g.eye(Vector2(70, 455), 12.0, Vector2(90, 300))
	g.eye(Vector2(110, 455), 12.0, Vector2(90, 300))
	g.circle(Vector2(90, 500), 8.0, s.outline, false)
	# you, cheeks puffed while holding
	var you := Vector2(360, 420)
	g.box(Rect2(you.x - 90, you.y + 80, 180, 480), s.alt, 50.0)
	var puff := 18.0 if g.down else 0.0
	g.circle(you, 100.0 + puff * 0.5, s.accent2.lightened(0.45))
	if g.down:
		g.circle(you + Vector2(-60, 30), 30.0, Color(1, 0.45, 0.45, 0.8), false)
		g.circle(you + Vector2(60, 30), 30.0, Color(1, 0.45, 0.45, 0.8), false)
		g.line(you + Vector2(-50, -20), you + Vector2(-20, -20), s.outline, 6.0)
		g.line(you + Vector2(20, -20), you + Vector2(50, -20), s.outline, 6.0)
		g.line(you + Vector2(-20, 50), you + Vector2(20, 50), s.outline, 6.0)
	else:
		var near := Vector2(0, 0)
		for c in clouds:
			if c.p.distance_to(nose) < near.distance_to(nose):
				near = c.p
		g.eye(you + Vector2(-35, -20), 18.0, near)
		g.eye(you + Vector2(35, -20), 18.0, near)
		g.ellipse(you + Vector2(0, 50), 14.0, 10.0, s.outline)
	g.ellipse(nose, 16.0, 22.0, s.accent2.lightened(0.3))
	for c in clouds:
		for k in 3:
			g.blob(c.p + Vector2.from_angle(c.wob + k * 2.1) * 20.0, CLOUD_R * 0.7, Color(0.45, 0.85, 0.25, 0.55), 0.2, false)
	# the breath meter
	g.box(Rect2(300, 130, 220, 30), s.dim, 15.0)
	g.box(Rect2(300, 130, 220 * air, 30), s.accent2 if air > 0.3 else s.accent, 15.0)


func _autoplay(g) -> Variant:
	var danger := false
	for c in clouds:
		var ahead: Vector2 = c.p + c.v * 0.12
		if c.p.distance_to(nose) < CLOUD_R + 50.0 or ahead.distance_to(nose) < CLOUD_R + 40.0:
			danger = true
	return {"down": danger}
