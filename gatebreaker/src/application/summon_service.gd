extends RefCounted
## Memanggil (summon) unit dari garis slot. Unit hidup di array `units` bersama
## Combat — TIDAK dimasukkan ke lane Battlefield (lane itu hanya untuk musuh).

const Unit = preload("res://src/domain/combat/unit.gd")

var _units: Array
var _units_data: Dictionary
var _bus

func _init(units: Array, units_data: Dictionary, bus) -> void:
	_units = units
	_units_data = units_data
	_bus = bus

func summon(unit_kind: String, lane: int, x: float, stats_override: Dictionary = {}, target = null):
	var stats: Dictionary = {}
	var resolved_kind := unit_kind
	if _units_data.has(unit_kind):
		stats = _units_data[unit_kind].duplicate(true)
	elif not _units_data.is_empty():
		resolved_kind = str(_units_data.keys()[0])
		stats = _units_data[resolved_kind].duplicate(true)
	for key in stats_override:
		stats[key] = stats_override[key]
	var unit = Unit.new(resolved_kind, stats, lane, x)
	var destination: Array = target if target != null else _units
	destination.append(unit)
	_bus.emit("UnitSummoned", {"unit_kind": resolved_kind, "lane": lane})
	return unit