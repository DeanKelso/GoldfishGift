## Shop + coupons in the games book: S opens the shop, buy a food tier (straight away),
## C opens coupons, buy one (confirm card), then My coupons shows it with the date.
extends RefCounted


func run(s) -> void:
	var m = s.main
	m.state.junk.clear()
	m._give(940)
	m._on_nav("Shop")
	await s.wait(1.0)
	await s.shot("shop")
	var book = s.node("%GamesBook")
	var shop = book._shop
	shop.get_node("%FoodCard/%Buy").pressed.emit()
	await s.wait(0.35)
	s.log("after food buy: tier=%d coins=%d" % [m.state.food_tier, m.state.coins])
	await s.shot("bought")
	m._on_nav("Coupons")
	await s.wait(1.0)
	await s.shot("coupons")
	var cps = book._coupons
	var first: CouponTicket = cps.get_node("%Grid").get_child(0)
	first.get_node("%Buy").pressed.emit()
	await s.wait(0.2)
	await s.shot("confirm")
	cps.get_node("%Confirm/%Yes").pressed.emit()
	await s.wait(0.3)
	s.log("after coupon: coins=%d bought=%s next=%s" % [m.state.coins, m.state.coupons_bought, first.get_node("%Price").text])
	cps.show_mine(true)
	await s.wait(0.3)
	await s.shot("mine")
