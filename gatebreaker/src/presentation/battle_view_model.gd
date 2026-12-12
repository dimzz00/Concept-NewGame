extends RefCounted
## View-model murni (tanpa node): memetakan state domain ke data yang siap digambar
## view. Semua kebenaran tetap di domain; kelas ini hanya membaca & merapikan.

var _session
var _field
var _wallet
var _base_hp_max: int
var _unit_cap: int
var _units_data: Dictionary
var _enemies_data: Dictionary
var _cores_data: Dictionary
var _items_data: Dictionary
var _board: Array = []

func _init(session, field, wallet, base_hp_max: int, unit_cap: int, units_data: Dictionary = {}, enemies_data: Dictionary = {}, cores_data: Dictionary = {}, items_data: Dictionary = {}) -> void:
	_session = session
	_field = field
	_wallet = wallet
	_base_hp_max = base_hp_max
	_unit_cap = unit_cap
	_units_data = units_data
	_enemies_data = enemies_data
	_cores_data = cores_data
	_items_data = items_data

func hud() -> Dictionary:
	return {
		"wave": _session.current_wave(),
		"credits": _wallet.credits(),
		"energy": _wallet.energy(),
		"base_hp": _field.base_hp,
		"base_hp_max": _base_hp_max,
		"unit_count": _session.units().size(),
		"unit_cap": _unit_cap,
	}

func lanes() -> Array:
	var out: Array = []
	for lane in range(_field.lane_count):
		var enemies: Array = []
		for e in _field.combatants_in_lane(lane):
			if e.is_dead():
				continue
			var e_max := int(_enemies_data.get(e.kind, {}).get("hp", e.hp))
			enemies.append({"kind": e.kind, "x": e.x, "hp": e.hp, "hp_max": e_max, "flying": e.is_flying, "faction": "isekai"})
		var units: Array = []
		for u in _session.units():
			if u.lane == lane and not u.is_dead():
				var u_stats: Dictionary = _units_data.get(u.kind, {})
				var u_max := int(u_stats.get("hp", u.hp))
				units.append({"kind": u.kind, "x": u.x, "hp": u.hp, "hp_max": u_max, "faction": str(u_stats.get("faction", ""))})
		out.append({"index": lane, "enemies": enemies, "units": units})
	return out

func set_board(board: Array) -> void:
	_board = board

func board() -> Array:
	return _board

func loadout() -> Dictionary:
	var cores: Array = []
	for id in _session.equipped_cores():
		cores.append({"id": id, "name": str(_cores_data.get(id, {}).get("name", id))})
	var items: Array = []
	var inv: Dictionary = _session.items()
	for id in inv:
		var count := int(inv[id])
		if count > 0:
			items.append({"id": id, "name": str(_items_data.get(id, {}).get("name", id)), "count": count})
	return {"cores": cores, "items": items}