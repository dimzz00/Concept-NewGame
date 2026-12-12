extends RefCounted
## Absorb: leburkan unit sumber ke unit target (naik bintang/stat). Sumber dihapus
## dari array units; event UnitAbsorbed dipancarkan.

var _units: Array
var _bus

func _init(units: Array, bus) -> void:
	_units = units
	_bus = bus

func absorb(source, target, bonus_pct: float = 0.0) -> Dictionary:
	if source == target:
		return {"ok": false, "value": null, "error": "source == target"}
	if not _units.has(source):
		return {"ok": false, "value": null, "error": "source not in units"}
	if not _units.has(target):
		return {"ok": false, "value": null, "error": "target not in units"}
	if not target.absorb_unit(bonus_pct):
		return {"ok": false, "value": null, "error": "target at max stars"}
	_units.erase(source)
	_bus.emit("UnitAbsorbed", {"source_kind": source.kind, "target_kind": target.kind, "stars": target.stars})
	return {"ok": true, "value": target, "error": ""}