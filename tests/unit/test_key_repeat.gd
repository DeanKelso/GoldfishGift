extends GutTest
## Hold-to-repeat: one press now, then repeats after a delay at a steady rate.

func test_press_fires_once_immediately() -> void:
	var k := KeyRepeat.new()
	assert_eq(k.press(), 1)


func test_no_repeat_before_delay() -> void:
	var k := KeyRepeat.new()
	k.press()
	assert_eq(k.tick(0.3, 0.35, 0.05), 0)


func test_repeats_after_delay_at_rate() -> void:
	var k := KeyRepeat.new()
	k.press()
	assert_eq(k.tick(0.35, 0.35, 0.05), 1)
	assert_eq(k.tick(0.1, 0.35, 0.05), 2)


func test_release_stops_repeats() -> void:
	var k := KeyRepeat.new()
	k.press()
	k.release()
	assert_eq(k.tick(1.0, 0.35, 0.05), 0)


func test_big_frame_hitch_is_capped() -> void:
	var k := KeyRepeat.new()
	k.press()
	assert_lte(k.tick(5.0, 0.35, 0.05), 3)
