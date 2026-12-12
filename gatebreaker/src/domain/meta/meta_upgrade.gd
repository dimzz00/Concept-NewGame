extends RefCounted
## Meta-upgrade permanen yang dibeli dengan Intel. Katalog:
## {id: {base_cost:int, growth:float, max_level:int}}.

var _catalog: Dictionary

func _init(catalog: Dictionary) -> void:
	_catalog = catalog

func level_of(profile, id: String) -> int:
	return int(profile.upgrades.get(id, 0))

func cost_for_next(level: int, id: String) -> int:
	if not _catalog.has(id):
		return -1
	var entry: Dictionary = _catalog[id]
	return int(round(float(entry.get("base_cost", 0)) * pow(float(entry.get("growth", 1.0)), float(level))))

func purchase(profile, id: String) -> Dictionary:
	if not _catalog.has(id):
		return {"ok": false, "value": null, "error": "unknown upgrade"}
	var entry: Dictionary = _catalog[id]
	var max_level := int(entry.get("max_level", 0))
	var level := level_of(profile, id)
	if level >= max_level:
		return {"ok": false, "value": null, "error": "max level"}
	var cost := cost_for_next(level, id)
	if profile.intel < cost:
		return {"ok": false, "value": null, "error": "insufficient intel"}
	profile.intel -= cost
	profile.upgrades[id] = level + 1
	return {"ok": true, "value": level + 1, "error": ""}