extends RefCounted
## Sesi operasi: menyatukan slot (spin) + tempur + dompet + summon + absorb.
## Unit hidup di `_units` (dipakai Combat); lane Battlefield hanya untuk musuh.

const StageRunner = preload("res://src/domain/combat/stage_runner.gd")
const SpinUseCase = preload("res://src/application/spin_use_case.gd")
const SummonService = preload("res://src/application/summon_service.gd")
const AbsorbService = preload("res://src/application/absorb_service.gd")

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

func _init(battlefield, slot, waves: Array, bus, units_data: Dictionary, enemies_data: Dictionary, wallet, balance) -> void:
	_battlefield = battlefield
	_bus = bus
	_wallet = wallet
	_balance = balance
	_units = []
	_bench = []
	_stage = StageRunner.new(battlefield, _units, waves, bus, enemies_data,
		_balance.get_number("contact_distance", 0.5), _balance.get_number("enemy_atk_speed", 1.0))
	_spin_use_case = SpinUseCase.new(slot, bus, balance, wallet.data)
	_summon_service = SummonService.new(_units, units_data, bus)
	_absorb_service = AbsorbService.new(_units, bus)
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

func absorb(source, target) -> Dictionary:
	return _absorb_service.absorb(source, target)

func is_won() -> bool:
	return _stage.is_won()

func is_lost() -> bool:
	return _stage.is_lost()

func current_wave() -> int:
	return _stage.current_wave()

func _on_line_matched(payload: Dictionary) -> void:
	var line_count := int(payload.get("line_count", 0))
	if line_count <= 0:
		return
	var unit_line = null
	for line in payload.get("lines", []):
		if str(line.get("kind", "")) == "unit":
			unit_line = line
			break
	if unit_line == null:
		return
	var kind := _kind_from_symbol(str(unit_line.get("symbol_id", "")))
	var cells: Array = unit_line.get("cells", [0])
	var lane: int = (int(cells[0]) % 3) if not cells.is_empty() else 0
	var unit = _place_unit(kind, lane, 1.0)
	if unit == null:
		return
	# Spec §3.2: 1 garis = summon dasar; 2 garis = summon +1 bintang; 3+ = jackpot.
	if line_count == 2:
		unit.absorb_unit()
	elif line_count >= 3:
		_wallet.earn_credits(int(_balance.get_number("jackpot_credit_bonus", 25)))
		_bus.emit("Jackpot", {"line_count": line_count})

func _place_unit(kind: String, lane: int, x: float):
	if _units.size() < MAX_BOARD:
		return _summon_service.summon(kind, lane, x, {}, _units)
	if _bench.size() < MAX_BENCH:
		return _summon_service.summon(kind, lane, x, {}, _bench)
	return null

func _kind_from_symbol(symbol_id: String) -> String:
	if symbol_id.begins_with("unit_"):
		return symbol_id.substr(5)
	return symbol_id

func _on_enemy_killed(_payload: Dictionary) -> void:
	_wallet.earn_credits(int(_balance.get_number("credits_per_kill_base", 3)))