class_name ForeverGame
extends Node2D
## The base every microgame extends. A microgame is one file:
##
##   extends ForeverGame
##   const TITLE = "Soda Burp"           # its name on the road
##   const COMMAND = "BURP!"             # shouted on screen as it starts: one or two words
##   const VERB = "hold"                 # tap | hold | drag | swipe: the only thing the player does
##   const BLURB = "…"                   # one silly sentence for the level card
##   const THOUGHTS = ["…", "…"]         # little sayings, one shown per level
##   const LENGTH = 5.0                  # seconds at speed 1 (4–8)
##   const SURVIVE = false               # true: lasting until the end wins (dodge games); false: the end is a loss
##
##   func _build(g)        set up; read dials here: g.dial("Speed", easy, hard)
##   func _tick(g, dt)     one fixed step (1/60 s × speed); call g.win() or g.lose("why")
##   func _draw_game(g)    draw with g.* helpers or draw_* (only here)
##   func _autoplay(g)     the bot: null, {"down": bool, "pos": Vector2}, {"tap": Vector2},
##                         or {"swipe_from": Vector2, "swipe_vel": Vector2}
##
## `g` is FGKit, the only thing a microgame talks to.

var _kit = null


func _build(_g) -> void:
	pass


func _tick(_g, _dt: float) -> void:
	pass


func _draw_game(_g) -> void:
	pass


func _autoplay(_g) -> Variant:
	return null


func _draw() -> void:
	if _kit != null:
		_kit._draw_game_now()
