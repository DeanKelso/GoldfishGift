extends GutTest
## Hunger + dirt running down over real time, happiness from them, fainting, junk, offline catch-up.
## Test data is built here, never read from design/economy.

const H := 3600.0


func _cfg(over: Dictionary = {}) -> NeedsConfig:
	var needs := {hunger_hours = 12.0, dirt_hours = 24.0, happy_weight_hunger = 0.6,
		happy_weight_clean = 0.4, starve_faint_hours = 24.0}
	needs.merge(over, true)
	return NeedsConfig.make(needs, {junk_per_dirt = 8.0}, {hunger_mult = 1.0}, {dirt_mult = 1.0})


func test_hunger_runs_down_linearly() -> void:
	var g := GameState.new()
	Needs.advance(g, 6 * H, _cfg())
	assert_almost_eq(g.hunger, 50.0, 0.01)


func test_hunger_and_clean_never_go_below_zero() -> void:
	var g := GameState.new()
	Needs.advance(g, 100 * H, _cfg())
	assert_eq(g.hunger, 0.0)
	assert_eq(g.clean, 0.0)


func test_clean_runs_down_over_dirt_hours() -> void:
	var g := GameState.new()
	Needs.advance(g, 12 * H, _cfg())
	assert_almost_eq(g.clean, 50.0, 0.01)


func test_food_and_tank_multipliers_slow_the_meters() -> void:
	var needs := {hunger_hours = 12.0, dirt_hours = 24.0, happy_weight_hunger = 0.6,
		happy_weight_clean = 0.4, starve_faint_hours = 24.0}
	var cfg := NeedsConfig.make(needs, {junk_per_dirt = 8.0}, {hunger_mult = 1.5}, {dirt_mult = 2.0})
	var g := GameState.new()
	Needs.advance(g, 9 * H, cfg)
	assert_almost_eq(g.hunger, 50.0, 0.01, "12 h x 1.5 = 18 h to empty")
	assert_almost_eq(g.clean, 81.25, 0.01, "24 h x 2 = 48 h to dirty")


func test_happiness_is_weighted_mix() -> void:
	var g := GameState.new()
	assert_almost_eq(Needs.happiness(g, _cfg()), 1.0, 0.001)
	g.hunger = 0.0
	assert_almost_eq(Needs.happiness(g, _cfg()), 0.4, 0.001)
	g.hunger = 100.0
	g.clean = 0.0
	assert_almost_eq(Needs.happiness(g, _cfg()), 0.6, 0.001)


func test_happiness_area_of_one_big_jump_matches_many_small_steps() -> void:
	var big := GameState.new()
	big.hunger = 70.0
	big.clean = 40.0
	var small := GameState.new()
	small.hunger = 70.0
	small.clean = 40.0
	var area_big := Needs.advance(big, 30 * H, _cfg())
	var area_small := 0.0
	for i in 30 * 60:
		area_small += Needs.advance(small, 60.0, _cfg())
	assert_almost_eq(area_big, area_small, 1.0, "happiness-seconds")
	assert_almost_eq(big.hunger, small.hunger, 0.01)
	assert_almost_eq(big.clean, small.clean, 0.01)


func test_happiness_area_when_nothing_runs_out() -> void:
	var g := GameState.new()
	# 6 h: hunger 100 -> 50 (avg 75), clean 100 -> 75 (avg 87.5)
	var area := Needs.advance(g, 6 * H, _cfg())
	assert_almost_eq(area, 6 * H * (0.6 * 0.75 + 0.4 * 0.875), 1.0)


func test_faints_after_starving_long_enough() -> void:
	var g := GameState.new()
	Needs.advance(g, 12 * H + 23 * H, _cfg())
	assert_false(g.fainted, "23 h at zero is not enough")
	Needs.advance(g, 1 * H, _cfg())
	assert_true(g.fainted)


func test_starving_clock_only_counts_time_at_zero() -> void:
	var g := GameState.new()
	g.hunger = 10.0  # empty after 1.2 h
	Needs.advance(g, 3 * H, _cfg())
	assert_almost_eq(g.starving_secs, 1.8 * H, 1.0)


func test_feeding_stops_the_starving_clock() -> void:
	var g := GameState.new()
	Needs.advance(g, 20 * H, _cfg())
	Needs.feed(g, 30.0)
	assert_eq(g.starving_secs, 0.0)
	assert_eq(g.hunger, 30.0)


func test_feed_caps_at_full() -> void:
	var g := GameState.new()
	g.hunger = 80.0
	assert_almost_eq(Needs.feed(g, 50.0), 20.0, 0.001, "returns how much he actually ate")
	assert_eq(g.hunger, 100.0)


func test_junk_due_grows_with_dirt() -> void:
	var g := GameState.new()
	Needs.advance(g, 12 * H, _cfg())
	assert_almost_eq(g.junk_due, 4.0, 0.01, "half dirty = half of 8")
	Needs.advance(g, 100 * H, _cfg())
	assert_almost_eq(g.junk_due, 8.0, 0.01, "stops once fully dirty")


func test_catch_up_uses_time_since_last_seen() -> void:
	var g := GameState.new()
	g.last_seen_unix = 1_000_000
	Needs.catch_up(g, 1_000_000 + int(6 * H), _cfg())
	assert_almost_eq(g.hunger, 50.0, 0.01)


func test_catch_up_ignores_first_run_and_clock_going_back() -> void:
	var g := GameState.new()
	assert_eq(Needs.catch_up(g, 1_000_000, _cfg()), 0.0, "last_seen 0 = first run")
	assert_eq(g.hunger, 100.0)
	g.last_seen_unix = 2_000_000
	assert_eq(Needs.catch_up(g, 1_000_000, _cfg()), 0.0)
	assert_eq(g.hunger, 100.0)


func test_new_needs_fields_survive_save_round_trip() -> void:
	var g := GameState.new()
	g.junk_due = 3.5
	g.starving_secs = 120.0
	g.fainted = true
	g.food_tier = 2
	g.tank_tier = 4
	var back := GameState.from_dict(g.to_dict())
	assert_eq(back.junk_due, 3.5)
	assert_eq(back.starving_secs, 120.0)
	assert_true(back.fainted)
	assert_eq(back.food_tier, 2)
	assert_eq(back.tank_tier, 4)


# --- play (ball) ---

func _play_cfg(on := true) -> NeedsConfig:
	var needs := {hunger_hours = 12.0, dirt_hours = 24.0, happy_weight_hunger = 0.6,
		happy_weight_clean = 0.4, happy_weight_play = 0.3, play_fade_hours = 8.0, starve_faint_hours = 24.0}
	return NeedsConfig.make(needs, {junk_per_dirt = 8.0}, {hunger_mult = 1.0}, {dirt_mult = 1.0}, on)


func test_play_starts_full_so_unlocking_the_ball_never_drops_mood() -> void:
	var g := GameState.new()
	assert_eq(g.play, 100.0)
	assert_almost_eq(Needs.happiness(g, _play_cfg()), 1.0, 0.001)


func test_play_fades_over_play_fade_hours_once_unlocked() -> void:
	var g := GameState.new()
	Needs.advance(g, 4 * H, _play_cfg())
	assert_almost_eq(g.play, 50.0, 0.01)
	Needs.advance(g, 10 * H, _play_cfg())
	assert_eq(g.play, 0.0)


func test_play_waits_while_the_ball_is_locked() -> void:
	var g := GameState.new()
	Needs.advance(g, 4 * H, _play_cfg(false))
	assert_eq(g.play, 100.0)


func test_play_only_counts_toward_happiness_once_unlocked() -> void:
	var g := GameState.new()
	g.play = 0.0
	assert_almost_eq(Needs.happiness(g, _play_cfg(false)), 1.0, 0.001, "bag tank isn't punished")
	assert_almost_eq(Needs.happiness(g, _play_cfg(true)), 1.0 / 1.3, 0.001)


func test_play_counts_in_happiness_seconds() -> void:
	var g := GameState.new()
	g.hunger = 100.0
	g.clean = 100.0
	g.play = 0.0
	var hs := Needs.advance(g, 1.0, _play_cfg())
	assert_almost_eq(hs, 1.0 / 1.3, 0.01)


func test_bonk_adds_play_up_to_full() -> void:
	var g := GameState.new()
	g.play = 50.0
	Needs.play(g, 8.0)
	assert_eq(g.play, 58.0)
	g.play = 97.0
	Needs.play(g, 8.0)
	assert_eq(g.play, 100.0)


func test_play_saves() -> void:
	var g := GameState.new()
	g.play = 42.0
	assert_eq(GameState.from_dict(g.to_dict()).play, 42.0)
