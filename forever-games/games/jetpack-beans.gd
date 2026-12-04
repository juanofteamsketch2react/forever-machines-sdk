extends ForeverGame
const TITLE = "Jetpack Beans"
const COMMAND = "TOOT!"
const VERB = "hold"
const BLURB = "Three cans of beans, one brave kid, zero jetpack. Hold to toot upward, let go to drop. Don't touch the washing lines."
const THOUGHTS = ["Science is just beans with a plan.", "Every toot is a small rocket launch.", "The neighbours call it pollution. We call it propulsion."]
const LENGTH = 5.0
const SURVIVE = true

var y := 480.0
var vy := 0.0
var lines := []
var scroll := 240.0
var gap := 260.0
var puff_t := 0.0
const KID_X := 140.0
const KID_R := 30.0


func _build(g) -> void:
	scroll = g.dial("Speed", 230.0, 380.0)
	gap = g.dial("Gap", 300.0, 190.0)
	var n := 4
	var x := 520.0
	for i in n:
		lines.append({"x": x, "c": g.roll(260.0, 720.0)})
		x += g.roll(320.0, 420.0)


func _tick(g, dt: float) -> void:
	if g.down:
		vy -= 1900.0 * dt
		puff_t -= dt
		if puff_t <= 0.0:
			puff_t = 0.14
			g.sfx("fart", g.roll_int(0, 3), 0.7)
			g.burst(Vector2(KID_X - 20, y + 30), Color(0.6, 0.75, 0.3, 0.8), 3, 120.0)
	else:
		puff_t = 0.0
	vy += 950.0 * dt
	vy = clampf(vy, -460.0, 520.0)
	y += vy * dt
	if y < 70.0 or y > 900.0:
		g.sfx("thud", 0)
		g.lose("bonk")
		return
	for l in lines:
		l.x -= scroll * dt
		if absf(l.x - KID_X) < KID_R + 16.0 and absf(y - l.c) > gap / 2.0 - KID_R:
			g.sfx("boing", 0)
			g.shake(10.0)
			g.lose("tangled in pants")
			return


func _draw_game(g) -> void:
	var s = g.skin
	g.bg(s.bg)
	g.rect(Rect2(0, 900, 540, 60), s.dim)
	for l in lines:
		var top: float = l.c - gap / 2.0
		var bot: float = l.c + gap / 2.0
		# a pole and laundry hanging from it, top and bottom
		g.rect(Rect2(l.x - 10, 0, 20, top), s.fill.darkened(0.2))
		g.rect(Rect2(l.x - 10, bot, 20, 960 - bot), s.fill.darkened(0.2))
		g.box(Rect2(l.x - 34, top - 70, 68, 70), s.accent, 8.0)
		g.box(Rect2(l.x - 30, bot, 60, 56), s.alt, 8.0)
		g.text(Vector2(l.x, top - 36), "XL", 20, s.white, false)
	# the kid with the bean jetpack
	var tilt := clampf(vy / 900.0, -0.4, 0.4)
	g.box(Rect2(KID_X - 44, y - 20, 22, 50), s.fill2, 6.0)
	g.circle(Vector2(KID_X, y), KID_R, s.accent2.lightened(0.3))
	g.eye(Vector2(KID_X + 8, y - 6 + tilt * 10.0), 9.0, Vector2(KID_X + 200, y + vy * 0.3))
	g.arc(Vector2(KID_X + 6, y + 10), 10.0, 0.2, PI - 0.2, s.outline, 3.0)
	if g.down:
		g.blob(Vector2(KID_X - 40, y + 44), 16.0 + g.wiggle(12.0, 4.0), Color(0.6, 0.75, 0.3, 0.8), 0.25, false)


func _autoplay(g) -> Variant:
	var target := 480.0
	for l in lines:
		if l.x + 26.0 > KID_X - KID_R:
			target = l.c
			break
	return {"down": y + vy * 0.16 > target + 10.0}
