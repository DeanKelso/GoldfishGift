extends GutTest
## Regression: the shop pages must fit inside the games book's right page at the real book size
## (BookRig 0.05–0.91 × 0.2–0.76 of the screen, minus page margins).
## 308×449 = 390×844 phone · 308×365 = iPhone SE (screen expands wider than tall) · 420×400 = tablet-ish.

const SHOP := preload("res://src/shop/ui/shop_page.tscn")
const COUPONS := preload("res://src/shop/ui/coupons_page.tscn")
const SIZES := [Vector2i(308, 449), Vector2i(308, 365), Vector2i(420, 400)]


func _in_vp(scene: PackedScene, vp_size: Vector2i, g: GameState) -> Control:
	var vp := SubViewport.new()
	vp.size = vp_size
	add_child_autofree(vp)
	var page: Control = scene.instantiate()
	vp.add_child(page)
	page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	page.setup(g)
	return page


func test_shop_cards_fit_at_every_size() -> void:
	for s: Vector2i in SIZES:
		for tier in [0, 3, 5]:  # longest names sit mid-track; 5 = maxed
			var g := GameState.new()
			g.food_tier = tier
			g.tank_tier = tier
			var page := _in_vp(SHOP, s, g)
			await wait_process_frames(3)
			var where := "%s tier %d" % [s, tier]
			assert_lte(page.get_combined_minimum_size().y, float(s.y) + 0.5, "content fits: " + where)
			var tank: Control = page.get_node("%TankCard")
			assert_lte(tank.get_global_rect().end.y, float(s.y) + 0.5, "tank card on the page: " + where)
			assert_lte(page.get_combined_minimum_size().x, float(s.x) + 0.5, "not too wide: " + where)


func test_eight_tickets_show_before_scrolling() -> void:
	for s: Vector2i in SIZES:
		var g := GameState.new()
		g.coins = 900
		var page := _in_vp(COUPONS, s, g)
		await wait_process_frames(3)
		var scroll: Control = page.get_node("%Scroll")
		var bottom := scroll.get_global_rect().end.y
		var shown := 0
		for t: Control in page.get_node("%Grid").get_children():
			if t.visible and t.get_global_rect().end.y <= bottom + 0.5:
				shown += 1
		assert_gte(shown, 8, "tickets fully visible at %s" % s)
		assert_lte(page.get_combined_minimum_size().x, float(s.x) + 0.5, "not too wide: %s" % s)


func test_my_coupons_lists_every_buy_newest_first() -> void:
	var g := GameState.new()
	g.coupons_bought = [{name = "Compliment", unix = 1765000000}, {name = "Attention", unix = 1765100000}]
	var page: CouponsPage = _in_vp(COUPONS, SIZES[0], g)
	page.show_mine(true)
	await wait_process_frames(2)
	var shown: Array = []
	for t: CouponTicket in page.get_node("%Grid").get_children():
		if t.visible:
			shown.append(t.coupon)
	assert_eq(shown, ["Attention", "Compliment"])
