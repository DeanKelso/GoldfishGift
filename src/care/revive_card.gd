## "Gilligin fainted!" card: opened by tapping him while he's fainted. Revive pays and wakes
## him (main does the rules); Not yet just closes it. Edit text/layout in revive_card.tscn —
## the Revive button's text is a template: %d becomes the cost.
## Keys: Enter = Revive, Esc = Not yet.
class_name ReviveCard
extends Control

signal revive_pressed

var _template := ""


func _ready() -> void:
	hide()
	_template = %Revive.text
	%Revive.pressed.connect(func() -> void:
		hide()
		revive_pressed.emit())
	%Later.pressed.connect(hide)
	$Dim.gui_input.connect(func(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.pressed:
			hide())


func open(cost: int) -> void:
	%Revive.text = _template % cost if cost > 0 else %Revive.text.get_slice("·", 0).strip_edges() + " · free"
	show()


func _unhandled_key_input(e: InputEvent) -> void:
	if not visible or not e.pressed:
		return
	var k := (e as InputEventKey).keycode
	if k == KEY_ENTER or k == KEY_KP_ENTER:
		%Revive.pressed.emit()
		get_viewport().set_input_as_handled()
	elif k == KEY_ESCAPE:
		hide()
		get_viewport().set_input_as_handled()
