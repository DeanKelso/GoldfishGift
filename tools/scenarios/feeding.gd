## Feeding: hungry Gilligin, the food box shaken over the water, flakes sinking, him eating.
## Drives the box like a finger would: press, drag over the water, wiggle, let go.
extends RefCounted


func run(s) -> void:
	s.main.state.hunger = 20.0
	s.main.show_state()
	await s.wait(0.4)
	await s.shot("shelf")
	var box: Control = s.node("%FoodBox")
	var tank: Control = s.node("Tank")
	var start := box.get_global_rect().get_center()
	var over := tank.global_position + Vector2(tank.size.x * 0.5, -10.0)
	_press(box, start, true)
	for i in 12:
		_move(box, start.lerp(over, (i + 1) / 12.0))
		await s.wait(0.02)
	for i in 10:  # wiggle
		_move(box, over + Vector2(30.0 if i % 2 == 0 else -30.0, 0))
		await s.wait(0.06)
	await s.shot("shaking")
	_press(box, over, false)
	s.log("flakes in water: %d" % tank.flakes.count())
	await s.wait(1.5)
	await s.shot("eating")
	await s.wait(4.0)
	s.log("hunger after eating: %.0f" % s.main.state.hunger)
	await s.shot("after")


func _press(box: Control, at: Vector2, down: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = down
	e.global_position = at
	e.position = at - box.global_position
	box._gui_input(e)


func _move(box: Control, at: Vector2) -> void:
	var e := InputEventMouseMotion.new()
	e.global_position = at
	box._gui_input(e)
