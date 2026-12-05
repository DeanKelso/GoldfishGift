@tool
## Cottage room greybox: striped wall, window, shelf with books, plant, dog figurine.
## Draws inside this Control's rect (resize/move it in the editor). Placeholder — swap for art in M5.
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
	_r(0.62, 0.1, 0.27, 0.42, Palette.BARK_DARK)          # window frame
	_r(0.64, 0.13, 0.23, 0.35, Color("#9fd3e0"))          # sky
	_r(0.64, 0.36, 0.23, 0.12, Color("#7fbf5a"))          # hills
	_r(0.75, 0.13, 0.01, 0.35, Palette.BARK_DARK)
	_r(0.6, 0.52, 0.31, 0.05, Palette.BARK)               # window sill
	_r(0.08, 0.6, 0.42, 0.05, Palette.BARK)               # shelf
	var books := [Color("#7b4a8a"), Color("#2f6e7a"), Color("#b55d4c"), Color("#4f7a35"), Color("#d9a441")]
	for i in books.size():
		var h := 0.16 + (i % 3) * 0.03
		_r(0.1 + i * 0.03, 0.6 - h, 0.025, h, books[i])
	_r(0.33, 0.5, 0.05, 0.1, Color("#a0603a"))            # plant pot
	_r(0.34, 0.38, 0.015, 0.12, Palette.PLANT)
	_r(0.36, 0.34, 0.015, 0.16, Palette.LEAF)
	_r(0.41, 0.53, 0.06, 0.07, Color("#c8a27a"))          # dog figurine
	_r(0.45, 0.49, 0.03, 0.05, Color("#c8a27a"))
	_r(0, 0.88, 1, 0.12, Color("#7a5236"))                # desk edge
