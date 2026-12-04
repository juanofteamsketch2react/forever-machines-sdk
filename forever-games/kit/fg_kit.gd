class_name FGKit
extends Node2D
## `g`: everything a microgame can see and do. One FGKit runs one microgame once (a few seconds), then emits
## `finished`. The same code runs a human round, a bot round in the headless playtest, and a replay on the server
## side of the leaderboard: a fixed 60 Hz step, seeded randomness, and an input log.

signal finished(result: Dictionary)

const W := 540.0
const H := 960.0
const SIZE := Vector2(540, 960)
const CENTER := Vector2(270, 480)
const STEP := 1.0 / 60.0
const OUTLINE := 4.0
const FONT_PATH := "res://kit/fonts/bricolage-800.ttf"

## the same as W, H and CENTER, as plain members a microgame can read: g.w, g.h, g.center
var w := 540.0
var h := 960.0
var center := Vector2(270, 480)

# ── who and what ──
var title := ""
var command := ""
var verb := "tap"
var length := 5.0
var survive := false
var level_seed := 0
var run_seed := 0
## 0 (a gentle debut) … 0.9 (a species back for the fifth time)
var difficulty := 0.1
## 1.0 … faster every round of a stage and every few games of Forever Mode
var speed := 1.0
var assist := false
var skin: FGSkins.Skin

# ── time ──
## game time since the start, in seconds (runs `speed` times faster than the wall clock)
var t := 0.0
## game time left before the fuse runs out
var left := 5.0
## "play", "won", "lost"
var state := "play"
var reason := ""

# ── input, as one finger ──
var down := false
var pressed := false
var released := false
## a press and release in place, under a third of a second
var tapped := false
var pos := CENTER
var press_pos := CENTER
var held_for := 0.0
## on the step a quick flick is released: its velocity in px/s, else Vector2.ZERO
var swipe := Vector2.ZERO

# ── who is playing ──
## "" (a person), "idle", "random", "auto", "sloppy", "replay"
var bot := ""
## headless: no sound, no wall clock; the caller steps it
var sim := false

var game: ForeverGame
var dials := {}
var steps := 0
var input_log: Array = []

var _srng: FGRng
var _rrng: FGRng
var _brng: FGRng
var _raw_down := false
var _raw_pos := CENTER
var _hist: Array[Vector2] = []
var _queue: Array = []
var _delay: Array = []
var _bot_pos := CENTER
var _rb_t := 0.0
var _rb_target := CENTER
var _replay: Array = []
var _replay_i := 0
var _acc := 0.0
var _wall := 0.0
var _end_wall := -1.0
var _emitted := false
var _slow := 0
var _canvas: CanvasItem
var _overlay: Node2D
var _sfx: FGSfx
var _font: Font
var _box := StyleBoxFlat.new()
var _parts: Array = []
var _texts: Array = []
var _shake := 0.0
var _flash := Color(1, 1, 1, 0)
var _scale: Array = [0, 2, 4, 7, 9]
var _root := 60
var _sched: Array = []


class Overlay:
	extends Node2D
	var kit: FGKit

	func _draw() -> void:
		kit._draw_overlay(self)


## info: seed, run_seed, difficulty, speed, skin, assist. opts: bot, sim, replay (an input log).
func setup(script, info: Dictionary, opts: Dictionary = {}) -> void:
	var consts := script.get_script_constant_map()
	title = String(consts.get("TITLE", "?"))
	command = String(consts.get("COMMAND", "GO!"))
	verb = String(consts.get("VERB", "tap"))
	length = clampf(float(consts.get("LENGTH", 5.0)), 2.0, 10.0)
	survive = bool(consts.get("SURVIVE", false))
	level_seed = int(info.get("seed", 1))
	run_seed = int(info.get("run_seed", level_seed ^ 0x2545F491))
	difficulty = float(info.get("difficulty", 0.1))
	speed = float(info.get("speed", 1.0))
	assist = bool(info.get("assist", false))
	skin = info.get("skin", null)
	if skin == null:
		skin = FGSkins.by_name("live")
	bot = String(opts.get("bot", ""))
	sim = bool(opts.get("sim", false))
	_replay = opts.get("replay", [])
	if not _replay.is_empty():
		bot = "replay"
	_srng = FGRng.new(level_seed)
	_rrng = FGRng.new(run_seed)
	_brng = FGRng.new(run_seed ^ 0x5bd1e995)
	var sr := FGRng.new(level_seed ^ 0x51ed270b)
	_root = sr.int_between(55, 64)
	_scale = sr.pick([[0, 2, 4, 7, 9], [0, 3, 5, 7, 10], [0, 2, 3, 5, 7, 9, 10], [0, 2, 4, 5, 7, 9, 11], [0, 1, 4, 5, 7, 8, 10]])
	left = length
	if ResourceLoader.exists(FONT_PATH):
		_font = load(FONT_PATH)
	else:
		_font = ThemeDB.fallback_font
	if not sim:
		_sfx = FGSfx.new()
		add_child(_sfx)
	game = script.new()
	game._kit = self
	add_child(game)
	_overlay = Overlay.new()
	_overlay.kit = self
	add_child(_overlay)
	game._build(self)


# ── the loop ──

func _process(delta: float) -> void:
	if sim:
		return
	_wall += delta
	if state == "play":
		_acc += minf(delta, 0.1)
		while _acc >= STEP and state == "play":
			step()
			_acc -= STEP
	else:
		_fx(delta)
		if not _emitted and _wall >= _end_wall:
			_emitted = true
			finished.emit(result())
	game.position = Vector2(_brng.next() - 0.5, _brng.next() - 0.5) * _shake * 2.0 if _shake > 0.5 else Vector2.ZERO
	game.queue_redraw()
	_overlay.queue_redraw()


## One fixed step. The playtest and the replay verifier call this directly.
func step() -> void:
	if state != "play":
		return
	_read_input()
	var dt := STEP * speed
	var t0 := Time.get_ticks_usec()
	game._tick(self, dt)
	if Time.get_ticks_usec() - t0 > 40000:
		_slow += 1
		if _slow > 20:
			_end(false, "it froze")
	else:
		_slow = 0
	t += dt
	left = maxf(0.0, length - t)
	steps += 1
	if state == "play" and t >= length:
		if survive:
			win()
		else:
			lose("too slow")
	_fx(STEP)


func result() -> Dictionary:
	return {"won": state == "won", "reason": reason, "t": t, "steps": steps, "log": input_log, "title": title}


# ── the end ──

func win() -> void:
	_end(true, "")


func lose(why: String = "") -> void:
	_end(false, why)


func _end(won: bool, why: String) -> void:
	if state != "play":
		return
	state = "won" if won else "lost"
	reason = why
	_end_wall = _wall + 0.75
	if sim:
		_emitted = true
		finished.emit(result())
		return
	if won:
		for i in 3:
			_sched.append([_wall + 0.07 * i, "chime", [0, 2, 4][i] + 7])
		burst(CENTER, skin.accent2, 22, 420.0)
	else:
		sfx("splat", 0)
		_sched.append([_wall + 0.12, "fart", 0])
		shake(14.0)


# ── input ──

func _unhandled_input(e: InputEvent) -> void:
	if bot != "" or sim:
		return
	var mb := e as InputEventMouseButton
	if mb != null and mb.button_index == MOUSE_BUTTON_LEFT:
		var le = make_input_local(mb)
		_raw_down = mb.pressed
		_raw_pos = le.position
		return
	var mm := e as InputEventMouseMotion
	if mm != null:
		var lm = make_input_local(mm)
		_raw_pos = lm.position
		return
	var ke := e as InputEventKey
	if ke != null and not ke.echo:
		var k: int = ke.keycode
		if k == KEY_SPACE or k == KEY_ENTER or k == KEY_Z or k == KEY_X:
			_raw_down = ke.pressed
		elif ke.pressed and verb == "swipe":
			var d := {KEY_LEFT: Vector2.LEFT, KEY_RIGHT: Vector2.RIGHT, KEY_UP: Vector2.UP, KEY_DOWN: Vector2.DOWN}
			if d.has(k):
				_swipe_gesture(_raw_pos, d[k] * 1500.0)


func _read_input() -> void:
	var want_down := _raw_down
	var want_pos := _raw_pos
	if bot == "replay":
		while _replay_i < _replay.size() and int(_replay[_replay_i][0]) <= steps:
			var ev: Array = _replay[_replay_i]
			_raw_down = int(ev[1]) == 1
			_raw_pos = Vector2(float(ev[2]), float(ev[3]))
			_replay_i += 1
		want_down = _raw_down
		want_pos = _raw_pos
	elif not _queue.is_empty():
		var q: Array = _queue.pop_front()
		want_down = q[0]
		want_pos = q[1]
	elif bot != "":
		var b := _bot_step()
		want_down = b[0]
		want_pos = b[1]
	elif _keys_held():
		want_pos = _raw_pos
	if bot == "" and (want_down != down or (want_down and want_pos.distance_to(pos) >= 1.0)):
		input_log.append([steps, 1 if want_down else 0, int(round(want_pos.x)), int(round(want_pos.y))])
	pressed = want_down and not down
	released = down and not want_down
	tapped = false
	swipe = Vector2.ZERO
	if pressed:
		press_pos = want_pos
		held_for = 0.0
		_hist.clear()
	if down or want_down:
		_hist.append(want_pos)
		if _hist.size() > 6:
			_hist.pop_front()
	if released:
		var v := Vector2.ZERO
		if _hist.size() >= 2:
			v = (_hist[-1] - _hist[0]) / (STEP * (_hist.size() - 1))
		if v.length() > 450.0 and want_pos.distance_to(press_pos) > 28.0:
			swipe = v
		elif held_for < 0.33 and want_pos.distance_to(press_pos) < 28.0:
			tapped = true
	down = want_down
	pos = want_pos
	if down:
		held_for += STEP


func _keys_held() -> bool:
	if bot != "" or sim or verb != "drag":
		return false
	var d := Vector2.ZERO
	if Input.is_key_pressed(KEY_LEFT): d.x -= 1
	if Input.is_key_pressed(KEY_RIGHT): d.x += 1
	if Input.is_key_pressed(KEY_UP): d.y -= 1
	if Input.is_key_pressed(KEY_DOWN): d.y += 1
	if d == Vector2.ZERO:
		return false
	_raw_pos = (_raw_pos + d.normalized() * 620.0 * STEP).clamp(Vector2.ZERO, SIZE)
	_raw_down = true
	return true


# ── bots ──

func _bot_step() -> Array:
	match bot:
		"idle":
			return [false, _bot_pos]
		"random":
			return _random_bot()
	var d: Variant = game._autoplay(self)
	if bot == "sloppy":
		# a slower, less exact person: everything a beat late, a little off target
		_delay.append(d)
		d = _delay.pop_front() if _delay.size() > 4 else null
	if d == null:
		return [false, _bot_pos]
	var dd: Dictionary = d
	var jitter := Vector2.ZERO
	if bot == "sloppy":
		jitter = Vector2(_brng.next() - 0.5, _brng.next() - 0.5) * 24.0
	if dd.has("tap"):
		var p: Vector2 = dd.tap + jitter
		_queue.append([true, p])
		_queue.append([false, p])
		_bot_pos = p
		return [false, p] if down else [true, p]
	if dd.has("swipe_vel"):
		var v: Vector2 = dd.swipe_vel
		if bot == "sloppy":
			v = v.rotated((_brng.next() - 0.5) * 0.07) * (1.0 + (_brng.next() - 0.5) * 0.08)
		_swipe_gesture(Vector2(dd.get("swipe_from", _bot_pos)) + jitter, v)
		var first: Array = _queue.pop_front()
		return first
	if dd.has("pos"):
		_bot_pos = Vector2(dd.pos) + jitter * 0.5
	return [bool(dd.get("down", false)), _bot_pos]


func _swipe_gesture(from: Vector2, vel: Vector2) -> void:
	var p := from
	if down:
		_queue.append([false, p])
	_queue.append([true, p])
	for i in 5:
		p += vel * STEP
		_queue.append([true, p])
	_queue.append([false, p])
	_bot_pos = p


func _random_bot() -> Array:
	_rb_t -= STEP
	var rp := Vector2(_brng.between(30, W - 30), _brng.between(120, H - 60))
	match verb:
		"tap":
			if _rb_t <= 0.0:
				_rb_t = _brng.between(0.15, 0.7)
				_queue.append([true, rp])
				_queue.append([false, rp])
				return [false, rp]
			return [false, _bot_pos]
		"hold":
			if _rb_t <= 0.0:
				_rb_t = _brng.between(0.08, 0.9)
				return [not down, rp]
			return [down, pos]
		"drag":
			if _rb_t <= 0.0 or _bot_pos.distance_to(_rb_target) < 10.0:
				_rb_t = _brng.between(0.3, 1.2)
				_rb_target = rp
			_bot_pos = _bot_pos.move_toward(_rb_target, 700.0 * STEP)
			return [true, _bot_pos]
		"swipe":
			if _rb_t <= 0.0:
				_rb_t = _brng.between(0.35, 1.1)
				_swipe_gesture(rp, Vector2.from_angle(_brng.next() * TAU) * _brng.between(800, 1800))
				return _queue.pop_front()
			return [false, _bot_pos]
	return [false, _bot_pos]


# ── seeded tuning: what this variation is ──

## A tuning value, from `easy` (a debut) to `hard` (a species back many times), with a little seeded character.
func dial(label: String, easy: float, hard: float) -> float:
	var k := clampf(difficulty + (_srng.next() - 0.5) * 0.12, 0.0, 1.0)
	if assist:
		k *= 0.35
	var v := lerpf(easy, hard, k)
	dials[label] = v
	return v


func dial_int(label: String, easy: int, hard: int) -> int:
	return int(round(dial(label, float(easy), float(hard))))


## One of the options, fixed for this variation.
func variant(options: Array) -> Variant:
	return _srng.pick(options)


## Randomness for this round only: every round is different.
func chance(p: float) -> bool:
	return _rrng.chance(p)


func roll(lo: float, hi: float) -> float:
	return _rrng.between(lo, hi)


func roll_int(lo: int, hi: int) -> int:
	return _rrng.int_between(lo, hi)


func pick(arr: Array) -> Variant:
	return _rrng.pick(arr)


func sign1() -> float:
	return _rrng.sign1()


## A smooth back-and-forth on game time: wiggle(2.0, 10.0) swings ±10 twice a second.
func wiggle(freq: float, amp: float, phase: float = 0.0) -> float:
	return sin(t * freq * TAU + phase) * amp


# ── sound ──

## Play a sound. Melodic voices (blip, pluck, chime, honk, boing, pop) follow the level's scale by `degree`;
## the crude ones (fart, burp, squelch, slap, splat, thud, hiss, zap) take it as a rough pitch.
func sfx(kind: String, degree: int = 0, vol: float = 1.0) -> void:
	if sim or _sfx == null:
		return
	var n := _scale.size()
	var octave := int(floor(float(degree) / n))
	var semis: int = _scale[posmod(degree, n)] + 12 * octave
	var base := _root
	if kind in ["fart", "burp"]:
		base = _root - 26
	elif kind in ["squelch", "thud", "splat"]:
		base = _root - 12
	var f := 440.0 * pow(2.0, float(base + semis - 69) / 12.0)
	_sfx.play(kind, f, vol)


# ── juice ──

func shake(px: float) -> void:
	_shake = maxf(_shake, px)


func flash(c: Color) -> void:
	_flash = c


func burst(p: Vector2, c: Color, n: int = 12, spd: float = 260.0) -> void:
	if sim:
		return
	for i in n:
		var a := _brng.next() * TAU
		_parts.append({"p": p, "v": Vector2.from_angle(a) * spd * (0.4 + _brng.next() * 0.8), "life": 0.5 + _brng.next() * 0.4, "max": 0.9, "c": c, "r": 4.0 + _brng.next() * 6.0})


func float_text(p: Vector2, s: String, c: Color) -> void:
	if sim:
		return
	_texts.append({"p": p, "s": s, "c": c, "life": 0.9})


func _fx(dt: float) -> void:
	_shake = maxf(0.0, _shake - dt * 60.0)
	_flash.a = maxf(0.0, _flash.a - dt * 3.0)
	for p in _parts:
		p.v = p.v * 0.97 + Vector2(0, 520.0 * dt)
		p.p += p.v * dt
		p.life -= dt
	_parts = _parts.filter(func(p): return p.life > 0.0)
	for x in _texts:
		x.p += Vector2(0, -60.0 * dt)
		x.life -= dt
	_texts = _texts.filter(func(x): return x.life > 0.0)
	if not _sched.is_empty():
		var keep := []
		for s in _sched:
			if _wall >= float(s[0]):
				sfx(s[1], s[2])
			else:
				keep.append(s)
		_sched = keep


# ── drawing (only inside _draw_game) ──

func _draw_game_now() -> void:
	_canvas = game
	game._draw_game(self)
	_canvas = null


func bg(c: Color) -> void:
	_canvas.draw_rect(Rect2(Vector2(-40, -40), SIZE + Vector2(80, 80)), c)


func circle(p: Vector2, r: float, c: Color, outline: bool = true) -> void:
	_canvas.draw_circle(p, r, c)
	if outline:
		_canvas.draw_arc(p, r, 0.0, TAU, maxi(16, int(r)), skin.outline, OUTLINE, true)


func ring(p: Vector2, r: float, c: Color, width: float = OUTLINE) -> void:
	_canvas.draw_arc(p, r, 0.0, TAU, maxi(16, int(r)), c, width, true)


func arc(p: Vector2, r: float, a0: float, a1: float, c: Color, width: float = OUTLINE) -> void:
	_canvas.draw_arc(p, r, a0, a1, maxi(8, int(r * absf(a1 - a0) / 6.0)), c, width, true)


func line(a: Vector2, b: Vector2, c: Color, width: float = OUTLINE) -> void:
	_canvas.draw_line(a, b, c, width, true)


func rect(r: Rect2, c: Color) -> void:
	_canvas.draw_rect(r, c)


## A rounded box with a cartoon outline.
func box(r: Rect2, c: Color, radius: float = 14.0, outline: bool = true) -> void:
	_box.bg_color = c
	_box.set_corner_radius_all(int(radius))
	_box.set_border_width_all(int(OUTLINE) if outline else 0)
	_box.border_color = skin.outline
	_box.anti_aliasing = true
	_canvas.draw_style_box(_box, r)


func poly(points: PackedVector2Array, c: Color, outline: bool = true) -> void:
	if points.size() < 3:
		return
	_canvas.draw_colored_polygon(points, c)
	if outline:
		var closed := points.duplicate()
		closed.append(points[0])
		_canvas.draw_polyline(closed, skin.outline, OUTLINE, true)


func ellipse(p: Vector2, rx: float, ry: float, c: Color, outline: bool = true, rot: float = 0.0) -> void:
	var pts := PackedVector2Array()
	for i in 28:
		var a := TAU * i / 28.0
		pts.append(p + Vector2(cos(a) * rx, sin(a) * ry).rotated(rot))
	poly(pts, c, outline)


## A wobbly cartoon blob: the house style for anything squishy.
func blob(p: Vector2, r: float, c: Color, wobble: float = 0.07, outline: bool = true) -> void:
	var pts := PackedVector2Array()
	for i in 26:
		var a := TAU * i / 26.0
		var k := 1.0 + wobble * sin(a * 3.0 + t * 5.0) + wobble * 0.6 * sin(a * 5.0 - t * 7.0)
		pts.append(p + Vector2(cos(a), sin(a)) * r * k)
	poly(pts, c, outline)


## A googly eye looking at `look`.
func eye(p: Vector2, r: float, look: Vector2) -> void:
	circle(p, r, skin.white)
	var d := (look - p)
	var off := d.normalized() * minf(d.length(), r * 0.45) if d.length() > 0.01 else Vector2.ZERO
	_canvas.draw_circle(p + off, r * 0.45, skin.outline)


func text(p: Vector2, s: String, size: int, c: Color, outline: bool = true) -> void:
	var w := 1000.0
	var at := Vector2(p.x - w / 2.0, p.y + size * 0.36)
	if outline:
		_canvas.draw_string_outline(_font, at, s, HORIZONTAL_ALIGNMENT_CENTER, w, size, maxi(4, size / 7), skin.outline)
	_canvas.draw_string(_font, at, s, HORIZONTAL_ALIGNMENT_CENTER, w, size, c)


# ── the overlay: command, fuse, particles, the verdict ──

func _draw_overlay(o: Node2D) -> void:
	_canvas = o
	var off := game.position
	for p in _parts:
		o.draw_circle(p.p + off, p.r * clampf(p.life / 0.5, 0.0, 1.0), p.c)
	for x in _texts:
		text(x.p + off, x.s, 34, x.c)
	# the fuse
	var frac := clampf(left / length, 0.0, 1.0)
	var y := H - 26.0
	o.draw_rect(Rect2(20, y - 9, W - 40, 18), skin.dim)
	o.draw_rect(Rect2(20, y - 9, (W - 40) * frac, 18), skin.accent)
	if state == "play":
		var sx := 20.0 + (W - 40.0) * frac
		o.draw_circle(Vector2(sx, y), 9.0 + 4.0 * sin(_wall * 40.0), skin.alt)
		o.draw_circle(Vector2(sx, y), 5.0, skin.white)
	# the command, shouted for the first moment
	if state == "play" and _wall < 0.9:
		var k := clampf(_wall / 0.12, 0.0, 1.0)
		var sz := int(lerpf(140.0, 84.0, k))
		text(Vector2(W / 2.0, H * 0.42), command, sz, skin.white)
	if state != "play":
		var won := state == "won"
		text(Vector2(W / 2.0, H * 0.42), "NICE!" if won else "NOPE!", 96, skin.accent2 if won else skin.accent)
		if reason != "":
			text(Vector2(W / 2.0, H * 0.42 + 84.0), reason, 34, skin.white)
	if _flash.a > 0.0:
		o.draw_rect(Rect2(Vector2.ZERO, SIZE), _flash)
	_canvas = null
