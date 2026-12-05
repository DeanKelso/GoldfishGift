extends GutTest
## Tile animations must never leave a tile out of place.

const TILE := preload("res://src/word/ui/tile.tscn")


func _tile() -> WordTile:
	var t: WordTile = TILE.instantiate()
	add_child_autofree(t)
	t.position.x = 10.0
	return t


func test_spammed_shakes_return_to_rest_spot() -> void:
	var t := _tile()
	t.shake()
	t.position.x = 16.0  # mid-shake
	t.shake()
	assert_eq(t.position.x, 10.0)
	t.stop_shake()
	assert_eq(t.position.x, 10.0)


func test_typing_during_delete_anim_shows_new_letter() -> void:
	var t := _tile()
	t.set_letter("a")
	t.remove_letter()
	t.set_letter("b")
	assert_eq(t.letter, "b")
	assert_eq(t.get_node("%Letter").scale, Vector2.ONE)
	assert_eq(t.get_node("%Letter").modulate.a, 1.0)


func test_remove_letter_clears_logical_letter_now() -> void:
	var t := _tile()
	t.set_letter("a")
	t.remove_letter()
	assert_eq(t.letter, "")


func test_ghost_letter_shows_faintly_only_while_empty() -> void:
	var t := _tile()
	t.set_ghost("r")
	var lbl: Label = t.get_node("%Letter")
	assert_eq(lbl.text, "R")
	assert_lt(lbl.modulate.a, 1.0, "ghost is faint")
	t.set_letter("a")
	assert_eq(lbl.text, "A")
	assert_eq(lbl.modulate.a, 1.0)
	t.set_letter("")
	assert_eq(lbl.text, "R", "ghost comes back when the letter is deleted")
	assert_eq(t.letter, "", "a ghost isn't a typed letter")
