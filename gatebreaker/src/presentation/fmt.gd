extends RefCounted
## Format angka untuk HUD (dok 05 §3): memakai BigNum agar "1.2K / 3.4M".

const BigNum = preload("res://src/core/big_num.gd")

static func short(value: float) -> String:
	return BigNum.of(value).format()
