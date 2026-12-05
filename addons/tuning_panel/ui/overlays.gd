## Things drawn over the game even with the panel closed, top-left: the A/B
## badge and the FPS overlay. Above the panel so the side panel never hides them.
class_name TpOverlays
extends CanvasLayer

const FPS_REFRESH: float = 0.25

var _badge: Label
var _fps: Label
var _fps_left: float = 0.0


func _ready() -> void:
	layer = 129
	process_mode = Node.PROCESS_MODE_ALWAYS
	var row: HBoxContainer = HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.position = Vector2(8, 8)
	row.alignment = BoxContainer.ALIGNMENT_BEGIN
	add_child(row)
	_badge = _make_label(row, 28)
	_fps = _make_label(row, 14)
	_fps.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_badge.visible = false
	_fps.visible = false


## Shows "A" or "B" ("" hides it). Pops a little on change.
func show_badge(profile: String) -> void:
	var changed: bool = _badge.text.strip_edges() != profile
	_badge.visible = not profile.is_empty()
	_badge.text = " %s " % profile
	if changed and _badge.visible:
		_badge.pivot_offset = _badge.size * 0.5
		_badge.scale = Vector2(1.35, 1.35)
		create_tween().tween_property(_badge, "scale", Vector2.ONE, 0.15)


func set_fps_visible(on: bool) -> void:
	_fps.visible = on


func fps_visible() -> bool:
	return _fps.visible


func _process(delta: float) -> void:
	if not _fps.visible:
		return
	_fps_left -= delta / maxf(Engine.time_scale, 0.0001)
	if _fps_left > 0.0:
		return
	_fps_left = FPS_REFRESH
	_fps.text = " %d FPS · %.1f ms · %d draws " % [
		Engine.get_frames_per_second(),
		Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0,
		Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
	]


func _make_label(parent: Control, font_size: int) -> Label:
	var label: Label = Label.new()
	label.add_theme_font_size_override("font_size", font_size)
	var box: StyleBoxFlat = StyleBoxFlat.new()
	box.bg_color = Color(0, 0, 0, 0.6)
	box.set_corner_radius_all(4)
	box.set_content_margin_all(4)
	label.add_theme_stylebox_override("normal", box)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(label)
	return label
