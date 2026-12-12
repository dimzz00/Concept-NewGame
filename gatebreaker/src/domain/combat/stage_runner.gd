extends RefCounted
## Menjalankan beberapa wave berurutan. Tiap wave memakai Combat baru, tetapi
## Battlefield dan array `units` yang SAMA (unit bertahan antar wave — dok 07 §B7).
## Meng-emit StageWon / StageLost sekali saat stage selesai.

const Combat = preload("res://src/domain/combat/combat.gd")
const Wave = preload("res://src/domain/combat/wave.gd")

var _battlefield
var _units: Array
var _waves: Array
var _bus
var _enemies_data: Dictionary
var _contact_distance: float
var _enemy_atk_speed: float
var _effects
var _index: int = 0
var _combat
var _finished: bool = false
var _won: bool = false
var _stage_emitted: bool = false

func _init(battlefield, units: Array, waves: Array, bus, enemies_data: Dictionary, contact_distance: float = 0.5, enemy_atk_speed: float = 1.0, effects = null) -> void:
	_battlefield = battlefield
	_units = units
	_waves = waves
	_bus = bus
	_enemies_data = enemies_data
	_contact_distance = contact_distance
	_enemy_atk_speed = enemy_atk_speed
	_effects = effects
	if _waves.is_empty():
		_finished = true
		_won = true
		_combat = null
	else:
		_start_wave(0)

func _start_wave(index: int) -> void:
	_index = index
	if _effects != null and _effects.wave_shield > 0:
		for unit in _units:
			unit.add_shield(_effects.wave_shield)
	_combat = Combat.new(_battlefield, _units, Wave.new(_waves[index]), _bus, _enemies_data, 10.0, _contact_distance, _enemy_atk_speed, _effects)

func step(dt: float) -> void:
	if _finished or _combat == null:
		_emit_stage_end()
		return
	_combat.step(dt)
	if _combat.is_lost():
		_finished = true
		_won = false
		_emit_stage_end()
	elif _combat.is_won():
		if _index + 1 < _waves.size():
			_start_wave(_index + 1)
		else:
			_finished = true
			_won = true
			_emit_stage_end()

func current_wave() -> int:
	return _index + 1

func is_finished() -> bool:
	return _finished

func is_won() -> bool:
	return _won

func is_lost() -> bool:
	return _finished and not _won

func _emit_stage_end() -> void:
	if not _finished or _stage_emitted:
		return
	_stage_emitted = true
	_bus.emit("StageWon" if _won else "StageLost", {})
