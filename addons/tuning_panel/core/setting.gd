## One value the tuning panel can change: a number, whole number, yes/no or
## pick-one word. Comes from a line of code (source "code") or a JSON data file
## (source "data").
class_name TpSetting
extends RefCounted

## Unique name: "player/speed" for code, "design/rat.json|stats/hp" for data.
var id: String = ""
## "code" or "data".
var source: String = "code"
## Data only: the file's full path, e.g. "res://design/rat.json".
var file: String = ""
## Data only: where in the file, keys and list indexes joined by "/".
var key: String = ""
## "number", "whole", "yes_no" or "choice".
var type: String = "number"
## What it is now (float, int, bool or String).
var value: Variant
## What it was when last loaded or saved (for the "changed" mark).
var saved_value: Variant
## Code only: the default written in the code.
var default_value: Variant
## Plain-words hover text, e.g. "Controls how fast the player walks."
var description: String = ""
## Shown after the value, e.g. "m/s".
var unit: String = ""
## Hard limits: the value can never go past these.
var low: float = 0.0
var high: float = 0.0
var has_low: bool = false
var has_high: bool = false
## Slider range: what the slider covers (typing can go further, up to the hard limits).
var soft_low: float = 0.0
var soft_high: float = 0.0
var has_soft: bool = false
## The allowed words of a "choice".
var choices: PackedStringArray = []


## True when it differs from what was loaded or saved.
func is_changed() -> bool:
	return value != saved_value


## True when there's no hover text yet.
func missing_description() -> bool:
	return description.strip_edges().is_empty()


## [param input] made fit for this setting (clamped, rounded), or null when it
## can't be used (wrong kind, a word that isn't a choice).
func clean(input: Variant) -> Variant:
	match type:
		"number", "whole":
			if not (input is float or input is int):
				return null
			var number: float = float(input)
			if has_low:
				number = maxf(number, low)
			if has_high:
				number = minf(number, high)
			return roundi(number) if type == "whole" else number
		"yes_no":
			return input if input is bool else null
		"choice":
			return input if input is String and choices.has(input) else null
	return null


## Takes descriptions, units, limits, slider range, type and choices from
## [param meta] (keys: desc, unit, min, max, soft_min, soft_max, type, choices).
## With [param overwrite] false, only fills what isn't set yet.
func apply_meta(meta: Dictionary, overwrite: bool) -> void:
	var words: Variant = meta.get("desc", meta.get("description"))
	if words != null and (overwrite or description.is_empty()):
		description = str(words)
	if meta.has("unit") and (overwrite or unit.is_empty()):
		unit = str(meta["unit"])
	if meta.has("min") and (overwrite or not has_low):
		has_low = true
		low = float(meta["min"])
	if meta.has("max") and (overwrite or not has_high):
		has_high = true
		high = float(meta["max"])
	if (meta.has("soft_min") or meta.has("soft_max")) and (overwrite or not has_soft):
		var auto: Vector2 = TpSliderMath.auto_range(_as_float(saved_value))
		has_soft = true
		soft_low = float(meta.get("soft_min", auto.x))
		soft_high = float(meta.get("soft_max", auto.y))
	if meta.has("choices") and (overwrite or choices.is_empty()):
		choices = PackedStringArray(meta["choices"])
		if value is String:
			type = "choice"
	if meta.has("type") and overwrite and str(meta["type"]) in ["number", "whole"]:
		_retype(str(meta["type"]))


func _retype(new_type: String) -> void:
	if not type in ["number", "whole"]:
		return
	type = new_type
	value = clean(value)
	saved_value = clean(saved_value)


func _as_float(input: Variant) -> float:
	return float(input) if input is float or input is int else 0.0
