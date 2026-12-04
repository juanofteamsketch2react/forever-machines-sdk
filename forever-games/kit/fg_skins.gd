class_name FGSkins
extends RefCounted
## The skins, ported from Forever Machines' themes.js (same names, same colours, same mutant recipe), with the roles a
## microgame paints with. Cartoon outlines are always near-black, so every skin reads the same way: loud and crude.

const CURATED := {
	"live": {"label": "Live", "page": "#cdb8f0", "page-ink": "#2a1f3d", "dev": "#b4b4b4", "head": "#bebebe", "line": "#9a9a9a", "ink": "#111111", "dim": "#4a4a4a", "accent": "#ffad1f", "accent2": "#12dcef", "accent-ink": "#111111", "track": "#3b3b3b", "field": "#d6d6d6", "screen": "#1c1c1c", "screen-ink": "#12dcef", "screen-alt": "#ffad1f", "screen-dim": "#3a3a3a"},
	"phosphor": {"label": "Phosphor", "page": "#07110a", "page-ink": "#7dffa8", "dev": "#111a13", "head": "#16221a", "line": "#243427", "ink": "#b9ffcf", "dim": "#5e8a6a", "accent": "#ffb000", "accent2": "#39ff7a", "accent-ink": "#031007", "track": "#24342a", "field": "#0b130d", "screen": "#020805", "screen-ink": "#39ff7a", "screen-alt": "#ffb000", "screen-dim": "#12301c"},
	"bakelite": {"label": "Bakelite", "page": "#2b1d15", "page-ink": "#efe2c4", "dev": "#e9dfc8", "head": "#ddd0b3", "line": "#c2b292", "ink": "#2b1a10", "dim": "#7a634c", "accent": "#c8401c", "accent2": "#2f6b5e", "accent-ink": "#fff8ea", "track": "#b8a689", "field": "#f6efdd", "screen": "#24170f", "screen-ink": "#ffbf5a", "screen-alt": "#ff6a3d", "screen-dim": "#4a3424"},
	"riso": {"label": "Riso", "page": "#f1ece1", "page-ink": "#1d3fbb", "dev": "#fffdf7", "head": "#f6f1e4", "line": "#d9d2c2", "ink": "#1d3fbb", "dim": "#6b7bb8", "accent": "#ff4f9a", "accent2": "#1d3fbb", "accent-ink": "#ffffff", "track": "#e2dccd", "field": "#ffffff", "screen": "#1d3fbb", "screen-ink": "#fffdf7", "screen-alt": "#ff4f9a", "screen-dim": "#3553c8"},
	"midnight": {"label": "Midnight", "page": "#070a1c", "page-ink": "#c9d0ff", "dev": "#151b3d", "head": "#1b2249", "line": "#28326a", "ink": "#dfe4ff", "dim": "#7d87c4", "accent": "#ff3d9a", "accent2": "#3df5e0", "accent-ink": "#ffffff", "track": "#2a3470", "field": "#0d1230", "screen": "#05071a", "screen-ink": "#3df5e0", "screen-alt": "#ff3d9a", "screen-dim": "#1c2350"},
	"sulfur": {"label": "Sulfur", "page": "#1a1a12", "page-ink": "#f2d633", "dev": "#f2d633", "head": "#e8cb22", "line": "#c9ae12", "ink": "#141414", "dim": "#5b5110", "accent": "#141414", "accent2": "#e0301e", "accent-ink": "#f2d633", "track": "#b99f12", "field": "#fff5b0", "screen": "#141414", "screen-ink": "#f2d633", "screen-alt": "#e0301e", "screen-dim": "#3a3510"},
	"lab": {"label": "Laboratory", "page": "#dde2e6", "page-ink": "#1b1f23", "dev": "#f7f8f9", "head": "#eef0f2", "line": "#d5d9dd", "ink": "#1b1f23", "dim": "#8a9299", "accent": "#ff3b30", "accent2": "#0a84ff", "accent-ink": "#ffffff", "track": "#d5d9dd", "field": "#ffffff", "screen": "#e9edf0", "screen-ink": "#1b1f23", "screen-alt": "#ff3b30", "screen-dim": "#c7cdd2"},
	"moss": {"label": "Moss", "page": "#0f160e", "page-ink": "#e9e4cf", "dev": "#2d3a2a", "head": "#344331", "line": "#445640", "ink": "#e9e4cf", "dim": "#9aa58b", "accent": "#ff9d6b", "accent2": "#c6e86b", "accent-ink": "#1b1b1b", "track": "#1d261b", "field": "#1d261b", "screen": "#121a11", "screen-ink": "#c6e86b", "screen-alt": "#ff9d6b", "screen-dim": "#263224"},
	"ivory": {"label": "Ivory Tower", "page": "#4a4038", "page-ink": "#f4ecdc", "dev": "#f4ecdc", "head": "#eae0cc", "line": "#d4c7ad", "ink": "#2c2620", "dim": "#8c7f6c", "accent": "#3a6ea5", "accent2": "#c9772e", "accent-ink": "#ffffff", "track": "#d9ccb2", "field": "#fffaf0", "screen": "#2c2620", "screen-ink": "#f4ecdc", "screen-alt": "#c9772e", "screen-dim": "#4d433a"},
	"ultraviolet": {"label": "Ultraviolet", "page": "#12001f", "page-ink": "#e2c6ff", "dev": "#24073b", "head": "#2d0b49", "line": "#45176b", "ink": "#efdcff", "dim": "#a07cc2", "accent": "#d4ff3a", "accent2": "#b26bff", "accent-ink": "#12001f", "track": "#3a1460", "field": "#1a042c", "screen": "#0b0014", "screen-ink": "#d4ff3a", "screen-alt": "#ff5ed8", "screen-dim": "#2b0e47"},
	"textmode": {"label": "Text Mode", "page": "#1b1f4a", "page-ink": "#efe6cf", "dev": "#e3d9c3", "head": "#d8ccb1", "line": "#b8ab90", "ink": "#1b1f4a", "dim": "#6c6a8a", "accent": "#f2542d", "accent2": "#1f9bdc", "accent-ink": "#fffaf0", "track": "#c2b597", "field": "#f5efe0", "screen": "#0a1fa8", "screen-ink": "#e8e8e8", "screen-alt": "#ffd23f", "screen-dim": "#2236c0"},
}

const EXTRA := {
	"council": {"label": "Council", "page": "#24251f", "page-ink": "#e4dfcf", "dev": "#a8a59b", "head": "#b4b1a6", "line": "#8b887e", "ink": "#1c1d1a", "dim": "#55544c", "accent": "#ff8a1c", "accent2": "#2f5d4a", "accent-ink": "#1c1d1a", "track": "#7d7a70", "field": "#cbc8bc", "screen": "#12231c", "screen-ink": "#ffb35c", "screen-alt": "#f2df4a", "screen-dim": "#2c4a3d"},
	"lagoon": {"label": "Lagoon", "page": "#04141a", "page-ink": "#cdeee6", "dev": "#0b2a31", "head": "#0e343c", "line": "#1a4c56", "ink": "#d9f5ee", "dim": "#6fa7a4", "accent": "#ff8fc0", "accent2": "#5cf2c8", "accent-ink": "#04141a", "track": "#12404a", "field": "#06191e", "screen": "#031014", "screen-ink": "#5cf2c8", "screen-alt": "#ff8fc0", "screen-dim": "#0f3138"},
}

## Curated names in a fixed order, so the seeded pick is the same everywhere.
const ORDER := ["live", "phosphor", "bakelite", "riso", "midnight", "sulfur", "lab", "moss", "ivory", "ultraviolet", "textmode"]


class Skin:
	extends RefCounted
	var name := ""
	var label := ""
	var vars := {}
	## the page behind the game, and text on it
	var bg: Color
	var bg_ink: Color
	## the two loud colours, and a third and fourth fill for props and characters
	var accent: Color
	var accent2: Color
	var alt: Color
	var fill: Color
	var fill2: Color
	## a soft colour for shadows, ground, background shapes
	var dim: Color
	## cartoon outline: always near-black
	var outline := Color(0.07, 0.05, 0.09)
	## white of eyes, teeth, highlights
	var white := Color(0.98, 0.97, 0.93)

	func c(role: String) -> Color:
		return Color.html(String(vars.get(role, "#ff00ff")))


static func _make(n: String, v: Dictionary) -> Skin:
	var s := Skin.new()
	s.name = n
	s.label = String(v.get("label", n))
	s.vars = v
	s.bg = s.c("page")
	s.bg_ink = s.c("page-ink")
	s.accent = s.c("accent")
	s.accent2 = s.c("accent2")
	s.alt = s.c("screen-alt")
	s.fill = s.c("dev")
	s.fill2 = s.c("screen-ink")
	s.dim = s.bg.lerp(s.bg_ink, 0.18)
	# a skin whose accent is near the page (sulfur's black accent) still needs a loud colour
	if _dist(s.accent, s.bg) < 0.25:
		s.accent = s.alt
	if _dist(s.accent2, s.bg) < 0.25:
		s.accent2 = s.fill2
	if _dist(s.fill, s.bg) < 0.2:
		s.fill = s.c("field")
	return s


static func _dist(a: Color, b: Color) -> float:
	return Vector3(a.r - b.r, a.g - b.g, a.b - b.b).length()


static func by_name(n: String) -> Skin:
	if CURATED.has(n):
		return _make(n, CURATED[n])
	if EXTRA.has(n):
		return _make(n, EXTRA[n])
	return null


static func curated_names() -> Array:
	return ORDER.duplicate()


## hsl → hex, as themes.js does (so a mutant skin is the same colour on the site and here)
static func _hex(h: float, s: float, l: float) -> String:
	s /= 100.0
	l /= 100.0
	var a := s * minf(l, 1.0 - l)
	var out := "#"
	for n in [0.0, 8.0, 4.0]:
		var k := fmod(n + h / 30.0, 12.0)
		var f := l - a * maxf(-1.0, minf(k - 3.0, minf(9.0 - k, 1.0)))
		out += "%02x" % int(round(f * 255.0))
	return out


## A mutant skin from a seeded rng: a base hue, a light or dark body, two loud accents.
static func mutant(r: FGRng) -> Skin:
	var h := floorf(r.next() * 360.0)
	var dark := r.next() < 0.55
	var a1 := h + 140.0 + floorf(r.next() * 80.0)
	var a2 := h + 200.0 + floorf(r.next() * 60.0)
	var ds := 8.0 + floorf(r.next() * 22.0)
	var v := {}
	if dark:
		v = {"page": _hex(h, ds, 5), "page-ink": _hex(h, 40, 82), "dev": _hex(h, ds, 15), "head": _hex(h, ds, 19), "line": _hex(h, ds, 26), "ink": _hex(h, 25, 90), "dim": _hex(h, 15, 60), "track": _hex(h, ds, 28), "field": _hex(h, ds, 10), "screen": _hex(h, ds, 6), "screen-dim": _hex(h, ds + 10, 20)}
	else:
		v = {"page": _hex(h + 30, 30, 30), "page-ink": _hex(h, 30, 92), "dev": _hex(h, ds, 80), "head": _hex(h, ds, 85), "line": _hex(h, ds, 66), "ink": _hex(h, 30, 10), "dim": _hex(h, 15, 35), "track": _hex(h, ds, 58), "field": _hex(h, ds, 92), "screen": _hex(h, 30, 10), "screen-dim": _hex(h, 25, 22)}
	v["accent"] = _hex(a1, 95, 58)
	v["accent2"] = _hex(a2, 90, 60)
	v["accent-ink"] = _hex(h, 30, 8)
	v["screen-ink"] = _hex(a2, 95, 66)
	v["screen-alt"] = _hex(a1, 100, 62)
	v["label"] = "Mutant %d°" % int(h)
	return _make("mutant-%d" % int(h), v)
