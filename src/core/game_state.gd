## Everything that gets saved. Bump VERSION when the shape changes and migrate in from_dict.
class_name GameState
extends RefCounted

const VERSION := 1

var coins: int = 0
var fish_name: String = "Gilligin"
var skin: String = "gold"
var hunger: float = 100.0  # fullness: 100 = just fed, 0 = starving
var clean: float = 100.0  # 100 = spotless, 0 = fully dirty
var play: float = 100.0  # ball play, 100 = just played; only fades once the ball is unlocked
var ball_tip_day: String = ""  # puzzle day the ball tips below belong to
var ball_tips_today: int = 0  # coins paid by ball bonks that day (capped)
var junk_due: float = 0.0  # junk the dirt has earned that is not in the tank yet
var junk: Array = []  # junk lying in the tank: {kind, x, y} with x/y 0..1 across the sand
var coin_bubbles: Array = []  # away coins waiting to be popped: {value, x, y} (x/y 0..1 seeds)
var coin_pile: int = 0  # rare bonus pile on the sand, 0 = none
var coin_pile_x: float = 0.5
var idle_bank: float = 0.0  # live idle coins not yet a whole coin
var gold_due: float = 0.0  # gold he has eaten but not pooped out yet (coins)
var digest_secs: float = 0.0  # time since he last ate / last pooped
var found: Dictionary = {}  # collection: rare junk kind -> how many found (kept forever)
var unlocks: Array = []  # cosmetics found (e.g. "xmas_hat" from a present); kept on death
var starving_secs: float = 0.0  # time spent at zero hunger; fainting is checked against it
var fainted: bool = false
var food_tier: int = 0  # index into design/economy/food.json tiers
var tank_tier: int = 0  # index into design/economy/tanks.json tiers
var last_seen_unix: int = 0
var word: WordDaily = WordDaily.new()
var coupons_bought: Array = []  # {name, unix} per buy; never removed, even on death
var compliments_seen: Array = []  # lines shown this pass through design/compliments.json


func to_dict() -> Dictionary:
	return {version = VERSION, coins = coins, fish_name = fish_name, skin = skin,
		hunger = hunger, clean = clean, play = play, ball_tip_day = ball_tip_day, ball_tips_today = ball_tips_today, junk_due = junk_due, junk = junk.duplicate(true),
		unlocks = unlocks.duplicate(), coin_bubbles = coin_bubbles.duplicate(true), coin_pile = coin_pile,
		coin_pile_x = coin_pile_x, idle_bank = idle_bank, gold_due = gold_due, digest_secs = digest_secs,
		found = found.duplicate(), starving_secs = starving_secs,
		fainted = fainted, food_tier = food_tier, tank_tier = tank_tier, last_seen_unix = last_seen_unix,
		word = word.to_dict(), coupons_bought = coupons_bought.duplicate(true),
		compliments_seen = compliments_seen.duplicate()}


static func from_dict(d: Dictionary) -> GameState:
	var g := GameState.new()
	g.coins = int(d.get("coins", 0))
	g.fish_name = str(d.get("fish_name", g.fish_name))
	g.skin = str(d.get("skin", g.skin))
	g.hunger = float(d.get("hunger", 100.0))
	g.clean = float(d.get("clean", 100.0))
	g.play = float(d.get("play", 100.0))
	g.ball_tip_day = str(d.get("ball_tip_day", ""))
	g.ball_tips_today = int(d.get("ball_tips_today", 0))
	g.junk_due = float(d.get("junk_due", 0.0))
	g.starving_secs = float(d.get("starving_secs", 0.0))
	g.fainted = bool(d.get("fainted", false))
	g.food_tier = int(d.get("food_tier", 0))
	g.tank_tier = int(d.get("tank_tier", 0))
	g.last_seen_unix = int(d.get("last_seen_unix", 0))
	var w: Variant = d.get("word", {})
	if w is Dictionary:
		g.word = WordDaily.from_dict(w)
	var c: Variant = d.get("coupons_bought", [])
	if c is Array:
		for item: Variant in c:  # old saves stored plain names; now {name, unix}
			if item is Dictionary:
				g.coupons_bought.append({name = str(item.get("name", "")), unix = int(item.get("unix", 0))})
			else:
				g.coupons_bought.append({name = str(item), unix = 0})
	var jk: Variant = d.get("junk", [])
	if jk is Array:
		g.junk = jk.duplicate(true)
	var cb: Variant = d.get("coin_bubbles", [])
	if cb is Array:
		g.coin_bubbles = cb.duplicate(true)
	g.coin_pile = int(d.get("coin_pile", 0))
	g.coin_pile_x = float(d.get("coin_pile_x", 0.5))
	g.idle_bank = float(d.get("idle_bank", 0.0))
	g.gold_due = float(d.get("gold_due", 0.0))
	g.digest_secs = float(d.get("digest_secs", 0.0))
	var fd: Variant = d.get("found", {})
	if fd is Dictionary:
		g.found = fd.duplicate()
	var un: Variant = d.get("unlocks", [])
	if un is Array:
		g.unlocks = un.duplicate()
	var seen: Variant = d.get("compliments_seen", [])
	if seen is Array:
		g.compliments_seen = seen.duplicate()
	return g
