extends GutTest
## Gold poop: what he eats turns into gold; a little after eating he poops it out as
## nuggets of about nugget_value, one every gap seconds, until it's all out.

func _cfg() -> Dictionary:
	return {pay_full = 30.0, food_mult = 1.0, delay_secs = 4.0, gap_secs = 1.0, nugget_value = 5}


func test_eating_from_empty_to_full_makes_pay_full_gold() -> void:
	var g := GameState.new()
	GoldPoop.eat(g, 100.0, _cfg())
	assert_almost_eq(g.gold_due, 30.0, 0.001)


func test_better_food_makes_more_gold() -> void:
	var g := GameState.new()
	var c := _cfg()
	c.food_mult = 2.0
	GoldPoop.eat(g, 50.0, c)
	assert_almost_eq(g.gold_due, 30.0, 0.001)


func test_nothing_comes_out_before_the_delay() -> void:
	var g := GameState.new()
	GoldPoop.eat(g, 100.0, _cfg())
	assert_eq(GoldPoop.step(g, 3.9, _cfg()), 0)


func test_after_the_delay_a_nugget_comes_out() -> void:
	var g := GameState.new()
	GoldPoop.eat(g, 100.0, _cfg())
	assert_eq(GoldPoop.step(g, 4.0, _cfg()), 5)
	assert_almost_eq(g.gold_due, 25.0, 0.001)


func test_next_nugget_waits_the_gap() -> void:
	var g := GameState.new()
	GoldPoop.eat(g, 100.0, _cfg())
	GoldPoop.step(g, 4.0, _cfg())
	assert_eq(GoldPoop.step(g, 0.5, _cfg()), 0)
	assert_eq(GoldPoop.step(g, 0.5, _cfg()), 5)


func test_eating_again_restarts_the_delay() -> void:
	var g := GameState.new()
	GoldPoop.eat(g, 10.0, _cfg())
	GoldPoop.step(g, 3.0, _cfg())
	GoldPoop.eat(g, 10.0, _cfg())
	assert_eq(GoldPoop.step(g, 3.0, _cfg()), 0, "still eating: no poop yet")


func test_last_nugget_holds_the_leftover_whole_coins() -> void:
	var g := GameState.new()
	GoldPoop.eat(g, 10.0, _cfg())  # 3 gold
	assert_eq(GoldPoop.step(g, 4.0, _cfg()), 3)
	assert_eq(GoldPoop.step(g, 10.0, _cfg()), 0, "nothing left")


func test_under_one_coin_waits_for_more_food() -> void:
	var g := GameState.new()
	GoldPoop.eat(g, 2.0, _cfg())  # 0.6 gold
	assert_eq(GoldPoop.step(g, 10.0, _cfg()), 0)
	assert_almost_eq(g.gold_due, 0.6, 0.001)


func test_gold_due_survives_a_save() -> void:
	var g := GameState.new()
	GoldPoop.eat(g, 40.0, _cfg())
	var back := GameState.from_dict(JSON.parse_string(JSON.stringify(g.to_dict())))
	assert_almost_eq(back.gold_due, 12.0, 0.001)
