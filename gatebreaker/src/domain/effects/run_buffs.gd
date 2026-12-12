extends RefCounted
## Buff modifier run yang bersifat sementara (design §7.2). Satu objek dibaca live
## oleh Combat; timer di-tick oleh RunSession.

var attack_speed_mult: float = 1.0
var _remaining: float = 0.0
var _mult: float = 1.0

func apply_overclock(mult: float, duration: float) -> void:
	_mult = mult
	_remaining = duration
	attack_speed_mult = mult

func tick(dt: float) -> void:
	if _remaining > 0.0:
		_remaining = maxf(0.0, _remaining - dt)
		if _remaining == 0.0:
			attack_speed_mult = 1.0

func attack_speed() -> float:
	return attack_speed_mult