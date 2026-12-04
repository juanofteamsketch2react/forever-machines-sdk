extends ForeverGame
const TITLE = "Nose Hair Trim"
const COMMAND = "SNIP!"
const VERB = "tap"
const BLURB = "One heroic nose hair waves from a giant nostril. Tap to snip when it swings between the blades. Snip the nose and you'll hear about it."
const THOUGHTS = ["Some hairs are just trying to see the world.", "A nostril is a cave with opinions.", "Snip once, measure never."]
const LENGTH = 5.0

var hairs := []
var snipped := 0
var blade_a := 0.0
var window := 0.18
var snap := 0.0


func _build(g) -> void:
	var n: int = g.dial_int("Hairs", 1, 3)
	window = g.dial("Blades", 0.22, 0.11)
	var swing: float = g.dial("Swing", 1.1, 2.0)
	blade_a = g.roll(-0.5, 0.5)
	for i in n:
		hairs.append({"phase": g.roll(0.0, TAU), "rate": swing * g.roll(0.85, 1.15), "amp": g.roll(0.8, 1.1), "cut": false})


func _angle(h: Dictionary, tt: float) -> float:
	return sin(tt * float(h.rate) * TAU * 0.5 + float(h.phase)) * float(h.amp)


func _current() -> Variant:
	for h in hairs:
		if not h.cut:
			return h
	return null


func _tick(g, dt: float) -> void:
	snap = maxf(0.0, snap - dt * 5.0)
	var h = _current()
	if h == null:
		return
	if g.pressed:
		snap = 1.0
		if absf(_angle(h, g.t) - blade_a) < window:
			h.cut = true
			snipped += 1
			g.sfx("pop", 5 + snipped)
			g.sfx("slap", 0, 0.4)
			if _current() == null:
				g.win()
		else:
			g.sfx("honk", -4, 1.2)
			g.shake(16.0)
			g.flash(Color(1, 0.3, 0.3, 0.5))
			g.lose("OW! the nose!")


func _draw_game(g) -> void:
	var s = g.skin
	g.bg(s.bg)
	# a nose the size of a mountain, seen from below
	var nose_col: Color = s.accent2.lightened(0.35)
	g.blob(Vector2(270, 120), 330.0, nose_col, 0.01)
	var hole := Vector2(270, 330)
	g.ellipse(hole, 110.0, 70.0, nose_col.darkened(0.55))
	# the hairs, the current one long and proud
	var root := hole + Vector2(0, 30)
	for i in hairs.size():
		var h = hairs[i]
		if h.cut:
			g.line(root + Vector2(-20 + i * 20, 0), root + Vector2(-20 + i * 20, 22), s.outline, 6.0)
			continue
		var a := _angle(h, g.t) + PI / 2.0
		var r0 := root + Vector2(-20 + i * 20, 0)
		var mid := r0 + Vector2.from_angle(a) * 160.0
		var tip := r0 + Vector2.from_angle(a + 0.15) * 320.0
		g.line(r0, mid, s.outline, 7.0)
		g.line(mid, tip, s.outline, 6.0)
	# the scissors, blades open on one spot
	var c := root + Vector2.from_angle(blade_a + PI / 2.0) * 300.0
	var open := 0.5 * (1.0 - snap)
	var d := Vector2.from_angle(blade_a + PI / 2.0)
	g.line(c + d.rotated(open) * -70.0, c + d.rotated(open) * 70.0, s.fill, 14.0)
	g.line(c + d.rotated(-open) * -70.0, c + d.rotated(-open) * 70.0, s.fill, 14.0)
	g.circle(c, 10.0, s.accent)
	var handle := c + d * 90.0
	g.ring(handle + d.orthogonal() * 30.0, 26.0, s.accent, 10.0)
	g.ring(handle - d.orthogonal() * 30.0, 26.0, s.accent, 10.0)
	g.text(Vector2(270, 900), "%d / %d" % [snipped, hairs.size()], 40, s.bg_ink)


func _autoplay(g) -> Variant:
	var h = _current()
	if h == null or g.down:
		return null
	# tap while the hair is in the blades and still inside them a beat later
	var now := _angle(h, g.t)
	var soon := _angle(h, g.t + 2.0 / 60.0 * g.speed)
	if absf(now - blade_a) < window * 0.6 and absf(soon - blade_a) < window * 0.6:
		return {"tap": Vector2(270, 700)}
	return null
