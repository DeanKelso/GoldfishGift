extends GutTest
## Shop rules: food/tank tiers bought in order, coupons priced up 25% per repeat, nothing goes negative.

func _tiers() -> Array[Dictionary]:
	var t: Array[Dictionary] = [
		{name = "A", price = 0}, {name = "B", price = 100}, {name = "C", price = 250}]
	return t


func _coupons() -> Dictionary:
	return {repeat_rise = 0.25, coupons = {"Compliment": 300, "Movie": 800}}


func _rich(coins: int = 10000) -> GameState:
	var g := GameState.new()
	g.coins = coins
	return g


# --- tiers ---

func test_next_tier_is_the_one_after_current() -> void:
	assert_eq(Shop.next_tier(_tiers(), 0).name, "B")
	assert_eq(Shop.next_tier(_tiers(), 1).name, "C")


func test_next_tier_empty_when_maxed() -> void:
	assert_true(Shop.next_tier(_tiers(), 2).is_empty())


func test_buy_food_spends_and_steps_up_one() -> void:
	var g := _rich(150)
	var r := Shop.buy_food(g, _tiers())
	assert_true(r.ok)
	assert_eq(g.food_tier, 1)
	assert_eq(g.coins, 50)


func test_buy_tank_spends_and_steps_up_one() -> void:
	var g := _rich(1000)
	assert_true(Shop.buy_tank(g, _tiers()).ok)
	assert_true(Shop.buy_tank(g, _tiers()).ok)
	assert_eq(g.tank_tier, 2, "never skips a tier")
	assert_eq(g.coins, 650)
	assert_eq(g.food_tier, 0, "food untouched")


func test_buy_tier_when_poor_does_nothing() -> void:
	var g := _rich(99)
	var r := Shop.buy_food(g, _tiers())
	assert_false(r.ok)
	assert_eq(r.reason, "poor")
	assert_eq(g.food_tier, 0)
	assert_eq(g.coins, 99)


func test_buy_tier_when_maxed_does_nothing() -> void:
	var g := _rich()
	g.tank_tier = 2
	var r := Shop.buy_tank(g, _tiers())
	assert_false(r.ok)
	assert_eq(r.reason, "maxed")
	assert_eq(g.coins, 10000)


# --- coupons ---

func test_coupon_price_rises_per_repeat() -> void:
	assert_eq(Shop.coupon_price(300, 0, 0.25), 300)
	assert_eq(Shop.coupon_price(300, 1, 0.25), 375)
	assert_eq(Shop.coupon_price(300, 2, 0.25), 469)


func test_buy_coupon_spends_and_records_name_and_time() -> void:
	var g := _rich(1000)
	var r := Shop.buy_coupon(g, "Compliment", _coupons(), 1765000000)
	assert_true(r.ok)
	assert_eq(r.price, 300)
	assert_eq(g.coins, 700)
	assert_eq(g.coupons_bought, [{name = "Compliment", unix = 1765000000}])


func test_second_buy_costs_more_and_counts() -> void:
	var g := _rich(1000)
	Shop.buy_coupon(g, "Compliment", _coupons(), 1)
	var r := Shop.buy_coupon(g, "Compliment", _coupons(), 2)
	assert_eq(r.price, 375)
	assert_eq(Shop.times_bought(g, "Compliment"), 2)
	assert_eq(Shop.times_bought(g, "Movie"), 0)
	assert_eq(Shop.next_coupon_price(g, "Compliment", _coupons()), 469)


func test_buy_coupon_when_poor_does_nothing() -> void:
	var g := _rich(299)
	var r := Shop.buy_coupon(g, "Compliment", _coupons(), 1)
	assert_false(r.ok)
	assert_eq(r.reason, "poor")
	assert_eq(g.coins, 299)
	assert_true(g.coupons_bought.is_empty())


func test_unknown_coupon_does_nothing() -> void:
	var g := _rich()
	var r := Shop.buy_coupon(g, "Nope", _coupons(), 1)
	assert_false(r.ok)
	assert_eq(r.reason, "unknown")
	assert_eq(g.coins, 10000)


# --- save ---

func test_tiers_and_coupons_survive_save_round_trip() -> void:
	var g := _rich()
	Shop.buy_food(g, _tiers())
	Shop.buy_tank(g, _tiers())
	Shop.buy_coupon(g, "Movie", _coupons(), 1765000000)
	var back := GameState.from_dict(JSON.parse_string(JSON.stringify(g.to_dict())))
	assert_eq(back.food_tier, 1)
	assert_eq(back.tank_tier, 1)
	assert_eq(back.coupons_bought.size(), 1)
	assert_eq(back.coupons_bought[0].name, "Movie")
	assert_eq(int(back.coupons_bought[0].unix), 1765000000, "JSON turns ints to floats; unix stays whole")


func test_old_plain_string_coupons_migrate() -> void:
	var back := GameState.from_dict({coupons_bought = ["Compliment"]})
	assert_eq(back.coupons_bought, [{name = "Compliment", unix = 0}])
	assert_eq(Shop.times_bought(back, "Compliment"), 1)
