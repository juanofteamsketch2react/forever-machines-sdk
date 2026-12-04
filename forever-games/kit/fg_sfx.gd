class_name FGSfx
extends Node
## Every sound is synthesised, rendered once into a little AudioStreamWAV and cached (this plays in the web export's
## sample mode, where streamed generators don't). Crude by design: farts, burps, squelches, boings, slaps, honks,
## plus a few clean voices for melody (blip, pluck, chime) that the kit keeps on the level's scale.

const RATE := 22050
const KINDS := ["blip", "pluck", "chime", "thud", "pop", "zap", "hiss", "fart", "burp", "squelch", "boing", "slap", "honk", "splat"]

var _players: Array[AudioStreamPlayer] = []
var _cache := {}
var _next := 0
var muted := false


func _ready() -> void:
	for i in 12:
		var p := AudioStreamPlayer.new()
		p.bus = "Master"
		add_child(p)
		_players.append(p)


func play(kind: String, freq: float, vol: float = 1.0) -> void:
	if muted or _players.is_empty():
		return
	var key := "%s:%d" % [kind, int(freq)]
	var s: AudioStreamWAV = _cache.get(key)
	if s == null:
		s = render(kind, freq)
		_cache[key] = s
	var p: AudioStreamPlayer = null
	for q in _players:
		if not q.playing:
			p = q
			break
	if p == null:
		p = _players[_next % _players.size()]
		_next += 1
	p.stream = s
	p.volume_db = linear_to_db(clampf(vol, 0.0, 2.0) * 0.55)
	p.play()


static func render(kind: String, f: float) -> AudioStreamWAV:
	var dur := 0.3
	match kind:
		"blip": dur = 0.09
		"pluck": dur = 0.4
		"chime": dur = 1.0
		"thud": dur = 0.3
		"pop": dur = 0.08
		"zap": dur = 0.2
		"hiss": dur = 0.3
		"fart": dur = 0.55
		"burp": dur = 0.7
		"squelch": dur = 0.25
		"boing": dur = 0.4
		"slap": dur = 0.1
		"honk": dur = 0.28
		"splat": dur = 0.3
	var n := int(dur * RATE)
	var data := PackedByteArray()
	data.resize(n * 2)
	var r := FGRng.new(FGRng.hash32(kind + str(int(f))))
	var ph := 0.0
	var ph2 := 0.0
	var lp := 0.0
	for i in n:
		var t := float(i) / RATE
		var x := 0.0
		match kind:
			"blip":
				ph += f / RATE
				x = (1.0 if fmod(ph, 1.0) < 0.5 else -1.0) * 0.3 * (1.0 - t / dur)
			"pluck":
				ph += f / RATE
				x = (sin(TAU * ph) + 0.5 * sin(2.0 * TAU * ph) + 0.25 * sin(3.0 * TAU * ph)) * 0.32 * exp(-t * 9.0)
			"chime":
				ph += f / RATE
				x = (sin(TAU * ph) * exp(-t * 3.0) + 0.4 * sin(2.76 * TAU * ph) * exp(-t * 5.0) + 0.25 * sin(5.4 * TAU * ph) * exp(-t * 8.0)) * 0.35
			"thud":
				ph += lerpf(150.0, 45.0, minf(1.0, t * 6.0)) / RATE
				x = sin(TAU * ph) * exp(-t * 14.0) * 0.8
			"pop":
				ph += lerpf(f, f * 3.0, t / dur) / RATE
				x = sin(TAU * ph) * (1.0 - t / dur) * 0.5
			"zap":
				ph += lerpf(f * 2.0, f * 0.4, t / dur) / RATE
				x = (fmod(ph, 1.0) * 2.0 - 1.0) * 0.3 * (1.0 - t / dur)
			"hiss":
				lp += 0.35 * (r.next() * 2.0 - 1.0 - lp)
				x = lp * exp(-t * 12.0) * 0.8
			"fart":
				# a buzzing lip: a sawtooth at 60–110 Hz whose pitch wobbles, through a soft filter, with a breathy edge
				var fr := f * (1.0 + 0.18 * sin(TAU * 7.0 * t) + 0.25 * sin(TAU * 2.3 * t)) * lerpf(1.1, 0.8, t / dur)
				ph += fr / RATE
				var saw := fmod(ph, 1.0) * 2.0 - 1.0
				lp += 0.25 * (saw + (r.next() * 2.0 - 1.0) * 0.35 - lp)
				var env := minf(1.0, t * 40.0) * (1.0 - pow(t / dur, 3.0))
				x = lp * env * 0.9
			"burp":
				var fr2 := f * (1.0 + 0.1 * sin(TAU * 11.0 * t)) * lerpf(1.0, 0.75, t / dur)
				ph += fr2 / RATE
				ph2 += fr2 * 4.1 / RATE
				var buzz := (fmod(ph, 1.0) * 2.0 - 1.0) * (0.6 + 0.4 * sin(TAU * ph2))
				lp += 0.18 * (buzz - lp)
				x = lp * minf(1.0, t * 25.0) * (1.0 - t / dur) * 1.1
			"squelch":
				ph += lerpf(f * 1.5, f * 0.5, t / dur) / RATE
				lp += 0.4 * (r.next() * 2.0 - 1.0 - lp)
				x = (sin(TAU * ph) * 0.5 + lp * 0.5) * (1.0 - t / dur) * 0.7
			"boing":
				ph += f * (1.0 + 0.6 * t / dur) * (1.0 + 0.08 * sin(TAU * 18.0 * t)) / RATE
				x = sin(TAU * ph) * exp(-t * 5.0) * 0.5
			"slap":
				lp += 0.7 * (r.next() * 2.0 - 1.0 - lp)
				x = lp * exp(-t * 45.0) + sin(TAU * 180.0 * t) * exp(-t * 60.0) * 0.5
			"honk":
				ph += f / RATE
				ph2 += f * 1.013 / RATE
				x = ((1.0 if fmod(ph, 1.0) < 0.4 else -1.0) + (1.0 if fmod(ph2, 1.0) < 0.4 else -1.0)) * 0.16 * minf(1.0, (dur - t) * 20.0)
			"splat":
				lp += 0.3 * (r.next() * 2.0 - 1.0 - lp)
				ph += lerpf(220.0, 60.0, t / dur) / RATE
				x = (lp * 0.8 + sin(TAU * ph) * 0.4) * exp(-t * 10.0)
		data.encode_s16(i * 2, int(clampf(x, -1.0, 1.0) * 32000.0))
	var s := AudioStreamWAV.new()
	s.format = AudioStreamWAV.FORMAT_16_BITS
	s.mix_rate = RATE
	s.stereo = false
	s.data = data
	return s
