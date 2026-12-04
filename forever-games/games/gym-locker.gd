extends ForeverGame
const TITLE = "Gym Locker"
const COMMAND = "FRESHEN!"
const VERB = "drag"
const BLURB = "The locker room has developed weather. Drag the air freshener onto every green stink cloud and hold it there until it's gone."
const THOUGHTS = ["Every gym sock is a tiny storm system.", "Lavender is losing this war.", "The cloud does not leave. It is merely outnumbered."]
const LENGTH = 5.0

var clouds := []
var can := Vector2(270, 860)
var flee := 0.0
const SPRAY_R := 80.0


func _build(g) -> void:
	var n: int = g.dial_int("Clouds", 2, 4)
	var tough: float = g.dial("Stink", 0.35, 0.6)
	flee = g.dial("Sneaky", 0.0, 160.0)
	for i in n:
		clouds.append({"p": Vector2(g.roll(90.0, 450.0), g.roll(200.0, 700.0)), "v": Vector2.from_angle(g.roll(0.0, TAU)) * g.roll(40.0, 90.0), "hp": tough, "max": tough, "wob": g.roll(0.0, 6.0)})


func _tick(g, dt: float) -> void:
	if g.down:
		can = can.move_toward(g.pos, 2000.0 * dt)
	var left := 0
	for c in clouds:
		if c.hp <= 0.0:
			continue
		left += 1
		c.wob += dt * 2.5
		var away: Vector2 = c.p - can
		if g.down and flee > 0.0 and away.length() < 200.0:
			c.v = c.v.lerp(away.normalized() * flee, 0.05)
		c.p += c.v * dt
		if c.p.x < 70.0 or c.p.x > 470.0:
			c.v.x = -c.v.x
			c.p.x = clampf(c.p.x, 70.0, 470.0)
		if c.p.y < 180.0 or c.p.y > 740.0:
			c.v.y = -c.v.y
			c.p.y = clampf(c.p.y, 180.0, 740.0)
		if g.down and c.p.distance_to(can) < SPRAY_R:
			c.hp -= dt
			if int(c.hp * 20.0) != int((c.hp + dt) * 20.0):
				g.sfx("hiss", 0, 0.3)
			if c.hp <= 0.0:
				g.sfx("chime", 4 + left)
				g.burst(c.p, g.skin.white, 14, 220.0)
	if left == 0:
		g.win()


func _draw_game(g) -> void:
	var s = g.skin
	g.bg(s.bg)
	# a wall of lockers and a bench
	for i in 6:
		g.box(Rect2(10 + i * 88, 120, 80, 640), s.fill, 6.0)
		for k in 3:
			g.line(Vector2(30 + i * 88, 150 + k * 14), Vector2(70 + i * 88, 150 + k * 14), s.outline, 3.0)
	g.box(Rect2(30, 800, 480, 40), s.accent, 10.0)
	g.ellipse(Vector2(400, 790), 40.0, 16.0, s.white.darkened(0.2))
	for c in clouds:
		if c.hp <= 0.0:
			continue
		var r: float = 40.0 + 40.0 * c.hp / c.max
		for k in 4:
			g.blob(c.p + Vector2.from_angle(c.wob + k * 1.6) * r * 0.45, r * 0.65, Color(0.45, 0.85, 0.25, 0.7), 0.15, false)
		g.eye(c.p + Vector2(-14, -6), 9.0, can)
		g.eye(c.p + Vector2(14, -6), 9.0, can)
	# the can and its mist
	if g.down:
		for k in 5:
			g.circle(can + Vector2.from_angle(g.t * 9.0 + k * 1.3) * SPRAY_R * 0.6, 22.0, Color(s.white, 0.35), false)
	g.box(Rect2(can.x - 22, can.y - 10, 44, 90), s.accent2, 12.0)
	g.box(Rect2(can.x - 12, can.y - 26, 24, 20), s.white, 4.0)


func _autoplay(g) -> Variant:
	var best = null
	var bd := 1e9
	for c in clouds:
		if c.hp > 0.0 and c.p.distance_to(can) < bd:
			bd = c.p.distance_to(can)
			best = c
	if best == null:
		return {"down": false}
	var lead: Vector2 = best.p + best.v * 0.1
	return {"down": true, "pos": can.move_toward(lead, 1500.0 / 60.0)}
