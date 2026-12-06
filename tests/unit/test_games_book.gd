extends GutTest
## The games book opens on the games list, turns to Wordle, and turns back.

var book: GamesBook


func before_each() -> void:
	Engine.time_scale = 20.0  # tests don't wait for the tuned turn time
	book = load("res://src/book/games_book.tscn").instantiate()
	add_child_autofree(book)
	book.size = Vector2(390, 844)
	book.open()


func after_each() -> void:
	Engine.time_scale = 1.0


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


func test_book_rises_when_the_word_page_opens() -> void:
	var b: Control = book.get_node("BookRig")
	var base := b.offset_top
	book._on_game_chosen("Wordle")
	await wait_for_signal(book.get_node("%PageTurner").turned, 3.0)
	await wait_seconds(0.2)
	assert_lt(b.offset_top, base - 1.0, "book moved up for the keyboard")


func test_book_settles_back_down_on_the_games_list() -> void:
	var b: Control = book.get_node("BookRig")
	var base := b.offset_top
	book._on_game_chosen("Wordle")
	await wait_for_signal(book.get_node("%PageTurner").turned, 3.0)
	book.back()
	await wait_for_signal(book.get_node("%PageTurner").turned, 3.0)
	await wait_seconds(0.2)
	assert_almost_eq(b.offset_top, base, 0.5)


func test_reopening_starts_at_the_resting_spot() -> void:
	var b: Control = book.get_node("BookRig")
	var base := b.offset_top
	book._on_game_chosen("Wordle")
	await wait_for_signal(book.get_node("%PageTurner").turned, 3.0)
	book.close()
	book.open()
	assert_almost_eq(b.offset_top, base, 0.5)


func _setup_word(answer: String) -> GameState:
	var g := GameState.new()
	var l := WordLists.new()
	l.set_valid(["bread"])
	l.schedule = {book.today(): answer}
	book.setup(g, l)
	return g


func test_keyboard_shows_only_on_the_word_page() -> void:
	_setup_word("drake")
	assert_false(book.get_node("%KeyboardTray").visible)
	book._on_game_chosen("Wordle")
	await wait_for_signal(book.get_node("%PageTurner").turned, 3.0)
	assert_true(book.get_node("%KeyboardTray").visible)
	assert_true(book.get_node("%Back").visible, "back caret shows on a game page")
	book.back()
	assert_false(book.get_node("%Back").visible, "caret hides on the games list")
	await wait_seconds(Tune.whole("book/tray_slide_ms", 250) / 1000.0 + 0.1)
	assert_false(book.get_node("%KeyboardTray").visible, "keyboard hides after sliding down")


func test_click_off_the_book_closes_it() -> void:
	book.open()
	var m := InputEventMouseButton.new()
	m.button_index = MOUSE_BUTTON_LEFT
	m.pressed = true
	book._gui_input(m)
	assert_false(book.visible)


func test_solving_with_the_tray_pays_coins() -> void:
	var g := _setup_word("drake")
	book._on_game_chosen("Wordle")
	await wait_for_signal(book.get_node("%PageTurner").turned, 3.0)
	var tray := book.get_node("%KeyboardTray")
	for code in ["d", "r", "a", "k", "e", "enter"]:
		tray.key_pressed.emit(code)
	await wait_for_signal(book.word_finished, 3.0)
	assert_gt(g.coins, 0)
	assert_eq(g.word.current.state, WordRound.State.WON)


func test_book_closes_by_itself_after_the_word_is_finished() -> void:
	_setup_word("drake")
	book._on_game_chosen("Wordle")
	await wait_for_signal(book.get_node("%PageTurner").turned, 3.0)
	for code in ["d", "r", "a", "k", "e", "enter"]:
		book.get_node("%KeyboardTray").key_pressed.emit(code)
	await wait_for_signal(book.word_finished, 3.0)
	assert_true(book.visible, "stays open a moment to show the result")
	await wait_for_signal(book.closed, 3.0)
	assert_false(book.visible)


func test_book_waits_for_the_page_turn_before_rising() -> void:
	_setup_word("drake")
	book.open()
	var rest: float = book.get_node("BookRig").offset_top
	Engine.time_scale = 1.0  # real speed, so the turn is still going a few frames in
	book._on_game_chosen("Wordle")
	await wait_frames(6)
	assert_eq(book.get_node("BookRig").offset_top, rest, "book stays put while the page turns")
	assert_false(book.get_node("%KeyboardTray").visible, "no keyboard during the turn")
	await wait_for_signal(book.get_node("%PageTurner").turned, 3.0)
	await wait_seconds(Tune.whole("book/raise_ms", 250) / 1000.0 + 0.1)
	assert_lt(book.get_node("BookRig").offset_top, rest, "book rises after the turn")
	assert_true(book.get_node("%KeyboardTray").visible)
