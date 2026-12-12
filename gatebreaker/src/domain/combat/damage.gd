extends RefCounted
## Perhitungan damage: armor mengurangi serangan, dengan lantai 1.

static func compute(attack: int, armor: int) -> int:
	return maxi(1, attack - armor)
