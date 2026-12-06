## Reads design/economy/*.json with any live F3 changes applied, so tuning takes effect
## without a restart. Tiers keep the file's order.
class_name EconomyData
extends RefCounted

const FOLDER := "res://design/economy/"
const TUNE_PREFIX := "design/economy/"


## The whole file (minus _meta), every number swapped for its live value.
static func read(file: String) -> Dictionary:
	var text := FileAccess.get_file_as_string(FOLDER + file)
	var data: Variant = JSON.parse_string(text)
	if not (data is Dictionary):
		push_warning("EconomyData: can't read %s" % file)
		return {}
	return _live(data, TUNE_PREFIX + file + "|", "")


## Tier entries in order (food.json / tanks.json), each with its "name" added.
static func tiers(file: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var t: Variant = read(file).get("tiers", {})
	if t is Dictionary:
		for name: String in t:
			var entry: Dictionary = (t[name] as Dictionary).duplicate()
			entry.name = name
			out.append(entry)
	return out


## Needs numbers for the fish's current food and tank tier.
static func needs_config(g: GameState) -> NeedsConfig:
	return NeedsConfig.make(read("needs.json"), read("care.json"),
		_tier(tiers("food.json"), g.food_tier), _tier(tiers("tanks.json"), g.tank_tier))


static func _tier(list: Array[Dictionary], i: int) -> Dictionary:
	return list[clampi(i, 0, list.size() - 1)] if not list.is_empty() else {}


static func _live(v: Variant, id_head: String, key: String) -> Variant:
	if v is Dictionary:
		var out := {}
		for k: String in v:
			if not k.begins_with("_"):
				out[k] = _live(v[k], id_head, k if key.is_empty() else key + "/" + k)
		return out
	if v is float or v is int:
		var live: Variant = Tune.value(id_head + key)
		return live if live != null else v
	return v
