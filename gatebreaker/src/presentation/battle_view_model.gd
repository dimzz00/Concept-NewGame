extends RefCounted
## View-model murni (tanpa node): memetakan state domain ke data yang siap digambar
## view. Semua kebenaran tetap di domain; kelas ini hanya membaca & merapikan.

var _session
var _field
var _wallet
var _base_hp_max: int
var _unit_cap: int
var _board: Array = []

func _init(session, field, wallet, base_hp_max: int, unit_cap: int) -> void:
	_session = session
	_field = field
	_wallet = wallet
	_base_hp_max = base_hp_max
	_unit_cap = unit_cap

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
			enemies.append({"kind": e.kind, "x": e.x, "hp": e.hp, "flying": e.is_flying})
		var units: Array = []
		for u in _session.units():
			if u.lane == lane and not u.is_dead():
				units.append({"kind": u.kind, "x": u.x, "hp": u.hp})
		out.append({"index": lane, "enemies": enemies, "units": units})
	return out

func set_board(board: Array) -> void:
	_board = board

func board() -> Array:
	return _board
