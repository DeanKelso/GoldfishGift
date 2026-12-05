## Wordle page: header, board, message line. Layout lives in word_page.tscn;
## tiles are tile.tscn instances, made to fit the word length (3–8 letters).
## The keyboard is outside the page (KeyboardTray in games_book.tscn).
class_name WordPage
extends PanelContainer

signal help_pressed
signal hint_pressed
signal round_finished(result: Dictionary)
signal keys_changed(keys: Dictionary)

const TILE := preload("res://src/word/ui/tile.tscn")

var session: WordSession
var _tiles: Array = []  # rows of WordTile
var _busy := false      # while a row is flipping


func _ready() -> void:
	%Help.pressed.connect(help_pressed.emit)
	%Hint.pressed.connect(hint_pressed.emit)
	%BoardArea.resized.connect(_fit_tiles)


func setup(s: WordSession) -> void:
	session = s
	_build_board()
	_refresh_all()
	%Message.text = _done_text() if session.is_over() else ""
	keys_changed.emit(session.keys)


## code: a letter, "enter" or "backspace" (from the tray or the physical keyboard).
func press(code: String) -> void:
	if session == null or _busy or session.is_over():
		return
	match code:
		"enter":
			_submit()
		"backspace":
			session.backspace()
			_show_typed()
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
	if r.finished:
		%Message.text = _done_text()
		round_finished.emit(r)
	else:
		%Message.text = ""


func _done_text() -> String:
	if session.round.state == WordRound.State.WON:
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
	var area: Vector2 = %BoardArea.size
	var side := minf((area.x - gap * (cols - 1)) / cols, (area.y - gap * (rows - 1)) / rows)
	side = clampf(side, 16.0, Tune.number("word/tile_max_px", 56.0, {min = 16.0, max = 120.0, unit = "px", desc = "Biggest a letter tile gets."}))
	for row in _tiles:
		for t in row:
			t.custom_minimum_size = Vector2(side, side)


func _refresh_all() -> void:
	for r in _tiles.size():
		for c in session.word_length():
			var t: WordTile = _tiles[r][c]
			if r < session.round.guesses.size():
				t.set_letter(session.round.guesses[r][c])
				t.set_result(session.round.results[r][c])
			else:
				t.set_result(-1)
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
		var x: float = t.position.x
		var tw := t.create_tween()
		for dx in [-6.0, 6.0, -4.0, 4.0, 0.0]:
			tw.tween_property(t, "position:x", x + dx, 0.04)


func _say(text: String) -> void:
	%Message.text = text
