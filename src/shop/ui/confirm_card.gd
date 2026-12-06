## "Buy X for N?" Yes / No card over the page. Esc or a tap outside = No.
## Words: edit `question_format` in the Inspector (first %s = coupon, %d = price).
class_name ConfirmCard
extends Control

signal answered(yes: bool)

@export var question_format := "Buy %s for %d?"


func _ready() -> void:
	hide()
	%Yes.pressed.connect(_answer.bind(true))
	%No.pressed.connect(_answer.bind(false))


func ask(coupon: String, price: int) -> void:
	%Question.text = question_format % [coupon, price]
	show()


func _answer(yes: bool) -> void:
	hide()
	answered.emit(yes)


## Taps that reach the dim backdrop missed the card: No.
func _gui_input(event: InputEvent) -> void:
	var m := event as InputEventMouseButton
	if m and m.pressed and m.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		_answer(false)


## Esc while asking = No (returns true so the book doesn't also go back).
func cancel() -> bool:
	if not visible:
		return false
	_answer(false)
	return true
