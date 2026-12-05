## "Next word in 6h 12m": counts down to the next daily word while it's on screen.
## Put it in any scene; change the wording with `template` in the Inspector.
class_name CountdownLabel
extends Label

@export var template := "Next word in %s"

var _left := 0.0


func _process(dt: float) -> void:
	_left -= dt
	if _left <= 0.0:
		_left = 1.0
		text = template % WordDay.countdown_text(WordTuning.seconds_until_next())
