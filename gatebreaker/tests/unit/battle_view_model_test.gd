extends "res://tests/TestCase.gd"

const ContentCatalog = preload("res://src/domain/content/content_catalog.gd")
const Balance = preload("res://src/infrastructure/balance.gd")
const SessionFactory = preload("res://src/presentation/session_factory.gd")
const BattleViewModel = preload("res://src/presentation/battle_view_model.gd")

func _vm(seed: int = 7):
	var catalog = ContentCatalog.new()
	catalog.load_all()
	var ctx = SessionFactory.build(catalog, Balance.new(), "stage_1", seed)
	return BattleViewModel.new(ctx["session"], ctx["field"], ctx["wallet"], ctx["base_hp_max"], ctx["unit_cap"])

func test_hud_reads_domain() -> void:
	var h = _vm().hud()
	assert_eq(int(h["wave"]), 1, "wave dari session")
	assert_eq(int(h["credits"]), 500, "credits dari wallet")
	assert_eq(int(h["base_hp"]), int(h["base_hp_max"]), "base penuh di awal")
	assert_eq(int(h["unit_count"]), 0, "belum ada unit")

func test_lanes_has_three_entries() -> void:
	assert_eq(_vm().lanes().size(), 3, "3 lane")

func test_board_roundtrip() -> void:
	var vm = _vm()
	assert_eq(vm.board().size(), 0, "board kosong di awal")
	vm.set_board([{"id": "unit_grunt"}])
	assert_eq(vm.board().size(), 1, "board tersimpan")

func test_lane_tokens_match_domain() -> void:
	var catalog = ContentCatalog.new()
	catalog.load_all()
	var ctx = SessionFactory.build(catalog, Balance.new(), "stage_1", 1)
	var vm = BattleViewModel.new(ctx["session"], ctx["field"], ctx["wallet"], ctx["base_hp_max"], ctx["unit_cap"])
	for _i in range(30):
		if ctx["session"].units().size() > 0:
			break
		ctx["session"].spin()
	var token_units := 0
	for lane in vm.lanes():
		token_units += lane["units"].size()
	assert_eq(token_units, ctx["session"].units().size(), "token unit = units() domain")
