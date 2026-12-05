## The A/B bar above the tabs: Start A/B Test, then A | B with flip, the
## differences list, and Save current / Save as preset / Cancel.
class_name TpAbBar
extends VBoxContainer

const ACTIVE: Color = Color("5fd38a")

var tune: Node

var _idle: HBoxContainer
var _resume: HBoxContainer
var _running: VBoxContainer
var _status: Label
var _diff_button: Button
var _diff_list: Label


func setup(owner_tune: Node) -> void:
	tune = owner_tune
	_idle = HBoxContainer.new()
	add_child(_idle)
	tune.panel.add_tip(_button(_idle, "Start A/B Test", _start), "A/B test",
		"Saves the current values as A and a copy as B. Change B, then flip with %s while playing."
		% TpKeyBindings.pretty(tune.keys.key_for("ab/flip")))
	_resume = HBoxContainer.new()
	add_child(_resume)
	var note: Label = Label.new()
	note.text = "An A/B test was left unfinished."
	note.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_resume.add_child(note)
	_button(_resume, "Continue", func() -> void:
		tune.ab.resume()
		refresh())
	_button(_resume, "Discard", func() -> void:
		tune.ab.finish()
		refresh())
	_running = VBoxContainer.new()
	add_child(_running)
	var line: HBoxContainer = HBoxContainer.new()
	_running.add_child(line)
	_status = Label.new()
	_status.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line.add_child(_status)
	_button(line, "Flip", func() -> void: tune.ab.flip())
	_diff_button = _button(line, "Differences", func() -> void: _diff_list.visible = not _diff_list.visible)
	var finish: HBoxContainer = HBoxContainer.new()
	_running.add_child(finish)
	tune.panel.add_tip(_button(finish, "Save current", _save_current), "", "Writes the active profile's values to the files and ends the test.")
	_button(finish, "Save as preset…", _save_preset)
	_button(finish, "Cancel", func() -> void:
		tune.ab.cancel()
		tune.panel.report("A/B test cancelled: back to A.", true)
		refresh())
	_diff_list = Label.new()
	_diff_list.visible = false
	_diff_list.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_running.add_child(_diff_list)
	add_child(HSeparator.new())
	refresh()


func refresh() -> void:
	var running: bool = tune.ab.is_running()
	var unfinished: bool = not running and tune.ab.has_saved_session()
	_resume.visible = unfinished
	_idle.visible = not running and not unfinished
	_running.visible = running
	if not running:
		return
	var key: String = TpKeyBindings.pretty(tune.keys.key_for("ab/flip"))
	_status.text = "A/B test — playing %s   (flip: %s)" % [tune.ab.active, key]
	_status.add_theme_color_override("font_color", ACTIVE)
	var diffs: Array[Dictionary] = tune.ab.differences()
	_diff_button.text = "Differences (%d)" % diffs.size()
	var lines: PackedStringArray = []
	for diff: Dictionary in diffs:
		lines.append("%s:  A %s  →  B %s" % [diff["id"], str(diff["a"]), str(diff["b"])])
	_diff_list.text = "\n".join(lines) if not lines.is_empty() else "No differences yet: change some values."


func _start() -> void:
	tune.ab.start()
	tune.panel.report("A/B test started. You're on B: change things, then flip with %s." % TpKeyBindings.pretty(tune.keys.key_for("ab/flip")), true)
	refresh()


func _save_current() -> void:
	var active: String = tune.ab.active
	var failed: PackedStringArray = tune.ab_save_current()
	tune.panel.report(
		"Saved %s and ended the test." % active if failed.is_empty() else "Couldn't write: " + ", ".join(failed),
		failed.is_empty()
	)
	refresh()


func _save_preset() -> void:
	tune.panel.ask_name("Save %s as preset" % tune.ab.active, func(preset: String) -> void:
		tune.save_preset(preset)
		tune.panel.report("Saved %s as preset %s." % [tune.ab.active, preset], true))


func _button(parent: Control, text: String, action: Callable) -> Button:
	var button: Button = Button.new()
	button.text = text
	button.focus_mode = Control.FOCUS_NONE
	button.pressed.connect(action)
	parent.add_child(button)
	return button
