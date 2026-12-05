## The Debug tab: panel & game options (pause while open, game speed, FPS),
## then every debug command as a button in foldable sections, with search.
class_name TpDebugTab
extends VBoxContainer

var tune: Node

var _search: LineEdit
var _list: VBoxContainer
var _speed: HSlider
var _speed_label: Label
var _buttons: Array[Button] = []


func setup(owner_tune: Node) -> void:
	tune = owner_tune
	name = "Debug"
	_build_options()
	add_child(HSeparator.new())
	_search = LineEdit.new()
	_search.placeholder_text = "Search commands"
	_search.clear_button_enabled = true
	_search.text_changed.connect(func(_text: String) -> void: _filter())
	add_child(_search)
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_list)
	rebuild()


## Lists the commands again (after one is added or a key is rebound).
func rebuild() -> void:
	for child: Node in _list.get_children():
		child.queue_free()
	_buttons.clear()
	for section: String in tune.commands.sections():
		var group: TpGroupBox = TpGroupBox.new()
		_list.add_child(group)
		group.setup(section, section, false)
		for entry: TpCommands.Entry in tune.commands.in_section(section):
			group.body.add_child(_command_button(entry))
	_filter()


func refresh() -> void:
	_speed.set_value_no_signal(tune.state.game_speed)
	_speed_label.text = "Game speed %s×" % String.num(tune.state.game_speed, 2)
	for button: Button in _buttons:
		var entry: TpCommands.Entry = button.get_meta("entry")
		if entry.is_toggle:
			button.set_pressed_no_signal(entry.on)


func _build_options() -> void:
	var pause: CheckBox = CheckBox.new()
	pause.text = "Pause game while panel is open"
	pause.button_pressed = tune.state.pause_while_open
	pause.toggled.connect(func(on: bool) -> void:
		tune.state.set_pause_while_open(on)
		tune.prefs.set_value("pause_while_open", on))
	add_child(pause)
	var line: HBoxContainer = HBoxContainer.new()
	add_child(line)
	_speed_label = Label.new()
	_speed_label.custom_minimum_size.x = 140
	line.add_child(_speed_label)
	_speed = HSlider.new()
	_speed.min_value = 0.0
	_speed.max_value = 2.0
	_speed.step = 0.05
	_speed.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tune.panel.add_tip(_speed, "Game speed", "Slow-mo: really slows the game down (time scale).")
	_speed.value_changed.connect(func(speed: float) -> void:
		tune.state.set_game_speed(speed)
		refresh())
	line.add_child(_speed)
	var reset: Button = Button.new()
	reset.text = "1×"
	reset.focus_mode = Control.FOCUS_NONE
	reset.pressed.connect(func() -> void:
		tune.state.reset_game_speed()
		refresh())
	line.add_child(reset)
	var fps: CheckBox = CheckBox.new()
	fps.text = "FPS overlay (%s)" % tune.keys.key_for("debug/fps")
	fps.toggled.connect(func(on: bool) -> void: tune.panel.set_fps_visible(on))
	add_child(fps)
	refresh()


func _command_button(entry: TpCommands.Entry) -> Button:
	var button: Button = Button.new()
	var key: String = tune.keys.key_for(entry.action)
	button.text = entry.name + ("   [%s]" % TpKeyBindings.pretty(key) if not key.is_empty() else "")
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.toggle_mode = entry.is_toggle
	button.focus_mode = Control.FOCUS_NONE
	tune.panel.add_tip(button, entry.name, entry.description if not entry.description.is_empty() else entry.path)
	button.set_meta("entry", entry)
	button.pressed.connect(func() -> void:
		tune.commands.run(entry.path)
		refresh())
	_buttons.append(button)
	return button


func _filter() -> void:
	var words: PackedStringArray = _search.text.to_lower().split(" ", false)
	for button: Button in _buttons:
		var entry: TpCommands.Entry = button.get_meta("entry")
		var text: String = (entry.path + " " + entry.description).to_lower()
		button.visible = words.is_empty() or Array(words).all(func(word: String) -> bool: return text.contains(word))
