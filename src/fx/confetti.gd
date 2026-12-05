## Special-word confetti: a one-shot burst from the top of the screen.
## It's a node in main.tscn: move it, or change amount/colours in the Inspector.
class_name Confetti
extends CPUParticles2D

const COLORS := [Color("#e8b33a"), Color("#c4452f"), Color("#5b8f3a"), Color("#3f7fb5"), Color("#a05aa8"), Color("#f1e3c4")]


func _ready() -> void:
	emitting = false
	one_shot = true
	explosiveness = 0.85
	lifetime = 2.6
	direction = Vector2(0, 1)
	spread = 70.0
	gravity = Vector2(0, 260)
	initial_velocity_min = 80.0
	initial_velocity_max = 260.0
	angular_velocity_min = -360.0
	angular_velocity_max = 360.0
	scale_amount_min = 3.0
	scale_amount_max = 5.0
	var offsets := PackedFloat32Array()
	for i in COLORS.size():
		offsets.append(float(i) / (COLORS.size() - 1))
	var g := Gradient.new()
	g.offsets = offsets
	g.colors = PackedColorArray(COLORS)
	color_initial_ramp = g


func burst() -> void:
	amount = Tune.whole("fx/confetti_amount", 90, {min = 10, max = 400, desc = "How many confetti bits a special word throws."})
	emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	emission_rect_extents = Vector2(get_viewport_rect().size.x / 2.0, 4)
	restart()
