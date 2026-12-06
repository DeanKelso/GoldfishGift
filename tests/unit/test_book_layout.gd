extends GutTest
## Book layout (Dean 2026-12-05: "stuff moving off the book or not being in the right place").
## One BookRig owns the position; inside it the Spread is the book folded open on one page (the
## other page folded behind it, Dean 2026-12-05), and every part is anchored to the Spread / RightPage.

const SIZES := [Vector2(390, 844), Vector2(360, 640), Vector2(430, 932)]


func _book(size: Vector2) -> GamesBook:
	Engine.time_scale = 20.0
	var vp := SubViewport.new()  # a phone screen of this size
	vp.size = Vector2i(size)
	add_child_autofree(vp)
	var b: GamesBook = load("res://src/book/games_book.tscn").instantiate()
	vp.add_child(b)
	b.open()
	return b


func after_each() -> void:
	Engine.time_scale = 1.0


func _rel(b: GamesBook, path: String) -> Rect2:
	var rig: Control = b.get_node("BookRig")
	var c: Control = b.get_node(path)
	return Rect2(c.global_position - rig.global_position, c.size)


const PARTS := ["BookRig/Spread/RightPage", "BookRig/Spread/Tabs", "BookRig/Spread/Ribbons",
	"BookRig/Spread/Bookmark", "BookRig/Spread/BookArt"]


func test_raising_the_book_moves_every_part_together() -> void:
	var b := _book(SIZES[0])
	await wait_process_frames(2)
	var before := {}
	for p: String in PARTS:
		before[p] = _rel(b, p)
	var rig_y: float = b.get_node("BookRig").global_position.y
	b._on_game_chosen("Wordle")
	await wait_for_signal(b.get_node("%PageTurner").turned, 3.0)
	await wait_seconds(0.3)
	assert_lt(b.get_node("BookRig").global_position.y, rig_y - 1.0, "the rig rose for the keyboard")
	for p: String in PARTS:
		var now := _rel(b, p)
		assert_almost_eq(now.position.x, before[p].position.x, 0.5, p + " x")
		assert_almost_eq(now.position.y, before[p].position.y, 0.5, p + " y")


func test_one_page_folded_open_and_the_book_centred_on_screen() -> void:
	for sz: Vector2 in SIZES:
		var b := _book(sz)
		await wait_process_frames(2)
		assert_null(b.get_node_or_null("BookRig/Spread/LeftPage"), "no page off screen")
		var spread: Rect2 = b.get_node("BookRig/Spread").get_global_rect()
		var page: Rect2 = b.get_node("BookRig/Spread/RightPage").get_global_rect()
		assert_gte(spread.position.x, 0.0, "book starts on screen at %s" % sz)
		assert_lte(spread.end.x, sz.x, "book ends on screen at %s" % sz)
		assert_gt(page.size.x, spread.size.x * 0.85, "the page fills the book at %s" % sz)
		assert_lt(absf(spread.get_center().x - sz.x / 2.0), 16.0, "book centred at %s" % sz)


func test_pages_fill_the_right_page() -> void:
	for s: Vector2 in SIZES:
		var b := _book(s)
		await wait_process_frames(2)
		var page: Rect2 = b.get_node("BookRig/Spread/RightPage").get_global_rect()
		var turner: Rect2 = b.get_node("%PageTurner").get_global_rect()
		assert_true(page.grow(0.5).encloses(turner), "page turner inside the right page at %s" % s)
		var back: Rect2 = b.get_node("%Back").get_global_rect()
		assert_true(page.grow(0.5).encloses(back), "back caret on the right page at %s" % s)


func test_ribbons_sit_on_the_right_edge_and_tabs_on_top_at_every_size() -> void:
	for s: Vector2 in SIZES:
		var b := _book(s)
		await wait_process_frames(2)
		var spread: Rect2 = b.get_node("BookRig/Spread").get_global_rect()
		var ribbons: Rect2 = b.get_node("BookRig/Spread/Ribbons").get_global_rect()
		var tabs: Rect2 = b.get_node("BookRig/Spread/Tabs").get_global_rect()
		assert_lt(absf(ribbons.position.x - spread.end.x), 30.0, "ribbons hug the right edge at %s" % s)
		assert_lte(ribbons.end.x, s.x + 0.5, "ribbons stay on screen at %s" % s)
		assert_lt(absf(tabs.end.y - spread.position.y), 12.0, "tabs sit on the top edge at %s" % s)
		assert_gte(tabs.position.x, spread.position.x, "tabs start over the book at %s" % s)
		assert_lte(tabs.end.x, spread.end.x, "tabs end over the book at %s" % s)
