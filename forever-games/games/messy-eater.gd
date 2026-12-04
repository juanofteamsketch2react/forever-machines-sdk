extends ForeverGame
const TITLE = "Messy Eater"
const COMMAND = "WIPE!"
const VERB = "swipe"
const BLURB = "The baby has discovered spaghetti, and most of it is on the baby. Swipe across that face until it shines."
const THOUGHTS = ["Babies don't eat food. They wear it.", "Every wipe is a negotiation.", "The sauce was on the ceiling too. Nobody knows how."]
const LENGTH = 5.0

var face := Vector2(270, 470)
var smudges := []
var need := 6
var wipes := 0
var fling_t := 1.5
var fling_every := 9.0
var squirm := 40.0
const FACE_R := 150.0


func _build(g) -> void:
	need = g.dial_int("Mess", 5, 10)
	squirm = g.dial("Squirm", 30.0, 110.0)
	fling_every = g.dial("Flinging", 9.0, 1.4)
	fling_t = fling_every * g.roll(0.5, 1.0)
	for i in need:
		smudges.append(Vector2.from_angle(g.roll(0.0, TAU)) * g.roll(20.0, 120.0))


func _tick(g, dt: float) -> void:
	face = Vector2(270 + sin(g.t * 2.1) * squirm, 470 + cos(g.t * 1.6) * squirm * 0.4)
	fling_t -= dt
	if fling_t <= 0.0:
		fling_t = fling_every
		smudges.append(Vector2.from_angle(g.roll(0.0, TAU)) * g.roll(20.0, 120.0))
		g.sfx("splat", 3, 0.6)
	if g.swipe != Vector2.ZERO:
		# a swipe counts if its stroke passes over the face
		var a: Vector2 = g.press_pos
		var b: Vector2 = g.pos
		var closest := Geometry2D.get_closest_point_to_segment(face, a, b)
		if closest.distance_to(face) < FACE_R:
			if not smudges.is_empty():
				smudges.pop_front()
				wipes += 1
				g.sfx("squelch", wipes, 0.6)
				g.burst(closest, g.skin.accent, 6, 200.0)
	if smudges.is_empty():
		g.sfx("chime", 6)
		g.win()


func _draw_game(g) -> void:
	var s = g.skin
	g.bg(s.bg)
	# the high chair tray
	g.box(Rect2(40, 700, 460, 80), s.fill, 20.0)
	g.box(Rect2(200, 690, 140, 40), s.white, 20.0)
	g.blob(Vector2(270, 700), 30.0, s.accent, 0.3)
	var skin_col: Color = s.accent2.lightened(0.4)
	g.circle(face, FACE_R, skin_col)
	g.blob(face + Vector2(0, -FACE_R + 10), 20.0, s.outline, 0.3, false)
	g.eye(face + Vector2(-50, -30), 24.0, g.pos)
	g.eye(face + Vector2(50, -30), 24.0, g.pos)
	g.ellipse(face + Vector2(0, 60), 34.0, 22.0 + g.wiggle(2.0, 8.0), s.outline)
	for sm in smudges:
		g.blob(face + sm, 30.0, Color(s.accent, 0.85), 0.25, false)
		g.circle(face + sm + Vector2(12, 10), 8.0, s.accent.darkened(0.3), false)
	if smudges.is_empty():
		g.text(face + Vector2(90, -90), "*", 50, s.white, false)
	if g.down:
		g.box(Rect2(g.pos.x - 40, g.pos.y - 30, 80, 60), s.white, 12.0)


func _autoplay(g) -> Variant:
	if g.down:
		return null
	var dir := 1.0 if wipes % 2 == 0 else -1.0
	return {"swipe_from": face + Vector2(-dir * 140.0, 30), "swipe_vel": Vector2(dir * 1600.0, -100)}
