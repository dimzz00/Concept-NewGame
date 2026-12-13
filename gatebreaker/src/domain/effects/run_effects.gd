extends RefCounted
## Modifier run dari Core yang terpasang (design §7.2/§9.5). Satu objek, dibaca
## live oleh Combat/StageRunner; direcompute saat Core berubah.

var attack_speed_mult: float = 1.0
var lifesteal_pct: float = 0.0
var wave_shield: int = 0
var absorb_bonus_pct: float = 0.0
var volatile_damage: int = 0
var cryo_slow_pct: float = 0.0
var cryo_duration: float = 0.0
var chain_pct: float = 0.0
var swarm_pct: float = 0.0
var command_link_pct: float = 0.0
var jackpot_pct: float = 0.0

func _init(equipped: Array = [], cores_data: Dictionary = {}) -> void:
	recompute(equipped, cores_data)

func recompute(equipped: Array, cores_data: Dictionary) -> void:
	attack_speed_mult = 1.0
	lifesteal_pct = 0.0
	wave_shield = 0
	absorb_bonus_pct = 0.0
	volatile_damage = 0
	cryo_slow_pct = 0.0
	cryo_duration = 0.0
	chain_pct = 0.0
	swarm_pct = 0.0
	command_link_pct = 0.0
	jackpot_pct = 0.0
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
			"volatile_damage":
				volatile_damage += int(core.get("value", 0))
			"cryo_slow_pct":
				cryo_slow_pct += float(core.get("value", 0))
				cryo_duration = maxf(cryo_duration, float(core.get("duration", 0)))
			"chain_pct":
				chain_pct += float(core.get("value", 0))
			"swarm_pct":
				swarm_pct += float(core.get("value", 0))
			"command_link_pct":
				command_link_pct += float(core.get("value", 0))
			"jackpot_pct":
				jackpot_pct += float(core.get("value", 0))
	attack_speed_mult = 1.0 + speed / 100.0