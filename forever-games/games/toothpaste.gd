extends ForeverGame
const TITLE = "Toothpaste"
const COMMAND = "SQUEEZE!"
const VERB = "hold"
const BLURB = "The brush slides under the tube. Hold to squeeze while it's under, let go when it isn't. Paste on the sink is a crime."
const THOUGHTS = ["The tube always has one more squeeze in it.", "Nobody has ever put the cap back on. Nobody.", "A pea-sized amount is a lie told by dentists."]
const LENGTH = 6.0

var bx := 600.0
var dir := -1.0
var spd := 180.0
var half := 60.0
var bins := []
var sink := 0.0
var prev_k := -1.0
const NOZZLE_X := 270.0
const BINS := 10


func _build(g) -> void:
	spd = g.dial("Brush speed", 170.0, 360.0)
	half = g.dial("Brush", 66.0, 44.0)
	if g.chance(0.5):
		bx = -60.0
		dir = 1.0
	for i in BINS:
		bins.append(false)


func _tick(g, dt: float) -> void:
	bx += dir * spd * dt
	if (dir < 0.0 and bx < 20.0) or (dir > 0.0 and bx > 520.0):
		dir = -dir
	if g.down:
		var k := (NOZZLE_X - (bx - half)) / (2.0 * half)
		if k >= 0.0 and k < 1.0:
			# fill every bin the nozzle crossed since the last step, so a fast brush leaves no gaps
			var from := k if prev_k < 0.0 else prev_k
			for i in range(int(minf(from, k) * BINS), int(maxf(from, k) * BINS) + 1):
				if i >= 0 and i < BINS and not bins[i]:
					bins[i] = true
					g.sfx("squelch", i, 0.35)
			prev_k = k
		else:
			prev_k = -1.0
			sink += dt
			if sink > 0.14:
				g.sfx("splat", 0)
				g.lose("paste on the sink")
				return
	if not g.down:
		prev_k = -1.0
	var n := 0
	for b in bins:
		if b:
			n += 1
	if n >= int(BINS * 0.8):
		g.sfx("chime", 5)
		g.burst(Vector2(bx, 600), g.skin.white, 14, 220.0)
		g.win()


func _draw_game(g) -> void:
	var s = g.skin
	g.bg(s.bg)
	# the mirror, the tiles, the sink
	for y in range(0, 560, 70):
		g.line(Vector2(0, y), Vector2(540, y), s.dim, 2.0)
	g.box(Rect2(40, 640, 460, 340), s.white, 40.0)
	g.ellipse(Vector2(270, 780), 150.0, 60.0, s.fill.darkened(0.1))
	g.circle(Vector2(270, 790), 10.0, s.outline, false)
	# the tube, squeezed flatter while held
	var squash := 0.55 if g.down else 1.0
	g.box(Rect2(NOZZLE_X - 60 * squash, 140, 120 * squash, 300), s.accent, 24.0)
	g.box(Rect2(NOZZLE_X - 18, 430, 36, 60), s.white, 8.0)
	g.text(Vector2(NOZZLE_X, 280), "MINT", 26, s.white, false)
	if g.down:
		g.rect(Rect2(NOZZLE_X - 12, 490, 24, 90), s.white)
	# the brush
	var y := 590.0
	g.box(Rect2(bx - half, y + 4, 2 * half, 26), s.accent2, 8.0)
	var handle_x := bx + half if dir < 0.0 else bx - half - 150.0
	g.box(Rect2(handle_x, y + 8, 150, 18), s.accent2, 9.0)
	for i in BINS:
		var x0 := bx - half + (2.0 * half) * i / BINS
		g.rect(Rect2(x0 + 2, y - 18, 2.0 * half / BINS - 4, 22), s.fill)
		if bins[i]:
			g.blob(Vector2(x0 + half / BINS, y - 26), half / BINS + 6.0, s.white, 0.12)
	if sink > 0.0:
		g.blob(Vector2(NOZZLE_X, 760), 20.0 + sink * 120.0, s.white, 0.2)


func _autoplay(g) -> Variant:
	var k := (NOZZLE_X - (bx - half)) / (2.0 * half)
	var i := int(k * BINS)
	var under := k > 0.06 and k < 0.94
	return {"down": under and i >= 0 and i < BINS and not bins[i]}
