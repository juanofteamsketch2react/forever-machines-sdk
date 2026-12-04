extends ForeverGame
const TITLE = "Sock Sniff"
const COMMAND = "SNIFF!"
const VERB = "swipe"
const BLURB = "Two socks. One is fresh from the wash. One has been in a gym bag since March. Swipe the nose toward the clean one."
const THOUGHTS = ["The nose knows. The nose wishes it didn't.", "Every sock is innocent until sniffed.", "Somewhere, its partner is also alone, and also smells."]
const LENGTH = 5.0

## two socks, each at slot 0 (left) or 1 (right); sock 0 is the clean one
var slot := [0, 1]
var swaps := 0
var swap_t := 0.0
var swap_len := 0.5
var swapping := false
var turned := 0.0
var verdict := 0


func _build(g) -> void:
	swaps = g.dial_int("Shuffles", 0, 4)
	swap_len = g.dial("Shuffle speed", 0.5, 0.28)
	if g.chance(0.5):
		slot = [1, 0]
	swap_t = 0.35


func _x(i: int) -> float:
	var a := 110.0 if slot[i] == 0 else 430.0
	if swapping:
		var k := clampf(1.0 - swap_t / swap_len, 0.0, 1.0)
		var b := 430.0 if slot[i] == 0 else 110.0
		return lerpf(b, a, k)
	return a


func _y(i: int) -> float:
	if swapping:
		var k := clampf(1.0 - swap_t / swap_len, 0.0, 1.0)
		return 520.0 + sin(k * PI) * (-140.0 if i == 0 else 140.0)
	return 520.0


func _tick(g, dt: float) -> void:
	if swaps > 0 or swapping:
		swap_t -= dt
		if swap_t <= 0.0:
			if swapping:
				swapping = false
				swap_t = 0.08
			elif swaps > 0:
				swaps -= 1
				slot = [slot[1], slot[0]]
				swapping = true
				swap_t = swap_len
				g.sfx("boing", swaps + 2, 0.5)
	if verdict != 0:
		return
	if g.swipe != Vector2.ZERO and absf(g.swipe.x) > absf(g.swipe.y):
		var side := 1 if g.swipe.x > 0.0 else 0
		turned = -1.0 if side == 0 else 1.0
		if not swapping and slot[0] == side:
			verdict = 1
			g.sfx("chime", 4)
			g.burst(Vector2(_x(0), 520), g.skin.white, 16, 260.0)
			g.win()
		else:
			verdict = -1
			g.sfx("fart", 0, 1.2)
			g.flash(Color(0.4, 0.9, 0.2, 0.5))
			g.lose("pee-yew")


func _draw_game(g) -> void:
	var s = g.skin
	g.bg(s.bg)
	g.rect(Rect2(0, 700, 540, 260), s.dim)
	for i in 2:
		var p := Vector2(_x(i), _y(i))
		var col: Color = s.white if i == 0 else s.white.darkened(0.35)
		var pts := PackedVector2Array([p + Vector2(-30, -90), p + Vector2(30, -90), p + Vector2(30, 20), p + Vector2(70, 50), p + Vector2(60, 90), p + Vector2(-30, 70)])
		g.poly(pts, col)
		g.rect(Rect2(p.x - 30, p.y - 90, 60, 22), s.accent)
		if i == 0:
			for k in 3:
				var sp := p + Vector2(-50 + k * 50, -130 + g.wiggle(1.5, 8.0, k))
				g.text(sp, "*", 34, s.alt, false)
		else:
			for k in 3:
				var base := p + Vector2(-30 + k * 30, -110)
				for j in 4:
					var a := base + Vector2(sin(g.t * 6.0 + j + k) * 10.0, -j * 18.0)
					g.circle(a, 4.0, Color(0.45, 0.85, 0.25, 0.9), false)
			g.circle(p + Vector2(40 + g.wiggle(3.0, 20.0), -30 + g.wiggle(4.0, 15.0)), 6.0, s.outline, false)
	# the face in the middle, a nose the size of a pear
	var face := Vector2(270, 280)
	g.blob(face, 110.0, s.accent2, 0.02)
	g.eye(face + Vector2(-40, -40), 20.0, Vector2(270 + turned * 200.0, 520))
	g.eye(face + Vector2(40, -40), 20.0, Vector2(270 + turned * 200.0, 520))
	g.ellipse(face + Vector2(turned * 22.0, 15), 34.0, 46.0, s.accent2.darkened(0.15), true, turned * 0.3)
	if verdict == -1:
		g.blob(face, 110.0, Color(0.45, 0.85, 0.25, 0.6), 0.1, false)
	g.arc(face + Vector2(0, 70), 26.0, 0.2, PI - 0.2, s.outline, 5.0)


func _autoplay(g) -> Variant:
	if swaps > 0 or swapping or verdict != 0 or g.down:
		return null
	var dir := -1.0 if slot[0] == 0 else 1.0
	return {"swipe_from": Vector2(270, 600), "swipe_vel": Vector2(dir * 1300.0, 0)}
