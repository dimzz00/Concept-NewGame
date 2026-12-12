extends RefCounted
## Sesi operasi: menyatukan slot (spin) + tempur + dompet + summon + absorb,
## plus Core terpasang & Item konsumabel (design Core/Item §7).

const StageRunner = preload("res://src/domain/combat/stage_runner.gd")
const SpinUseCase = preload("res://src/application/spin_use_case.gd")
const SummonService = preload("res://src/application/summon_service.gd")
const AbsorbService = preload("res://src/application/absorb_service.gd")
const RunEffects = preload("res://src/domain/effects/run_effects.gd")
const ItemUseCase = preload("res://src/application/item_use_case.gd")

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

func _init(battlefield, slot, waves: Array, bus, units_data: Dictionary, enemies_data: Dictionary, wallet, balance, cores_data: Dictionary = {}, items_data: Dictionary = {}) -> void:
	_battlefield = battlefield
	_bus = bus
	_wallet = wallet
	_balance = balance
	_cores_data = cores_data
	_items_data = items_data
	_units = []
	_bench = []
	_effects = RunEffects.new([], _cores_data)
	_stage = StageRunner.new(battlefield, _units, waves, bus, enemies_data,
		_balance.get_number("contact_distance", 0.5), _balance.get_number("enemy_atk_speed", 1.0), _effects)
	_spin_use_case = SpinUseCase.new(slot, bus, balance, wallet.data)
	_summon_service = SummonService.new(_units, units_data, bus)
	_absorb_service = AbsorbService.new(_units, bus)
	_item_use_case = ItemUseCase.new(wallet, battlefield, _items_data)
	_bus.subscribe("LineMatched", _on_line_matched)
	_bus.subscribe("EnemyKilled", _on_enemy_killed)

func units() -> Array:
	return _units

func bench() -> Array:
	return _bench

func spin() -> Dictionary:
	return _spin_use_case.spin()

func spin_cost() -> float:
	return _spin_use_case.spin_cost()

func can_spin() -> bool:
	return _spin_use_case.can_spin()

func step(dt: float) -> void:
	_stage.step(dt)

func is_won() -> bool:
	return _stage.is_won()

func is_lost() -> bool:
	return _stage.is_lost()

func current_wave() -> int:
	return _stage.current_wave()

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

func _on_enemy_killed(_payload: Dictionary) -> void:
	_wallet.earn_credits(int(_balance.get_number("credits_per_kill_base", 3)))