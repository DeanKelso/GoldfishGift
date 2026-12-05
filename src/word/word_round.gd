## One word puzzle: guesses, results, win/lose, and a single letter hint.
class_name WordRound
extends RefCounted

enum State { PLAYING, WON, LOST }

var answer: String
var max_guesses: int
var guesses: Array = []
var results: Array = []
var state: State = State.PLAYING
var hint_index: int = -1


func _init(p_answer: String = "", extra_guesses: int = 1) -> void:
	answer = p_answer.to_lower()
	max_guesses = answer.length() + extra_guesses


## Returns {error: "" | "length" | "unknown" | "over", result: Array}.
## is_valid(word) -> bool checks the dictionary; the answer itself is always valid.
func submit(guess: String, is_valid: Callable) -> Dictionary:
	var g := guess.to_lower()
	if state != State.PLAYING:
		return {error = "over", result = []}
	if g.length() != answer.length():
		return {error = "length", result = []}
	if g != answer and not is_valid.call(g):
		return {error = "unknown", result = []}
	var res := WordScorer.score(g, answer)
	guesses.append(g)
	results.append(res)
	if g == answer:
		state = State.WON
	elif guesses.size() >= max_guesses:
		state = State.LOST
	return {error = "", result = res}


## Reveals one letter not already found green. pick chooses among candidates
## (pass randi() in game, a fixed number in tests). Returns the index, or -1.
func reveal_hint(pick: int) -> int:
	if hint_index != -1 or state != State.PLAYING:
		return -1
	var known := {}
	for res in results:
		for i in res.size():
			if res[i] == WordScorer.GREEN:
				known[i] = true
	var options: Array = []
	for i in answer.length():
		if not known.has(i):
			options.append(i)
	if options.is_empty():
		return -1
	hint_index = options[posmod(pick, options.size())]
	return hint_index


func to_dict() -> Dictionary:
	return {answer = answer, max_guesses = max_guesses, guesses = guesses.duplicate(),
		results = results.duplicate(true), state = int(state), hint_index = hint_index}


static func from_dict(d: Dictionary) -> WordRound:
	var r := WordRound.new(d.get("answer", ""), 0)
	r.max_guesses = int(d.get("max_guesses", r.answer.length() + 1))
	r.guesses = Array(d.get("guesses", [])).map(func(x: Variant) -> String: return str(x))
	r.results = []
	for res in d.get("results", []):
		r.results.append(Array(res).map(func(x: Variant) -> int: return int(x)))
	r.state = int(d.get("state", 0)) as State
	r.hint_index = int(d.get("hint_index", -1))
	return r
