## The games book that PLAY opens. Layout lives in games_book.tscn (drag things in the editor):
## BookRig is the ONLY node that moves (place it where the book should rest; it slides up for the
## keyboard). Inside it, Spread is the book folded open on one page (the other folded behind it)
## and every part is anchored to it; page content lives in RightPage.
## The pages are their own scenes. This script only opens/closes and turns pages.
## Keys: Esc = back to the games list, or close the book from there. Click off the book = close.
class_name GamesBook
extends Control

signal closed
signal coins_changed
## Today's word just finished (win or lose); result from WordSession.submit().
signal word_finished(result: Dictionary)
## Something was bought in the shop: {track, price, from} for tiers, {coupon, price, from} for coupons.
signal purchased(info: Dictionary)

@export var contents_scene: PackedScene = preload("res://src/book/contents_page.tscn")
@export var word_scene: PackedScene = preload("res://src/word/ui/word_page.tscn")
@export var shop_scene: PackedScene = preload("res://src/shop/ui/shop_page.tscn")
@export var coupons_scene: PackedScene = preload("res://src/shop/ui/coupons_page.tscn")

var _contents: Control
var _word: Control
var _shop: ShopPage
var _coupons: CouponsPage
var _rest_top := 0.0     # where you placed BookRig in the editor
var _rest_bottom := 0.0
var _raise: Tween
var _tray_tw: Tween
var _tray_up := false
var _backspace := KeyRepeat.new()
var _state: GameState
var _lists: WordLists


func _ready() -> void:
	hide()
	_contents = contents_scene.instantiate()
	_word = word_scene.instantiate()
	_shop = shop_scene.instantiate()
	_coupons = coupons_scene.instantiate()
	_shop.purchased.connect(_on_purchased)
	_coupons.purchased.connect(_on_purchased)
	%ShopTab.pressed.connect(open_to.bind("shop"))
	%GamesTab.pressed.connect(open_to.bind("games"))
	%CouponsTab.pressed.connect(open_to.bind("coupons"))
	_contents.game_chosen.connect(_on_game_chosen)
	_word.round_finished.connect(_on_word_finished)
	_word.coins_spent.connect(coins_changed.emit)
	_word.keys_changed.connect(%KeyboardTray.show_colors)
	%KeyboardTray.key_pressed.connect(_word.press)
	%PageTurner.turned.connect(_update_tray)
	%Back.pressed.connect(back)
	%Close.pressed.connect(close)
	%PageTurner.show_page(_contents)
	%Back.hide()
	_rest_top = $BookRig.offset_top
	_rest_bottom = $BookRig.offset_bottom


## Called once by main with the saved game and the word files.
func setup(state: GameState, lists: WordLists) -> void:
	_state = state
	_lists = lists
	_shop.setup(state)
	_coupons.setup(state)


## Opens the book straight to a page: "games", "shop" or "coupons" (SHOP / COUPONS buttons, S / C keys).
func open_to(page: String) -> void:
	if not visible:
		open()
	match page:
		"shop":
			_turn_to_page(_shop)
		"coupons":
			_coupons.show_mine(false)
			_turn_to_page(_coupons)
		_:
			_turn_to_page(_contents)


## Pages draw inside the page turner's SubViewport, so their points are page-local: map to the screen.
func _on_purchased(info: Dictionary) -> void:
	var out := info.duplicate()
	out.from = %PageTurner.get_global_transform() * Vector2(info.from)
	purchased.emit(out)


## Re-reads coins/tiers on the shop pages (after a buy or coins changing).
func refresh_shop() -> void:
	_shop.refresh()
	_coupons.refresh()


## True while the word keyboard is up (letters go to the board, not hotkeys).
func typing() -> bool:
	return visible and %KeyboardTray.visible


## Pulls up the bookmark of the page that's open (game pages count as Games).
func _mark_tab(page: Control) -> void:
	%ShopTab.active = page == _shop
	%CouponsTab.active = page == _coupons
	%GamesTab.active = page != _shop and page != _coupons


## Turns to a non-game page (contents, shop, coupons); leaving a game drops the keyboard + book first.
func _turn_to_page(page: Control) -> void:
	if %PageTurner.current_page() == page:
		return
	_backspace.release()
	if _tray_up:
		_slide_tray(false)
		_move_book(0.0)
	if page != _contents:
		refresh_shop()
	_mark_tab(page)
	%PageTurner.turn_to(page, page == _contents)


func open() -> void:
	refresh_shop()
	_mark_tab(_contents)
	%PageTurner.show_page(_contents)
	_move_book(0.0, false)
	if _tray_tw:
		_tray_tw.kill()
	_tray_up = false
	%KeyboardTray.hide()
	%Back.hide()
	get_tree().call_group(&"compliments", &"refresh")
	show()


func close() -> void:
	_backspace.release()
	hide()
	closed.emit()


func back() -> void:
	_backspace.release()
	%Back.hide()
	_slide_tray(false)
	_move_book(0.0)
	%PageTurner.turn_to(_contents, true)


func on_contents() -> bool:
	return %PageTurner.current_page() == _contents


func _on_game_chosen(id: String) -> void:
	if id == "Wordle":
		_start_word()
		%PageTurner.turn_to(_word)  # rise + keyboard wait for the turn (_update_tray)


## Finished: let the result sink in, then close so Gilligin can react in the tank.
func _on_word_finished(r: Dictionary) -> void:
	word_finished.emit(r)
	var secs := Tune.whole("word/finish_close_ms", 2200, {min = 0, max = 10000, unit = "ms", desc = "After finishing the word, how long before the book closes."}) / 1000.0
	await get_tree().create_timer(secs).timeout
	if visible and %PageTurner.current_page() == _word:
		close()


func _start_word() -> void:
	if _state and _lists:
		_word.setup(WordSession.new(_state, _lists, today(), Tune.whole("word/extra_guesses", 1,
			{min = 0, max = 5, desc = "Guesses = word length + this."})))


## Debug: rebuild the Wordle page from the (just reset) save if it's showing.
func restart_word() -> void:
	if %PageTurner.current_page() == _word:
		_start_word()


## Slides the book up by `up` px from where it sits in the editor (0 = resting spot).
func _move_book(up: float, animate := true) -> void:
	if _raise:
		_raise.kill()
	var top := _rest_top - up
	var bottom := _rest_bottom - up
	if not animate:
		$BookRig.offset_top = top
		$BookRig.offset_bottom = bottom
		return
	var secs := Tune.whole("book/raise_ms", 250, {min = 0, max = 2000, unit = "ms", desc = "How long the book takes to slide up/down."}) / 1000.0
	_raise = create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_raise.tween_property($BookRig, "offset_top", top, secs)
	_raise.tween_property($BookRig, "offset_bottom", bottom, secs)


## Today's puzzle day ("YYYY-MM-DD"); a new day starts at word/rollover_hour local time.
func today() -> String:
	return WordTuning.today()


## After a page turn: the book rises and the keyboard slides in (game pages only).
func _update_tray() -> void:
	var on_game: bool = %PageTurner.current_page() == _word
	%Back.visible = not on_contents()
	if on_game and not _tray_up:
		_move_book(Tune.number("book/raise_px", 70.0, {min = 0.0, max = 400.0, unit = "px",
			desc = "How far the book slides up to make room for the keyboard."}))
		_slide_tray(true)


## Keyboard slides up from below the screen (or back down and hides).
func _slide_tray(up: bool) -> void:
	if _tray_tw:
		_tray_tw.kill()
	_tray_up = up
	var tray: Control = %KeyboardTray
	var below := get_viewport_rect().size.y - tray.position.y + tray.offset_top
	var secs := Tune.whole("book/tray_slide_ms", 250, {min = 0, max = 2000, unit = "ms", desc = "How long the keyboard takes to slide up/down."}) / 1000.0
	if up:
		tray.offset_top = below
		tray.offset_bottom = below
		tray.show()
	_tray_tw = create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT if up else Tween.EASE_IN)
	var rest := Tune.number("book/tray_drop_px", 20.0, {min = -200.0, max = 200.0, unit = "px",
		desc = "Moves the keyboard down from where it sits in the editor (negative = up). Applies next time it slides in."})
	_tray_tw.tween_property(tray, "offset_top", rest if up else below, secs)
	_tray_tw.tween_property(tray, "offset_bottom", rest if up else below, secs)
	if not up:
		_tray_tw.chain().tween_callback(tray.hide)


func _process(delta: float) -> void:
	if _backspace.held:
		for i in _backspace.tick(delta, WordKey.repeat_delay(), WordKey.repeat_rate()):
			_word.press("backspace")


## Clicks that reach the book's root missed the book and the keyboard: close.
func _gui_input(event: InputEvent) -> void:
	var m := event as InputEventMouseButton
	if m and m.pressed and m.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		close()


func _unhandled_input(event: InputEvent) -> void:
	var k := event as InputEventKey
	if k and k.keycode == KEY_BACKSPACE and not k.pressed:
		_backspace.release()
	if visible and k and k.pressed and k.echo and k.keycode == KEY_BACKSPACE:
		get_viewport().set_input_as_handled()  # our own repeat handles holding
		return
	if visible and k and k.pressed and not k.echo and %KeyboardTray.visible:
		if k.keycode == KEY_ENTER or k.keycode == KEY_KP_ENTER:
			_word.press("enter")
		elif k.keycode == KEY_BACKSPACE:
			_backspace.press()
			_word.press("backspace")
		elif k.unicode >= 97 and k.unicode <= 122 or k.unicode >= 65 and k.unicode <= 90:
			_word.press(char(k.unicode).to_lower())
		else:
			k = null
		if k:
			get_viewport().set_input_as_handled()
			return
	if visible and event.is_action_pressed("ui_cancel"):
		if %PageTurner.current_page() == _coupons and _coupons.cancel():
			pass
		elif %PageTurner.current_page() == _word and _word.close_help():
			pass
		elif on_contents():
			close()
		else:
			back()
		get_viewport().set_input_as_handled()


func _exit_tree() -> void:
	for page in [_contents, _word, _shop, _coupons]:
		if is_instance_valid(page) and not page.is_inside_tree():
			page.free()
