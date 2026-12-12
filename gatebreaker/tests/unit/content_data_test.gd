extends "res://tests/TestCase.gd"

const DataLoader = preload("res://src/infrastructure/data_loader.gd")
const ContentCatalog = preload("res://src/domain/content/content_catalog.gd")

func _units() -> Dictionary:
	return DataLoader.units_by_id(DataLoader.load_json("res://data/units.json")["value"])

func test_units_have_twelve() -> void:
	var units = _units()
	assert_eq(units.size(), 12, "12 unit")
	for id in units:
		var unit = units[id]
		assert_true(unit.has("hp") and unit.has("atk") and unit.has("atk_speed") and unit.has("range"), str(id) + " punya field wajib")

func test_units_air_flag() -> void:
	var units = _units()
	assert_true(bool(units["wisp"].get("can_hit_air", false)), "wisp anti-air")
	assert_true(bool(units["kestrel"].get("can_hit_air", false)), "kestrel anti-air")
	assert_true(bool(units["arkana"].get("can_hit_air", false)), "arkana anti-air")
	assert_false(bool(units["grunt"].get("can_hit_air", false)), "grunt bukan anti-air")

func test_enemies_have_boss() -> void:
	var enemies = DataLoader.load_json("res://data/enemies.json")["value"]
	assert_true(enemies.has("gorum"), "boss gorum ada")
	assert_true(enemies.size() >= 9, "8 musuh + boss")

func test_waves_stage_one_fifteen() -> void:
	var waves = DataLoader.load_json("res://data/waves.json")["value"]["stage_1"]["waves"]
	assert_eq(waves.size(), 15, "15 wave")
	var has_boss := false
	for entry in waves[14]["entries"]:
		if str(entry["enemy_kind"]) == "gorum":
			has_boss = true
	assert_true(has_boss, "boss di wave 15")

func test_cores_and_items_counts() -> void:
	var cores = DataLoader.load_json("res://data/cores.json")["value"]["cores"]
	var items = DataLoader.load_json("res://data/items.json")["value"]["items"]
	assert_eq(cores.size(), 10, "10 core")
	assert_eq(items.size(), 12, "12 item")

func test_enemy_stats_pinned() -> void:
	var enemies = DataLoader.load_json("res://data/enemies.json")["value"]
	assert_eq(int(enemies["gorum"]["hp"]), 900, "gorum hp")
	assert_eq(int(enemies["dark_knight"]["armor"]), 8, "dark_knight armor")
	assert_eq(int(enemies["ogre"]["hp"]), 220, "ogre hp")
	assert_true(bool(enemies["wyvern"]["is_flying"]), "wyvern terbang")

## Review Focus #4: titik kontak harus di dalam jangkauan minimum unit, agar
## musuh yang berhenti tetap bisa ditembak balik oleh blocker-nya.
func test_contact_distance_within_min_unit_range() -> void:
	var units = DataLoader.load_json("res://data/units.json")["value"]["units"]
	var bal = DataLoader.load_json("res://data/balance.json")["value"]
	var contact := float(bal.get("contact_distance", 0.5))
	var min_range := INF
	for unit in units:
		min_range = minf(min_range, float(unit.get("range", 1.0)))
	assert_true(contact < min_range, "contact_distance < range minimum unit")

func test_three_stages_fifteen_waves() -> void:
	var waves = DataLoader.load_json("res://data/waves.json")["value"]
	for stage in ["stage_1", "stage_2", "stage_3"]:
		assert_true(waves.has(stage), stage + " ada")
		assert_eq(waves[stage]["waves"].size(), 15, stage + " 15 wave")
		var last = waves[stage]["waves"][14]["entries"]
		var has_boss := false
		for e in last:
			if str(e["enemy_kind"]) == "gorum":
				has_boss = true
		assert_true(has_boss, stage + " boss di wave 15")

func test_run_sim_base_hp_aligned() -> void:
	var bal = DataLoader.load_json("res://data/balance.json")["value"]
	assert_eq(int(bal.get("run_base_hp", -1)), int(bal.get("sim_base_hp", -2)), "run_base_hp == sim_base_hp (no drift)")

func test_meta_upgrades_present() -> void:
	var cat = ContentCatalog.new()
	cat.load_all()
	assert_true(cat.meta_upgrades().has("fortify"), "fortify ada")
	assert_true(cat.meta_upgrades().has("logistics"), "logistics ada")