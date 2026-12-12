extends RefCounted
## Modifier run dari Core yang terpasang (design §7.2/§9.5). Satu objek, dibaca
## live oleh Combat/StageRunner; direcompute saat Core berubah.

var attack_speed_mult: float = 1.0
var lifesteal_pct: float = 0.0
var wave_shield: int = 0
var absorb_bonus_pct: float = 0.0

func _init(equipped: Array = [], cores_data: Dictionary = {}) -> void:
	recompute(equipped, cores_data)

func recompute(equipped: Array, cores_data: Dictionary) -> void:
	attack_speed_mult = 1.0
	lifesteal_pct = 0.0
	wave_shield = 0
	absorb_bonus_pct = 0.0
	var speed := 0.0
	for id in equipped:
		var core: Dictionary = cores_data.get(id, {})
		match str(core.get("effect", "")):
			"attack_speed_pct":
				speed += float(core.get("value", 0))
			"lifesteal_pct":
				lifesteal_pct += float(core.get("value", 0))
			"wave_shield":
				wave_shield += int(core.get("value", 0))
			"absorb_bonus_pct":
				absorb_bonus_pct += float(core.get("value", 0))
	attack_speed_mult = 1.0 + speed / 100.0