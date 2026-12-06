@tool
## Base for room decor: a Control that draws placeholder blocks inside its own rect, so
## Dean can drag/resize each object in the editor and the game uses exactly that spot.
## Swap for a sprite later by replacing the object's script/children.
class_name RoomObject
extends Control


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)


## x, y, w, h in 0..1 of this object's rect.
func _r(x: float, y: float, w: float, h: float, c: Color) -> void:
	draw_rect(Rect2(size * Vector2(x, y), size * Vector2(w, h)), c)
