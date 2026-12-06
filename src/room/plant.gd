@tool
## Potted plant. Placeholder art.
class_name Plant
extends RoomObject


func _draw() -> void:
	_r(0.0, 0.615, 1.0, 0.385, Color("#a0603a"))  # pot
	_r(0.2, 0.154, 0.3, 0.462, Palette.PLANT)
	_r(0.6, 0.0, 0.3, 0.615, Palette.LEAF)
