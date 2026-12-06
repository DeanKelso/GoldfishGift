## Shop page in the games book: the Food and Tank cards (upgrade_card.tscn), stacked.
## Tiers buy straight away on tap (Dean 2026-12-06). Main does the confetti/spin/coins.
class_name ShopPage
extends PanelContainer

## A buy went through: {track, price, from} (from = global point the coins fly to).
signal purchased(info: Dictionary)

var _state: GameState


func _ready() -> void:
	for card: UpgradeCard in [%FoodCard, %TankCard]:
		card.buy_pressed.connect(_buy)


func setup(state: GameState) -> void:
	_state = state
	refresh()


func refresh() -> void:
	if _state == null:
		return
	%FoodCard.show_track(EconomyData.tiers("food.json"), _state.food_tier, _state.coins)
	%TankCard.show_track(EconomyData.tiers("tanks.json"), _state.tank_tier, _state.coins)


func _buy(track: String) -> void:
	var tiers := EconomyData.tiers("food.json" if track == "food" else "tanks.json")
	var before := _state.coins
	var r := Shop.buy_food(_state, tiers) if track == "food" else Shop.buy_tank(_state, tiers)
	if r.ok:
		var card: UpgradeCard = %FoodCard if track == "food" else %TankCard
		purchased.emit({track = track, price = before - _state.coins, from = card.buy_center()})
	refresh()
