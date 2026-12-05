extends GutTest
## The whole saved game: coins, needs, word puzzle; versioned; unknown/missing fields get defaults.

func test_new_game_defaults() -> void:
	var g := GameState.new()
	assert_eq(g.coins, 0)
	assert_eq(g.fish_name, "Gilligin")
	assert_eq(g.skin, "gold")
	assert_eq(g.hunger, 100.0)
	assert_eq(g.clean, 100.0)


func test_round_trip_through_dict() -> void:
	var g := GameState.new()
	g.coins = 1234
	g.hunger = 55.5
	g.last_seen_unix = 1798200000
	g.word.round_for("2026-12-25", {"2026-12-25": "fishy"}, [], 1).submit("shift", func(_w: String) -> bool: return true)
	var g2 := GameState.from_dict(g.to_dict())
	assert_eq(g2.coins, 1234)
	assert_eq(g2.hunger, 55.5)
	assert_eq(g2.last_seen_unix, 1798200000)
	assert_eq(g2.word.current.guesses, ["shift"])


func test_saves_include_version() -> void:
	assert_eq(GameState.new().to_dict().version, GameState.VERSION)


func test_missing_fields_use_defaults() -> void:
	var g := GameState.from_dict({version = 1, coins = 5})
	assert_eq(g.coins, 5)
	assert_eq(g.hunger, 100.0)
	assert_eq(g.fish_name, "Gilligin")


func test_bought_coupons_kept() -> void:
	var g := GameState.new()
	g.coupons_bought.append({id = "attention", day = "2026-12-25"})
	assert_eq(GameState.from_dict(g.to_dict()).coupons_bought.size(), 1)
