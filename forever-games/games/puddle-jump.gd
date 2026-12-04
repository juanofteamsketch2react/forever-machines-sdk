extends ForeverGame
const TITLE = "Puddle Jump"
const COMMAND = "JUMP!"
const VERB = "hold"
const BLURB = "New shoes, a muddy puddle, and grandma's prize roses right behind it. Hold to crouch and power up, let go to jump. Land on the path."
const THOUGHTS = ["Every puddle is deeper than it looks. That's the rule.", "New shoes are a dare.", "Grandma will forgive the shoes. Grandma will not forgive the roses."]
const LENGTH = 5.0

var x := 40.0
var run := 160.0
var power := 0.0
var charge := 0.9
var jumping := false
var jx0 := 0.0
var jdist := 0.0
var jt := 0.0
var landed := false
var puddle_a := 260.0
var puddle_b := 380.0
var roses := 470.0
const MIN_JUMP := 60.0
const MAX_JUMP := 470.0
const GROUND := 760.0


func _build(g) -> void:
	run = g.dial("Run", 140.0, 210.0)
	charge = g.dial("Charge", 1.0, 0.6)
	var land: float = g.dial("Landing", 120.0, 46.0)
	puddle_a = g.roll(200.0, 280.0)
	puddle_b = puddle_a + g.dial("Puddle", 100.0, 150.0)
	roses = puddle_b + land


func _tick(g, dt: float) -> void:
	if landed:
		return
	if jumping:
		jt += dt / 0.6
		if jt >= 1.0:
			landed = true
			x = jx0 + jdist
			if x < puddle_b:
				g.sfx("splat", 0, 1.3)
				g.burst(Vector2(x, GROUND), Color(0.45, 0.3, 0.2), 24, 340.0)
				g.lose("splosh")
			elif x > roses:
				g.sfx("squelch", 0)
				g.burst(Vector2(x, GROUND - 20), g.skin.accent, 20, 280.0)
				g.lose("the roses!")
			else:
				g.sfx("chime", 5)
				g.win()
		return
	if g.down:
		power = minf(1.0, power + dt / charge)
		if g.pressed:
			g.sfx("boing", 0, 0.4)
	elif g.released and power > 0.0:
		jumping = true
		jx0 = x
		jdist = MIN_JUMP + power * (MAX_JUMP - MIN_JUMP)
		g.sfx("boing", 7)
	else:
		power = 0.0
		x += run * dt
		if x >= puddle_a:
			landed = true
			g.sfx("splat", 0, 1.3)
			g.burst(Vector2(x, GROUND), Color(0.45, 0.3, 0.2), 24, 340.0)
			g.lose("ran right in")


func _kid() -> Vector2:
	if jumping and not landed:
		return Vector2(jx0 + jdist * jt, GROUND - 60 - sin(jt * PI) * (80.0 + jdist * 0.4))
	return Vector2(x, GROUND - 60)


func _draw_game(g) -> void:
	var s = g.skin
	g.bg(s.accent2.lightened(0.3))
	g.circle(Vector2(450, 120), 50.0, s.alt)
	g.rect(Rect2(0, GROUND, 540, 200), s.fill.darkened(0.2))
	# the puddle, the safe path, the roses
	g.ellipse(Vector2((puddle_a + puddle_b) / 2.0, GROUND + 12), (puddle_b - puddle_a) / 2.0 + 10.0, 22.0, Color(0.45, 0.3, 0.2))
	g.rect(Rect2(puddle_b, GROUND, roses - puddle_b, 14), s.white)
	g.box(Rect2(roses, GROUND - 90, 600 - roses, 100), Color(0.25, 0.6, 0.25), 20.0)
	for i in 6:
		g.blob(Vector2(roses + 22 + i * 30, GROUND - 90 + (i % 2) * 22), 15.0, s.accent, 0.15)
	# grandma, watching
	g.circle(Vector2(500, 300), 40.0, s.white.darkened(0.1))
	g.eye(Vector2(488, 298), 9.0, _kid())
	g.eye(Vector2(512, 298), 9.0, _kid())
	# the kid
	var k := _kid()
	var crouch := power * 24.0 if not jumping else 0.0
	g.box(Rect2(k.x - 22, k.y - 10 + crouch, 44, 60 - crouch), s.accent, 14.0)
	g.circle(k + Vector2(0, -30 + crouch), 26.0, s.accent2.darkened(0.1).lightened(0.4))
	g.eye(k + Vector2(10, -34 + crouch), 8.0, k + Vector2(200, 0))
	# the power meter over the kid's head
	if g.down and not jumping:
		g.box(Rect2(k.x - 50, k.y - 110, 100, 18), s.dim, 9.0)
		g.box(Rect2(k.x - 50, k.y - 110, 100 * power, 18), s.accent, 9.0)


func _autoplay(g) -> Variant:
	if jumping or landed:
		return null
	var target := (puddle_b + roses) / 2.0
	var need := (target - x - MIN_JUMP) / (MAX_JUMP - MIN_JUMP)
	if need > 0.95:
		return {"down": false}
	# let go half a step early, so the last step of charge lands on target
	var gain: float = g.speed / 60.0 / charge
	return {"down": power + gain * 0.5 < need}
