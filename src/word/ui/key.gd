## One keyboard key. Set `code` in the Inspector: a letter, "enter" or "backspace".
## The text on the key is just its label: rename it freely.
class_name WordKey
extends Button

signal key_pressed(code: String)

const STYLE := {-1: &"KeyPlain", 0: &"KeyGray", 1: &"KeyYellow", 2: &"KeyGreen"}

@export var code := "a"


func _ready() -> void:
	focus_mode = Control.FOCUS_NONE
	pressed.connect(func() -> void: key_pressed.emit(code))


func set_result(r: int) -> void:
	theme_type_variation = STYLE.get(r, &"KeyPlain")
