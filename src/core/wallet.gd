## Earning and spending coins. Coins never go negative; a spend you can't afford does nothing.
class_name Wallet
extends RefCounted


## Adds coins (zero/negative amounts are ignored). Returns the new total.
static func earn(g: GameState, amount: int) -> int:
	if amount > 0:
		g.coins += amount
	return g.coins


static func can_afford(g: GameState, amount: int) -> bool:
	return amount >= 0 and g.coins >= amount


## Takes coins if there are enough. Returns true if it went through.
static func spend(g: GameState, amount: int) -> bool:
	if not can_afford(g, amount):
		return false
	g.coins -= amount
	return true
