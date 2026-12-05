## Wordle page. Layout lives in word_page.tscn; board + keyboard come in the next pieces.
extends PanelContainer

signal help_pressed
signal hint_pressed


func _ready() -> void:
	%Help.pressed.connect(help_pressed.emit)
	%Hint.pressed.connect(hint_pressed.emit)
