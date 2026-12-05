## The real engine for TpPanelState: mouse mode, the tree's pause and time scale.
class_name TpEngine
extends RefCounted

var _node: Node

var mouse_mode: int:
	get:
		return Input.mouse_mode
	set(mode):
		Input.mouse_mode = mode as Input.MouseMode

var paused: bool:
	get:
		return _node.get_tree().paused if _node.is_inside_tree() else false
	set(on):
		if _node.is_inside_tree():
			_node.get_tree().paused = on

var time_scale: float:
	get:
		return Engine.time_scale
	set(scale):
		Engine.time_scale = scale


func _init(node: Node) -> void:
	_node = node
