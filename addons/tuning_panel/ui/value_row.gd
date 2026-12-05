## One setting in the Tuning tab: pin, name, slider (or checkbox / pick list),
## value box and re-center. Hover for what it does. Double-click the name to
## reset to the saved value. Click the value to type; mouse wheel on it nudges.
class_name TpValueRow
extends HBoxContainer

const CHANGED: Color = Color("ffd75e")
const MISSING: Color = Color("ff9b6b")

var tune: Node
var setting_id: String = ""
## The group boxes this row sits in, innermost last (for the changed marks).
var groups: Array[Control] = []

var _label_text: String = ""
var _pin: Button
var _name: Label
var _slider: TpFineSlider
var _field: LineEdit
var _check: CheckBox
var _option: OptionButton
var _center: Button


func setup(owner_tune: Node, setting: TpSetting, label_text: String) -> void:
	tune = owner_tune
	setting_id = setting.id
	_label_text = label_text
	mouse_filter = Control.MOUSE_FILTER_PASS
	_pin = _small_button("☆", "Pin to the top")
	_pin.pressed.connect(func() -> void: tune.panel.toggle_pin(setting_id))
	_name = Label.new()
	_name.custom_minimum_size.x = 150
	_name.clip_text = true
	_name.mouse_filter = Control.MOUSE_FILTER_PASS
	_name.gui_input.connect(_on_name_input)
	add_child(_name)
	match setting.type:
		"yes_no":
			_check = CheckBox.new()
			_check.toggled.connect(func(on: bool) -> void: tune.set_value(setting_id, on))
			add_child(_check)
		"choice":
			_option = OptionButton.new()
			for word: String in setting.choices:
				_option.add_item(word)
			_option.item_selected.connect(
				func(index: int) -> void: tune.set_value(setting_id, _option.get_item_text(index))
			)
			add_child(_option)
		_:
			_build_number()
	mouse_entered.connect(_on_hover)
	refresh()


func setting() -> TpSetting:
	return tune.registry.get_setting(setting_id)


## Shows the setting's value and marks (changed *, missing description ?).
func refresh() -> void:
	var current: TpSetting = setting()
	if current == null:
		return
	var mark: String = (" *" if current.is_changed() else "") + (" ?" if current.missing_description() else "")
	_name.text = _label_text + mark
	if current.is_changed():
		_name.add_theme_color_override("font_color", CHANGED)
	elif current.missing_description():
		_name.add_theme_color_override("font_color", MISSING)
	else:
		_name.remove_theme_color_override("font_color")
	_pin.text = "★" if tune.is_pinned(setting_id) else "☆"
	if _check != null:
		_check.set_pressed_no_signal(current.value)
	elif _option != null:
		_option.select(current.choices.find(current.value))
	elif _slider != null:
		var span: Vector2 = TpSliderMath.soft_range(current)
		_slider.set_view(span.x, span.y, float(current.value))
		if not _field.has_focus():
			_field.text = TpFormat.with_unit(current)


## One step up/down (arrow keys / wheel). Shift fine, Ctrl coarse.
func nudge(direction: int, fine: bool, coarse: bool) -> void:
	var current: TpSetting = setting()
	if current != null and current.type in ["number", "whole"]:
		tune.set_value(setting_id, TpSliderMath.nudge(current, direction, fine, coarse))


## Moves the slider range around the current value.
func recenter() -> void:
	var current: TpSetting = setting()
	if current != null and current.type in ["number", "whole"]:
		TpSliderMath.recenter(current)
		refresh()


func reset() -> void:
	var current: TpSetting = setting()
	if current != null:
		tune.set_value(setting_id, current.saved_value)


func _on_hover() -> void:
	tune.panel.hovered_row = self
	tune.panel.show_tip(self, func() -> Control:
		var current: TpSetting = setting()
		return TpHoverTip.for_setting(current) if current != null else null)


func _build_number() -> void:
	_slider = TpFineSlider.new()
	_slider.mouse_entered.connect(_on_hover)
	_slider.dragged.connect(func(to: float) -> void: tune.set_value(setting_id, to))
	add_child(_slider)
	_field = LineEdit.new()
	_field.custom_minimum_size.x = 92
	_field.select_all_on_focus = true
	_field.text_submitted.connect(func(_text: String) -> void: _apply_typed())
	_field.focus_entered.connect(func() -> void: _field.text = TpFormat.value(setting(), setting().value))
	_field.focus_exited.connect(func() -> void: _apply_typed())
	_field.gui_input.connect(_on_field_input)
	add_child(_field)
	_center = _small_button("↔", "Re-center the slider around the current value (R)")
	_center.pressed.connect(recenter)


func _apply_typed() -> void:
	var text: String = _field.text.strip_edges().split(" ", false)[0] if not _field.text.strip_edges().is_empty() else ""
	if text.is_valid_float():
		tune.set_value(setting_id, text.to_float())
	if _field.has_focus():
		_field.release_focus()
	refresh()


func _on_field_input(event: InputEvent) -> void:
	var button: InputEventMouseButton = event as InputEventMouseButton
	if button == null or not button.pressed:
		return
	if button.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
		nudge(1 if button.button_index == MOUSE_BUTTON_WHEEL_UP else -1, button.shift_pressed, button.ctrl_pressed)
		_field.accept_event()


func _on_name_input(event: InputEvent) -> void:
	var button: InputEventMouseButton = event as InputEventMouseButton
	if button != null and button.double_click and button.button_index == MOUSE_BUTTON_LEFT:
		reset()


func _small_button(text: String, tip: String) -> Button:
	var button: Button = Button.new()
	button.text = text
	button.flat = true
	button.focus_mode = Control.FOCUS_NONE
	add_child(button)
	tune.panel.add_tip(button, "", tip)
	return button
