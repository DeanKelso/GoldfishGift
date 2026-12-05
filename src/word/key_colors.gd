## Keyboard colours: each letter keeps its best result so far (green > yellow > gray).
class_name KeyColors
extends RefCounted


static func merge(keys: Dictionary, guess: String, result: Array) -> Dictionary:
	for i in mini(guess.length(), result.size()):
		var ch := guess[i].to_lower()
		keys[ch] = maxi(int(keys.get(ch, -1)), int(result[i]))
	return keys


static func from_round(r: WordRound) -> Dictionary:
	var keys := {}
	for i in r.guesses.size():
		merge(keys, r.guesses[i], r.results[i])
	return keys
