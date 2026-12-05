## Keeps today's single puzzle and whether its coins were claimed. Saved with the game.
class_name WordDaily
extends RefCounted

var day: String = ""
var current: WordRound = null
var claimed: bool = false


## Today's round; makes a fresh one when the day has changed.
func round_for(today: String, schedule: Dictionary, answers: Array, extra_guesses: int) -> WordRound:
	if current == null or day != today:
		day = today
		current = WordRound.new(WordDay.answer_for(today, schedule, answers), extra_guesses)
		claimed = false
	return current


func is_done(today: String) -> bool:
	return day == today and current != null and current.state != WordRound.State.PLAYING


## True the first time coins are claimed for a finished round today.
func claim(today: String) -> bool:
	if not is_done(today) or claimed:
		return false
	claimed = true
	return true


## Debug: forget today's round so the next open starts it fresh (coins already earned stay).
func reset_today() -> void:
	day = ""
	current = null
	claimed = false


func to_dict() -> Dictionary:
	return {day = day, claimed = claimed, current = current.to_dict() if current else {}}


static func from_dict(d: Dictionary) -> WordDaily:
	var w := WordDaily.new()
	w.day = str(d.get("day", ""))
	w.claimed = bool(d.get("claimed", false))
	var c: Dictionary = d.get("current", {})
	if not c.is_empty():
		w.current = WordRound.from_dict(c)
	return w
