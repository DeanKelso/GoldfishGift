extends GutTest
## Ball physics: floats up to the surface, knocked around underwater, bounces off glass and sand,
## never leaves the tank. Sim clock: fixed steps, no frames.

const WATER := Rect2(0, 100, 400, 300)  # surface at y=100, sand at y=400


func _p() -> Dictionary:
	return {radius = 12.0, buoyancy = 600.0, gravity = 900.0, drag = 2.0, air_drag = 0.3, settle = 3.0, bounce = 0.6, float_depth = 0.3}


func _run(b: BallMotion, secs: float, p := _p()) -> void:
	for i in int(secs * 120.0):
		b.step(1.0 / 120.0, WATER, p)


func test_floats_up_from_the_sand_to_the_surface() -> void:
	var b := BallMotion.new(Vector2(200, 380))
	_run(b, 6.0)
	assert_almost_eq(b.pos.y, b.rest_y(WATER, _p()), 3.0, "rests at the surface")
	assert_lt(b.vel.length(), 10.0, "settled")


func test_rest_sits_mostly_above_the_surface() -> void:
	var b := BallMotion.new()
	var rest := b.rest_y(WATER, _p())
	assert_gt(rest, WATER.position.y - 12.0)
	assert_lt(rest, WATER.position.y)


func test_kick_down_pushes_it_under_then_it_comes_back() -> void:
	var b := BallMotion.new(Vector2(200, 96))
	b.kick(Vector2(0, 500))
	_run(b, 0.2)
	assert_gt(b.pos.y, 120.0, "went under")
	_run(b, 6.0)
	assert_almost_eq(b.pos.y, b.rest_y(WATER, _p()), 3.0)


func test_bounces_off_the_glass() -> void:
	var b := BallMotion.new(Vector2(380, 200))
	b.kick(Vector2(800, 0))
	_run(b, 0.2)
	assert_lt(b.vel.x, 0.0, "heading back left")
	assert_lte(b.pos.x, WATER.end.x - 12.0 + 0.01)


func test_never_leaves_the_tank_even_with_huge_kicks() -> void:
	var b := BallMotion.new(Vector2(200, 200))
	var dirs := [Vector2(5000, 0), Vector2(0, 5000), Vector2(-5000, -5000), Vector2(0, -9000)]
	for d: Vector2 in dirs:
		b.kick(d)
		for i in 240:
			b.step(1.0 / 120.0, WATER, _p())
			assert_true(b.pos.x >= WATER.position.x + 11.9 and b.pos.x <= WATER.end.x - 11.9, "x inside")
			assert_true(b.pos.y <= WATER.end.y - 11.9, "above the sand")
			assert_true(b.pos.y >= WATER.position.y - 36.1, "no flying off the top")


func test_rolling_spins_it() -> void:
	var b := BallMotion.new(Vector2(100, 96))
	b.kick(Vector2(200, 0))
	_run(b, 0.3)
	assert_gt(b.spin, 0.0, "rolls clockwise going right")


func test_more_buoyancy_comes_up_faster() -> void:
	var slow := BallMotion.new(Vector2(200, 380))
	var fast := BallMotion.new(Vector2(200, 380))
	var p2 := _p()
	p2.buoyancy = 1500.0
	_run(slow, 0.5)
	_run(fast, 0.5, p2)
	assert_lt(fast.pos.y, slow.pos.y)
