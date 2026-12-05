## A slider made for tuning. Click to jump there; drag moves relative to where
## you are: Shift = fine (×0.1), Ctrl = coarse (×10). Shift/Ctrl-click starts a
## drag without jumping. The mouse wheel is left to scroll the list.
class_name TpFineSlider
extends Control

## While dragging or after a click, with the new (unclamped) value.
signal dragged(value: float)

const TRACK: Color = Color(1, 1, 1, 0.10)
const FILL: Color = Color(0.35, 0.65, 1.0, 0.55)
const KNOB: Color = Color(1, 1, 1, 0.95)

var min_value: float = 0.0
var max_value: float = 1.0
var value: float = 0.0

var _dragging: bool = false


func _init() -> void:
	custom_minimum_size = Vector2(110, 20)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mouse_filter = Control.MOUSE_FILTER_STOP
	focus_mode = Control.FOCUS_NONE
	mouse_default_cursor_shape = Control.CURSOR_HSIZE


func set_view(low: float, high: float, current: float) -> void:
	min_value = low
	max_value = high
	value = current
	queue_redraw()


func _draw() -> void:
	var bar: Rect2 = Rect2(0, size.y * 0.5 - 3, size.x, 6)
	draw_rect(bar, TRACK)
	var ratio: float = clampf(inverse_lerp(min_value, max_value, value), 0.0, 1.0)
	draw_rect(Rect2(bar.position, Vector2(bar.size.x * ratio, bar.size.y)), FILL)
	var x: float = size.x * ratio
	draw_rect(Rect2(x - 1.5, 2, 3, size.y - 4), KNOB)


func _gui_input(event: InputEvent) -> void:
	var button: InputEventMouseButton = event as InputEventMouseButton
	if button != null and button.button_index == MOUSE_BUTTON_LEFT:
		_dragging = button.pressed
		if button.pressed and not (button.shift_pressed or button.ctrl_pressed):
			dragged.emit(lerpf(min_value, max_value, clampf(button.position.x / maxf(size.x, 1.0), 0.0, 1.0)))
		accept_event()
		return
	var motion: InputEventMouseMotion = event as InputEventMouseMotion
	if motion != null and _dragging and not (motion.button_mask & MOUSE_BUTTON_MASK_LEFT):
		# The button was let go somewhere we didn't hear about: stop dragging.
		_dragging = false
		return
	if motion != null and _dragging:
		var multiplier: float = 1.0
		if motion.shift_pressed:
			multiplier = TpSliderMath.FINE
		elif motion.ctrl_pressed:
			multiplier = TpSliderMath.COARSE
		var per_pixel: float = (max_value - min_value) / maxf(size.x, 1.0)
		dragged.emit(value + motion.relative.x * per_pixel * multiplier)
		accept_event()

