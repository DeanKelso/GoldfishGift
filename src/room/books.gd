@tool
## A row of books standing on the bottom edge of this rect.
class_name Books
extends RoomObject

const COLORS := [Color("#7b4a8a"), Color("#2f6e7a"), Color("#b55d4c"), Color("#4f7a35"), Color("#d9a441")]


func _draw() -> void:
	var step := 1.0 / COLORS.size()
	for i in COLORS.size():
		var h := (0.16 + (i % 3) * 0.03) / 0.22
		_r(i * step, 1.0 - h, step * 0.83, h, COLORS[i])
