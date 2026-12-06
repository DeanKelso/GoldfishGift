@tool
## The window with sky, hills and sill. Placeholder art.
class_name RoomWindow
extends RoomObject


func _draw() -> void:
	_r(0.065, 0.0, 0.871, 0.894, Palette.BARK_DARK)      # frame
	_r(0.129, 0.064, 0.742, 0.745, Color("#9fd3e0"))     # sky
	_r(0.129, 0.553, 0.742, 0.255, Color("#7fbf5a"))     # hills
	_r(0.484, 0.064, 0.032, 0.745, Palette.BARK_DARK)    # middle bar
	_r(0.0, 0.894, 1.0, 0.106, Palette.BARK)             # sill
