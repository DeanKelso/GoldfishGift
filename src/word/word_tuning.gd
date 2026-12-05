## Word game balance knobs (F3 panel → word/*). Starting values from Dean, 2026-12-05.
class_name WordTuning
extends RefCounted


static func win_base() -> int:
	return Tune.whole("word/win_base", 120, {min = 0, unit = "coins", desc = "Coins for solving the daily word, before the spare-guess bonus."})


static func bonus_per_spare() -> int:
	return Tune.whole("word/bonus_per_spare", 40, {min = 0, unit = "coins", desc = "Extra coins for every guess you didn't need."})


static func loss_payout() -> int:
	return Tune.whole("word/loss_payout", 10, {min = 0, unit = "coins", desc = "Tiny consolation coins when the word isn't solved."})


static func hint_cost() -> int:
	return Tune.whole("word/hint_cost", 40, {min = 0, unit = "coins", desc = "Price of the once-a-day hint (reveals one letter)."})


static func special_mult() -> float:
	return Tune.number("word/special_mult", 2.0, {min = 1.0, max = 10.0, desc = "Payout multiplier for special words."})


static func rollover_hour() -> int:
	return Tune.whole("word/rollover_hour", 4, {min = 0, max = 23, unit = "h", desc = "Local hour when the next daily word unlocks."})


## This device's offset from UTC in minutes.
static func utc_offset_minutes() -> int:
	return int(Time.get_time_zone_from_system().get("bias", 0))


static func now() -> int:
	return int(Time.get_unix_time_from_system())


## Today's puzzle day ("YYYY-MM-DD"); a new day starts at rollover_hour local time.
static func today() -> String:
	return WordDay.day_key(now(), utc_offset_minutes(), rollover_hour())


static func seconds_until_next() -> int:
	return WordDay.seconds_until_next(now(), utc_offset_minutes(), rollover_hour())


## Total coins for a finished round.
static func payout(won: bool, guesses_used: int, max_guesses: int, is_special: bool) -> int:
	var c := WordDay.payout(won, guesses_used, max_guesses, win_base(), bonus_per_spare(), loss_payout())
	return WordDay.with_special(c, is_special and won, special_mult())
