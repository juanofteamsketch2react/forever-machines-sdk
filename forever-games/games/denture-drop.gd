extends ForeverGame
const TITLE = "Denture Drop"
const COMMAND = "CATCH!"
const VERB = "drag"
const BLURB = "Grandpa laughed so hard his teeth flew out the window. Drag the glass of water and catch them before they hit the pavement."
const THOUGHTS = ["Teeth that can fly were always going to try.", "A glass of water is a little bed for a smile.", "Grandpa will laugh again. Be ready."]
const LENGTH = 5.5

var teeth := []
var glass_x := 270.0
var glass_w := 110.0
var grav := 500.0
const GLASS_Y := 840.0


func _build(g) -> void:
	glass_w = g.dial("Glass", 130.0, 84.0)
	grav = g.dial("Gravity", 420.0, 760.0)
	var n: int = g.dial_int("Sets of teeth", 1, 3)
	for i in n:
		teeth.append({"p": Vector2(g.roll(120.0, 420.0), 150.0), "v": Vector2(g.roll(-220.0, 220.0), g.roll(-260.0, -80.0)), "delay": i * g.roll(0.7, 1.1), "in": false, "chat": 0.0})


func _tick(g, dt: float) -> void:
	if g.down:
		glass_x = move_toward(glass_x, clampf(g.pos.x, 60.0, 480.0), 1600.0 * dt)
	var waiting := false
	for d in teeth:
		if d["in"]:
			continue
		waiting = true
		if d.delay > 0.0:
			d.delay -= dt
			if d.delay <= 0.0:
				g.sfx("boing", 5)
			continue
		d.v.y += grav * dt
		d.p += d.v * dt
		d.chat += dt * 25.0
		if d.p.x < 30.0 or d.p.x > 510.0:
			d.v.x = -d.v.x
			d.p.x = clampf(d.p.x, 30.0, 510.0)
		if d.p.y >= GLASS_Y - 30.0 and d.v.y > 0.0:
			if absf(d.p.x - glass_x) < glass_w / 2.0:
				d["in"] = true
				g.sfx("pluck", 4)
				g.burst(Vector2(glass_x, GLASS_Y - 40), g.skin.accent2, 12, 200.0)
			elif d.p.y > GLASS_Y + 60.0:
				g.sfx("slap", 0)
				g.burst(d.p, g.skin.white, 10, 200.0)
				g.lose("chomp on the pavement")
				return
	if not waiting:
		g.win()


func _land_x(d: Dictionary) -> Array:
	# where and when these teeth reach the rim of the glass, with bounces off the walls
	var p: Vector2 = d.p
	var v: Vector2 = d.v
	var tt := maxf(0.0, d.delay)
	for i in 400:
		if p.y >= GLASS_Y - 30.0 and v.y > 0.0:
			break
		v.y += grav / 60.0
		p += v / 60.0
		tt += 1.0 / 60.0
		if p.x < 30.0 or p.x > 510.0:
			v.x = -v.x
			p.x = clampf(p.x, 30.0, 510.0)
	return [p.x, tt]


func _draw_game(g) -> void:
	var s = g.skin
	g.bg(s.bg)
	# the house and grandpa at the window
	g.box(Rect2(20, -20, 300, 260), s.fill, 10.0)
	g.box(Rect2(60, 60, 140, 140), s.dim.lightened(0.2), 6.0)
	g.blob(Vector2(130, 150), 46.0, s.accent2.lightened(0.3), 0.03)
	g.ellipse(Vector2(130, 175), 22.0, 14.0, s.outline)
	g.eye(Vector2(112, 135), 10.0, Vector2(300, 600))
	g.eye(Vector2(148, 135), 10.0, Vector2(300, 600))
	g.rect(Rect2(0, 880, 540, 80), s.dim)
	for d in teeth:
		if d["in"] or d.delay > 0.0:
			continue
		var open: float = 6.0 + absf(sin(d.chat)) * 12.0
		g.box(Rect2(d.p.x - 32, d.p.y - 14 - open, 64, 22), Color(1, 0.55, 0.6), 10.0)
		g.box(Rect2(d.p.x - 32, d.p.y + open - 8, 64, 22), Color(1, 0.55, 0.6), 10.0)
		for k in 4:
			g.rect(Rect2(d.p.x - 24 + k * 13, d.p.y - open + 6, 11, 10), s.white)
			g.rect(Rect2(d.p.x - 24 + k * 13, d.p.y + open - 14, 11, 10), s.white)
	# the glass, filling with smiles
	var gx := glass_x
	g.poly(PackedVector2Array([Vector2(gx - glass_w / 2, GLASS_Y - 40), Vector2(gx + glass_w / 2, GLASS_Y - 40), Vector2(gx + glass_w / 2 - 10, GLASS_Y + 60), Vector2(gx - glass_w / 2 + 10, GLASS_Y + 60)]), Color(s.accent2, 0.45))
	g.rect(Rect2(gx - glass_w / 2 + 8, GLASS_Y - 10, glass_w - 16, 66), Color(s.accent2, 0.5))
	var caught := 0
	for d in teeth:
		if d["in"]:
			caught += 1
	for k in caught:
		g.text(Vector2(gx, GLASS_Y + 30 - k * 22), "WWW", 22, s.white, false)


func _autoplay(g) -> Variant:
	var best_t := 1e9
	var best_x := glass_x
	for d in teeth:
		if d["in"]:
			continue
		var l := _land_x(d)
		if l[1] < best_t:
			best_t = l[1]
			best_x = l[0]
	return {"down": true, "pos": Vector2(best_x, GLASS_Y)}
