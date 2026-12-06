## Wordle page: header, board, message line. Layout lives in word_page.tscn;
## tiles are tile.tscn instances, made to fit the word length (3–8 letters).
## The keyboard is outside the page (KeyboardTray in games_book.tscn).
class_name WordPage
extends PanelContainer

signal round_finished(result: Dictionary)
signal coins_spent
signal keys_changed(keys: Dictionary)

const TILE := preload("res://src/word/ui/tile.tscn")

var session: WordSession
var _tiles: Array = []  # rows of WordTile
var _busy := false      # while a row is flipping


func _ready() -> void:
	%Help.pressed.connect(%HelpCard.show)
	%Hint.pressed.connect(_buy_hint)
	resized.connect(_fit_tiles)
	%After.visibility_changed.connect(_fit_soon)


## The page moves between the turner's two viewports: refit when the one we're in resizes.
func _notification(what: int) -> void:
	if what == NOTIFICATION_ENTER_TREE:
		if not get_viewport().size_changed.is_connected(_fit_tiles):
			get_viewport().size_changed.connect(_fit_tiles)
		_fit_soon()
	elif what == NOTIFICATION_EXIT_TREE:
		if get_viewport().size_changed.is_connected(_fit_tiles):
			get_viewport().size_changed.disconnect(_fit_tiles)


func _fit_soon() -> void:
	_fit_tiles.call_deferred()


func setup(s: WordSession) -> void:
	session = s
	_build_board()
	_refresh_all()
	%Message.text = _done_text() if session.is_over() else ""
	%After.visible = session.is_over()
	_refresh_hint()
	keys_changed.emit(session.keys)


## Esc: closes the help card if it's open. Returns true if it did.
func close_help() -> bool:
	if %HelpCard.visible:
		%HelpCard.hide()
		return true
	return false


## code: a letter, "enter" or "backspace" (from the tray or the physical keyboard).
func press(code: String) -> void:
	%HelpCard.hide()
	if session == null or _busy or session.is_over():
		return
	match code:
		"enter":
			_submit()
		"backspace":
			var n := session.typed.length()
			session.backspace()
			if session.typed.length() < n:
				_tiles[session.round.guesses.size()][n - 1].remove_letter()
		_:
			var before := session.typed.length()
			session.type_letter(code)
			_show_typed()
			if session.typed.length() > before:
				_tiles[session.round.guesses.size()][before].pop()


func _submit() -> void:
	var row := session.round.guesses.size()
	var word := session.typed
	var r := session.submit()
	match r.error:
		"length":
			_shake(row)
			_say("Not enough letters")
			return
		"unknown":
			_shake(row)
			_say("Not in my word list")
			return
		"over":
			return
	_busy = true
	var step := Tune.whole("word/flip_stagger_ms", 120, {min = 0, max = 1000, unit = "ms", desc = "Gap between tiles flipping in a row."}) / 1000.0
	for i in word.length():
		_tiles[row][i].flip_to(r.result[i], i * step)
	var flip := Tune.whole("word/flip_ms", 300) / 1000.0
	await get_tree().create_timer(step * (word.length() - 1) + flip + 0.05).timeout
	_busy = false
	keys_changed.emit(session.keys)
	_refresh_hint()
	if r.finished:
		%Message.text = _done_text()
		for rest in range(row + 1, _tiles.size()):
			for t: WordTile in _tiles[rest]:
				t.set_ghost("")
		if r.won:
			_bounce(row)
		%After.show()
		%Compliment.refresh()
		round_finished.emit(r)
	else:
		%Message.text = ""


func _done_text() -> String:
	if session.round.state == WordRound.State.WON:
		if session.lists.is_special(session.round.answer):
			return session.lists.special_message(session.round.answer)
		return "You got it!"
	return "The word was %s" % session.round.answer.to_upper()


func _build_board() -> void:
	for c in %Board.get_children():
		c.queue_free()
	_tiles = []
	%Board.columns = session.word_length()
	for r in session.round.max_guesses:
		var row: Array = []
		for c in session.word_length():
			var t: WordTile = TILE.instantiate()
			%Board.add_child(t)
			row.append(t)
		_tiles.append(row)
	_fit_tiles.call_deferred()


## Square tiles as big as fit, capped by word/tile_max_px.
func _fit_tiles() -> void:
	if _tiles.is_empty():
		return
	var cols := session.word_length()
	var rows := session.round.max_guesses
	var gap := 5.0
	# Space left for the board = the page AREA (our parent's rect, not our own size, which
	# grows past the edges if the content is too tall) minus margins and everything else.
	var area: Vector2 = get_parent_area_size() - get_theme_stylebox("panel").get_minimum_size()
	var shown := 0
	for c: Control in %VBox.get_children():
		if c == %After:
			area.y -= _after_room()
			shown += 1
		elif c.visible and c != %BoardArea:
			area.y -= c.get_combined_minimum_size().y
			shown += 1
	area.y -= %VBox.get_theme_constant("separation") * shown
	var side := minf((area.x - gap * (cols - 1)) / cols, (area.y - gap * (rows - 1)) / rows)
	side = clampf(side, 10.0, Tune.number("word/tile_max_px", 56.0, {min = 16.0, max = 120.0, unit = "px", desc = "Biggest a letter tile gets."}))
	for row in _tiles:
		for t: WordTile in row:
			t.fit(side)


## Room kept for the countdown + compliment even while they're hidden, so the board
## doesn't shrink when you win: the countdown plus two compliment lines (or more if the
## real one is taller).
func _after_room() -> float:
	var countdown: Control = %After.get_child(0)
	var lines: float = countdown.get_combined_minimum_size().y + %After.get_theme_constant("separation") 			+ 2.0 * %Compliment.get_line_height()
	return maxf(lines, %After.get_combined_minimum_size().y) if %After.visible else lines


func _refresh_all() -> void:
	for r in _tiles.size():
		for c in session.word_length():
			var t: WordTile = _tiles[r][c]
			if r < session.round.guesses.size():
				t.set_letter(session.round.guesses[r][c])
				t.set_result(session.round.results[r][c])
			else:
				t.set_result(-1)
				t.set_ghost(session.hint_letter() if c == session.round.hint_index and not session.is_over() else "")
				t.set_letter("")
	_show_typed()


func _show_typed() -> void:
	var row := session.round.guesses.size()
	if row >= _tiles.size():
		return
	for c in session.word_length():
		_tiles[row][c].set_letter(session.typed[c] if c < session.typed.length() else "")


func _shake(row: int) -> void:
	if row >= _tiles.size():
		return
	for t: WordTile in _tiles[row]:
		t.shake()


func _buy_hint() -> void:
	if session == null or _busy:
		return
	var r := session.buy_hint(randi(), WordTuning.hint_cost())
	if not r.ok:
		return
	for row in range(session.round.guesses.size(), _tiles.size()):
		_tiles[row][r.index].set_ghost(session.hint_letter())
	_refresh_hint()
	coins_spent.emit()


## Hint button: shows the price, greys out when used / can't afford / round over.
func _refresh_hint() -> void:
	if session == null:
		return
	var cost := WordTuning.hint_cost()
	var why := session.hint_state(cost)
	%Hint.text = "Hint %d" % cost
	%Hint.disabled = why != &"ready"
	%Hint.tooltip_text = {
		&"ready": "Show one letter (%d coins, once a day)" % cost,
		&"used": "Hint already used today",
		&"over": "Today's word is done",
		&"not_enough_coins": "Hint costs %d coins" % cost,
	}[why]


## Winning row hops one tile after another.
func _bounce(row: int) -> void:
	var px := Tune.number("word/win_bounce_px", 10.0, {min = 0.0, max = 40.0, unit = "px", desc = "How high winning tiles hop."})
	for i in _tiles[row].size():
		var t: WordTile = _tiles[row][i]
		var y := t.position.y
		var tw := t.create_tween()
		tw.tween_interval(i * 0.08)
		tw.tween_property(t, "position:y", y - px, 0.12).set_ease(Tween.EASE_OUT)
		tw.tween_property(t, "position:y", y, 0.16).set_ease(Tween.EASE_IN)


func _say(text: String) -> void:
	%Message.text = text
