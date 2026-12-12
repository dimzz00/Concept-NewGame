class_name BigNum
extends RefCounted
## Angka besar: mantissa × 10^exponent, dengan exponent selalu kelipatan 3.
## Dipakai untuk Credits/Intel agar presisi aman dan format enak dibaca (1.2K, 3.4M).

var mantissa: float = 0.0
var exponent: int = 0

static func of(value: float) -> BigNum:
	var b := BigNum.new()
	if value == 0.0 or not is_finite(value):
		return b
	var sign_value := signf(value)
	var magnitude := absf(value)
	var e := int(floor(log(magnitude) / log(10.0)))
	var group := int(floor(float(e) / 3.0)) * 3
	var m := magnitude / pow(10.0, float(group))
	# koreksi galat pembulatan float pada batas 1000
	while m >= 1000.0:
		m /= 1000.0
		group += 3
	while m < 1.0 and group > -300:
		m *= 1000.0
		group -= 3
	b.mantissa = m * sign_value
	b.exponent = group
	return b

func to_float() -> float:
	return mantissa * pow(10.0, float(exponent))

func add(other: BigNum) -> BigNum:
	return BigNum.of(to_float() + other.to_float())

func mul(other: BigNum) -> BigNum:
	return BigNum.of(to_float() * other.to_float())

func cmp(other: BigNum) -> int:
	var a := to_float()
	var b := other.to_float()
	if a < b:
		return -1
	if a > b:
		return 1
	return 0

func format() -> String:
	if mantissa == 0.0:
		return "0"
	var suffix := ""
	match exponent:
		3:
			suffix = "K"
		6:
			suffix = "M"
		9:
			suffix = "B"
		12:
			suffix = "T"
	if suffix != "":
		return "%.1f%s" % [mantissa, suffix]
	if exponent == 0:
		if is_equal_approx(mantissa, round(mantissa)):
			return "%d" % int(round(mantissa))
		return "%.1f" % mantissa
	return "%.1fe%d" % [mantissa, exponent]

func _to_string() -> String:
	return format()
