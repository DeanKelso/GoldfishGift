extends GutTest
## Gilligin's swimming: accelerates toward a target, capped speed, stays in the water, faces travel direction.

func _p() -> Dictionary:
	return {accel = 300.0, max_speed = 80.0, drag = 2.0, arrive_radius = 6.0}


func test_moves_toward_target() -> void:
	var s := FishMotion.new(Vector2(100, 100))
	for i in 30:
		s.step(1.0 / 60.0, Vector2(300, 100), Rect2(0, 0, 400, 400), _p())
	assert_gt(s.pos.x, 100.0)
	assert_almost_eq(s.pos.y, 100.0, 1.0)


func test_speed_capped() -> void:
	var s := FishMotion.new(Vector2(0, 200))
	for i in 600:
		s.step(1.0 / 60.0, Vector2(10000, 200), Rect2(0, 0, 20000, 400), _p())
	assert_lte(s.vel.length(), 80.0 + 0.01)


func test_stays_inside_water() -> void:
	var s := FishMotion.new(Vector2(10, 10))
	var water := Rect2(0, 0, 200, 100)
	for i in 300:
		s.step(1.0 / 60.0, Vector2(-500, -500), water, _p())
	assert_true(water.grow(0.01).has_point(s.pos))


func test_faces_direction_of_travel() -> void:
	var s := FishMotion.new(Vector2(200, 100))
	for i in 30:
		s.step(1.0 / 60.0, Vector2(0, 100), Rect2(0, 0, 400, 400), _p())
	assert_eq(s.facing, -1)
	for i in 120:
		s.step(1.0 / 60.0, Vector2(400, 100), Rect2(0, 0, 400, 400), _p())
	assert_eq(s.facing, 1)


func test_slows_down_when_arrived() -> void:
	var s := FishMotion.new(Vector2(100, 100))
	for i in 600:
		s.step(1.0 / 60.0, Vector2(150, 100), Rect2(0, 0, 400, 400), _p())
	assert_lt(s.vel.length(), 10.0)
	assert_almost_eq(s.pos.distance_to(Vector2(150, 100)), 0.0, 10.0)
