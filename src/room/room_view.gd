@tool
## Cottage room greybox: just the striped wall and desk edge. The decor (window, shelf, books,
## plant, figurine, plush, food box) are child nodes: drag/resize them in main.tscn.
## Placeholder — swap for art in M5.
class_name RoomView
extends Control


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)


func _r(x: float, y: float, w: float, h: float, c: Color) -> void:
	# x, y, w, h in 0..1 of this control
	draw_rect(Rect2(size * Vector2(x, y), size * Vector2(w, h)), c)


func _draw() -> void:
	_r(0, 0, 1, 1, Palette.WALL)
	for i in 10:
		_r(i * 0.12, 0, 0.03, 1, Palette.WALL_STRIPE)
	_r(0, 0.88, 1, 0.12, Color("#7a5236"))                # desk edge
