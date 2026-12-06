@tool
## The food box on the shelf. Press and drag it over the water, then wiggle side to side:
## every shake drops a pinch of flakes (shaken signal). Let go and it floats home.
## Placeholder art drawn in code; move/resize the node in main.tscn.
class_name FoodBox
extends Control

## Global point where flakes come out, and how many.
signal shaken(mouth_global: Vector2, flakes: int)

const BOX := Color("#d9a441")
const BOX_DARK := Color("#a8742a")
const LABEL := Color("#fbf3dc")
const FLAKE := Color("#e05a3a")

var _wiggle := SprinkleWiggle.new()
var _held := false
var _home_pos := Vector2.ZERO
var _grab_offset := Vector2.ZERO
var _vx := 0.0
var _last_x := 0.0
var _tween: Tween


func _ready() -> void:
	resized.connect(queue_redraw)
	pivot_offset = size / 2.0
	if Engine.is_editor_hint():
		return
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_DRAG
	tooltip_text = ""


func is_held() -> bool:
	return _held


func _gui_input(e: InputEvent) -> void:
	var b := e as InputEventMouseButton
	if b and b.button_index == MOUSE_BUTTON_LEFT:
		if b.pressed and not _held:
			_pick_up(b.global_position)
		elif not b.pressed and _held:
			_put_back()
		accept_event()
	elif e is InputEventMouseMotion and _held:
		global_position = (e as InputEventMouseMotion).global_position - _grab_offset
		accept_event()


func _pick_up(pointer: Vector2) -> void:
	if _tween and _tween.is_running():
		_tween.kill()  # grabbed mid-float: keep the old home
	else:
		_home_pos = position
	_held = true
	_grab_offset = pointer - global_position
	z_index = 20
	_wiggle.min_px = _t("food/wiggle_min_px", 30.0, {min = 2.0, max = 80.0, unit = "px", desc = "How far one side-to-side stroke must travel to count as a shake."})
	_wiggle.per_shake = _tw("food/flakes_per_shake", 2, {min = 1, max = 20, desc = "Flakes dropped per shake."})
	_wiggle.warm_up = _tw("food/warm_up_shakes", 3, {min = 0, max = 20, desc = "Shakes after picking the box up before any flakes come out."})
	_wiggle.reset()
	_last_x = global_position.x
	scale = Vector2.ONE * _t("food/lift_scale", 1.15, {min = 1.0, max = 2.0, desc = "How much bigger the box looks while held."})


func _put_back() -> void:
	_held = false
	_tween = create_tween().set_parallel()
	var secs := _t("food/return_ms", 250.0, {min = 0.0, max = 1500.0, unit = "ms", desc = "How long the box takes to float back to the shelf."}) / 1000.0
	_tween.tween_property(self, "position", _home_pos, secs).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_tween.tween_property(self, "rotation", 0.0, secs)
	_tween.tween_property(self, "scale", Vector2.ONE, secs)
	_tween.chain().tween_callback(func() -> void: z_index = 0)


func _process(dt: float) -> void:
	if Engine.is_editor_hint() or not _held:
		return
	var x := global_position.x
	_vx = lerpf(_vx, (x - _last_x) / maxf(dt, 0.001), clampf(dt * 12.0, 0.0, 1.0))
	_last_x = x
	var tilt_max := _t("food/box_tilt_max", 0.7, {min = 0.0, max = 1.6, unit = "rad", desc = "Most the box tips over while you shake it."})
	var tilt := clampf(_vx * _t("food/box_tilt", 0.0012, {min = 0.0, max = 0.01, desc = "How much shaking speed tips the box."}), -tilt_max, tilt_max)
	var held := deg_to_rad(_t("food/held_angle", 135.0, {min = 0.0, max = 180.0, unit = "°", desc = "How far the box tips while held (180 = open top straight down)."}))
	rotation = lerpf(rotation, held + tilt, clampf(dt * 14.0, 0.0, 1.0))
	var n := _wiggle.feed(x, true)
	if n > 0:
		shaken.emit(mouth_global(), n)


## Where the flakes fall from: the box's open top, wherever it is pointing.
func mouth_global() -> Vector2:
	return get_global_transform() * Vector2(size.x * 0.5, 0.0)


func _draw() -> void:
	var w := size.x
	var h := size.y
	draw_rect(Rect2(0, h * 0.08, w, h * 0.92), BOX)
	draw_rect(Rect2(0, h * 0.08, w * 0.15, h * 0.92), BOX_DARK)
	draw_rect(Rect2(w * 0.2, h * 0.35, w * 0.65, h * 0.3), LABEL)
	draw_rect(Rect2(w * 0.4, h * 0.42, w * 0.25, h * 0.16), FLAKE)
	draw_rect(Rect2(w * 0.1, 0, w * 0.8, h * 0.1), BOX_DARK)  # open top


func _t(id: String, v: float, o: Dictionary) -> float:
	var tune := get_node_or_null("/root/Tune")
	return tune.number(id, v, o) if tune else v


func _tw(id: String, v: int, o: Dictionary) -> int:
	var tune := get_node_or_null("/root/Tune")
	return tune.whole(id, v, o) if tune else v
