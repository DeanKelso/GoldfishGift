extends GutTest
## Reviving a fainted Gilligin: costs a share of her coins, wakes him hungry, loses nothing else.

func _cfg() -> Dictionary:
	return {share = 0.2, wake_hunger = 25.0}


func _fainted(coins: int) -> GameState:
	var g := GameState.new()
	g.fainted = true
	g.hunger = 0.0
	g.starving_secs = 90000.0
	g.coins = coins
	return g


func test_cost_is_a_share_of_her_coins_rounded() -> void:
	assert_eq(Revive.cost(_fainted(420), _cfg()), 84)
	assert_eq(Revive.cost(_fainted(17), _cfg()), 3)


func test_free_when_she_has_no_coins() -> void:
	var g := _fainted(0)
	assert_eq(Revive.revive(g, _cfg()), 0)
	assert_false(g.fainted, "still wakes him")


func test_revive_wakes_him_hungry_and_takes_the_coins() -> void:
	var g := _fainted(420)
	assert_eq(Revive.revive(g, _cfg()), 84)
	assert_eq(g.coins, 336)
	assert_false(g.fainted)
	assert_eq(g.starving_secs, 0.0, "the faint clock starts over")
	assert_eq(g.hunger, 25.0)


func test_nothing_else_is_lost() -> void:
	var g := _fainted(100)
	g.tank_tier = 3
	g.food_tier = 2
	g.unlocks = ["xmas_hat"]
	g.coupons_bought = ["movie night"]
	Revive.revive(g, _cfg())
	assert_eq(g.tank_tier, 3)
	assert_eq(g.food_tier, 2)
	assert_eq(g.unlocks, ["xmas_hat"])
	assert_eq(g.coupons_bought, ["movie night"])


func test_does_nothing_when_he_is_awake() -> void:
	var g := GameState.new()
	g.coins = 100
	g.hunger = 60.0
	assert_eq(Revive.revive(g, _cfg()), 0)
	assert_eq(g.coins, 100)
	assert_eq(g.hunger, 60.0)
