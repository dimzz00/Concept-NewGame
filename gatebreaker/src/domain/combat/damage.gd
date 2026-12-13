extends RefCounted
## Perhitungan damage: armor mengurangi serangan, dengan lantai 1.

static func compute(attack: int, armor: int, bonus_pct: float = 0.0) -> int:
	return maxi(1, int(round(float(attack) * (1.0 + bonus_pct / 100.0))) - armor)
