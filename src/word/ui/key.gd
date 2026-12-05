## One keyboard key. Set `code` in the Inspector: a letter, "enter" or "backspace".
## The text on the key is just its label: rename it freely.
class_name WordKey
extends Button

signal key_pressed(code: String)

const STYLE := {-1: &"KeyPlain", 0: &"KeyGray", 1: &"KeyYellow", 2: &"KeyGreen"}

@export var code := "a"
## Keep typing while held (Backspace). Timing: word/repeat_delay_ms, word/repeat_rate_ms.
@export var repeats := false

var _repeat := KeyRepeat.new()


func _ready() -> void:
	focus_mode = Control.FOCUS_NONE
	set_process(repeats)
	if repeats:
		button_down.connect(func() -> void: _fire(_repeat.press()))
		button_up.connect(_repeat.release)
	else:
		pressed.connect(func() -> void: key_pressed.emit(code))


func _process(delta: float) -> void:
	if _repeat.held:
		_fire(_repeat.tick(delta, WordKey.repeat_delay(), WordKey.repeat_rate()))


func _fire(times: int) -> void:
	for i in times:
		key_pressed.emit(code)


static func repeat_delay() -> float:
	return Tune.whole("word/repeat_delay_ms", 350, {min = 50, max = 1500, unit = "ms", desc = "Hold Backspace: wait before it starts repeating."}) / 1000.0


static func repeat_rate() -> float:
	return Tune.whole("word/repeat_rate_ms", 45, {min = 10, max = 500, unit = "ms", desc = "Hold Backspace: time between repeats."}) / 1000.0


func set_result(r: int) -> void:
	theme_type_variation = STYLE.get(r, &"KeyPlain")
