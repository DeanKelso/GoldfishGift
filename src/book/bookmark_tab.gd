## A ribbon bookmark sticking up out of the top of the book (like the side ribbons in docs/Ref/Book.png).
## Drawn in code: colour, notch and text are Inspector knobs. The bottom tucks behind the page.
## The page that's open has its bookmark pulled up higher (`active`).
@tool
class_name BookmarkTab
extends Control

signal pressed

@export var text := "Shop":
	set(v):
		text = v
		queue_redraw()
@export var ribbon_color := Color("#c4452f"):
	set(v):
		ribbon_color = v
		queue_redraw()
@export var outline_color := Color("#3a2113")
@export var outline_px := 3.0
@export var notch_px := 9.0  # depth of the V cut in the top
@export var sunk_px := 10.0  # how much lower the closed bookmarks sit
@export var font_size := 15
@export var active := false:
	set(v):
		active = v
		queue_redraw()


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND


func _gui_input(event: InputEvent) -> void:
	var m := event as InputEventMouseButton
	if m and m.pressed and m.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		pressed.emit()


func _draw() -> void:
	var top := 0.0 if active else sunk_px
	var w := size.x
	var h := size.y
	var shape := PackedVector2Array([Vector2(0, top), Vector2(w / 2.0, top + notch_px), Vector2(w, top),
		Vector2(w, h), Vector2(0, h)])
	var fill := ribbon_color if active else ribbon_color.darkened(0.18)
	draw_colored_polygon(shape, fill)
	var line := shape.duplicate()
	line.append(shape[0])
	draw_polyline(line, outline_color, outline_px, true)
	var font := get_theme_font(&"font", &"Label")
	var ts := font.get_string_size(text, HORIZONTAL_ALIGNMENT_CENTER, -1, font_size)
	var base := Vector2((w - ts.x) / 2.0, top + notch_px + (h - top - notch_px - 8.0 + ts.y) / 2.0 - 3.0)
	draw_string_outline(font, base, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, 4, outline_color)
	draw_string(font, base, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Color("#fff8ea"))
