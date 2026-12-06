## Gold poop (rules only): what Gilligin eats becomes gold; a little after he stops eating
## he poops it out as nuggets. cfg = {pay_full, food_mult, delay_secs, gap_secs, nugget_value}.
class_name GoldPoop
extends RefCounted


## He ate [param eaten] hunger points: pay_full gold per empty→full meal, scaled by food tier.
## Eating restarts the wait, so the poop comes once he's done.
static func eat(g: GameState, eaten: float, cfg: Dictionary) -> void:
	if eaten <= 0.0:
		return
	g.gold_due += eaten / 100.0 * float(cfg.pay_full) * float(cfg.food_mult)
	g.digest_secs = 0.0


## Moves digestion on. Returns the coins in a nugget pooped right now (0 = none).
static func step(g: GameState, dt: float, cfg: Dictionary) -> int:
	g.digest_secs += dt
	if g.gold_due < 1.0 or g.digest_secs < float(cfg.delay_secs):
		return 0
	var piece := mini(floori(g.gold_due), maxi(1, int(cfg.nugget_value)))
	g.gold_due -= piece
	g.digest_secs = float(cfg.delay_secs) - float(cfg.gap_secs)
	return piece
