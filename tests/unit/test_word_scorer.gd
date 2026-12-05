extends GutTest
## Guess scoring: 2 = right spot (green), 1 = in word elsewhere (yellow), 0 = not in word (gray).

const G := 2
const Y := 1
const X := 0


func test_all_correct() -> void:
	assert_eq(WordScorer.score("fishy", "fishy"), [G, G, G, G, G])


func test_none_in_word() -> void:
	assert_eq(WordScorer.score("crumb", "fishy"), [X, X, X, X, X])


func test_wrong_spot_is_yellow() -> void:
	assert_eq(WordScorer.score("shift", "fishy"), [Y, Y, Y, Y, X])


func test_case_insensitive() -> void:
	assert_eq(WordScorer.score("FISHY", "fishy"), [G, G, G, G, G])


func test_repeat_letter_only_counted_as_often_as_in_answer() -> void:
	# answer has one L: the green L uses it, the other L is gray
	assert_eq(WordScorer.score("llama", "hello"), [Y, Y, X, X, X])


func test_green_takes_priority_over_earlier_yellow() -> void:
	# answer "apple" has one E at the end; guess "eerie": only last E green, others gray
	assert_eq(WordScorer.score("eerie", "apple"), [X, X, X, X, G])


func test_two_repeats_both_found() -> void:
	assert_eq(WordScorer.score("otter", "tooth"), [Y, Y, Y, X, X])


func test_longer_word() -> void:
	assert_eq(WordScorer.score("dragon", "drugas"), [G, G, Y, G, X, X])


func test_length_mismatch_returns_empty() -> void:
	assert_eq(WordScorer.score("fish", "fishy"), [])
