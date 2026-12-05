## A foldable group (folder, file or key group) in the Tuning and Debug tabs.
class_name TpGroupBox
extends VBoxContainer

const INDENT: int = 14
const CHANGED: Color = Color("ffd75e")

## Fold state key, kept across rebuilds.
var path: String = ""
## Where new rows and subgroups go.
var body: VBoxContainer

var _header: Button
var _title: String = ""
var _folded: bool = false


func setup(title: String, group_path: String, folded: bool) -> void:
	_title = title
	path = group_path
	_header = Button.new()
	_header.flat = true
	_header.alignment = HORIZONTAL_ALIGNMENT_LEFT
	_header.focus_mode = Control.FOCUS_NONE
	_header.pressed.connect(func() -> void: set_folded(not _folded, true))
	add_child(_header)
	var margin: MarginContainer = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", INDENT)
	add_child(margin)
	body = VBoxContainer.new()
	body.add_theme_constant_override("separation", 1)
	margin.add_child(body)
	set_folded(folded, false)
	set_changed(false)


## Folds or opens. [param remember] tells the owner (it keeps fold states).
func set_folded(folded: bool, remember: bool) -> void:
	_folded = folded
	body.get_parent().visible = not folded
	_header.text = ("▸ " if folded else "▾ ") + _title + (" *" if _header.has_meta("changed") else "")
	if remember:
		folded_changed.emit(path, folded)


func is_folded() -> bool:
	return _folded


## Yellow * when something inside changed.
func set_changed(changed: bool) -> void:
	if changed:
		_header.set_meta("changed", true)
		_header.add_theme_color_override("font_color", CHANGED)
	else:
		_header.remove_meta("changed")
		_header.remove_theme_color_override("font_color")
	_header.text = ("▸ " if _folded else "▾ ") + _title + (" *" if changed else "")


signal folded_changed(group_path: String, folded: bool)
