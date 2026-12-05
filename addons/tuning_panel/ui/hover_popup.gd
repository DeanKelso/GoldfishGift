## The panel's hover pop-up: solid black, opens to the LEFT of the mouse (so it
## sits over the game, not over the panel). Shows after a short delay while the
## mouse stays on the source control, hides as soon as it leaves.
class_name TpHoverPopup
extends PanelContainer

const DELAY: float = 0.35
const GAP: Vector2 = Vector2(14, 10)
const EDGE: float = 4.0

var _source: Control
var _builder: Callable
var _wait: float = 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_level = true
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = Color.BLACK
	style.border_color = Color(1, 1, 1, 0.25)
	style.set_border_width_all(1)
	style.set_corner_radius_all(4)
	style.set_content_margin_all(10)
	add_theme_stylebox_override("panel", style)
	visible = false


## Hovering [param source] starts the delay; [param builder] makes the content.
func request(source: Control, builder: Callable) -> void:
	if source == _source:
		return
	_hide_tip()
	_source = source
	_builder = builder
	_wait = DELAY


## Shows a pop-up with a title and text on [param control] when hovered.
func attach(control: Control, title: String, body: String) -> void:
	control.mouse_entered.connect(
		func() -> void: request(control, func() -> Control: return TpHoverTip.simple(title, body))
	)


func _process(delta: float) -> void:
	if _source == null:
		return
	if not is_instance_valid(_source) or not _source.is_visible_in_tree() \
			or not _source.get_global_rect().has_point(_source.get_global_mouse_position()):
		_hide_tip()
		_source = null
		return
	if visible:
		return
	_wait -= delta / maxf(Engine.time_scale, 0.0001)
	if _wait <= 0.0:
		_show_tip()


func _show_tip() -> void:
	var content: Control = _builder.call()
	if content == null:
		return
	content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(content)
	visible = true
	reset_size()
	var mouse: Vector2 = get_global_mouse_position()
	var screen: Vector2 = get_viewport_rect().size
	var spot: Vector2 = Vector2(mouse.x - size.x - GAP.x, mouse.y + GAP.y)
	spot.x = clampf(spot.x, EDGE, maxf(EDGE, screen.x - size.x - EDGE))
	spot.y = clampf(spot.y, EDGE, maxf(EDGE, screen.y - size.y - EDGE))
	global_position = spot


func _hide_tip() -> void:
	visible = false
	for child: Node in get_children():
		child.queue_free()
