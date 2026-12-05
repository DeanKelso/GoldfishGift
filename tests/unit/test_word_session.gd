extends GutTest
## Typing, submitting and getting paid for today's puzzle; progress lives in the save.

var g: GameState
var lists: WordLists
var s: WordSession


func before_each() -> void:
	g = GameState.new()
	lists = WordLists.new()
	lists.set_valid(["bread", "trace", "crane", "shift"])
	lists.set_special({"drake": "dragon"})
	lists.schedule = {"2026-12-25": "drake", "2026-12-26": "crane"}
	s = WordSession.new(g, lists, "2026-12-25", 1)
	s.payout_fn = func(won: bool, used: int, max_g: int, special: bool) -> int:
		return (100 + used * 0 + max_g * 0) * (2 if special else 1) if won else 10


func _type(w: String) -> void:
	for ch in w:
		s.type_letter(ch)


func test_round_is_todays_word() -> void:
	assert_eq(s.round.answer, "drake")
	assert_eq(s.word_length(), 5)


func test_typing_fills_and_stops_at_word_length() -> void:
	_type("breadx")
	assert_eq(s.typed, "bread")


func test_typing_ignores_non_letters_and_lowercases() -> void:
	s.type_letter("B")
	s.type_letter("1")
	s.type_letter("é")
	assert_eq(s.typed, "b")


func test_backspace_removes_last_letter() -> void:
	_type("bre")
	s.backspace()
	assert_eq(s.typed, "br")
	s.backspace(); s.backspace(); s.backspace()
	assert_eq(s.typed, "")


func test_short_guess_is_rejected_and_kept() -> void:
	_type("bre")
	var r := s.submit()
	assert_eq(r.error, "length")
	assert_eq(s.typed, "bre")


func test_unknown_word_is_rejected_and_kept() -> void:
	_type("zzzzz")
	assert_eq(s.submit().error, "unknown")
	assert_eq(s.typed, "zzzzz")


func test_good_guess_scores_and_clears_typing() -> void:
	_type("bread")
	var r := s.submit()
	assert_eq(r.error, "")
	assert_eq(r.result.size(), 5)
	assert_eq(s.typed, "")
	assert_eq(s.keys["r"], WordScorer.GREEN)


func test_win_pays_once_and_marks_special() -> void:
	_type("drake")
	var r := s.submit()
	assert_true(r.finished)
	assert_true(r.won)
	assert_true(r.special)
	assert_eq(r.coins, 200)
	assert_eq(g.coins, 200)
	_type("drake")
	assert_eq(s.submit().error, "over")
	assert_eq(g.coins, 200)


func test_loss_pays_consolation() -> void:
	for i in 6:
		_type("bread")
		s.submit()
	assert_eq(s.round.state, WordRound.State.LOST)
	assert_eq(g.coins, 10)


func test_typing_does_nothing_once_finished() -> void:
	_type("drake")
	s.submit()
	s.type_letter("a")
	assert_eq(s.typed, "")


func test_progress_survives_save_and_reload() -> void:
	_type("bread")
	s.submit()
	var g2 := GameState.from_dict(g.to_dict())
	var s2 := WordSession.new(g2, lists, "2026-12-25", 1)
	assert_eq(s2.round.guesses, ["bread"])
	assert_eq(s2.keys["r"], WordScorer.GREEN)


func test_new_day_gives_new_word() -> void:
	var s2 := WordSession.new(g, lists, "2026-12-26", 1)
	assert_eq(s2.round.answer, "crane")


func test_buying_hint_spends_coins_and_reveals_a_letter() -> void:
	g.coins = 100
	var r := s.buy_hint(0, 40)
	assert_true(r.ok)
	assert_eq(g.coins, 60)
	assert_eq(r.index, 0)
	assert_eq(s.hint_letter(), "d")


func test_hint_only_once_per_day() -> void:
	g.coins = 100
	s.buy_hint(0, 40)
	var r := s.buy_hint(1, 40)
	assert_false(r.ok)
	assert_eq(r.reason, &"used")
	assert_eq(g.coins, 60, "second try costs nothing")


func test_hint_refused_without_enough_coins() -> void:
	g.coins = 39
	var r := s.buy_hint(0, 40)
	assert_false(r.ok)
	assert_eq(r.reason, &"not_enough_coins")
	assert_eq(s.round.hint_index, -1)
	assert_eq(g.coins, 39)


func test_hint_refused_when_round_over() -> void:
	g.coins = 100
	_type("drake")
	s.submit()
	var r := s.buy_hint(0, 40)
	assert_eq(r.reason, &"over")
	assert_eq(g.coins, 100 + 200, "only the win payout (drake is special, x2)")


func test_hint_state_says_why_button_is_grey() -> void:
	g.coins = 10
	assert_eq(s.hint_state(40), &"not_enough_coins")
	g.coins = 50
	assert_eq(s.hint_state(40), &"ready")
	s.buy_hint(0, 40)
	assert_eq(s.hint_state(40), &"used")


func test_hint_survives_reload_through_save() -> void:
	g.coins = 100
	s.buy_hint(2, 40)
	var g2 := GameState.from_dict(g.to_dict())
	var s2 := WordSession.new(g2, lists, "2026-12-25", 1)
	assert_eq(s2.hint_letter(), s.hint_letter())
	assert_eq(s2.hint_state(40), &"used")
