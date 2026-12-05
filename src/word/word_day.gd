## Which day it is (with a rollover hour), which word that day gets, and the payout.
class_name WordDay
extends RefCounted


## "YYYY-MM-DD" for the player's local day, where the day starts at rollover_hour.
static func day_key(unix_time: int, utc_offset_minutes: int, rollover_hour: int) -> String:
	var local := unix_time + utc_offset_minutes * 60 - rollover_hour * 3600
	return Time.get_date_string_from_unix_time(local)


## Scheduled word for that day if Dean set one, else a stable pick from the list.
## Seconds until the next daily word unlocks (rollover_hour, local time).
static func seconds_until_next(unix_time: int, utc_offset_minutes: int, rollover_hour: int) -> int:
	var local := unix_time + utc_offset_minutes * 60 - rollover_hour * 3600
	return 86400 - posmod(local, 86400)


## "6h 12m", "12m" or "less than a minute".
static func countdown_text(seconds: int) -> String:
	var h := seconds / 3600
	var m := (seconds % 3600) / 60
	if h > 0:
		return "%dh %dm" % [h, m]
	if m > 0:
		return "%dm" % m
	return "less than a minute"


static func answer_for(day: String, schedule: Dictionary, answers: Array) -> String:
	if schedule.has(day):
		return str(schedule[day]).strip_edges().to_lower()
	if answers.is_empty():
		return "fishy"
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("gilligin:" + day)
	return str(answers[rng.randi_range(0, answers.size() - 1)]).to_lower()


## Win: base + bonus for every unused guess. Loss: small consolation.
static func payout(won: bool, guesses_used: int, max_guesses: int, base: int,
		bonus_per_spare: int, fail_coins: int) -> int:
	if not won:
		return fail_coins
	return base + bonus_per_spare * maxi(0, max_guesses - guesses_used)


## Special words pay more (rounded to whole coins).
static func with_special(coins: int, is_special: bool, mult: float) -> int:
	return roundi(coins * mult) if is_special else coins
