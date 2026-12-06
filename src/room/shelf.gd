@tool
## The shelf board, along the bottom of this rect (the space above is for what stands on it;
## child nodes like Books move with it).
class_name Shelf
extends RoomObject


func _draw() -> void:
	_r(0.0, 0.815, 1.0, 0.185, Palette.BARK)
