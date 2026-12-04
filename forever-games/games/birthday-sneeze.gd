extends ForeverGame
const TITLE = "Birthday Sneeze"
const COMMAND = "ACHOO!"
const VERB = "tap"
const BLURB = "Grandpa can't blow out the candles, but he can sneeze. Tap when the sneeze is at its biggest. Nobody wants that cake now."
const THOUGHTS = ["Every birthday wish is a little bit sprayed.", "The cake was a lie. The sneeze was real.", "Ninety candles, one nose, no regrets."]
const LENGTH = 5.0

var phase := 0.0
var rate := 1.0
var zone := 0.2
var power := 0.0
var rising := true
var candles := 4
var out := 0
var sneezed := false


func _build(g) -> void:
	rate = g.dial("Twitchiness", 0.55, 1.2)
	zone = g.dial("Sweet spot", 0.2, 0.08)
	candles = g.dial_int("Candles", 3, 7)
	phase = g.roll(0.0, 0.4)


func _tick(g, dt: float) -> void:
	if sneezed:
		return
	var before := power
	phase += rate * dt
	power = absf(sin(phase * PI))
	rising = power > before
	if g.pressed:
		sneezed = true
		g.sfx("hiss", 0, 1.5)
		g.sfx("honk", 7)
		g.shake(16.0 * power)
		out = int(round(candles * clampf(power / (1.0 - zone), 0.0, 1.0)))
		g.burst(Vector2(270, 470), g.skin.white, int(30 * power), 520.0 * power)
		if power >= 1.0 - zone:
			out = candles
			g.win()
		else:
			g.lose("only %d candles" % out)


func _draw_game(g) -> void:
	var s = g.skin
	g.bg(s.bg)
	# grandpa at the top, nose twitching harder as the sneeze builds
	var head := Vector2(270, 250)
	g.blob(head, 130.0, s.accent2.lightened(0.35), 0.02 + 0.03 * power)
	g.blob(head + Vector2(0, -110), 70.0, s.white, 0.1)
	var squint := 4.0 + 20.0 * power
	g.line(head + Vector2(-70, -30), head + Vector2(-30, -30 + squint * 0.2), s.outline, 6.0)
	g.line(head + Vector2(70, -30), head + Vector2(30, -30 + squint * 0.2), s.outline, 6.0)
	g.ellipse(head + Vector2(0, 20), 36.0 + 10.0 * power, 30.0 + 8.0 * power, Color(1, 0.55, 0.55))
	g.ellipse(head + Vector2(-12, 34), 6.0, 4.0 + 6.0 * power, s.outline, false)
	g.ellipse(head + Vector2(12, 34), 6.0, 4.0 + 6.0 * power, s.outline, false)
	if not sneezed:
		g.text(head + Vector2(0, 160), "ah" + "h".repeat(int(power * 6)) + "..." , 34 + int(power * 20), s.bg_ink)
	# the cake
	g.box(Rect2(110, 640, 320, 180), s.accent, 18.0)
	g.box(Rect2(90, 600, 360, 60), s.white, 30.0)
	for i in candles:
		var x := 140.0 + 260.0 * i / maxf(1.0, candles - 1.0)
		g.rect(Rect2(x - 7, 530, 14, 74), s.fill2)
		if i >= out or not sneezed:
			g.blob(Vector2(x, 515), 12.0, s.alt, 0.25)
	# the meter
	g.box(Rect2(470, 420, 40, 400), s.fill, 20.0)
	g.rect(Rect2(476, 426, 28, 388 * zone), Color(s.accent2, 0.9))
	var y := 814.0 - 388.0 * power
	g.line(Vector2(462, y), Vector2(518, y), s.outline, 6.0)


func _autoplay(g) -> Variant:
	if sneezed or g.down:
		return null
	if power >= 1.0 - zone * 0.45 and rising:
		return {"tap": Vector2(270, 600)}
	return null
