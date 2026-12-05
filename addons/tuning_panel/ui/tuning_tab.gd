## The Tuning tab: search, filters, save/revert, presets, fold all, and every
## setting as a row grouped folder > file > group (pinned ones on top).
class_name TpTuningTab
extends VBoxContainer

## Keys of a list item shown next to its number, e.g. "0  (id rat)".
const NAME_KEYS: PackedStringArray = ["id", "name", "level", "kind", "unit"]

var tune: Node

var _search: LineEdit
var _changed_only: CheckBox
var _pinned_only: CheckBox
var _missing_only: CheckBox
var _save: Button
var _presets: MenuButton
var _list: VBoxContainer
var _rows: Array[TpValueRow] = []
var _groups: Array[TpGroupBox] = []
var _folded: Dictionary = {}
var _last_file: String = ""


func setup(owner_tune: Node) -> void:
	tune = owner_tune
	name = "Tuning"
	var top: HBoxContainer = HBoxContainer.new()
	add_child(top)
	_search = LineEdit.new()
	_search.placeholder_text = "Search names and descriptions (Ctrl+F)"
	_search.clear_button_enabled = true
	_search.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_search.text_changed.connect(func(_text: String) -> void: apply_filter())
	top.add_child(_search)
	var filters: HBoxContainer = HBoxContainer.new()
	add_child(filters)
	_changed_only = _filter_box(filters, "Changed")
	_pinned_only = _filter_box(filters, "Pinned")
	_missing_only = _filter_box(filters, "No description")
	var tools: HFlowContainer = HFlowContainer.new()
	add_child(tools)
	_save = _tool(tools, "Save (Ctrl+S)", func() -> void: tune.panel.save_all())
	tune.panel.add_tip(_tool(tools, "Revert file", _revert_last_file), "", "Throws away unsaved changes in the file you last touched.")
	_tool(tools, "Revert all", func() -> void:
		tune.revert_all()
		tune.panel.report("Reverted every unsaved change.", true))
	_tool(tools, "Fold all", func() -> void: _fold_all(true))
	_tool(tools, "Open all", func() -> void: _fold_all(false))
	_presets = MenuButton.new()
	_presets.text = "Presets ▾"
	_presets.flat = false
	_presets.about_to_popup.connect(_fill_presets)
	_presets.get_popup().id_pressed.connect(_on_preset_picked)
	tools.add_child(_presets)
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_list)
	rebuild()


func focus_search() -> void:
	_search.grab_focus()
	_search.select_all()


## Lists every setting again (start, file reloads, pins).
func rebuild() -> void:
	for child: Node in _list.get_children():
		child.queue_free()
	_rows.clear()
	_groups.clear()
	var pins: Dictionary = tune.prefs.pins()
	if not pins.is_empty():
		var pinned: TpGroupBox = _make_group(_list, "★ Pinned", "★", false)
		for id: String in pins:
			var setting: TpSetting = tune.registry.get_setting(id)
			if setting != null:
				_add_row(pinned.body, setting, id.replace("|", " › "), [pinned])
	var by_path: Dictionary = {}
	for setting: TpSetting in tune.registry.all():
		var parts: PackedStringArray = _parts(setting.id)
		var parent: VBoxContainer = _list
		var chain: Array[Control] = []
		var path: String = ""
		for depth: int in parts.size() - 1:
			path += "/" + parts[depth]
			if not by_path.has(path):
				var title: String = _title(setting, parts, depth)
				by_path[path] = _make_group(parent, title, path, _folded.get(path, parts[depth].ends_with(".json")))
			var group: TpGroupBox = by_path[path]
			chain.append(group)
			parent = group.body
		_add_row(parent, setting, parts[parts.size() - 1], chain)
	apply_filter()
	refresh()


## Redraws values and changed marks.
func refresh() -> void:
	for row: TpValueRow in _rows:
		row.refresh()
	_refresh_marks()


func _refresh_marks() -> void:
	var count: int = tune.changed_count()
	_save.text = "Save %d (Ctrl+S)" % count if count > 0 else "Save (Ctrl+S)"
	var changed_groups: Dictionary = {}
	for row: TpValueRow in _rows:
		var setting: TpSetting = row.setting()
		if setting != null and setting.is_changed():
			for group: Control in row.groups:
				changed_groups[group] = true
	for group: TpGroupBox in _groups:
		group.set_changed(changed_groups.has(group))


## Redraws only the rows of [param id].
func refresh_setting(id: String) -> void:
	for row: TpValueRow in _rows:
		if row.setting_id == id:
			row.refresh()
			var setting: TpSetting = row.setting()
			if setting != null and setting.source == "data":
				_last_file = setting.file
	_refresh_marks()


func apply_filter() -> void:
	var words: String = _search.text.strip_edges()
	var options: Dictionary = {
		"changed_only": _changed_only.button_pressed,
		"pinned_only": _pinned_only.button_pressed,
		"missing_only": _missing_only.button_pressed,
		"pins": tune.prefs.pins(),
	}
	var filtering: bool = not words.is_empty() or options["changed_only"] or options["pinned_only"] or options["missing_only"]
	var shown_groups: Dictionary = {}
	for row: TpValueRow in _rows:
		var setting: TpSetting = row.setting()
		row.visible = setting != null and TpFilter.matches(setting, words, options)
		if row.visible:
			for group: Control in row.groups:
				shown_groups[group] = true
	for group: TpGroupBox in _groups:
		group.visible = shown_groups.has(group)
		if filtering and group.visible:
			group.set_folded(false, false)
		elif not filtering:
			group.set_folded(_folded.get(group.path, group.is_folded()), false)


func _parts(id: String) -> PackedStringArray:
	if id.contains("|"):
		var parts: PackedStringArray = id.get_slice("|", 0).split("/")
		parts.append_array(id.get_slice("|", 1).split("/"))
		return parts
	return id.split("/")


# "0  (id rat)" for a list item with a name-like key, else the part itself.
func _title(setting: TpSetting, parts: PackedStringArray, depth: int) -> String:
	var part: String = parts[depth]
	if not part.is_valid_int() or setting.source != "data":
		return part
	var file_depth: int = setting.id.get_slice("|", 0).split("/").size()
	var keys: PackedStringArray = parts.slice(file_depth, depth + 1)
	var at: Variant = tune.json.doc(setting.file)
	for key: String in keys:
		if at is Array and key.is_valid_int() and int(key) < at.size():
			at = at[int(key)]
		elif at is Dictionary and at.has(key):
			at = at[key]
		else:
			return "#" + part
	if at is Dictionary:
		for name_key: String in NAME_KEYS:
			if at.has(name_key):
				return "%s  (%s %s)" % [part, name_key, str(at[name_key])]
	return "#" + part


func _make_group(parent: Control, title: String, path: String, folded: bool) -> TpGroupBox:
	var group: TpGroupBox = TpGroupBox.new()
	parent.add_child(group)
	group.setup(title, path, folded)
	group.folded_changed.connect(func(group_path: String, is_folded: bool) -> void: _folded[group_path] = is_folded)
	_groups.append(group)
	return group


func _add_row(parent: Control, setting: TpSetting, label: String, chain: Array[Control]) -> void:
	var row: TpValueRow = TpValueRow.new()
	row.groups = chain
	parent.add_child(row)
	row.setup(tune, setting, label)
	_rows.append(row)


func _fold_all(folded: bool) -> void:
	for group: TpGroupBox in _groups:
		group.set_folded(folded, true)


func _revert_last_file() -> void:
	if _last_file.is_empty():
		tune.panel.report("Change something in a data file first.", false)
		return
	tune.revert_file(_last_file)
	tune.panel.report("Reverted " + _last_file.get_file(), true)


func _fill_presets() -> void:
	var popup: PopupMenu = _presets.get_popup()
	popup.clear()
	popup.add_item("Save preset as…", 0)
	popup.add_separator()
	var names: PackedStringArray = tune.list_presets()
	for index: int in names.size():
		popup.add_item("Load: " + names[index], index + 1)
	if names.is_empty():
		popup.add_item("(no presets yet)", -2)
		popup.set_item_disabled(popup.item_count - 1, true)


func _on_preset_picked(id: int) -> void:
	if id == 0:
		tune.panel.ask_name("Save preset as", func(preset: String) -> void:
			tune.save_preset(preset)
			tune.panel.report("Saved preset " + preset, true))
		return
	var preset_name: String = tune.list_presets()[id - 1]
	var unknown: PackedStringArray = tune.load_preset(preset_name)
	var note: String = "" if unknown.is_empty() else " (%d old values skipped)" % unknown.size()
	tune.panel.report("Loaded preset %s as unsaved changes%s." % [preset_name, note], unknown.is_empty())


func _filter_box(parent: Control, text: String) -> CheckBox:
	var box: CheckBox = CheckBox.new()
	box.text = text
	box.focus_mode = Control.FOCUS_NONE
	box.toggled.connect(func(_on: bool) -> void: apply_filter())
	parent.add_child(box)
	return box


func _tool(parent: Control, text: String, action: Callable) -> Button:
	var button: Button = Button.new()
	button.text = text
	button.focus_mode = Control.FOCUS_NONE
	button.pressed.connect(action)
	parent.add_child(button)
	return button
