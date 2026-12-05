## How values are written in the panel: sensible decimals, units.
class_name TpFormat
extends RefCounted


## [param input] as text for [param setting], e.g. "4.5", "12", "yes".
static func value(setting: TpSetting, input: Variant) -> String:
	match setting.type:
		"whole":
			return str(int(input)) if input is float or input is int else str(input)
		"number":
			if not (input is float or input is int):
				return str(input)
			var step: float = TpSliderMath.step(setting, true, false)
			var decimals: int = clampi(ceili(-log(maxf(step, 1e-6)) / log(10.0)), 0, 5)
			var text: String = String.num(snappedf(float(input), pow(10.0, -decimals)), decimals)
			if text.contains("."):
				text = text.rstrip("0").trim_suffix(".")
			return text
		"yes_no":
			return "yes" if input else "no"
	return str(input)


## The value with its unit, e.g. "4.5 m/s".
static func with_unit(setting: TpSetting) -> String:
	var text: String = value(setting, setting.value)
	return text + (" " + setting.unit if not setting.unit.is_empty() else "")
