## Everything that gets saved. Bump VERSION when the shape changes and migrate in from_dict.
class_name GameState
extends RefCounted

const VERSION := 1

var coins: int = 0
var fish_name: String = "Gilligin"
var skin: String = "gold"
var hunger: float = 100.0
var clean: float = 100.0
var last_seen_unix: int = 0
var word: WordDaily = WordDaily.new()
var coupons_bought: Array = []  # never removed, even on death
var compliments_seen: Array = []  # lines shown this pass through design/compliments.json


func to_dict() -> Dictionary:
	return {version = VERSION, coins = coins, fish_name = fish_name, skin = skin,
		hunger = hunger, clean = clean, last_seen_unix = last_seen_unix,
		word = word.to_dict(), coupons_bought = coupons_bought.duplicate(true),
		compliments_seen = compliments_seen.duplicate()}


static func from_dict(d: Dictionary) -> GameState:
	var g := GameState.new()
	g.coins = int(d.get("coins", 0))
	g.fish_name = str(d.get("fish_name", g.fish_name))
	g.skin = str(d.get("skin", g.skin))
	g.hunger = float(d.get("hunger", 100.0))
	g.clean = float(d.get("clean", 100.0))
	g.last_seen_unix = int(d.get("last_seen_unix", 0))
	var w: Variant = d.get("word", {})
	if w is Dictionary:
		g.word = WordDaily.from_dict(w)
	var c: Variant = d.get("coupons_bought", [])
	if c is Array:
		g.coupons_bought = c.duplicate(true)
	var seen: Variant = d.get("compliments_seen", [])
	if seen is Array:
		g.compliments_seen = seen.duplicate()
	return g
