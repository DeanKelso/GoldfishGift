extends GutTest
## Shaking the food box: each side-to-side turn over the water drops a pinch.

func _w(min_px := 15.0, per_shake := 3) -> SprinkleWiggle:
	return SprinkleWiggle.new(min_px, per_shake)


func _move(w: SprinkleWiggle, xs: Array, over_water := true) -> int:
	var total := 0
	for x: float in xs:
		total += w.feed(x, over_water)
	return total


func test_steady_drag_drops_nothing() -> void:
	assert_eq(_move(_w(), [0.0, 10.0, 20.0, 30.0, 40.0, 50.0]), 0)


func test_one_turn_drops_one_pinch() -> void:
	assert_eq(_move(_w(), [0.0, 10.0, 20.0, 15.0, 5.0]), 3)


func test_each_turn_counts() -> void:
	# right, left, right, left = 3 turns
	assert_eq(_move(_w(), [0.0, 20.0, 0.0, 20.0, 0.0]), 9)


func test_jitter_smaller_than_min_travel_is_ignored() -> void:
	assert_eq(_move(_w(15.0), [0.0, 5.0, 0.0, 5.0, 0.0, 5.0]), 0)


func test_short_stroke_after_a_long_one_still_needs_min_travel() -> void:
	# long right, tiny left wobble, back right: the wobble is not a shake
	assert_eq(_move(_w(15.0), [0.0, 30.0, 26.0, 40.0]), 0)


func test_no_flakes_when_not_over_water() -> void:
	assert_eq(_move(_w(), [0.0, 20.0, 0.0, 20.0, 0.0], false), 0)


func test_reset_forgets_the_last_stroke() -> void:
	var w := _w()
	_move(w, [0.0, 20.0])
	w.reset()
	assert_eq(_move(w, [100.0, 90.0, 80.0]), 0, "first stroke after a reset is not a turn")


func test_warm_up_shakes_drop_nothing() -> void:
	var w := _w(15.0, 2)
	w.warm_up = 2
	# 4 turns: the first 2 only loosen the flakes
	assert_eq(_move(w, [0.0, 20.0, 0.0, 20.0, 0.0, 20.0]), 4, "turns 3 and 4 drop 2 each")


func test_reset_restarts_the_warm_up() -> void:
	var w := _w(15.0, 2)
	w.warm_up = 1
	_move(w, [0.0, 20.0, 0.0, 20.0])
	w.reset()
	assert_eq(_move(w, [0.0, 20.0, 0.0]), 0, "first turn after picking it up again is warm-up")
