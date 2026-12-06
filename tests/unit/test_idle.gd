extends GutTest
## Idle coins: happiness over time pays a trickle; away time is capped and waits in the
## tank as coin bubbles to pop, with a rare pile bonus. Live coins pay whole coins as they fill.

func _cfg() -> Dictionary:
	return {idle_per_hour = 2.0, food_mult = 1.0, tank_mult = 1.0, offline_cap_secs = 12.0 * 3600.0,
		bubble_value = 5, max_bubbles = 12, pile_chance = 0.0, pile_bonus = 0.5, pile_min = 10}


func _rng() -> RandomNumberGenerator:
	var r := RandomNumberGenerator.new()
	r.seed = 3
	return r


func test_an_hour_fully_happy_pays_the_rate() -> void:
	assert_almost_eq(Idle.coins_from(3600.0, _cfg()), 2.0, 0.001)


func test_food_and_tank_multiply() -> void:
	var c := _cfg()
	c.food_mult = 1.5
	c.tank_mult = 2.0
	assert_almost_eq(Idle.coins_from(3600.0, c), 6.0, 0.001)


func test_offline_is_capped() -> void:
	# 24 h away, fully happy the whole time (24 h of happiness-seconds): only 12 h pays
	assert_almost_eq(Idle.offline_coins(24.0 * 3600.0, 24.0 * 3600.0, _cfg()), 24.0, 0.001)


func test_offline_under_the_cap_pays_it_all() -> void:
	assert_almost_eq(Idle.offline_coins(1800.0, 3600.0, _cfg()), 1.0, 0.001)


func test_away_coins_split_into_bubbles_of_about_bubble_value() -> void:
	var p := Idle.away_payout(23, _rng(), _cfg())
	assert_eq(p.bubbles.size(), 5)
	assert_eq(p.bubbles.reduce(func(a: int, b: int) -> int: return a + b, 0), 23, "nothing lost")


func test_a_few_coins_still_make_one_bubble() -> void:
	assert_eq(Idle.away_payout(2, _rng(), _cfg()).bubbles, [2])


func test_no_coins_no_bubbles() -> void:
	assert_eq(Idle.away_payout(0, _rng(), _cfg()).bubbles, [])


func test_bubbles_never_exceed_the_max_but_keep_every_coin() -> void:
	var p := Idle.away_payout(200, _rng(), _cfg())
	assert_eq(p.bubbles.size(), 12)
	assert_eq(p.bubbles.reduce(func(a: int, b: int) -> int: return a + b, 0), 200)


func test_pile_bonus_when_lucky() -> void:
	var c := _cfg()
	c.pile_chance = 1.0
	assert_eq(Idle.away_payout(40, _rng(), c).pile, 20, "half the payout")
	assert_eq(Idle.away_payout(4, _rng(), c).pile, 10, "at least pile_min")


func test_no_pile_when_unlucky() -> void:
	assert_eq(Idle.away_payout(40, _rng(), _cfg()).pile, 0)


func test_payout_waits_in_the_tank_then_pays_once_when_popped() -> void:
	var g := GameState.new()
	Idle.add_away(g, {bubbles = [5, 4], pile = 10}, _rng())
	assert_eq(g.coin_bubbles.size(), 2)
	assert_eq(g.coins, 0, "not paid until popped")
	assert_eq(Idle.pop_bubble(g, 0), 5)
	assert_eq(g.coins, 5)
	assert_eq(g.coin_bubbles.size(), 1)
	assert_eq(Idle.pop_bubble(g, 7), 0, "missing bubble pays nothing")
	assert_eq(Idle.collect_pile(g), 10)
	assert_eq(Idle.collect_pile(g), 0, "pile pays once")
	assert_eq(g.coins, 15)


func test_live_coins_pay_whole_coins_and_keep_the_fraction() -> void:
	var g := GameState.new()
	assert_eq(Idle.bank_live(g, 0.6), 0)
	assert_eq(Idle.bank_live(g, 0.6), 1)
	assert_eq(g.coins, 1)
	assert_almost_eq(g.idle_bank, 0.2, 0.001)


func test_bubbles_and_pile_survive_a_save() -> void:
	var g := GameState.new()
	Idle.add_away(g, {bubbles = [3], pile = 12}, _rng())
	g.idle_bank = 0.5
	var back := GameState.from_dict(JSON.parse_string(JSON.stringify(g.to_dict())))
	assert_eq(int(back.coin_bubbles[0].value), 3)
	assert_eq(back.coin_pile, 12)
	assert_almost_eq(back.idle_bank, 0.5, 0.001)
