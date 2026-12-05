## Every setting the panel knows about, from code and data, in the order they
## were added. Changing a value goes through here so [signal changed] fires.
class_name TpRegistry
extends RefCounted

## A setting's value changed (by the panel, A/B, a preset or a revert).
signal changed(id: String)

var _settings: Dictionary[String, TpSetting] = {}
var _order: Array[TpSetting] = []


## Adds [param setting], or returns the one already there with the same id.
func add(setting: TpSetting) -> TpSetting:
	if _settings.has(setting.id):
		return _settings[setting.id]
	_settings[setting.id] = setting
	_order.append(setting)
	return setting


func remove(id: String) -> void:
	var setting: TpSetting = _settings.get(id)
	if setting == null:
		return
	_settings.erase(id)
	_order.erase(setting)


func get_setting(id: String) -> TpSetting:
	return _settings.get(id)


func has(id: String) -> bool:
	return _settings.has(id)


## Every setting, in the order added.
func all() -> Array[TpSetting]:
	return _order.duplicate()


## The settings read from data file [param path].
func of_file(path: String) -> Array[TpSetting]:
	return _order.filter(func(setting: TpSetting) -> bool: return setting.file == path)


## Sets a value (cleaned to fit). False when there's no such setting or the
## value can't be used. Fires [signal changed] only when it really changes.
func set_value(id: String, input: Variant) -> bool:
	var setting: TpSetting = _settings.get(id)
	if setting == null:
		return false
	var clean: Variant = setting.clean(input)
	if clean == null:
		return false
	if typeof(clean) == typeof(setting.value) and clean == setting.value:
		return true
	setting.value = clean
	changed.emit(id)
	return true


## Every setting's value now, by id.
func snapshot() -> Dictionary:
	var values: Dictionary = {}
	for setting: TpSetting in _order:
		values[setting.id] = setting.value
	return values


## Sets every value in [param values]. Returns the ids that don't exist.
func apply(values: Dictionary) -> PackedStringArray:
	var unknown: PackedStringArray = []
	for id: String in values:
		if not _settings.has(id):
			unknown.append(id)
		else:
			set_value(id, values[id])
	return unknown
