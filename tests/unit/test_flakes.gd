extends GutTest
## Food flakes: sink, land on the sand, rot into junk if nobody eats them.

const FLOOR := 200.0


func _field() -> FlakeField:
	return FlakeField.new()


func test_flakes_sink_at_sink_speed() -> void:
	var f := _field()
	f.add(Vector2(50, 0))
	f.step(2.0, FLOOR, 10.0, 30.0)
	assert_almost_eq(f.positions()[0].y, 20.0, 0.001)


func test_flakes_stop_on_the_floor() -> void:
	var f := _field()
	f.add(Vector2(50, 190))
	f.step(5.0, FLOOR, 10.0, 30.0)
	assert_eq(f.positions()[0].y, FLOOR)


func test_flakes_rot_after_lying_on_the_floor() -> void:
	var f := _field()
	f.add(Vector2(50, FLOOR))
	assert_eq(f.step(29.0, FLOOR, 10.0, 30.0), 0)
	assert_eq(f.step(2.0, FLOOR, 10.0, 30.0), 1, "rotted")
	assert_eq(f.count(), 0)


func test_rot_clock_starts_only_when_landed() -> void:
	var f := _field()
	f.add(Vector2(50, 100))  # lands after 10 s
	assert_eq(f.step(35.0, FLOOR, 10.0, 30.0), 0, "only 25 s on the floor")
	assert_eq(f.step(6.0, FLOOR, 10.0, 30.0), 1)


func test_eat_near_takes_only_close_flakes() -> void:
	var f := _field()
	f.add(Vector2(10, 10))
	f.add(Vector2(14, 10))
	f.add(Vector2(100, 10))
	assert_eq(f.eat_near(Vector2(12, 10), 5.0), 2)
	assert_eq(f.count(), 1)


func test_nearest_finds_closest_flake() -> void:
	var f := _field()
	assert_null(f.nearest(Vector2.ZERO), "none when empty")
	f.add(Vector2(100, 0))
	f.add(Vector2(20, 5))
	assert_eq(f.nearest(Vector2.ZERO), Vector2(20, 5))


func test_field_has_a_cap() -> void:
	var f := FlakeField.new(3)
	for i in 5:
		f.add(Vector2(i, 0))
	assert_eq(f.count(), 3, "extra flakes are dropped, never unbounded")


func test_rotted_flakes_add_junk() -> void:
	var g := GameState.new()
	Needs.add_leftover_junk(g, 4, 0.25)
	assert_almost_eq(g.junk_due, 1.0, 0.001)
