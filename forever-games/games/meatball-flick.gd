extends ForeverGame
const TITLE = "Meatball Flick"
const COMMAND = "FLICK!"
const VERB = "swipe"
const BLURB = "A giant is snoring with his mouth wide open, and you have one meatball on a fork. Flick it in. He'll thank you later."
const THOUGHTS = ["Every open mouth is an invitation if you squint.", "Sauce goes where sauce wants.", "Giants sleep deeply and chew in their dreams."]
const LENGTH = 5.0

var mouth := Vector2(270, 260)
var mouth_base := 270.0
var sway := 0.0
var mouth_r := 52.0
var ball := Vector2(270, 800)
var vel := Vector2.ZERO
var flying := false
var done := false
const FORK := Vector2(270, 800)
const GRAV := 1300.0
const POWER := 0.6


func _build(g) -> void:
	mouth_r = g.dial("Mouth", 60.0, 36.0)
	sway = g.dial("Fidget", 0.0, 150.0)
	mouth_base = g.roll(150.0, 390.0)
	mouth = Vector2(mouth_base, g.roll(220.0, 330.0))


func _mouth_at(tt: float) -> Vector2:
	return Vector2(mouth_base + sin(tt * 1.7) * sway, mouth.y)


func _tick(g, dt: float) -> void:
	mouth = _mouth_at(g.t)
	if done:
		return
	if not flying and g.swipe != Vector2.ZERO and g.swipe.y < 0.0:
		vel = (g.swipe * POWER).limit_length(1700.0)
		flying = true
		g.sfx("zap", 4, 0.5)
	if flying:
		vel.y += GRAV * dt
		var before := ball
		ball += vel * dt
		if vel.y > 0.0 and before.y <= mouth.y and ball.y >= mouth.y - 10.0 and absf(ball.x - mouth.x) < mouth_r:
			done = true
			g.sfx("burp", 2, 1.2)
			g.shake(10.0)
			g.win()
		elif ball.y > 1000.0 or ball.x < -60.0 or ball.x > 600.0 or (vel.y > 0.0 and ball.y > mouth.y + 120.0):
			done = true
			g.sfx("splat", 0)
			g.burst(ball, g.skin.accent, 16, 240.0)
			g.lose("sauce everywhere")


func _draw_game(g) -> void:
	var s = g.skin
	g.bg(s.bg)
	# the giant's face fills the top of the screen
	var face := Vector2(mouth.x, mouth.y - 60)
	g.blob(face, 220.0, s.accent2.lightened(0.25), 0.02)
	g.line(face + Vector2(-110, -110), face + Vector2(-50, -100), s.outline, 6.0)
	g.line(face + Vector2(50, -100), face + Vector2(110, -110), s.outline, 6.0)
	g.text(face + Vector2(150, -170), "z", 40 + int(g.wiggle(1.0, 6.0)), s.bg_ink, false)
	g.text(face + Vector2(190, -220), "Z", 56, s.bg_ink, false)
	g.ellipse(mouth, mouth_r, mouth_r * 0.6 + g.wiggle(0.8, 6.0), s.outline)
	g.ellipse(mouth + Vector2(0, mouth_r * 0.25), mouth_r * 0.5, mouth_r * 0.22, Color(1, 0.4, 0.45), false)
	# the table and the fork
	g.rect(Rect2(0, 840, 540, 120), s.fill)
	g.line(FORK + Vector2(0, 30), FORK + Vector2(0, 160), s.dim.darkened(0.4), 10.0)
	if not flying and g.down:
		g.line(g.press_pos, g.pos, Color(s.white, 0.4), 6.0)
	g.blob(ball, 26.0, Color(0.55, 0.3, 0.2), 0.12)
	g.circle(ball + Vector2(-6, -8), 6.0, Color(0.9, 0.2, 0.15), false)


func _autoplay(g) -> Variant:
	if flying or done or g.down:
		return null
	# pick a flight time, then aim where the mouth will be, and let gravity do the rest
	var tau := 1.1
	var lead: float = 6.0 / 60.0 * g.speed
	var target := _mouth_at(g.t + tau + lead) + Vector2(0, -6)
	var v := (target - FORK) / tau - Vector2(0, 0.5 * GRAV * tau)
	# the ball must be coming down when it reaches the mouth
	return {"swipe_from": FORK, "swipe_vel": v / POWER}
