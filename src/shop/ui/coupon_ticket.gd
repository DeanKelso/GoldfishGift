## One paper coupon ticket. Buy mode: name, price, ×N chip, Buy. Owned mode (My coupons): name + date bought.
## Look lives in coupon_ticket.tscn; the coupons page fills in the words.
class_name CouponTicket
extends PanelContainer

signal buy_pressed(coupon: String)

@export var far_alpha := 0.55  # far-off coupons (price > far_factor × her coins) are faded
@export var far_factor := 3.0

var coupon := ""


func _ready() -> void:
	%Buy.pressed.connect(func() -> void: buy_pressed.emit(coupon))


func show_buy(name_: String, price: int, times: int, coins: int) -> void:
	coupon = name_
	%Name.text = name_
	%Price.text = str(price)
	%Times.text = "×%d" % times
	%Times.visible = times > 0
	%Buy.visible = true
	%Buy.disabled = coins < price
	modulate.a = far_alpha if price > coins * far_factor else 1.0


func show_owned(name_: String, unix: int) -> void:
	coupon = name_
	%Name.text = name_
	%Price.text = _date(unix) if unix > 0 else "long ago"
	%Times.visible = false
	%Buy.visible = false
	modulate.a = 1.0


const MONTHS := ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]


## "Dec 6, 2026" in her local time.
static func _date(unix: int) -> String:
	var bias: int = Time.get_time_zone_from_system().get("bias", 0) * 60
	var d := Time.get_date_dict_from_unix_time(unix + bias)
	return "%s %d, %d" % [MONTHS[d.month - 1], d.day, d.year]
