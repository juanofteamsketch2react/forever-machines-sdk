extends ForeverGame
const TITLE = "Soda Burp"
const COMMAND = "BURP!"
const VERB = "hold"
const BLURB = "Hold to chug. Let go in the green for a burp they'll hear next door. Too much and it comes out your nose."
const THOUGHTS = ["Every can contains exactly one legendary burp.", "Bubbles always find a way out.", "Manners are just burps you didn't believe in."]
const LENGTH = 5.0

var rate := 0.5
var band_lo := 0.6
var band_hi := 0.8
var p := 0.0
var hics := 0
var mood := 0.0


func _build(g) -> void:
	rate = g.dial("Chug", 0.42, 0.85)
	var width: float = g.dial("Green", 0.24, 0.11)
	var mid: float = g.roll(0.52 + width / 2.0, 0.9 - width / 2.0)
	band_lo = mid - width / 2.0
	band_hi = mid + width / 2.0


func _tick(g, dt: float) -> void:
	if g.down:
		p += rate * (0.6 + p) * dt
		if g.pressed:
			g.sfx("blip", 0, 0.4)
	if p >= 1.0:
		g.sfx("squelch", 0)
		g.burst(Vector2(270, 330), g.skin.accent2, 26, 380.0)
		g.flash(Color(g.skin.accent2, 0.5))
		g.lose("soda nose")
		return
	if g.released:
		if p >= band_lo and p <= band_hi:
			g.sfx("burp", 0, 1.4)
			g.shake(18.0)
			g.burst(Vector2(270, 380), g.skin.white, 18, 300.0)
			g.win()
		else:
			hics += 1
			g.sfx("pop", 4 + hics)
			g.float_text(Vector2(330, 300), "hic", g.skin.white)
	mood = lerpf(mood, p, 0.2)


func _draw_game(g) -> void:
	var s = g.skin
	g.bg(s.bg)
	# the floor and a fridge, for company
	g.rect(Rect2(0, 760, 540, 200), s.dim)
	g.box(Rect2(30, 300, 110, 460), s.fill, 10.0)
	g.line(Vector2(40, 470), Vector2(130, 470), s.outline)
	# the body: the belly swells with the fizz
	var belly: float = 120.0 + 70.0 * p + g.wiggle(9.0, 6.0 * p)
	g.blob(Vector2(270, 620), belly, s.accent2, 0.04 + 0.05 * p)
	g.ellipse(Vector2(270, 625), belly * 0.55, belly * 0.5, s.accent2.lightened(0.25), false)
	# the head
	var head := Vector2(270, 360 + g.wiggle(14.0, 3.0 * p))
	g.blob(head, 96.0, s.accent2.lightened(0.1), 0.03)
	var look := Vector2(400, 200) if g.down else Vector2(270, 520)
	g.eye(head + Vector2(-34, -20), 22.0 + 10.0 * p, look)
	g.eye(head + Vector2(34, -20), 22.0 + 10.0 * p, look)
	# cheeks redden as the pressure builds
	g.circle(head + Vector2(-60, 22), 16.0, Color(s.accent, 0.3 + 0.6 * p), false)
	g.circle(head + Vector2(60, 22), 16.0, Color(s.accent, 0.3 + 0.6 * p), false)
	if g.state == "won":
		g.ellipse(head + Vector2(0, 50), 50.0, 36.0, s.outline)
		for i in 3:
			g.ring(head + Vector2(0, 50), 70.0 + i * 40.0 + g.t * 200.0, Color(s.white, 0.6), 6.0)
	elif g.down:
		g.ellipse(head + Vector2(0, 52), 14.0, 10.0, s.outline)
	else:
		g.arc(head + Vector2(0, 40), 30.0, 0.3, PI - 0.3, s.outline, 6.0)
	# the can, tipped up while chugging
	var can_at := head + Vector2(70, 40) if g.down else Vector2(400, 610)
	var rot := -1.1 if g.down else 0.0
	var pts := PackedVector2Array()
	for v in [Vector2(-26, -55), Vector2(26, -55), Vector2(26, 55), Vector2(-26, 55)]:
		pts.append(can_at + v.rotated(rot))
	g.poly(pts, s.accent)
	g.text(can_at + Vector2(0, 0), "FIZZ", 18, s.white, false)
	# the pressure gauge
	var gx := 470.0
	g.box(Rect2(gx - 26, 170, 52, 520), s.fill, 26.0)
	var top := 190.0
	var bottom := 670.0
	var lo := lerpf(bottom, top, band_lo)
	var hi := lerpf(bottom, top, band_hi)
	g.rect(Rect2(gx - 20, hi, 40, lo - hi), Color(s.accent2, 0.85))
	var lvl := lerpf(bottom, top, clampf(p, 0.0, 1.0))
	g.rect(Rect2(gx - 14, lvl, 28, bottom - lvl), s.accent)
	g.line(Vector2(gx - 30, lvl), Vector2(gx + 30, lvl), s.outline, 5.0)
	g.text(Vector2(gx, 140), "FIZZ", 26, s.bg_ink)


func _autoplay(g) -> Variant:
	var target := (band_lo + band_hi) / 2.0
	return {"down": p < target - 0.02}
