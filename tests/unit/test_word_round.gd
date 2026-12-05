extends GutTest
## One puzzle: guesses = length + extra, win/lose, invalid guesses don't count, hint reveals a letter.

func _valid(_w: String) -> bool:
	return true


func test_max_guesses_is_length_plus_extra() -> void:
	assert_eq(WordRound.new("fishy", 1).max_guesses, 6)
	assert_eq(WordRound.new("drugas", 1).max_guesses, 7)
	assert_eq(WordRound.new("fishy", 2).max_guesses, 7)


func test_correct_guess_wins() -> void:
	var r := WordRound.new("fishy", 1)
	var res := r.submit("fishy", _valid)
	assert_eq(res.error, "")
	assert_eq(r.state, WordRound.State.WON)
	assert_eq(r.guesses.size(), 1)


func test_wrong_length_rejected_and_not_counted() -> void:
	var r := WordRound.new("fishy", 1)
	assert_eq(r.submit("fish", _valid).error, "length")
	assert_eq(r.guesses.size(), 0)


func test_unknown_word_rejected_and_not_counted() -> void:
	var r := WordRound.new("fishy", 1)
	assert_eq(r.submit("qzxvb", func(_w: String) -> bool: return false).error, "unknown")
	assert_eq(r.guesses.size(), 0)


func test_answer_always_valid_even_if_dictionary_says_no() -> void:
	var r := WordRound.new("drugas", 1)
	assert_eq(r.submit("drugas", func(_w: String) -> bool: return false).error, "")
	assert_eq(r.state, WordRound.State.WON)


func test_running_out_loses() -> void:
	var r := WordRound.new("fishy", 1)
	for i in 6:
		r.submit("crumb", _valid)
	assert_eq(r.state, WordRound.State.LOST)
	assert_eq(r.submit("fishy", _valid).error, "over")


func test_results_stored_per_guess() -> void:
	var r := WordRound.new("fishy", 1)
	r.submit("shift", _valid)
	assert_eq(r.results[0], [1, 1, 1, 1, 0])


func test_hint_reveals_an_unknown_letter_once() -> void:
	var r := WordRound.new("fishy", 1)
	r.submit("fixed", _valid)  # f, i green
	var h := r.reveal_hint(0)
	assert_true(h >= 2, "hint skips letters already green")
	assert_true(r.hint_index == h)
	assert_eq(r.reveal_hint(0), -1, "only one hint per round")


func test_round_round_trips_through_save_dict() -> void:
	var r := WordRound.new("fishy", 1)
	r.submit("shift", _valid)
	r.reveal_hint(3)
	var r2 := WordRound.from_dict(r.to_dict())
	assert_eq(r2.answer, "fishy")
	assert_eq(r2.guesses, ["shift"])
	assert_eq(r2.results, r.results)
	assert_eq(r2.hint_index, r.hint_index)
	assert_eq(r2.state, r.state)
