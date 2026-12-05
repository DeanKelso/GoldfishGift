## The Tune autoload: the tuning panel's public API.
##
##   var speed: float = Tune.number("player/walk_speed", 4.5, {unit = "m/s",
##       desc = "Controls how fast the player walks.", min = 0.0})
##   Tune.command("Time/Skip 60 seconds", func(): world.skip(60.0), KEY_F4, "Jumps the clock forward.")
##   Tune.changed.connect(func(id): ...)
##
## Reading a value every frame is fine (a dictionary lookup). Data file values:
## Tune.value("design/player.json|speed"). In release builds the panel, file
## watching and commands are off, but values still come from the saved files.
extends Node

## A value changed (panel, A/B flip, preset, revert, outside file edit).
signal changed(id: String)
## Settings were re-listed (a file was reloaded, or new ones were added in code
## or as commands after startup): the panel redraws.
signal rebuilt

const DEFAULT_CONFIG: Dictionary = {
	"data_folders": ["res://design"],
	"code_values_path": "res://tuning/code_values.json",
	"meta_path": "res://tuning/meta.json",
	"presets_dir": "res://tuning/presets",
	"user_dir": "user://tuning_panel",
	"default_keys_path": "res://addons/tuning_panel/default_keys.json",
}
const PANEL_SCRIPT: String = "res://addons/tuning_panel/ui/panel.gd"
const WATCH_SECONDS: float = 1.0

## False in release builds: no panel, no watching, no commands.
var debug_enabled: bool = OS.is_debug_build()
## True while outside file edits are being picked up.
var watching: bool = false
## The panel (null in release builds and in tests).
var panel: Node = null

var registry: TpRegistry
var json: TpJsonSource
var code_values: TpCodeValues
var meta: TpMeta
var ab: TpAbSession
var presets: TpPresets
var prefs: TpPrefs
var commands: TpCommands
var keys: TpKeyBindings
var state: TpPanelState

var _config: Dictionary = {}
var _is_setup: bool = false
var _watch_left: float = WATCH_SECONDS
var _rebuild_queued: bool = false


## Overrides paths (tests, or projects with other folders). Call before setup.
func configure(config: Dictionary) -> void:
	_config = DEFAULT_CONFIG.duplicate()
	_config.merge(config, true)


## Reads everything. Runs on its own at startup.
func setup() -> void:
	if _config.is_empty():
		var folders: Variant = ProjectSettings.get_setting(
			"tuning_panel/data_folders", DEFAULT_CONFIG["data_folders"]
		)
		configure({"data_folders": PackedStringArray(folders)})
	var user_dir: String = _config["user_dir"]
	registry = TpRegistry.new()
	registry.changed.connect(_on_changed)
	meta = TpMeta.load_file(_config["meta_path"])
	code_values = TpCodeValues.new(_config["code_values_path"])
	json = TpJsonSource.new(_config["data_folders"])
	json.load_all(registry, meta)
	ab = TpAbSession.new(registry, user_dir.path_join("ab_session.json"))
	presets = TpPresets.new(_config["presets_dir"])
	prefs = TpPrefs.new(user_dir.path_join("prefs.json"))
	keys = TpKeyBindings.new(_config["default_keys_path"], user_dir.path_join("keys.json"))
	commands = TpCommands.new()
	commands.enabled = debug_enabled
	state = TpPanelState.new(TpEngine.new(self))
	state.pause_while_open = prefs.get_value("pause_while_open", false)
	watching = debug_enabled
	_is_setup = true


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if not _is_setup:
		setup()
	if not debug_enabled:
		set_process(false)
		set_process_input(false)
		return
	TpBuiltins.add(self)
	if DisplayServer.get_name() == "headless":
		return
	panel = load(PANEL_SCRIPT).new()
	panel.tune = self
	add_child(panel)


func _process(delta: float) -> void:
	if not watching:
		return
	_watch_left -= delta / maxf(Engine.time_scale, 0.0001)
	if _watch_left <= 0.0:
		_watch_left = WATCH_SECONDS
		check_disk(true)


func _input(event: InputEvent) -> void:
	var key: InputEventKey = event as InputEventKey
	if key == null:
		return
	var text: String = TpKeyBindings.text_of(key)
	if not key.echo and text == keys.key_for("panel/mouse_to_game"):
		state.alt_held(key.pressed)
		return
	if panel != null and panel.key_event(key):
		get_viewport().set_input_as_handled()
		return
	if key.pressed and not key.echo and handle_key_text(text):
		get_viewport().set_input_as_handled()


#region Settings made in code


## A number setting. [param options]: min, max, soft_min, soft_max, unit, desc.
func number(id: String, default: float, options: Dictionary = {}) -> float:
	return float(_get_or_add(id, "number", float(default), options).value)


func whole(id: String, default: int, options: Dictionary = {}) -> int:
	return int(_get_or_add(id, "whole", default, options).value)


func yes_no(id: String, default: bool, options: Dictionary = {}) -> bool:
	return bool(_get_or_add(id, "yes_no", default, options).value)


func choice(id: String, default: String, words: Array, options: Dictionary = {}) -> String:
	var with_choices: Dictionary = options.duplicate()
	with_choices["choices"] = words
	return str(_get_or_add(id, "choice", default, with_choices).value)


func _get_or_add(id: String, type: String, default: Variant, options: Dictionary) -> TpSetting:
	if not _is_setup:
		setup()
	var found: TpSetting = registry.get_setting(id)
	if found != null:
		return found
	var setting: TpSetting = TpSetting.new()
	setting.id = id
	setting.type = type
	if options.has("choices"):
		setting.choices = PackedStringArray(options["choices"])
	setting.default_value = default
	setting.apply_meta(options, true)
	setting.value = setting.clean(default)
	if code_values.has(id):
		var saved: Variant = setting.clean(code_values.get_value(id))
		if saved != null:
			setting.value = saved
	setting.saved_value = setting.value
	setting.apply_meta(meta.lookup(id), false)
	registry.add(setting)
	_rebuild_soon()
	return setting


#endregion
#region Values, saving, reverting


## A setting's value now (code or data), or null when unknown.
func value(id: String) -> Variant:
	var setting: TpSetting = registry.get_setting(id)
	return setting.value if setting != null else null


## Changes a value in memory (Save writes it). False when it can't be used.
func set_value(id: String, input: Variant) -> bool:
	return registry.set_value(id, input)


## Writes every changed value (data files and code_values.json). Returns what failed.
func save_all() -> PackedStringArray:
	var failed: PackedStringArray = json.save_changed(registry)
	var changed: Dictionary = {}
	for setting: TpSetting in registry.all():
		if setting.source == "code" and setting.is_changed():
			changed[setting.id] = setting.value
	if not changed.is_empty():
		if code_values.save(changed):
			for id: String in changed:
				registry.get_setting(id).saved_value = changed[id]
		else:
			failed.append(code_values.path)
	return failed


## Number of settings with unsaved changes.
func changed_count() -> int:
	return registry.all().filter(func(setting: TpSetting) -> bool: return setting.is_changed()).size()


## Throws away unsaved changes in data file [param path].
func revert_file(path: String) -> void:
	var ids: Array = registry.of_file(path).map(func(setting: TpSetting) -> String: return setting.id)
	json.reload(path, registry, meta)
	_after_reload(ids)


## Throws away every unsaved change (data and code).
func revert_all() -> void:
	for path: String in json.changed_files(registry):
		revert_file(path)
	for setting: TpSetting in registry.all():
		if setting.source == "code" and setting.is_changed():
			registry.set_value(setting.id, setting.saved_value)


## Picks up data files edited outside the game. Returns the files reloaded.
func check_disk(quick: bool) -> PackedStringArray:
	var changed_files: PackedStringArray = json.check_disk(registry, meta, quick)
	for path: String in changed_files:
		_after_reload(
			registry.of_file(path).map(func(setting: TpSetting) -> String: return setting.id)
		)
	return changed_files


## Problems reading files, as readable lines.
func errors() -> PackedStringArray:
	var all: PackedStringArray = json.errors.duplicate()
	all.append_array(meta.errors)
	return all


# One rebuilt signal per frame, however many settings were added.
func _rebuild_soon() -> void:
	if _rebuild_queued or not is_inside_tree():
		return
	_rebuild_queued = true
	(func() -> void:
		_rebuild_queued = false
		rebuilt.emit()).call_deferred()


func _after_reload(ids: Array) -> void:
	for id: String in ids:
		changed.emit(id)
	rebuilt.emit()


func _on_changed(id: String) -> void:
	var setting: TpSetting = registry.get_setting(id)
	if setting != null and setting.source == "data":
		json.on_value(setting)
	ab.on_changed()
	changed.emit(id)


#endregion
#region A/B, presets, pins


## Ends the A/B test and saves the active profile's values.
func ab_save_current() -> PackedStringArray:
	ab.finish()
	return save_all()


## Saves every value now as preset [param preset_name].
func save_preset(preset_name: String) -> bool:
	return presets.save(preset_name, registry.snapshot())


## Applies a preset as unsaved changes. Returns ids it had that don't exist anymore.
func load_preset(preset_name: String) -> PackedStringArray:
	return registry.apply(presets.values_of(preset_name))


func list_presets() -> PackedStringArray:
	return presets.list()


func set_pinned(id: String, pinned: bool) -> void:
	prefs.set_pinned(id, pinned)


func is_pinned(id: String) -> bool:
	return prefs.pins().has(id)


#endregion
#region Debug commands and keys


## A Debug tab button, e.g. "Time/Skip 60 seconds". [param key]: a Key
## (KEY_F4) or text ("Shift+F5"); its hotkey works with the panel closed.
func command(path: String, callback: Callable, key: Variant = KEY_NONE, description: String = "") -> void:
	_add_command(path, callback, false, key, description)


## A Debug tab on/off switch; [param callback] gets the new state.
func toggle(path: String, callback: Callable, key: Variant = KEY_NONE, description: String = "") -> void:
	_add_command(path, callback, true, key, description)


func _add_command(path: String, callback: Callable, is_toggle: bool, key: Variant, description: String) -> void:
	if not _is_setup:
		setup()
	var entry: TpCommands.Entry = commands.add(path, callback, is_toggle, description)
	var key_text: String = ""
	if key is String:
		key_text = key
	elif key is int and key != KEY_NONE:
		key_text = TpKeyBindings.text_of_key(key)
	keys.add_action(entry.action, key_text)
	_rebuild_soon()


## Runs whatever is bound to [param key_text] ("F4", "Shift+F3"). True when something ran.
func handle_key_text(key_text: String) -> bool:
	if not debug_enabled:
		return false
	var handled: bool = false
	for action: String in keys.actions_for(key_text):
		handled = _run_action(action) or handled
	return handled


func _run_action(action: String) -> bool:
	if action.begins_with("cmd/"):
		return commands.run(action.trim_prefix("cmd/"))
	if action == "ab/flip" and ab.is_running():
		ab.flip()
		return true
	if panel != null and panel.has_method("run_action"):
		return panel.run_action(action)
	return false

#endregion
