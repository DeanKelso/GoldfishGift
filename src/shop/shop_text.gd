## Words on the shop cards, made from the tier data in food.json / tanks.json.
class_name ShopText
extends RefCounted


## "2 Tasty Pellets" -> "Tasty Pellets" (the number only keeps the JSON in order).
static func tier_name(tier: Dictionary) -> String:
	var n := str(tier.get("name", ""))
	var space := n.find(" ")
	return n.substr(space + 1) if space > 0 and n.left(space).is_valid_int() else n


## Two lines so every box is the same height. Food: hunger + gold. Tank: coins + what it adds.
static func effects(track: String, tier: Dictionary) -> String:
	if track == "food":
		return "hunger ×%s\ngold ×%s" % [_num(tier.get("hunger_mult", 1)), _num(tier.get("coin_mult", 1))]
	var extra := " "
	var spots := int(tier.get("decor_spots", 0))
	if str(tier.get("unlocks", "")) != "":
		extra = "unlocks the %s" % tier.unlocks
	elif spots > 0:
		extra = "%d decoration spot%s" % [spots, "" if spots == 1 else "s"]
	return "coins ×%s\n%s" % [_num(tier.get("coin_mult", 1)), extra]


static func _num(v: Variant) -> String:
	var f := snappedf(float(v), 0.01)
	return str(int(f)) if is_equal_approx(f, roundf(f)) else str(f)
