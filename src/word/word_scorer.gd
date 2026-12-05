## Scores a guess against the answer: 2 = right spot, 1 = elsewhere in word, 0 = not in word.
## Repeated letters are only marked as many times as they appear in the answer; greens first.
class_name WordScorer
extends RefCounted

const GREEN := 2
const YELLOW := 1
const GRAY := 0


static func score(guess: String, answer: String) -> Array:
	var g := guess.to_lower()
	var a := answer.to_lower()
	if g.length() != a.length():
		return []
	var out: Array = []
	out.resize(g.length())
	out.fill(GRAY)
	var left := {}  # answer letters not matched green -> count
	for i in g.length():
		if g[i] == a[i]:
			out[i] = GREEN
		else:
			left[a[i]] = left.get(a[i], 0) + 1
	for i in g.length():
		if out[i] == GREEN:
			continue
		var n: int = left.get(g[i], 0)
		if n > 0:
			out[i] = YELLOW
			left[g[i]] = n - 1
	return out
