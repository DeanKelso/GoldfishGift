extends GutTest
## The games book opens on the games list, turns to Wordle, and turns back.

var book: GamesBook


func before_each() -> void:
	book = load("res://src/book/games_book.tscn").instantiate()
	add_child_autofree(book)
	book.size = Vector2(390, 844)
	book.open()


func test_opens_on_the_games_list() -> void:
	assert_true(book.visible)
	assert_true(book.on_contents())


func test_choosing_wordle_turns_to_the_word_page() -> void:
	book._on_game_chosen("Wordle")
	await wait_for_signal(book.get_node("%PageTurner").turned, 3.0)
	assert_false(book.on_contents())
	assert_eq(book.get_node("%PageTurner").current_page().name, "WordPage")


func test_back_returns_to_the_games_list() -> void:
	book._on_game_chosen("Wordle")
	await wait_for_signal(book.get_node("%PageTurner").turned, 3.0)
	book.back()
	await wait_for_signal(book.get_node("%PageTurner").turned, 3.0)
	assert_true(book.on_contents())


func test_close_hides_the_book() -> void:
	book.close()
	assert_false(book.visible)


func test_visible_page_slot_is_on_top_for_taps() -> void:
	var turner: PageTurner = book.get_node("%PageTurner")
	var top_slot := turner.get_child(turner.get_child_count() - 1)
	assert_eq(top_slot.get_child(0).get_child(0), turner.current_page())
	book._on_game_chosen("Wordle")
	await wait_for_signal(turner.turned, 3.0)
	top_slot = turner.get_child(turner.get_child_count() - 1)
	assert_eq(top_slot.get_child(0).get_child(0), turner.current_page())
