extends GutTest
## Earning and spending coins: never negative, spending fails cleanly when short.

func test_earn_adds_coins() -> void:
	var g := GameState.new()
	assert_eq(Wallet.earn(g, 120), 120)
	assert_eq(Wallet.earn(g, 40), 160)
	assert_eq(g.coins, 160)


func test_earn_ignores_zero_and_negative() -> void:
	var g := GameState.new()
	g.coins = 50
	Wallet.earn(g, 0)
	Wallet.earn(g, -30)
	assert_eq(g.coins, 50)


func test_spend_when_affordable() -> void:
	var g := GameState.new()
	g.coins = 100
	assert_true(Wallet.spend(g, 40))
	assert_eq(g.coins, 60)


func test_spend_exact_amount_reaches_zero() -> void:
	var g := GameState.new()
	g.coins = 40
	assert_true(Wallet.spend(g, 40))
	assert_eq(g.coins, 0)


func test_spend_fails_when_short_and_keeps_coins() -> void:
	var g := GameState.new()
	g.coins = 39
	assert_false(Wallet.spend(g, 40))
	assert_eq(g.coins, 39)


func test_spend_rejects_negative() -> void:
	var g := GameState.new()
	g.coins = 10
	assert_false(Wallet.spend(g, -5))
	assert_eq(g.coins, 10)


func test_can_afford() -> void:
	var g := GameState.new()
	g.coins = 40
	assert_true(Wallet.can_afford(g, 40))
	assert_false(Wallet.can_afford(g, 41))
