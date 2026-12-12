extends RefCounted
## Memuat, menormalisasi, dan memvalidasi semua data konten dari res://data.

const DataLoader = preload("res://src/infrastructure/data_loader.gd")

var _units: Dictionary = {}
var _enemies: Dictionary = {}
var _cores: Dictionary = {}
var _items: Dictionary = {}
var _skills: Dictionary = {}
var _meta_upgrades: Dictionary = {}
var _stages: Dictionary = {}
var _base_path: String

func _init(base_path: String = "res://data") -> void:
	_base_path = base_path

func units() -> Dictionary:
	return _units

func enemies() -> Dictionary:
	return _enemies

func cores() -> Dictionary:
	return _cores

func items() -> Dictionary:
	return _items

func skills() -> Dictionary:
	return _skills

func meta_upgrades() -> Dictionary:
	return _meta_upgrades

## Daftar entry-array per wave untuk sebuah stage.
func stage(id: String) -> Array:
	return _stages.get(id, [])

func load_all() -> Dictionary:
	var files := {}
	for name in ["units", "enemies", "cores", "items", "skills", "meta_upgrades", "waves"]:
		var res = DataLoader.load_json(_base_path + "/" + name + ".json")
		if not res["ok"]:
			return {"ok": false, "error": res["error"]}
		files[name] = res["value"]
	_units = DataLoader.units_by_id(files["units"])
	_enemies = files["enemies"]
	_cores = DataLoader.list_by_id(files["cores"], "cores")
	_items = DataLoader.list_by_id(files["items"], "items")
	_skills = DataLoader.list_by_id(files["skills"], "skills")
	_meta_upgrades = DataLoader.list_by_id(files["meta_upgrades"], "upgrades")
	_stages = {}
	var entry_lists: Array = []
	var problems: Array = []
	for stage_id in files["waves"]:
		var stage_doc = files["waves"][stage_id]
		if typeof(stage_doc) != TYPE_DICTIONARY:
			problems.append("stage " + str(stage_id) + " is not an object")
			continue
		var waves: Array = stage_doc.get("waves", [])
		var lists: Array = []
		for wave in waves:
			var entries: Array = wave.get("entries", [])
			lists.append(entries)
			entry_lists.append(entries)
		_stages[stage_id] = lists
	problems.append_array(validate(_units, _enemies, entry_lists, _cores, _items, _skills, _meta_upgrades))
	if problems.size() > 0:
		return {"ok": false, "error": "; ".join(problems)}
	return {"ok": true, "error": ""}

## Mengembalikan daftar masalah (kosong = valid).
static func validate(units: Dictionary, enemies: Dictionary, stage_entry_lists: Array, cores: Dictionary = {}, items: Dictionary = {}, skills: Dictionary = {}, meta_upgrades: Dictionary = {}) -> Array:
	var problems: Array = []
	for id in units:
		var unit: Dictionary = units[id]
		for key in ["hp", "atk", "atk_speed", "range"]:
			if not unit.has(key):
				problems.append(str(id) + " missing field " + key)
	for id in enemies:
		var enemy: Dictionary = enemies[id]
		for key in ["hp", "atk", "armor", "speed", "is_flying"]:
			if not enemy.has(key):
				problems.append(str(id) + " missing field " + key)
	for id in cores:
		var core: Dictionary = cores[id]
		for key in ["name", "desc"]:
			if not core.has(key):
				problems.append(str(id) + " missing field " + key)
	for id in items:
		var item: Dictionary = items[id]
		for key in ["name", "desc"]:
			if not item.has(key):
				problems.append(str(id) + " missing field " + key)
	for id in skills:
		var skill: Dictionary = skills[id]
		for key in ["name", "desc", "effect"]:
			if not skill.has(key):
				problems.append(str(id) + " missing field " + key)
	for id in meta_upgrades:
		var up: Dictionary = meta_upgrades[id]
		for key in ["name", "desc", "effect"]:
			if not up.has(key):
				problems.append(str(id) + " missing field " + key)
		if int(up.get("base_cost", -1)) < 0:
			problems.append(str(id) + " invalid base_cost")
		if float(up.get("growth", 0.0)) <= 0.0:
			problems.append(str(id) + " invalid growth")
		if int(up.get("max_level", 0)) < 1:
			problems.append(str(id) + " invalid max_level")
		if int(up.get("value", 0)) <= 0:
			problems.append(str(id) + " invalid value")
		if up.has("effect") and not (str(up["effect"]) in ["base_hp_add", "energy_cap_add", "start_credits_add"]):
			problems.append(str(id) + " unknown effect: " + str(up["effect"]))
	for entries in stage_entry_lists:
		for entry in entries:
			for key in ["time", "lane", "enemy_kind"]:
				if not entry.has(key):
					problems.append("wave entry missing field " + key)
			if entry.has("enemy_kind") and not enemies.has(str(entry["enemy_kind"])):
				problems.append("unknown enemy_kind: " + str(entry["enemy_kind"]))
	return problems