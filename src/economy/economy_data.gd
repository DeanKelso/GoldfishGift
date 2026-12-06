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
		_tier(tiers("food.json"), g.food_tier), _tier(tiers("tanks.json"), g.tank_tier), ball_unlocked(g))


## True once she owns a tank tier that unlocks the ball (tanks.json "unlocks": "ball").
static func ball_unlocked(g: GameState) -> bool:
	return Unlocks.has_tank_unlock(tiers("tanks.json"), g.tank_tier, "ball")


## Ball tip config (see BallTips): tip per bonk scaled by the tank's coin_mult, daily cap, play per bonk.
static func ball_config(g: GameState) -> Dictionary:
	var care := read("care.json")
	var tank := _tier(tiers("tanks.json"), g.tank_tier)
	return {tip = float(care.get("ball_tip", 2)) * float(tank.get("coin_mult", 1.0)),
		daily_cap = int(care.get("ball_daily_cap", 20)),
		play_per_bonk = float(read("needs.json").get("play_per_bonk", 8.0))}


## Junk rules config (see Junk): kinds from junk.json, max junk from the tank tier, pay scaled by the tank's coin_mult,
## and each item cleans back the dirt that made it (100 / junk_per_dirt).
static func junk_config(g: GameState) -> Dictionary:
	var junk := read("junk.json")
	var care := read("care.json")
	var tank := _tier(tiers("tanks.json"), g.tank_tier)
	return {kinds = junk.get("kinds", {}), max_in_tank = int(tank.get("max_junk", 12)),
		junk_pay = float(care.get("junk_pay", 5)) * float(tank.get("coin_mult", 1.0)),
		clean_per_junk = 100.0 / maxf(1.0, float(care.get("junk_per_dirt", 8.0)))}


## Idle coin config (see Idle) for the fish's current food and tank tier.
static func idle_config(g: GameState) -> Dictionary:
	var care := read("care.json")
	return {idle_per_hour = float(care.get("idle_per_hour", 2.0)),
		food_mult = float(_tier(tiers("food.json"), g.food_tier).get("coin_mult", 1.0)),
		tank_mult = float(_tier(tiers("tanks.json"), g.tank_tier).get("coin_mult", 1.0)),
		offline_cap_secs = float(care.get("offline_cap_hours", 12.0)) * 3600.0,
		bubble_value = int(care.get("bubble_value", 5)), max_bubbles = int(care.get("max_bubbles", 12)),
		pile_chance = float(care.get("pile_chance", 0.15)), pile_bonus = float(care.get("pile_bonus", 0.5)),
		pile_min = int(care.get("pile_min", 10))}


## Gold poop config (see GoldPoop) for the fish's current food tier.
static func gold_config(g: GameState) -> Dictionary:
	var care := read("care.json")
	return {pay_full = float(care.get("feed_pay_full", 30.0)),
		food_mult = float(_tier(tiers("food.json"), g.food_tier).get("coin_mult", 1.0)),
		delay_secs = float(care.get("poop_delay_secs", 4.0)), gap_secs = float(care.get("poop_gap_secs", 1.2)),
		nugget_value = int(care.get("nugget_value", 5))}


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
