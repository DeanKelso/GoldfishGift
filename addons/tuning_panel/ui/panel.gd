## The F3 panel: A/B bar + Tuning, Debug and Keys tabs, shown as a side panel
## over the game or in its own window (Shift+F3). Made by the Tune autoload in
## debug builds only.
class_name TpPanel
extends Node

const SIDE_WIDTH: float = 500.0
const MIN_SIDE_WIDTH: float = 320.0
const WINDOW_SIZE: Vector2i = Vector2i(560, 820)
const OK_COLOR: Color = Color("5fd38a")
const BAD_COLOR: Color = Color("ff6b6b")

var tune: Node
## The row under the mouse (arrow keys nudge it, R re-centers it).
var hovered_row: TpValueRow

var _content: PanelContainer
var _side_layer: CanvasLayer
var _side: Control
var _window: Window
var _mode_button: Button
var _status: Label
var _ab_bar: TpAbBar
var _tuning: TpTuningTab
var _debug: TpDebugTab
var _keys: TpKeysTab
var _tabs: TabContainer
var _overlays: TpOverlays
var _tip: TpHoverPopup
var _open: bool = false
var _resizing: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_overlays = TpOverlays.new()
	add_child(_overlays)
	_tip = TpHoverPopup.new()
	_build_content()
	# Lives in the content, so it shows in whichever window the panel is in.
	_content.add_child(_tip)
	_build_side()
	tune.changed.connect(_on_changed)
	tune.rebuilt.connect(_on_rebuilt)
	_show_errors()


#region Open, close, side or window


func is_open() -> bool:
	return _open


func open() -> void:
	_open = true
	_place_content()
	tune.state.open()
	refresh()


func close() -> void:
	_open = false
	var focused: Control = _focus_owner()
	if focused != null:
		focused.release_focus()
	_side.visible = false
	if _window != null:
		_remember_window()
		_window.hide()
	tune.state.close()


## Switches between the side panel and its own window.
func toggle_mode() -> void:
	tune.prefs.set_value("mode", "side" if _mode() == "window" else "window")
	if _open:
		_place_content()


func _mode() -> String:
	return tune.prefs.get_value("mode", "side")


func _place_content() -> void:
	var window_mode: bool = _mode() == "window"
	_mode_button.text = "▣ Side panel" if window_mode else "⧉ Own window"
	if _content.get_parent() != null:
		_content.get_parent().remove_child(_content)
	if window_mode:
		_ensure_window()
		_side.visible = false
		_window.add_child(_content)
		_content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_window.show()
	else:
		if _window != null:
			_remember_window()
			_window.hide()
		_side.add_child(_content)
		_content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_content.offset_left = 6
		_side.visible = true


func _ensure_window() -> void:
	if _window != null:
		return
	_window = Window.new()
	_window.visible = false
	_window.title = "Tuning Panel"
	_window.force_native = true
	_window.min_size = Vector2i(380, 400)
	_window.size = Vector2i(tune.prefs.get_value("window_size", [WINDOW_SIZE.x, WINDOW_SIZE.y])[0], tune.prefs.get_value("window_size", [WINDOW_SIZE.x, WINDOW_SIZE.y])[1])
	var saved_position: Variant = tune.prefs.get_value("window_position")
	if saved_position is Array and saved_position.size() == 2:
		_window.position = Vector2i(saved_position[0], saved_position[1])
	else:
		_window.initial_position = Window.WINDOW_INITIAL_POSITION_CENTER_MAIN_WINDOW_SCREEN
	_window.close_requested.connect(close)
	_window.window_input.connect(func(event: InputEvent) -> void: tune._input(event))
	add_child(_window)


func _remember_window() -> void:
	if _window != null and _window.visible:
		tune.prefs.set_value("window_size", [_window.size.x, _window.size.y])
		tune.prefs.set_value("window_position", [_window.position.x, _window.position.y])


#endregion
#region Keys


## Runs a panel key binding. True when it did something.
func run_action(action: String) -> bool:
	match action:
		"panel/toggle":
			close() if _open else open()
			return true
		"panel/mode":
			toggle_mode()
			return true
		"debug/fps":
			set_fps_visible(not _overlays.fps_visible())
			return true
		"panel/save":
			if _open:
				save_all()
			return _open
		"panel/search":
			if _open:
				_tabs.current_tab = 0
				_tuning.focus_search()
			return _open
	return false


## Called by Tune before key bindings. True when the panel used the key (or
## it must not reach the bindings, e.g. typing ";" in the search box).
func key_event(event: InputEventKey) -> bool:
	if not event.pressed:
		return false
	if not _keys.capturing.is_empty():
		_keys.capture(event)
		return true
	var command_key: bool = event.ctrl_pressed or event.alt_pressed or event.meta_pressed or (event.keycode >= KEY_F1 and event.keycode <= KEY_F35)
	if _focus_owner() is LineEdit:
		if event.keycode == KEY_ESCAPE:
			_focus_owner().release_focus()
			return true
		return not command_key
	if not _open:
		return false
	if event.keycode == KEY_ESCAPE:
		close()
		return true
	if hovered_row != null and is_instance_valid(hovered_row) and hovered_row.is_visible_in_tree() \
			and hovered_row.get_global_rect().has_point(hovered_row.get_global_mouse_position()):
		match event.keycode:
			KEY_RIGHT, KEY_UP:
				hovered_row.nudge(1, event.shift_pressed, event.ctrl_pressed)
				return true
			KEY_LEFT, KEY_DOWN:
				hovered_row.nudge(-1, event.shift_pressed, event.ctrl_pressed)
				return true
			KEY_R:
				if not command_key:
					hovered_row.recenter()
					return true
	return false


func _focus_owner() -> Control:
	var viewport: Viewport = _window if _window != null and _window.visible else get_viewport()
	return viewport.gui_get_focus_owner()


#endregion
#region Things the tabs call


func save_all() -> void:
	var count: int = tune.changed_count()
	var failed: PackedStringArray = tune.save_all()
	if failed.is_empty():
		report("Saved %d value%s." % [count, "" if count == 1 else "s"], true)
	else:
		report("Couldn't write: " + ", ".join(failed), false)
	refresh()


func toggle_pin(id: String) -> void:
	tune.set_pinned(id, not tune.is_pinned(id))
	_tuning.rebuild()


func keys_changed() -> void:
	_keys.rebuild()
	_debug.rebuild()
	_ab_bar.refresh()


## Hover pop-up (black, opens left) with [param body] on [param control].
func add_tip(control: Control, title: String, body: String) -> void:
	_tip.attach(control, title, body)


## Hover pop-up made by [param builder] while the mouse is on [param control].
func show_tip(control: Control, builder: Callable) -> void:
	_tip.request(control, builder)


func set_fps_visible(on: bool) -> void:
	_overlays.set_fps_visible(on)


## Shows [param message] in the status line (green when [param good]).
func report(message: String, good: bool) -> void:
	_status.text = message
	_status.add_theme_color_override("font_color", OK_COLOR if good else BAD_COLOR)


## Asks for a name, then calls [param done] with it.
func ask_name(title: String, done: Callable) -> void:
	var dialog: AcceptDialog = AcceptDialog.new()
	dialog.title = title
	var field: LineEdit = LineEdit.new()
	field.custom_minimum_size.x = 260
	dialog.add_child(field)
	dialog.register_text_enter(field)
	dialog.confirmed.connect(func() -> void:
		var text: String = field.text.strip_edges()
		if not text.is_empty():
			done.call(text)
		dialog.queue_free())
	dialog.canceled.connect(dialog.queue_free)
	_content.add_child(dialog)
	dialog.popup_centered()
	field.grab_focus()


func refresh() -> void:
	_tuning.refresh()
	_debug.refresh()
	_ab_bar.refresh()
	_overlays.show_badge(tune.ab.active)


func _on_changed(id: String) -> void:
	if _open:
		_tuning.refresh_setting(id)
		_ab_bar.refresh()
	_overlays.show_badge(tune.ab.active)


func _on_rebuilt() -> void:
	_tuning.rebuild()
	_debug.rebuild()
	_keys.rebuild()


func _show_errors() -> void:
	var errors: PackedStringArray = tune.errors()
	if not errors.is_empty():
		report("%d file problem(s): %s" % [errors.size(), errors[0]], false)
		add_tip(_status, "File problems", "\n".join(errors))


#endregion
#region Building


func _build_content() -> void:
	_content = PanelContainer.new()
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = Color(0.09, 0.10, 0.12, 0.94)
	style.set_content_margin_all(8)
	_content.add_theme_stylebox_override("panel", style)
	var column: VBoxContainer = VBoxContainer.new()
	_content.add_child(column)
	var header: HBoxContainer = HBoxContainer.new()
	column.add_child(header)
	var title: Label = Label.new()
	title.text = "Tuning Panel  (%s)" % tune.keys.key_for("panel/toggle")
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)
	_mode_button = _header_button(header, "⧉ Own window", toggle_mode)
	_header_button(header, "✕", close)
	_ab_bar = TpAbBar.new()
	column.add_child(_ab_bar)
	_ab_bar.setup(tune)
	_tabs = TabContainer.new()
	_tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(_tabs)
	_tuning = TpTuningTab.new()
	_tabs.add_child(_tuning)
	_tuning.setup(tune)
	_debug = TpDebugTab.new()
	_tabs.add_child(_debug)
	_debug.setup(tune)
	_keys = TpKeysTab.new()
	_tabs.add_child(_keys)
	_keys.setup(tune)
	_status = Label.new()
	_status.text = "Hover a setting to see what it does. Shift = fine, Ctrl = coarse."
	_status.clip_text = true
	_status.mouse_filter = Control.MOUSE_FILTER_PASS
	column.add_child(_status)


func _build_side() -> void:
	_side_layer = CanvasLayer.new()
	_side_layer.layer = 128
	add_child(_side_layer)
	_side = Control.new()
	_side.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_side_layer.add_child(_side)
	_side.set_anchors_and_offsets_preset(Control.PRESET_RIGHT_WIDE)
	_side.offset_left = -float(tune.prefs.get_value("side_width", SIDE_WIDTH))
	_side.visible = false
	var grip: ColorRect = ColorRect.new()
	grip.color = Color(1, 1, 1, 0.08)
	grip.mouse_default_cursor_shape = Control.CURSOR_HSIZE
	_side.add_child(grip)
	grip.set_anchors_and_offsets_preset(Control.PRESET_LEFT_WIDE)
	grip.offset_right = 6
	grip.gui_input.connect(_on_grip_input)


func _on_grip_input(event: InputEvent) -> void:
	var button: InputEventMouseButton = event as InputEventMouseButton
	if button != null and button.button_index == MOUSE_BUTTON_LEFT:
		_resizing = button.pressed
		if not button.pressed:
			tune.prefs.set_value("side_width", -_side.offset_left)
	var motion: InputEventMouseMotion = event as InputEventMouseMotion
	if motion != null and _resizing:
		var screen_width: float = _side.get_viewport_rect().size.x
		_side.offset_left = clampf(_side.offset_left + motion.relative.x, -screen_width + 50.0, -MIN_SIDE_WIDTH)


func _header_button(parent: Control, text: String, action: Callable) -> Button:
	var button: Button = Button.new()
	button.text = text
	button.flat = true
	button.focus_mode = Control.FOCUS_NONE
	button.pressed.connect(action)
	parent.add_child(button)
	return button

#endregion
