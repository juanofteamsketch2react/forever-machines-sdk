extends ForeverGame
const TITLE = "Uncle Mosquito"
const COMMAND = "SLAP!"
const VERB = "tap"
const BLURB = "Uncle is napping. A mosquito is circling his big shiny head. Slap it the moment it lands. Slap too early and Uncle wakes up."
const THOUGHTS = ["A mosquito's whole life is one long bad decision.", "Never wake a napping uncle. Ever.", "The buzz is louder when you're trying to sleep. That's the plan."]
const LENGTH = 5.5

var bug := Vector2(100, 200)
var bug_v := Vector2(160, 60)
var landed := false
var land_t := 0.0
var land_len := 0.8
var next_land := 1.0
var spot := Vector2(270, 470)
var fakes := 0
var zz := 0.0
const HEAD := Vector2(270, 520)


func _build(g) -> void:
	land_len = g.dial("Landing", 0.9, 0.32)
	fakes = g.dial_int("Fake-outs", 0, 2)
	next_land = g.roll(0.6, 1.1)
	spot = HEAD + Vector2(g.roll(-90.0, 90.0), g.roll(-110.0, -40.0))
	bug = Vector2(g.roll(60.0, 480.0), 160.0)


func _tick(g, dt: float) -> void:
	zz += dt
	if landed:
		land_t -= dt
		if land_t <= 0.0:
			landed = false
			next_land = g.roll(0.5, 1.0)
			bug_v = Vector2(g.roll(-220.0, 220.0), -200.0)
			g.sfx("zap", 9, 0.3)
	else:
		next_land -= dt
		var goal := spot if next_land < 0.4 else Vector2(270 + sin(zz * 2.3) * 200.0, 230 + cos(zz * 3.1) * 90.0)
		bug_v = bug_v.lerp((goal - bug).limit_length(380.0), 0.07)
		bug_v += Vector2(g.roll(-60.0, 60.0), g.roll(-60.0, 60.0))
		bug += bug_v * dt
		if next_land <= 0.0 and bug.distance_to(spot) < 30.0 and fakes > 0:
			# a fake-out: it swerves off at the last moment
			fakes -= 1
			next_land = g.roll(0.5, 0.9)
			bug_v = Vector2(g.sign1() * 300.0, -260.0)
			g.sfx("zap", 10, 0.3)
		elif next_land <= 0.0 and bug.distance_to(spot) < 30.0:
			bug = spot
			landed = true
			land_t = land_len
			g.sfx("blip", 1, 0.4)
		if next_land < -1.2:
			bug = spot
	if g.pressed:
		if landed and g.pos.distance_to(bug) < 75.0:
			g.sfx("slap", 0, 1.4)
			g.shake(14.0)
			g.burst(bug, Color(0.8, 0.1, 0.1), 10, 200.0)
			landed = false
			g.win()
		else:
			g.sfx("slap", 0, 1.4)
			g.sfx("honk", 0)
			g.shake(10.0)
			g.lose("uncle is awake")


func _draw_game(g) -> void:
	var s = g.skin
	g.bg(s.bg)
	# the sofa
	g.box(Rect2(-30, 620, 600, 360), s.accent, 40.0)
	g.box(Rect2(10, 560, 520, 120), s.accent.lightened(0.15), 40.0)
	# uncle: a large shiny head, a moustache, and a snore
	var asleep: bool = g.state != "lost"
	g.circle(HEAD, 150.0, s.accent2.lightened(0.35))
	g.circle(HEAD + Vector2(-50, -80), 26.0, Color(s.white, 0.7), false)
	if asleep:
		g.arc(HEAD + Vector2(-50, 0), 22.0, 0.2, PI - 0.2, s.outline, 5.0)
		g.arc(HEAD + Vector2(50, 0), 22.0, 0.2, PI - 0.2, s.outline, 5.0)
		g.ellipse(HEAD + Vector2(0, 80), 16.0 + g.wiggle(0.7, 6.0), 12.0, s.outline)
		g.text(HEAD + Vector2(160, -150 - fmod(zz * 40.0, 60.0)), "z", 44, s.bg_ink, false)
	else:
		g.eye(HEAD + Vector2(-50, 0), 30.0, bug)
		g.eye(HEAD + Vector2(50, 0), 30.0, bug)
		g.ellipse(HEAD + Vector2(0, 80), 40.0, 30.0, s.outline)
	g.ellipse(HEAD + Vector2(-35, 45), 40.0, 14.0, s.fill.darkened(0.5), true, 0.2)
	g.ellipse(HEAD + Vector2(35, 45), 40.0, 14.0, s.fill.darkened(0.5), true, -0.2)
	# the mosquito
	if g.state != "won":
		var flap := 0.0 if landed else sin(zz * 80.0) * 10.0
		g.ellipse(bug + Vector2(-10, -10 - flap), 14.0, 7.0, Color(s.white, 0.7), false, -0.6)
		g.ellipse(bug + Vector2(10, -10 - flap), 14.0, 7.0, Color(s.white, 0.7), false, 0.6)
		g.ellipse(bug, 14.0, 8.0, s.outline, false)
		g.line(bug + Vector2(-12, 0), bug + Vector2(-30, 10), s.outline, 3.0)
		if landed:
			g.ring(bug, 34.0 + g.wiggle(6.0, 4.0), s.alt, 4.0)
	else:
		g.blob(bug, 18.0, Color(0.7, 0.1, 0.1), 0.3)


func _autoplay(g) -> Variant:
	if g.down or not landed or land_t > land_len - 0.05:
		return null
	return {"tap": bug}
