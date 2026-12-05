## The Keys tab: every panel key and debug command key. Click a key, press the
## new one (Esc cancels, Backspace unbinds). Conflicts show in red.
class_name TpKeysTab
extends VBoxContainer

const CONFLICT: Color = Color("ff6b6b")
const NAMES: Dictionary = {
	"panel/toggle": "Open / close panel",
	"panel/mode": "Side panel ↔ separate window",
	"panel/save": "Save (panel open)",
	"panel/search": "Search (panel open)",
	"panel/mouse_to_game": "Hold: give mouse to game",
	"ab/flip": "A/B flip",
	"debug/fps": "FPS overlay",
}

var tune: Node
## The action waiting for a key press, or "".
var capturing: String = ""

var _list: VBoxContainer


func setup(owner_tune: Node) -> void:
	tune = owner_tune
	name = "Keys"
	var top: HBoxContainer = HBoxContainer.new()
	add_child(top)
	var hint: Label = Label.new()
	hint.text = "Click a key, then press the new one."
	hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(hint)
	var reset: Button = Button.new()
	reset.text = "Reset to defaults"
	reset.focus_mode = Control.FOCUS_NONE
	reset.pressed.connect(func() -> void:
		tune.keys.reset_all()
		tune.panel.keys_changed())
	top.add_child(reset)
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_child(scroll)
	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_list)
	rebuild()


func rebuild() -> void:
	for child: Node in _list.get_children():
		child.queue_free()
	var conflicts: Dictionary = tune.keys.conflicts()
	var ordered: Array = Array(tune.keys.actions())
	ordered.sort_custom(func(one: String, two: String) -> bool:
		if one.begins_with("cmd/") != two.begins_with("cmd/"):
			return not one.begins_with("cmd/")
		return one < two)
	for action: String in ordered:
		if action.begins_with("cmd/") and tune.commands.get_entry(action.trim_prefix("cmd/")) == null:
			continue
		var line: HBoxContainer = HBoxContainer.new()
		_list.add_child(line)
		var label: Label = Label.new()
		label.text = NAMES.get(action, "Debug: " + action.trim_prefix("cmd/"))
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		line.add_child(label)
		var key: String = tune.keys.key_for(action)
		var button: Button = Button.new()
		button.custom_minimum_size.x = 130
		button.focus_mode = Control.FOCUS_NONE
		button.text = "Press a key…" if capturing == action else (TpKeyBindings.pretty(key) if not key.is_empty() else "—")
		if conflicts.has(key):
			button.add_theme_color_override("font_color", CONFLICT)
			tune.panel.add_tip(button, "Key conflict", "Also used by: " + ", ".join(conflicts[key]))
		button.pressed.connect(func() -> void:
			capturing = action
			rebuild())
		line.add_child(button)


## Called by the panel with every key press while [member capturing].
func capture(event: InputEventKey) -> void:
	if event.keycode in [KEY_SHIFT, KEY_CTRL, KEY_META] or (event.keycode == KEY_ALT and capturing != "panel/mouse_to_game"):
		return
	var action: String = capturing
	capturing = ""
	if event.keycode == KEY_ESCAPE:
		rebuild()
		return
	tune.keys.set_key(action, "" if event.keycode == KEY_BACKSPACE else TpKeyBindings.text_of(event))
	tune.panel.keys_changed()
