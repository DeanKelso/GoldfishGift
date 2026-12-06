extends GutTest
## Text on the shop cards, built from tier data.

func test_name_drops_the_order_number() -> void:
	assert_eq(ShopText.tier_name({name = "2 Tasty Pellets"}), "Tasty Pellets")
	assert_eq(ShopText.tier_name({name = "Plain"}), "Plain")


func test_food_effects() -> void:
	assert_eq(ShopText.effects("food", {hunger_mult = 1.1, coin_mult = 1.15}), "hunger ×1.1\ngold ×1.15")


func test_tank_effects_show_unlock_or_spots() -> void:
	assert_eq(ShopText.effects("tank", {coin_mult = 1.2, unlocks = "ball", decor_spots = 0}), "coins ×1.2\nunlocks the ball")
	assert_eq(ShopText.effects("tank", {coin_mult = 1.7, unlocks = "", decor_spots = 3}), "coins ×1.7\n3 decoration spots")
	assert_eq(ShopText.effects("tank", {coin_mult = 1.4, unlocks = "", decor_spots = 1}), "coins ×1.4\n1 decoration spot")
	assert_eq(ShopText.effects("tank", {coin_mult = 1.0, unlocks = "", decor_spots = 0}), "coins ×1\n ")
