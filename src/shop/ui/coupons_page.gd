## Coupons page in the games book: Buy / My coupons toggle over a 2-column grid of tickets.
## Coupons come from design/economy/coupons.json (price rises per repeat); buying asks first.
## My coupons = every coupon ever bought, newest first, with the day it was bought.
class_name CouponsPage
extends PanelContainer

## A coupon was bought: {coupon, price, from} (from = global point the coins fly to).
signal purchased(info: Dictionary)

@export var ticket_scene: PackedScene = preload("res://src/shop/ui/coupon_ticket.tscn")
@export var mine_format := "My coupons (%d)"

var _state: GameState
var _pending := ""  # coupon waiting on the confirm card
var _pending_from := Vector2.ZERO


func _ready() -> void:
	%BuyTab.pressed.connect(refresh)
	%MineTab.pressed.connect(refresh)
	%Confirm.answered.connect(_on_answer)


func setup(state: GameState) -> void:
	_state = state
	refresh()


func show_mine(mine: bool) -> void:
	%MineTab.button_pressed = mine
	%BuyTab.button_pressed = not mine
	refresh()


func refresh() -> void:
	if _state == null:
		return
	%MineTab.text = mine_format % _state.coupons_bought.size()
	var mine: bool = %MineTab.button_pressed
	var rows: Array = []
	if mine:
		for i in range(_state.coupons_bought.size() - 1, -1, -1):
			rows.append(_state.coupons_bought[i])
	else:
		var cfg := EconomyData.read("coupons.json")
		for c: String in cfg.get("coupons", {}):
			rows.append({name = c, price = Shop.next_coupon_price(_state, c, cfg), times = Shop.times_bought(_state, c)})
	var grid: GridContainer = %Grid
	while grid.get_child_count() < rows.size():
		var t: CouponTicket = ticket_scene.instantiate()
		t.buy_pressed.connect(_ask.bind(t))
		grid.add_child(t)
	for i in grid.get_child_count():
		var t: CouponTicket = grid.get_child(i)
		t.visible = i < rows.size()
		if not t.visible:
			continue
		if mine:
			t.show_owned(str(rows[i].name), int(rows[i].get("unix", 0)))
		else:
			t.show_buy(rows[i].name, rows[i].price, rows[i].times, _state.coins)
	%Empty.visible = mine and rows.is_empty()


## Esc: close the confirm card if it's up. Returns true if it used the key.
func cancel() -> bool:
	return %Confirm.cancel()


func _ask(coupon: String, ticket: CouponTicket) -> void:
	_pending = coupon
	_pending_from = ticket.global_position + ticket.size / 2.0
	%Confirm.ask(coupon, Shop.next_coupon_price(_state, coupon, EconomyData.read("coupons.json")))


func _on_answer(yes: bool) -> void:
	if yes and _pending != "":
		var r := Shop.buy_coupon(_state, _pending, EconomyData.read("coupons.json"), int(Time.get_unix_time_from_system()))
		if r.ok:
			purchased.emit({coupon = _pending, price = r.price, from = _pending_from})
	_pending = ""
	refresh()
