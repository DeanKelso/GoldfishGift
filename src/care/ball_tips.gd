## Ball bonks: each one adds play and pays a tiny tip, up to a daily cap.
## The day is the puzzle day (new day at the 4 AM rollover), passed in so tests pick it.
class_name BallTips
extends RefCounted


## cfg: {tip (already × tank coin_mult), daily_cap, play_per_bonk}. Returns the coins paid (0 once capped).
static func bonk(g: GameState, cfg: Dictionary, day: String) -> int:
	Needs.play(g, float(cfg.get("play_per_bonk", 8.0)))
	if g.ball_tip_day != day:
		g.ball_tip_day = day
		g.ball_tips_today = 0
	var pay := mini(roundi(float(cfg.get("tip", 2.0))), int(cfg.get("daily_cap", 20)) - g.ball_tips_today)
	if pay <= 0:
		return 0
	g.ball_tips_today += pay
	Wallet.earn(g, pay)
	return pay
