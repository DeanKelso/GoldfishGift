## One letter square. Looks come from the Theme (TileEmpty/TileFilled/TileGreen/TileYellow/TileGray).
class_name WordTile
extends PanelContainer

const STYLE := {-1: &"TileEmpty", 0: &"TileGray", 1: &"TileYellow", 2: &"TileGreen"}

var letter := ""
var result := -1  # -1 = not scored yet, else WordScorer value
var ghost := ""   # hint letter shown faintly while the tile is empty
var _rest_x := 0.0
var _shake_tw: Tween
var _delete_tw: Tween


func set_letter(ch: String) -> void:
	_stop_delete()
	letter = ch
	%Letter.text = ch.to_upper()
	if ch == "" and ghost != "" and result == -1:
		%Letter.text = ghost.to_upper()
		%Letter.modulate.a = Tune.number("word/ghost_alpha", 0.3, {min = 0.05, max = 1.0, desc = "How faint the hint's ghost letter is."})
	if result == -1:
		theme_type_variation = &"TileFilled" if ch != "" else &"TileEmpty"


func set_result(r: int) -> void:
	result = r
	theme_type_variation = STYLE.get(r, &"TileEmpty")
	%Letter.theme_type_variation = &"TileLetter" if r == -1 else &"TileLetterLight"


## Square side in px; the letter scales with it so small tiles stay square.
func fit(side: float) -> void:
	custom_minimum_size = Vector2(side, side)
	var k := Tune.number("word/letter_scale", 0.5, {min = 0.2, max = 0.8, desc = "Letter size as a share of the tile."})
	%Letter.add_theme_font_size_override(&"font_size", maxi(6, int(side * k)))


## Hint: show `ch` faintly whenever this tile is empty ("" to clear).
func set_ghost(ch: String) -> void:
	ghost = ch
	set_letter(letter)


## Flip over and land showing the result (delay lets a row flip one tile after another).
func flip_to(r: int, delay: float) -> void:
	var half := Tune.whole("word/flip_ms", 300, {min = 0, max = 2000, unit = "ms", desc = "How long one tile flip takes."}) / 2000.0
	pivot_offset = size / 2.0
	var tw := create_tween()
	tw.tween_interval(delay)
	tw.tween_property(self, "scale:y", 0.0, half).set_ease(Tween.EASE_IN)
	tw.tween_callback(set_result.bind(r))
	tw.tween_property(self, "scale:y", 1.0, half).set_ease(Tween.EASE_OUT)


func pop() -> void:
	pivot_offset = size / 2.0
	var tw := create_tween()
	tw.tween_property(self, "scale", Vector2(1.1, 1.1), 0.05)
	tw.tween_property(self, "scale", Vector2.ONE, 0.07)


## Side-to-side wiggle. Spamming it restarts from the rest spot instead of drifting away.
func shake(amount := 6.0, step := 0.04) -> void:
	stop_shake()
	_rest_x = position.x
	_shake_tw = create_tween()
	for k in [-1.0, 1.0, -0.66, 0.66, 0.0]:
		_shake_tw.tween_property(self, "position:x", _rest_x + amount * k, step)


func stop_shake() -> void:
	if _shake_tw and _shake_tw.is_valid():
		_shake_tw.kill()
		position.x = _rest_x
	_shake_tw = null


## Backspace: tiny shake, the letter shrinks + fades, then the square goes back to empty.
func remove_letter() -> void:
	var shown: String = %Letter.text
	set_letter("")
	if shown == "":
		return
	%Letter.text = shown
	%Letter.modulate.a = 1.0
	theme_type_variation = &"TileFilled" if result == -1 else theme_type_variation
	var secs := Tune.whole("word/delete_ms", 120, {min = 0, max = 1000, unit = "ms", desc = "Backspace: how long a letter takes to shrink away."}) / 1000.0
	shake(Tune.number("word/delete_shake_px", 3.0, {min = 0.0, max = 20.0, unit = "px", desc = "Backspace: how far the tile wiggles."}), secs / 5.0)
	var lbl: Label = %Letter
	lbl.pivot_offset = lbl.size / 2.0
	_delete_tw = create_tween().set_parallel()
	_delete_tw.tween_property(lbl, "scale", Vector2.ZERO, secs).set_ease(Tween.EASE_IN)
	_delete_tw.tween_property(lbl, "modulate:a", 0.0, secs)
	_delete_tw.chain().tween_callback(set_letter.bind(""))


func _stop_delete() -> void:
	if _delete_tw and _delete_tw.is_valid():
		_delete_tw.kill()
	_delete_tw = null
	%Letter.scale = Vector2.ONE
	%Letter.modulate.a = 1.0
