extends RefCounted
## Simulator balancing headless: memakai RunBuilder bersama (pool rilis: unit+core+item)
## dan kebijakan deterministik yang memakai skill & item, per stage.

const RunBuilder = preload("res://src/application/run_builder.gd")

var _catalog
var _balance

func _init(catalog, balance) -> void:
	_catalog = catalog
	_balance = balance

func simulate(seed: int, max_steps: int = 2000, base_hp_override: int = 0, stage_id: String = "stage_1") -> Dictionary:
	var base_hp: int = base_hp_override if base_hp_override > 0 else int(_balance.get_number("sim_base_hp", 100))
	var credits := int(_balance.get_number("sim_start_credits", 500))
	var lanes := int(_balance.get_number("sim_lanes", 3))
	var dt: float = _balance.get_number("sim_dt", 0.25)
	var ctx = RunBuilder.build(_catalog, _balance, stage_id, seed, base_hp, credits, lanes)
	var session = ctx["session"]
	var wallet = ctx["wallet"]
	var field = ctx["field"]
	var cap: int = int(ctx["unit_cap"])
	var steps := 0
	while not session.is_won() and not session.is_lost() and steps < max_steps:
		if session.units().size() < cap and session.can_spin():
			session.spin()
		_use_items(session, field)
		_use_skills(session, field, cap)
		_try_absorb(session)
		session.step(dt)
		steps += 1
	return {"won": session.is_won(), "wave": session.current_wave(), "credits": wallet.credits()}

func run_batch(count: int, base_seed: int, stage_id: String = "stage_1") -> Dictionary:
	if count <= 0:
		return {"runs": 0, "wins": 0, "win_rate": 0.0, "avg_wave": 0.0}
	var wins := 0
	var total_wave := 0
	for i in range(count):
		var result = simulate(base_seed + i, 2000, 0, stage_id)
		if result["won"]:
			wins += 1
		total_wave += int(result["wave"])
	return {
		"runs": count,
		"wins": wins,
		"win_rate": float(wins) / float(count),
		"avg_wave": float(total_wave) / float(count),
	}

func _use_items(session, field) -> void:
	var inv: Dictionary = session.items()
	var enemies := _enemy_count(field)
	for id in inv.keys():
		if int(inv[id]) <= 0:
			continue
		if id == "airstrike" and enemies <= 0:
			continue
		if id == "medkit" and field.base_hp >= field.base_hp_max:
			continue
		session.use_item(id)

func _use_skills(session, field, cap: int) -> void:
	var enemies := _enemy_count(field)
	_maybe(session, "airstrike", enemies >= 2)
	_maybe(session, "overclock", enemies > 0)
	_maybe(session, "barricade", enemies >= 3)
	_maybe(session, "emergency_summon", session.units().size() < cap)

func _maybe(session, id: String, cond: bool) -> void:
	if cond:
		session.use_skill(id)

func _enemy_count(field) -> int:
	var n := 0
	for lane in range(field.lane_count):
		n += field.combatants_in_lane(lane).size()
	return n

func _try_absorb(session) -> void:
	var units: Array = session.units()
	for i in range(units.size()):
		for j in range(units.size()):
			if i == j:
				continue
			if units[i].kind == units[j].kind:
				if session.absorb(units[i], units[j])["ok"]:
					return
