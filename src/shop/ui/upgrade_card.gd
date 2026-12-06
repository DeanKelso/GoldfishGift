## One shop track (Food or Tank): name + progress pips, now → next, one big Buy.
## Layout and words live in upgrade_card.tscn (rename the Title in the Inspector);
## tier names, effects and price come from the data each time show_track() runs.
class_name UpgradeCard
extends PanelContainer

signal buy_pressed(track: String)

@export_enum("food", "tank") var track := "food"
@export var pip_on := Color("#4f8a32")
@export var pip_off := Color("#d8ccb0")
@export var buy_format := "Buy · %d"
@export var maxed_text := "All done ✓"


func _ready() -> void:
	%Buy.pressed.connect(func() -> void: buy_pressed.emit(track))


## Fills the card from the tier list (EconomyData.tiers) at tier `at`, greying Buy if she can't afford it.
func show_track(tiers: Array[Dictionary], at: int, coins: int) -> void:
	_pips(tiers.size(), at)
	%NowName.text = ShopText.tier_name(tiers[at])
	%NowFx.text = ShopText.effects(track, tiers[at])
	var next := Shop.next_tier(tiers, at)
	%Arrow.visible = not next.is_empty()
	%Next.visible = not next.is_empty()
	if next.is_empty():
		%Buy.text = maxed_text
		%Buy.disabled = true
		return
	%NextName.text = ShopText.tier_name(next)
	%NextFx.text = ShopText.effects(track, next)
	%Buy.text = buy_format % int(next.price)
	%Buy.disabled = coins < int(next.price)


## Where the Buy button sits (coins fly here when she buys).
func buy_center() -> Vector2:
	return %Buy.global_position + %Buy.size / 2.0


func _pips(count: int, at: int) -> void:
	var box: HBoxContainer = %Pips
	while box.get_child_count() < count:
		var p := ColorRect.new()
		p.custom_minimum_size = Vector2(12, 5)
		p.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		p.mouse_filter = Control.MOUSE_FILTER_IGNORE
		box.add_child(p)
	for i in box.get_child_count():
		var p: ColorRect = box.get_child(i)
		p.visible = i < count
		p.color = pip_on if i <= at else pip_off
