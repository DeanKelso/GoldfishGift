extends GutTest
## Layout file: % rects become pixel rects for the current screen size.

func test_percent_to_pixels() -> void:
	var l := Layout.from_text('{"tank":[0,50,100,25]}')
	assert_eq(l.rect("tank", Vector2(400, 800)), Rect2(0, 400, 400, 200))


func test_missing_id_gives_empty_rect() -> void:
	assert_eq(Layout.from_text("{}").rect("nope", Vector2(400, 800)), Rect2())


func test_real_layout_has_main_blocks() -> void:
	var l := Layout.load_from("res://design/ui/layout.json")
	for id in ["room", "tank", "info", "nav"]:
		assert_true(l.has(id), id)
