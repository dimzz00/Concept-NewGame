extends "res://tests/TestCase.gd"

const ContentCatalog = preload("res://src/domain/content/content_catalog.gd")
const Balance = preload("res://src/infrastructure/balance.gd")
const SessionFactory = preload("res://src/presentation/session_factory.gd")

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
