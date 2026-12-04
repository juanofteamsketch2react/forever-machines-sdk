extends ForeverGame
const TITLE = "Back Hair"
const COMMAND = "SHAVE!"
const VERB = "drag"
const BLURB = "It's beach day and Dad's back looks like a doormat. Drag the razor over every single hair. He can't reach. He never could."
const THOUGHTS = ["A back is a lawn nobody can mow alone.", "Some hairs grow back out of spite.", "Smooth is a feeling, not a fact."]
const LENGTH = 5.0

var hairs := []
var razor := Vector2(270, 900)
const R := 44.0


func _build(g) -> void:
	var n: int = g.dial_int("Hairs", 16, 32)
	var regrow: float = g.dial("Stubbornness", 0.0, 0.3)
	for i in n:
		var p := Vector2(g.roll(110.0, 430.0), g.roll(260.0, 820.0))
		hairs.append({"p": p, "a": g.roll(-0.6, 0.6) - PI / 2.0, "len": g.roll(18.0, 34.0), "gone": false, "tough": g.chance(regrow)})


func _tick(g, dt: float) -> void:
	if g.down:
		razor = razor.move_toward(g.pos, 2400.0 * dt)
		for h in hairs:
			if not h.gone and h.p.distance_to(razor) < R:
				if h.tough:
					h.tough = false
					g.sfx("boing", 6, 0.5)
				else:
					h.gone = true
					g.sfx("blip", g.roll_int(3, 9), 0.25)
					g.burst(h.p, g.skin.outline, 3, 90.0)
	var left := 0
	for h in hairs:
		if not h.gone:
			left += 1
	if left == 0:
		g.sfx("chime", 7)
		g.win()


func _draw_game(g) -> void:
	var s = g.skin
	g.bg(s.bg)
	# sand and sea behind
	g.rect(Rect2(0, 0, 540, 180), s.accent2.lightened(0.2))
	g.rect(Rect2(0, 180, 540, 780), s.alt.lightened(0.5))
	# the back: a big wobbly slab of dad
	var body: Color = s.accent.lightened(0.45)
	g.box(Rect2(70, 200, 400, 700), body, 120.0)
	g.line(Vector2(270, 260), Vector2(270, 840), body.darkened(0.15), 6.0)
	g.ellipse(Vector2(270, 150), 80.0, 70.0, body)
	for h in hairs:
		if h.gone:
			continue
		var tip: Vector2 = h.p + Vector2.from_angle(h.a + g.wiggle(1.0, 0.15)) * h.len
		g.line(h.p, tip, s.outline, 4.0)
		g.line(tip, tip + Vector2.from_angle(h.a + 0.9) * 8.0, s.outline, 3.0)
		if h.tough:
			g.circle(h.p, 5.0, s.outline, false)
	# the razor
	if g.down or g.t < 0.5:
		g.box(Rect2(razor.x - 50, razor.y - 14, 100, 28), s.fill, 8.0)
		g.box(Rect2(razor.x - 10, razor.y + 10, 20, 90), s.accent2, 8.0)
		g.ring(razor, R, Color(s.white, 0.4), 3.0)


func _autoplay(g) -> Variant:
	var best = null
	var bd := 1e9
	for h in hairs:
		if not h.gone and h.p.distance_to(razor) < bd:
			bd = h.p.distance_to(razor)
			best = h
	if best == null:
		return {"down": false}
	return {"down": true, "pos": razor.move_toward(best.p, 1500.0 / 60.0)}
