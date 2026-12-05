## "How to play" card over the Wordle page. Tap anywhere (or Esc) to close.
## Text and the colour key are nodes in help_card.tscn: edit them in the editor.
class_name HelpCard
extends Control


func _ready() -> void:
	hide()


func _gui_input(event: InputEvent) -> void:
	var m := event as InputEventMouseButton
	if m and m.pressed and m.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		hide()
