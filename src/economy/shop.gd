## Shop rules: food/tank tiers bought one at a time, coupons that cost more each repeat.
## Plain static class; tiers come from EconomyData.tiers() (or built in tests), coupons_cfg from coupons.json.
## Every buy returns {ok, reason} ("poor", "maxed", "unknown"); a failed buy changes nothing.
class_name Shop
extends RefCounted


## The tier after `at`, or {} when there is none (maxed).
static func next_tier(tiers: Array[Dictionary], at: int) -> Dictionary:
	return tiers[at + 1] if at + 1 < tiers.size() else {}


static func buy_food(g: GameState, tiers: Array[Dictionary]) -> Dictionary:
	var r := _buy_tier(g, tiers, g.food_tier)
	if r.ok:
		g.food_tier += 1
	return r


static func buy_tank(g: GameState, tiers: Array[Dictionary]) -> Dictionary:
	var r := _buy_tier(g, tiers, g.tank_tier)
	if r.ok:
		g.tank_tier += 1
	return r


## base × (1 + rise)^n, rounded (300 → 375 → 469 at +25%).
static func coupon_price(base: int, times: int, rise: float) -> int:
	return roundi(base * pow(1.0 + rise, times))


static func times_bought(g: GameState, coupon: String) -> int:
	var n := 0
	for c: Variant in g.coupons_bought:
		if c is Dictionary and str(c.get("name", "")) == coupon:
			n += 1
	return n


## What the next buy of this coupon costs (-1 if it isn't in the list).
static func next_coupon_price(g: GameState, coupon: String, cfg: Dictionary) -> int:
	var list: Dictionary = cfg.get("coupons", {})
	if not list.has(coupon):
		return -1
	return coupon_price(int(list[coupon]), times_bought(g, coupon), float(cfg.get("repeat_rise", 0.0)))


## Spends and records {name, unix}. Bought coupons are kept forever.
static func buy_coupon(g: GameState, coupon: String, cfg: Dictionary, unix: int) -> Dictionary:
	var price := next_coupon_price(g, coupon, cfg)
	if price < 0:
		return {ok = false, price = 0, reason = "unknown"}
	if not Wallet.spend(g, price):
		return {ok = false, price = price, reason = "poor"}
	g.coupons_bought.append({name = coupon, unix = unix})
	return {ok = true, price = price, reason = ""}


static func _buy_tier(g: GameState, tiers: Array[Dictionary], at: int) -> Dictionary:
	var next := next_tier(tiers, at)
	if next.is_empty():
		return {ok = false, reason = "maxed"}
	if not Wallet.spend(g, int(next.get("price", 0))):
		return {ok = false, reason = "poor"}
	return {ok = true, reason = ""}
