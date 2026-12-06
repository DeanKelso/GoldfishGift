## The numbers the needs rules use, already combined with the current food and tank tier.
## Built from plain dictionaries (design/economy/*.json in the game, literals in tests).
class_name NeedsConfig
extends RefCounted

var hunger_secs := 12.0 * 3600.0  # full -> starving
var dirt_secs := 24.0 * 3600.0  # spotless -> fully dirty
var weight_hunger := 0.6
var weight_clean := 0.4
var faint_secs := 24.0 * 3600.0  # time at zero hunger before fainting
var junk_per_dirt := 8.0  # junk items from spotless to fully dirty
var play_on := false  # ball unlocked: play fades and counts toward happiness
var weight_play := 0.3
var play_fade_secs := 8.0 * 3600.0  # full play -> 0


## needs: needs.json · care: care.json · food / tank: the current tier's entry.
## ball: the ball is unlocked (any tank tier up to the current one unlocks it).
static func make(needs: Dictionary, care: Dictionary, food: Dictionary, tank: Dictionary, ball := false) -> NeedsConfig:
	var c := NeedsConfig.new()
	c.hunger_secs = maxf(1.0, float(needs.get("hunger_hours", 12.0)) * float(food.get("hunger_mult", 1.0)) * 3600.0)
	c.dirt_secs = maxf(1.0, float(needs.get("dirt_hours", 24.0)) * float(tank.get("dirt_mult", 1.0)) * 3600.0)
	c.weight_hunger = maxf(0.0, float(needs.get("happy_weight_hunger", 0.6)))
	c.weight_clean = maxf(0.0, float(needs.get("happy_weight_clean", 0.4)))
	c.faint_secs = float(needs.get("starve_faint_hours", 24.0)) * 3600.0
	c.junk_per_dirt = float(care.get("junk_per_dirt", 8.0))
	c.play_on = ball
	c.weight_play = maxf(0.0, float(needs.get("happy_weight_play", 0.3)))
	c.play_fade_secs = maxf(1.0, float(needs.get("play_fade_hours", 8.0)) * 3600.0)
	return c
