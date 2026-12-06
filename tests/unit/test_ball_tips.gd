extends GutTest
## Ball bonks: tiny tips up to a daily cap (new day at the 4 AM rollover), play goes up, unlock check.

func _cfg() -> Dictionary:
	return {tip = 2.0, daily_cap = 20, play_per_bonk = 8.0}


func test_bonk_pays_a_tip_and_adds_play() -> void:
	var g := GameState.new()
	g.play = 50.0
	assert_eq(BallTips.bonk(g, _cfg(), "2026-12-06"), 2)
	assert_eq(g.coins, 2)
	assert_eq(g.play, 58.0)


func test_tips_stop_at_the_daily_cap_but_play_still_rises() -> void:
	var g := GameState.new()
	for i in 10:
		BallTips.bonk(g, _cfg(), "2026-12-06")
	g.play = 10.0
	assert_eq(BallTips.bonk(g, _cfg(), "2026-12-06"), 0)
	assert_eq(g.coins, 20)
	assert_eq(g.play, 18.0)


func test_last_tip_is_trimmed_to_the_cap() -> void:
	var g := GameState.new()
	g.ball_tip_day = "2026-12-06"
	g.ball_tips_today = 19
	assert_eq(BallTips.bonk(g, _cfg(), "2026-12-06"), 1)


func test_new_day_resets_the_cap() -> void:
	var g := GameState.new()
	g.ball_tip_day = "2026-12-06"
	g.ball_tips_today = 20
	assert_eq(BallTips.bonk(g, _cfg(), "2026-12-07"), 2)
	assert_eq(g.ball_tip_day, "2026-12-07")
	assert_eq(g.ball_tips_today, 2)


func test_tank_multiplied_tip_rounds() -> void:
	var g := GameState.new()
	assert_eq(BallTips.bonk(g, {tip = 2.4, daily_cap = 20, play_per_bonk = 8.0}, "d"), 2)


func test_tips_save() -> void:
	var g := GameState.new()
	BallTips.bonk(g, _cfg(), "2026-12-06")
	var back := GameState.from_dict(JSON.parse_string(JSON.stringify(g.to_dict())))
	assert_eq(back.ball_tips_today, 2)
	assert_eq(back.ball_tip_day, "2026-12-06")


func test_ball_unlocks_at_its_tank_tier_and_stays() -> void:
	var tiers: Array[Dictionary] = [{unlocks = ""}, {unlocks = "ball"}, {unlocks = ""}]
	assert_false(Unlocks.has_tank_unlock(tiers, 0, "ball"))
	assert_true(Unlocks.has_tank_unlock(tiers, 1, "ball"))
	assert_true(Unlocks.has_tank_unlock(tiers, 2, "ball"), "bigger tanks keep it")
