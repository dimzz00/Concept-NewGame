extends RefCounted
## Medan tempur berbasis lane (dok. 07 §B3). Menyimpan combatant per lane dan HP base.

var lane_count: int
var base_hp: int
var base_hp_max: int
var _lanes: Array = []
var _barricade: Dictionary = {}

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

func barricade(lane: int, seconds: float) -> void:
	if lane >= 0 and lane < lane_count and seconds > 0.0:
		_barricade[lane] = maxf(float(_barricade.get(lane, 0.0)), seconds)

func is_lane_blocked(lane: int) -> bool:
	return float(_barricade.get(lane, 0.0)) > 0.0

func tick_barricades(dt: float) -> void:
	for lane in _barricade.keys():
		_barricade[lane] = maxf(0.0, float(_barricade[lane]) - dt)

func is_base_destroyed() -> bool:
	return base_hp <= 0