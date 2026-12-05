## Today's puzzle while you play it: typing, submitting, key colours, paying out once.
## The round itself lives in GameState.word, so progress is saved with the game.
class_name WordSession
extends RefCounted

var state: GameState
var lists: WordLists
var today: String
var round: WordRound
var typed := ""
var keys := {}  # letter -> best WordScorer result
## (won, guesses_used, max_guesses, is_special) -> coins. Defaults to the F3 word/* knobs.
var payout_fn: Callable = WordTuning.payout


func _init(g: GameState, l: WordLists, p_today: String, extra_guesses: int) -> void:
	state = g
	lists = l
	today = p_today
	round = g.word.round_for(today, l.schedule, l.answers, extra_guesses)
	keys = KeyColors.from_round(round)


func word_length() -> int:
	return round.answer.length()


func is_over() -> bool:
	return round.state != WordRound.State.PLAYING


func type_letter(ch: String) -> void:
	var c := ch.to_lower()
	if is_over() or typed.length() >= word_length() or c.length() != 1 or c < "a" or c > "z":
		return
	typed += c


func backspace() -> void:
	if not is_over():
		typed = typed.left(-1)


## Buys today's one-letter hint. pick chooses which hidden letter (randi() in game).
## Returns {ok, reason, index}; reason: &"used" | &"over" | &"not_enough_coins".
func buy_hint(pick: int, cost: int) -> Dictionary:
	var why := hint_state(cost)
	if why != &"ready":
		return {ok = false, reason = why, index = -1}
	var i := round.reveal_hint(pick)
	if i == -1:
		return {ok = false, reason = &"used", index = -1}
	Wallet.spend(state, cost)
	return {ok = true, reason = &"", index = i}


## Why the Hint button is (or isn't) usable: &"ready" | &"used" | &"over" | &"not_enough_coins".
func hint_state(cost: int) -> StringName:
	if is_over():
		return &"over"
	if round.hint_index != -1:
		return &"used"
	if not Wallet.can_afford(state, cost):
		return &"not_enough_coins"
	return &"ready"


## The revealed letter, or "" before buying.
func hint_letter() -> String:
	return round.answer[round.hint_index] if round.hint_index != -1 else ""


## Returns {error, result, finished, won, special, coins}. error: "" | "length" | "unknown" | "over".
func submit() -> Dictionary:
	var out := {error = "", result = [], finished = false, won = false, special = false, coins = 0}
	var r := round.submit(typed, lists.is_valid)
	if r.error != "":
		out.error = r.error
		return out
	out.result = r.result
	KeyColors.merge(keys, typed, r.result)
	typed = ""
	if is_over() and state.word.claim(today):
		out.finished = true
		out.won = round.state == WordRound.State.WON
		out.special = lists.is_special(round.answer)
		out.coins = payout_fn.call(out.won, round.guesses.size(), round.max_guesses, out.special)
		Wallet.earn(state, out.coins)
	return out
