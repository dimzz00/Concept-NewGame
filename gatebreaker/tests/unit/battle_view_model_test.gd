extends "res://tests/TestCase.gd"

const ContentCatalog = preload("res://src/domain/content/content_catalog.gd")
const Balance = preload("res://src/infrastructure/balance.gd")
const SessionFactory = preload("res://src/presentation/session_factory.gd")
const BattleViewModel = preload("res://src/presentation/battle_view_model.gd")

func _vm(seed: int = 7):
	var catalog = ContentCatalog.new()
	catalog.load_all()
	var ctx = SessionFactory.build(catalog, Balance.new(), "stage_1", seed)
	return BattleViewModel.new(ctx["session"], ctx["field"], ctx["wallet"], ctx["base_hp_max"], ctx["unit_cap"], catalog.units(), catalog.enemies())

func test_hud_reads_domain() -> void:
	var h = _vm().hud()
	assert_eq(int(h["wave"]), 1, "wave dari session")
	assert_eq(int(h["wave_total"]), 15, "total wave dari session")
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
	var vm = BattleViewModel.new(ctx["session"], ctx["field"], ctx["wallet"], ctx["base_hp_max"], ctx["unit_cap"], catalog.units(), catalog.enemies())
	for _i in range(30):
		if ctx["session"].units().size() > 0:
			break
		ctx["session"].spin()
	var token_units := 0
	for lane in vm.lanes():
		token_units += lane["units"].size()
		for u in lane["units"]:
			assert_true(int(u["hp_max"]) > 0, "unit token punya hp_max")
			assert_true(str(u["faction"]) != "", "unit token punya faction")
	assert_eq(token_units, ctx["session"].units().size(), "token unit = units() domain")

func test_lane_enemy_tokens_match_domain() -> void:
	var catalog = ContentCatalog.new()
	catalog.load_all()
	var ctx = SessionFactory.build(catalog, Balance.new(), "stage_1", 3)
	for _i in range(60):
		ctx["session"].step(1.0 / 30.0)
	var vm = BattleViewModel.new(ctx["session"], ctx["field"], ctx["wallet"], ctx["base_hp_max"], ctx["unit_cap"], catalog.units(), catalog.enemies())
	var token_enemies := 0
	for lane in vm.lanes():
		token_enemies += lane["enemies"].size()
	var domain_enemies := 0
	for i in range(ctx["field"].lane_count):
		domain_enemies += ctx["field"].combatants_in_lane(i).size()
	assert_true(domain_enemies > 0, "ada musuh setelah beberapa tick")
	assert_eq(token_enemies, domain_enemies, "token musuh = combatants_in_lane domain")

func test_fixed_step_deterministic() -> void:
	var catalog = ContentCatalog.new()
	catalog.load_all()
	var a = SessionFactory.build(catalog, Balance.new(), "stage_1", 99)
	var b = SessionFactory.build(catalog, Balance.new(), "stage_1", 99)
	for _i in range(300):
		a["session"].step(1.0 / 30.0)
		b["session"].step(1.0 / 30.0)
	assert_eq(a["session"].current_wave(), b["session"].current_wave(), "wave sama")
	assert_eq(a["session"].units().size(), b["session"].units().size(), "unit sama")
	assert_eq(a["wallet"].credits(), b["wallet"].credits(), "credits sama")

func test_loadout_reflects_session() -> void:
	var catalog = ContentCatalog.new()
	catalog.load_all()
	var ctx = SessionFactory.build(catalog, Balance.new(), "stage_1", 5)
	var vm = BattleViewModel.new(ctx["session"], ctx["field"], ctx["wallet"], ctx["base_hp_max"], ctx["unit_cap"], catalog.units(), catalog.enemies(), catalog.cores(), catalog.items())
	assert_eq(vm.loadout()["cores"].size(), 0, "tanpa core di awal")
	assert_eq(vm.loadout()["items"].size(), 0, "tanpa item di awal")

func test_unit_hp_max_reflects_absorb() -> void:
	var catalog = ContentCatalog.new()
	catalog.load_all()
	var ctx = SessionFactory.build(catalog, Balance.new(), "stage_1", 2)
	var bus = ctx["bus"]
	bus.emit("LineMatched", {"lines": [{"kind": "unit", "cells": [0, 1, 2], "symbol_id": "unit_grunt"}], "line_count": 1})
	bus.emit("LineMatched", {"lines": [{"kind": "unit", "cells": [0, 1, 2], "symbol_id": "unit_grunt"}], "line_count": 1})
	var session = ctx["session"]
	var units = session.units()
	var target = units[0]
	var before: int = target.hp_max
	session.absorb(units[1], target)
	assert_true(target.hp_max > before, "hp_max naik setelah absorb")
	var vm = BattleViewModel.new(session, ctx["field"], ctx["wallet"], ctx["base_hp_max"], ctx["unit_cap"], catalog.units(), catalog.enemies(), catalog.cores(), catalog.items())
	var found_max := 0
	for lane in vm.lanes():
		for u in lane["units"]:
			found_max = maxi(found_max, int(u["hp_max"]))
	assert_eq(found_max, target.hp_max, "view-model memakai unit.hp_max (bukan data)")
