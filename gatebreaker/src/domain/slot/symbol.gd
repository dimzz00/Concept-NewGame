extends RefCounted
## Satu simbol pada reel slot.
## kind: "unit" | "item" | "core" | "wild" | "void"

var id: String
var kind: String
var weight: float
var rarity: String

func _init(p_id: String = "", p_kind: String = "void", p_weight: float = 1.0, p_rarity: String = "common") -> void:
	id = p_id
	kind = p_kind
	weight = p_weight
	rarity = p_rarity
