extends RefCounted
## Medan tempur berbasis lane (dok. 07 §B3). Menyimpan combatant per lane dan HP base.

var lane_count: int
var base_hp: int
var base_hp_max: int
var _lanes: Array = []

func _init(p_lane_count: int = 3, p_base_hp: int = 20) -> void:
	lane_count = p_lane_count
	base_hp = p_base_hp
	base_hp_max = p_base_hp
	_lanes = []
	for _i in range(lane_count):
		_lanes.append([])

func add_combatant(lane: int, combatant) -> void:
	if lane < 0 or lane >= lane_count:
		return
	_lanes[lane].append(combatant)

func remove_combatant(combatant) -> void:
	for lane_units in _lanes:
		lane_units.erase(combatant)

func combatants_in_lane(lane: int) -> Array:
	if lane < 0 or lane >= lane_count:
		return []
	return _lanes[lane]

func damage_base(amount: int) -> void:
	base_hp = maxi(0, base_hp - amount)

func heal_base(amount: int) -> void:
	base_hp = mini(base_hp_max, base_hp + maxi(0, amount))

func is_base_destroyed() -> bool:
	return base_hp <= 0