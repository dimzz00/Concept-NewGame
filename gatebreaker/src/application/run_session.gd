extends RefCounted
## Sesi operasi: menyatukan slot (spin) + tempur + dompet + summon + absorb,
## plus Core terpasang & Item konsumabel (design Core/Item §7).

const StageRunner = preload("res://src/domain/combat/stage_runner.gd")
const SpinUseCase = preload("res://src/application/spin_use_case.gd")
const SummonService = preload("res://src/application/summon_service.gd")
const AbsorbService = preload("res://src/application/absorb_service.gd")
const RunEffects = preload("res://src/domain/effects/run_effects.gd")
const RunBuffs = preload("res://src/domain/effects/run_buffs.gd")
const ItemUseCase = preload("res://src/application/item_use_case.gd")
const SkillUseCase = preload("res://src/application/skill_use_case.gd")
const LineEvaluator = preload("res://src/domain/slot/line_evaluator.gd")
const RngSeeded = preload("res://src/core/rng_seeded.gd")

const MAX_BOARD: int = 6
const MAX_BENCH: int = 3

var _battlefield
var _bus
var _wallet
var _balance
var _units: Array = []
var _bench: Array = []
var _stage
var _spin_use_case
var _summon_service
var _absorb_service
var _cores_data: Dictionary
var _items_data: Dictionary
var _equipped: Array = []
var _items: Dictionary = {}
var _effects
var _item_use_case
var _attack_speed_mult: float = 1.0
var _skills_data: Dictionary
var _buffs
var _skill_use_case
var _units_fallen: int = 0
var _last_board: Array = []
var _energy_accum: float = 0.0
var _slot
var _units_data: Dictionary
var _summon_counter: int = 0

func _init(battlefield, slot, waves: Array, bus, units_data: Dictionary, enemies_data: Dictionary, wallet, balance, cores_data: Dictionary = {}, items_data: Dictionary = {}, skills_data: Dictionary = {}) -> void:
	_battlefield = battlefield
	_bus = bus
	_wallet = wallet
	_balance = balance
	_cores_data = cores_data
	_items_data = items_data
	_skills_data = skills_data
	_slot = slot
	_units_data = units_data
	_units = []
	_bench = []
	_buffs = RunBuffs.new()
	_effects = RunEffects.new([], _cores_data)
	var judgement: Array = _balance.get_array("judgement_waves", [])
	_stage = StageRunner.new(battlefield, _units, waves, bus, enemies_data,
		_balance.get_number("contact_distance", 0.5), _balance.get_number("enemy_atk_speed", 1.0), _effects, _buffs, judgement)
	_spin_use_case = SpinUseCase.new(slot, bus, balance, wallet.data)
	_summon_service = SummonService.new(_units, units_data, bus)
	_absorb_service = AbsorbService.new(_units, bus)
	_item_use_case = ItemUseCase.new(wallet, battlefield, _items_data, _slot, {"summon_random": Callable(self, "_random_summon")})
	_skill_use_case = SkillUseCase.new(wallet, battlefield, _buffs, _skills_data, Callable(self, "_free_spin"))
	_bus.subscribe("LineMatched", _on_line_matched)
	_bus.subscribe("EnemyKilled", _on_enemy_killed)
	_bus.subscribe("UnitDied", _on_unit_died)
	_bus.subscribe("JudgementCleared", _on_judgement_cleared)

func units() -> Array:
	return _units

func bench() -> Array:
	return _bench

func spin() -> Dictionary:
	var r = _spin_use_case.spin()
	if r["ok"]:
		_last_board = r["value"]["board"]
	return r

func spin_cost() -> float:
	return _spin_use_case.spin_cost()

func can_spin() -> bool:
	return _spin_use_case.can_spin()

func step(dt: float) -> void:
	_stage.step(dt)
	_buffs.tick(dt)
	_skill_use_case.tick(dt)
	_regen_energy(dt)

func use_skill(id: String) -> Dictionary:
	if is_won() or is_lost():
		return {"ok": false, "error": "run ended"}
	return _skill_use_case.use(id)

func skills_state() -> Array:
	var out: Array = []
	for id in _skills_data:
		var s: Dictionary = _skills_data[id]
		out.append({
			"id": id,
			"name": str(s.get("name", id)),
			"ready": _skill_use_case.can_use(id),
			"cooldown": _skill_use_case.cooldown(id),
			"energy_cost": int(s.get("energy_cost", 0)),
			"credit_cost": int(s.get("credit_cost", 0)),
		})
	return out

func last_board() -> Array:
	return _last_board

func rating() -> int:
	if not is_won():
		return 0
	var half_ok: bool = _battlefield.base_hp * 2 >= _battlefield.base_hp_max
	if _units_fallen == 0 and half_ok:
		return 3
	if half_ok:
		return 2
	return 1

func _free_spin() -> void:
	var r = _spin_use_case.spin_free()
	if r["ok"]:
		_last_board = r["value"]["board"]

func _on_unit_died(_payload: Dictionary) -> void:
	_units_fallen += 1

func _on_judgement_cleared(_payload: Dictionary) -> void:
	_wallet.earn_energy(int(_balance.get_number("judgement_energy_bonus", 0)))

func _regen_energy(dt: float) -> void:
	var rate: float = _balance.get_number("energy_regen_per_sec", 0.0)
	if rate <= 0.0:
		return
	_energy_accum += rate * dt
	var whole := int(_energy_accum)
	if whole <= 0:
		return
	_energy_accum -= float(whole)
	var cap: int = int(_wallet.energy_cap)
	var room: int = cap - int(_wallet.energy())
	if room > 0:
		_wallet.earn_energy(mini(whole, room))

func is_won() -> bool:
	return _stage.is_won()

func is_lost() -> bool:
	return _stage.is_lost()

func is_finished() -> bool:
	return _stage.is_finished()

func total_credits_earned() -> int:
	return _wallet.total_earned_credits()

func clearance_eligible() -> bool:
	return is_finished() and current_wave() >= int(_balance.get_number("clearance_min_wave", 10))

func current_wave() -> int:
	return _stage.current_wave()

func wave_total() -> int:
	return _stage.wave_total()

func effects():
	return _effects

func equipped_cores() -> Array:
	return _equipped.duplicate()

func items() -> Dictionary:
	return _items.duplicate()

func absorb(source, target) -> Dictionary:
	return _absorb_service.absorb(source, target, _effects.absorb_bonus_pct)

func equip_core(id: String) -> void:
	_equipped.append(id)
	_effects.recompute(_equipped, _cores_data)
	var new_mult: float = _effects.attack_speed_mult
	var ratio: float = new_mult / _attack_speed_mult if _attack_speed_mult > 0.0 else 1.0
	for u in _units:
		u.atk_speed = u.atk_speed * ratio
	for u in _bench:
		u.atk_speed = u.atk_speed * ratio
	_attack_speed_mult = new_mult
	var core: Dictionary = _cores_data.get(id, {})
	if str(core.get("effect", "")) == "jackpot_pct":
		var jmult := 1.0 + float(core.get("value", 0)) / 100.0
		_slot.add_weight("core", jmult)
		_slot.add_weight("item", jmult)
		_slot.add_weight("prism", jmult)

## Item emergency_summon: panggil unit acak (deterministik) ke papan/bench.
func _random_summon() -> void:
	if _units_data.is_empty():
		return
	var keys: Array = _units_data.keys()
	var kind := str(keys[_summon_counter % keys.size()])
	var lane := _summon_counter % 3
	_summon_counter += 1
	_place_unit(kind, lane, 1.0)

func add_item(id: String) -> void:
	_items[id] = int(_items.get(id, 0)) + 1

func use_item(id: String) -> Dictionary:
	if is_won() or is_lost():
		return {"ok": false, "error": "run ended"}
	if int(_items.get(id, 0)) <= 0:
		return {"ok": false, "error": "none left"}
	_items[id] = int(_items[id]) - 1
	return _item_use_case.use(id)

func _on_line_matched(payload: Dictionary) -> void:
	var unit_lines := 0
	var unit_line = null
	var core_line = null
	var item_line = null
	for line in payload.get("lines", []):
		match str(line.get("kind", "")):
			"unit":
				unit_lines += 1
				if unit_line == null:
					unit_line = line
			"core":
				if core_line == null:
					core_line = line
			"item":
				if item_line == null:
					item_line = line
	if core_line != null:
		var cid := _strip_prefix(str(core_line.get("symbol_id", "")), "core_")
		if cid != "":
			equip_core(cid)
	if item_line != null:
		var iid := _strip_prefix(str(item_line.get("symbol_id", "")), "item_")
		if iid != "":
			add_item(iid)
	if unit_line == null:
		return
	var kind := _kind_from_symbol(str(unit_line.get("symbol_id", "")))
	var cells: Array = unit_line.get("cells", [0])
	var lane: int = (int(cells[0]) % 3) if not cells.is_empty() else 0
	var unit = _place_unit(kind, lane, 1.0)
	if unit == null:
		return
	# Spec §3.2: 1 garis unit = summon dasar; 2 = +1 bintang; 3+ = jackpot.
	if unit_lines == 2:
		unit.absorb_unit()
	elif unit_lines >= 3:
		_wallet.earn_credits(int(_balance.get_number("jackpot_credit_bonus", 25)))
		_bus.emit("Jackpot", {"line_count": unit_lines})

func _place_unit(kind: String, lane: int, x: float):
	var unit = null
	if _units.size() < MAX_BOARD:
		unit = _summon_service.summon(kind, lane, x, {}, _units)
	elif _bench.size() < MAX_BENCH:
		unit = _summon_service.summon(kind, lane, x, {}, _bench)
	if unit != null and _attack_speed_mult != 1.0:
		unit.atk_speed = unit.atk_speed * _attack_speed_mult
	return unit

func _kind_from_symbol(symbol_id: String) -> String:
	if symbol_id.begins_with("unit_"):
		return symbol_id.substr(5)
	return symbol_id

func _strip_prefix(s: String, prefix: String) -> String:
	if s.begins_with(prefix):
		return s.substr(prefix.length())
	return s

## Reel manipulation callbacks
func _reroll(k: int) -> void:
	var indices: Array = []
	for i in range(min(k, _last_board.size())):
		if _last_board[i] != null:
			indices.append(i)
	if indices.is_empty():
		return
	for i in indices:
		_last_board[i] = _slot.random_symbol()
	_reevaluate_units(indices)

func _wild(k: int) -> void:
	var indices: Array = []
	for i in range(min(k, _last_board.size())):
		if _last_board[i] != null:
			indices.append(i)
	if indices.is_empty():
		return
	for i in indices:
		_last_board[i] = _slot.wild_symbol()
	_reevaluate_units(indices)

func _lock(k: int) -> void:
	for i in range(min(k, _last_board.size())):
		_slot.lock(i)

func _boost_weight(key: String, mult: float) -> void:
	_slot.add_weight(key, mult)

func _magnet() -> void:
	var cores_data: Dictionary = _cores_data
	var items_data: Dictionary = _items_data
	var cores_list: Array = []
	for id in _cores_data:
		if _cores_data[id].has("effect"):
			cores_list.append(id)
	var items_list: Array = []
	for id in _items_data:
		if _items_data[id].has("effect"):
			items_list.append(id)
	if cores_list.is_empty() or items_list.is_empty():
		return
	var rng = RngSeeded.new(int(Time.get_ticks_usec()))
	var core_id: String = str(_cores_data.keys()[rng.randi() % cores_list.size()])
	var item_id: String = str(_items_data.keys()[rng.randi() % items_list.size()])
	equip_core(core_id)
	add_item(item_id)

func _reevaluate_units(changed_indices: Array) -> void:
	var eval_result := LineEvaluator.evaluate(_last_board)
	for line in eval_result["lines"]:
		if line["kind"] != "unit":
			continue
		var has_changed := false
		for cell_idx in line["cells"]:
			if cell_idx in changed_indices:
				has_changed = true
				break
		if not has_changed:
			continue
		var kind := _kind_from_symbol(str(line["symbol_id"]))
		var cells: Array = line.get("cells", [0])
		var lane: int = (int(cells[0]) % 3) if not cells.is_empty() else 0
		_place_unit(kind, lane, 1.0)


func _on_item_used(_payload: Dictionary) -> void:
	var item_id := str(_payload.get("item_id", ""))
	if item_id == "":
		return
	var item: Dictionary = _items_data.get(item_id, {})
	var effect := str(item.get("effect", ""))
	match effect:
		"reroll_cells":
			_reroll(int(item.get("value", 3)))
		"lock_cells":
			_lock(int(item.get("value", 1)))
		"wild_cells":
			_wild(int(item.get("value", 1)))
		"add_weight":
			_boost_weight(str(item.get("key", "")), float(item.get("value", 0)))
		"collect_loot":
			_magnet()
		_:
			pass

func _on_enemy_killed(_payload: Dictionary) -> void:
	_wallet.earn_credits(int(_balance.get_number("credits_per_kill_base", 3)))
