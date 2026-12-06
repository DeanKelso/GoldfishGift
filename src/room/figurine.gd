@tool
## Little dog figurine. Placeholder art.
class_name Figurine
extends RoomObject

const CLAY := Color("#c8a27a")


func _draw() -> void:
	_r(0.0, 0.364, 0.857, 0.636, CLAY)   # body
	_r(0.571, 0.0, 0.429, 0.4545, CLAY)  # head
