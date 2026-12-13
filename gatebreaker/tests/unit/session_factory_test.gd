extends "res://tests/TestCase.gd"

const ContentCatalog = preload("res://src/domain/content/content_catalog.gd")
const Balance = preload("res://src/infrastructure/balance.gd")
const SessionFactory = preload("res://src/presentation/session_factory.gd")
const DataLoader = preload("res://src/infrastructure/data_loader.gd")

func _ctx(stage: String, seed: int = 7):
	var catalog = ContentCatalog.new()
	catalog.load_all()
	return SessionFactory.build(catalog, Balance.new(), stage, seed)

func test_build_stage_one() -> void:
	var ctx = _ctx("stage_1")
	assert_true(ctx["session"] != null, "sesi dibuat")
	assert_eq(ctx["wallet"].credits(), 500, "kredit awal run")
	assert_eq(ctx["field"].lane_count, 3, "3 lane")
	assert_eq(ctx["session"].current_wave(), 1, "mulai wave 1")
	assert_true(ctx["session"].can_spin(), "bisa spin di awal")

func test_same_seed_same_board() -> void:
	var a = _ctx("stage_1", 42)
	var b = _ctx("stage_1", 42)
	var ba = a["session"].spin()["value"]["board"]
	var bb = b["session"].spin()["value"]["board"]
	for i in range(9):
		assert_eq(ba[i].id, bb[i].id, "seed sama -> board sama di sel %d" % i)

func test_unknown_stage_no_crash() -> void:
	var ctx = _ctx("nope")
	assert_true(ctx["session"] != null, "stage tak dikenal tetap membangun")

func test_run_weights_present() -> void:
	var doc = DataLoader.load_json("res://data/balance.json")["value"]
	assert_true(doc.has("run_weight_common"), "ada run_weight_common (terpisah dari sim_*)")
	assert_true(doc.has("run_weight_void"), "ada run_weight_void")

func test_pool_includes_effect_cores_and_items() -> void:
	var catalog = ContentCatalog.new()
	catalog.load_all()
	var pool = SessionFactory.build_symbols(catalog, Balance.new())
	var ids := []
	for s in pool:
		ids.append(s.id)
	assert_true(ids.has("core_overclock"), "core ber-effect masuk pool")
	assert_true(ids.has("item_credit_chip"), "item ber-effect masuk pool")
	assert_false(ids.has("item_reroll_token"), "item tanpa effect tidak masuk pool")

func test_pool_includes_remaining_effects() -> void:
	var catalog = ContentCatalog.new()
	catalog.load_all()
	var pool = SessionFactory.build_symbols(catalog, Balance.new())
	var ids := []
	for s in pool:
		ids.append(s.id)
	for want in ["core_volatile", "core_cryo", "core_chain", "core_swarm", "core_command_link", "core_jackpot", "item_emergency_summon", "item_flare", "item_prism_shard"]:
		assert_true(ids.has(want), want + " masuk pool")

func test_build_wires_energy_and_skills() -> void:
	var ctx = _ctx("stage_1")
	assert_eq(ctx["wallet"].energy(), 5, "energy awal dari balance")
	assert_true(ctx["session"].skills_state().size() >= 4, "4 skill tersedia")
