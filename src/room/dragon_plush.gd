@tool
## Dragon plush placeholder (a nod to her favourite dragons). Move/resize it in the editor.
class_name DragonPlush
extends Control

const BODY := Color("#1d1d26")


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)


func _r(x: float, y: float, w: float, h: float, c: Color) -> void:
	draw_rect(Rect2(size * Vector2(x, y), size * Vector2(w, h)), c)


func _draw() -> void:
	_r(0.2, 0.4, 0.5, 0.4, BODY)    # body
	_r(0.6, 0.2, 0.3, 0.35, BODY)   # head
	_r(0.3, 0.1, 0.15, 0.3, BODY)   # wing
	_r(0.0, 0.6, 0.22, 0.1, BODY)   # tail
	_r(0.25, 0.8, 0.08, 0.15, BODY) # legs
	_r(0.55, 0.8, 0.08, 0.15, BODY)
	_r(0.68, 0.3, 0.08, 0.1, Palette.LIME)  # eyes
	_r(0.8, 0.3, 0.06, 0.1, Palette.LIME)
