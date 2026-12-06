extends GutTest
## Regression: the Wordle page must always fit inside its page area, whatever the book
## size, word length or whether the countdown is showing. (Bug 2026-12-05: header and
## bottom row were cut off because the board sized itself from the overgrown page.)

const PAGE := preload("res://src/word/ui/word_page.tscn")


func _page_in(vp_size: Vector2i, answer: String, finished: bool) -> Array:
	var vp := SubViewport.new()
	vp.size = vp_size
	add_child_autofree(vp)
	var page: WordPage = PAGE.instantiate()
	vp.add_child(page)
	page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var g := GameState.new()
	var l := WordLists.new()
	l.set_valid([answer])
	l.schedule = {"2026-12-25": answer}
	var s := WordSession.new(g, l, "2026-12-25", 1)
	if finished:
		for ch in answer:
			s.type_letter(ch)
		s.submit()
	page.setup(s)
	return [vp, page]


func _assert_fits(vp_size: Vector2i, answer: String, finished: bool) -> void:
	var made := _page_in(vp_size, answer, finished)
	var page: WordPage = made[1]
	await wait_frames(4)
	var where := "%s, %d letters, finished=%s" % [vp_size, answer.length(), finished]
	assert_lte(page.get_combined_minimum_size().y, float(vp_size.y) + 0.5, "content fits: " + where)
	assert_gte(page.position.y, -0.5, "top not cut off: " + where)
	assert_lte(page.position.y + page.size.y, float(vp_size.y) + 0.5, "bottom not cut off: " + where)


func test_fits_typical_book() -> void:
	await _assert_fits(Vector2i(300, 400), "crane", false)


func test_fits_short_book_with_countdown() -> void:
	await _assert_fits(Vector2i(300, 330), "crane", true)


func test_fits_long_word_many_rows() -> void:
	await _assert_fits(Vector2i(300, 360), "goldfish", true)


func test_fits_wide_short_page() -> void:
	await _assert_fits(Vector2i(420, 300), "fish", false)


func test_refits_when_the_page_area_shrinks() -> void:
	var made := _page_in(Vector2i(300, 460), "crane", false)
	var vp: SubViewport = made[0]
	var page: WordPage = made[1]
	await wait_frames(3)
	vp.size = Vector2i(300, 320)
	await wait_frames(4)
	assert_lte(page.position.y + page.size.y, 320.5, "shrinks with the book")
	assert_gte(page.position.y, -0.5)


## Dean 2026-12-05: "when you win why does it make the wordle thing so small" — the board
## must keep its size when the round ends and the countdown + compliment appear.
func test_board_keeps_its_size_when_the_round_ends() -> void:
	var playing: WordPage = _page_in(Vector2i(300, 420), "crane", false)[1]
	var done: WordPage = _page_in(Vector2i(300, 420), "crane", true)[1]
	await wait_frames(4)
	var before: Vector2 = playing._tiles[0][0].custom_minimum_size
	var after: Vector2 = done._tiles[0][0].custom_minimum_size
	assert_almost_eq(after.x, before.x, 0.5, "tile size after winning")
