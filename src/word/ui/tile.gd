## One letter square. Looks come from the Theme (TileEmpty/TileFilled/TileGreen/TileYellow/TileGray).
class_name WordTile
extends PanelContainer

const STYLE := {-1: &"TileEmpty", 0: &"TileGray", 1: &"TileYellow", 2: &"TileGreen"}

var letter := ""
var result := -1  # -1 = not scored yet, else WordScorer value


func set_letter(ch: String) -> void:
	letter = ch
	%Letter.text = ch.to_upper()
	if result == -1:
		theme_type_variation = &"TileFilled" if ch != "" else &"TileEmpty"


func set_result(r: int) -> void:
	result = r
	theme_type_variation = STYLE.get(r, &"TileEmpty")
	%Letter.theme_type_variation = &"TileLetter" if r == -1 else &"TileLetterLight"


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
