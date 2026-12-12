extends "res://tests/TestCase.gd"

const RngSeeded = preload("res://src/core/rng_seeded.gd")
const Symbol = preload("res://src/domain/slot/symbol.gd")
const Slot = preload("res://src/domain/slot/slot.gd")
const Battlefield = preload("res://src/domain/combat/battlefield.gd")
const EventBus = preload("res://src/core/event_bus.gd")
const Balance = preload("res://src/infrastructure/balance.gd")
const Wallet = preload("res://src/application/wallet.gd")
const RunSession = preload("res://src/application/run_session.gd")
const DataLoader = preload("res://src/infrastructure/data_loader.gd")

func _all_unit_slot():
	return Slot.new(RngSeeded.new(1), [Symbol.new("unit_grunt", "unit", 1.0, "common")], 6)

func _void_slot():
	return Slot.new(RngSeeded.new(2), [Symbol.new("void", "void", 1.0, "common")], 6)

func _units_data() -> Dictionary:
	return {"grunt": {"hp": 100, "atk": 100, "atk_speed": 10.0, "range": 2.0, "armor": 0}}

func _enemies_data() -> Dictionary:
	return {"goblin": {"hp": 40, "atk": 5, "armor": 0, "speed": 1.0, "is_flying": false}}

func _session(stage: Array, credits: int = 100, slot = null) -> Dictionary:
	var field = Battlefield.new(3, 20)
	var bus = EventBus.new()
	var wallet = Wallet.new(credits, 0)
	var actual_slot = slot if slot != null else _all_unit_slot()
	var session = RunSession.new(field, actual_slot, stage, bus, _units_data(), _enemies_data(), wallet, Balance.new())
	return {"session": session, "wallet": wallet, "bus": bus, "field": field}

func _emit_line(bus, line_count: int, jackpot: bool = false) -> void:
	bus.emit("LineMatched", {
		"lines": [{"kind": "unit", "cells": [0, 1, 2], "symbol_id": "unit_grunt"}],
		"line_count": line_count,
		"jackpot": jackpot,
	})

func test_one_line_summons_single_unit() -> void:
	var s := _session([[]])
	_emit_line(s["bus"], 1)
	assert_eq(s["session"].units().size(), 1, "1 garis -> tepat 1 unit")

func test_two_lines_summon_one_unit_at_two_stars() -> void:
	var s := _session([[]])
	_emit_line(s["bus"], 2)
	var units: Array = s["session"].units()
	assert_eq(units.size(), 1, "2 garis -> tetap 1 unit")
	assert_eq(units[0].stars, 2, "2 garis -> unit +1 bintang")

func test_three_lines_pay_jackpot_bonus() -> void:
	var s := _session([[]], 100)
	var before: int = s["wallet"].credits()
	_emit_line(s["bus"], 3, true)
	assert_eq(s["session"].units().size(), 1, "jackpot -> tetap 1 unit")
	assert_true(s["wallet"].credits() > before, "jackpot memberi bonus kredit")

func test_unit_cap_and_bench() -> void:
	var s := _session([[]])
	for _i in range(12):
		_emit_line(s["bus"], 1)
	assert_eq(s["session"].units().size(), 6, "cap papan 6")
	assert_eq(s["session"].bench().size(), 3, "bench 3")
	assert_eq(s["session"].units().size() + s["session"].bench().size(), 9, "sisanya dibuang")

func test_spin_summons_unit_from_line() -> void:
	var s := _session([[]])
	s["session"].spin()
	assert_eq(s["session"].units().size(), 1, "satu spin -> satu unit (bukan per-garis)")

func test_spin_deducts_credits() -> void:
	var s := _session([[]], 100, _void_slot())
	s["session"].spin()
	assert_eq(s["wallet"].credits(), 90, "biaya spin dasar 10 terpotong (tanpa garis/jackpot)")

func test_spin_rejected_when_broke() -> void:
	var s := _session([[]], 0)
	var result = s["session"].spin()
	assert_false(result["ok"], "saldo 0 -> spin ditolak")
	assert_eq(s["session"].units().size(), 0, "tidak ada unit dipanggil")
	assert_eq(s["wallet"].credits(), 0, "saldo tetap 0")

func test_kill_awards_credits_once() -> void:
	var s := _session([[{"time": 0.0, "lane": 0, "enemy_kind": "goblin"}]], 100)
	s["session"].spin()
	var before: int = s["wallet"].credits()
	for _i in range(40):
		s["session"].step(0.5)
	assert_eq(s["wallet"].credits() - before, 3, "kredit per kill (dasar 3) tepat sekali")

func test_absorb_through_session() -> void:
	var s := _session([[]])
	s["session"].spin()
	s["session"].spin()
	var units: Array = s["session"].units()
	assert_eq(units.size(), 2, "dua spin -> dua unit")
	var result = s["session"].absorb(units[0], units[1])
	assert_true(result["ok"], "absorb lewat sesi berhasil")
	assert_eq(s["session"].units().size(), 1, "sumber berkurang satu")

func test_win_delegates_to_stage() -> void:
	var s := _session([[]])
	s["session"].step(0.1)
	assert_true(s["session"].is_won(), "stage kosong -> menang")

func test_current_wave_starts_at_one() -> void:
	var s := _session([[], []])
	assert_eq(s["session"].current_wave(), 1, "mulai di wave 1")

func test_balance_has_combat_params() -> void:
	var doc = DataLoader.load_json("res://data/balance.json")["value"]
	assert_true(doc.has("contact_distance"), "balance punya contact_distance")
	assert_true(doc.has("enemy_atk_speed"), "balance punya enemy_atk_speed")

func test_enemy_blocked_by_unit_leaves_base_intact() -> void:
	var units_data := {"grunt": {"hp": 100000, "atk": 1, "atk_speed": 1.0, "range": 1.0, "armor": 0}}
	var enemies_data := {"tank": {"hp": 100000, "atk": 1, "armor": 0, "speed": 1.0, "is_flying": false}}
	var field = Battlefield.new(3, 20)
	var session = RunSession.new(field, _all_unit_slot(),
		[[{"time": 0.0, "lane": 0, "enemy_kind": "tank"}]], EventBus.new(),
		units_data, enemies_data, Wallet.new(100, 0), Balance.new())
	session.spin()  # summon grunt ke lane 0
	for _i in range(30):
		session.step(1.0)
	assert_eq(field.base_hp, 20, "musuh diblokir -> base utuh")

func test_spin_cost_and_can_spin_exposed() -> void:
	var s := _session([[]], 100)
	assert_eq(int(s["session"].spin_cost()), 10, "biaya spin dasar 10")
	assert_true(s["session"].can_spin(), "cukup kredit -> bisa spin")
	var broke := _session([[]], 0)
	assert_false(broke["session"].can_spin(), "kredit 0 -> tak bisa spin")