extends "res://tests/TestCase.gd"

const Battlefield = preload("res://src/domain/combat/battlefield.gd")
const Unit = preload("res://src/domain/combat/unit.gd")
const EventBus = preload("res://src/core/event_bus.gd")
const StageRunner = preload("res://src/domain/combat/stage_runner.gd")

const ENEMIES := {
	"goblin": {"hp": 10, "atk": 5, "armor": 0, "speed": 1.0, "is_flying": false},
	"brute": {"hp": 10, "atk": 999, "armor": 0, "speed": 5.0, "is_flying": false},
}

func _strong_unit():
	return Unit.new("grunt", {"hp": 1000, "atk": 999, "atk_speed": 10.0, "range": 10.0, "armor": 0}, 0, 1.0)

func test_empty_stage_wins_immediately() -> void:
	var field = Battlefield.new(3, 20)
	var stage = StageRunner.new(field, [], [], EventBus.new(), ENEMIES)
	stage.step(0.1)
	assert_true(stage.is_finished(), "stage kosong selesai")
	assert_true(stage.is_won(), "stage kosong menang")

func test_advances_to_next_wave() -> void:
	var field = Battlefield.new(3, 20)
	var waves = [
		[{"time": 0.0, "lane": 0, "enemy_kind": "goblin"}],
		[{"time": 0.0, "lane": 1, "enemy_kind": "goblin"}],
	]
	var stage = StageRunner.new(field, [_strong_unit()], waves, EventBus.new(), ENEMIES)
	for _i in range(30):
		stage.step(1.0)
	assert_true(stage.is_won(), "selesai menang")
	assert_eq(stage.current_wave(), 2, "menyelesaikan wave terakhir")

func test_units_persist_across_waves() -> void:
	var field = Battlefield.new(3, 20)
	var unit = _strong_unit()
	var units: Array = [unit]
	var waves = [
		[{"time": 0.0, "lane": 0, "enemy_kind": "goblin"}],
		[{"time": 0.0, "lane": 1, "enemy_kind": "goblin"}],
	]
	var stage = StageRunner.new(field, units, waves, EventBus.new(), ENEMIES)
	stage.step(0.1)
	assert_eq(units.size(), 1, "unit tidak hilang antar wave")
	assert_eq(units[0], unit, "unit yang sama masih ada")

func test_lost_stops_stage() -> void:
	var field = Battlefield.new(3, 1)
	var waves = [
		[{"time": 0.0, "lane": 0, "enemy_kind": "brute"}],
		[{"time": 0.0, "lane": 0, "enemy_kind": "goblin"}],
	]
	var stage = StageRunner.new(field, [], waves, EventBus.new(), ENEMIES)
	for _i in range(30):
		stage.step(1.0)
	assert_true(stage.is_lost(), "base hancur -> kalah")
	assert_true(stage.is_finished(), "stage berhenti")
	assert_eq(stage.current_wave(), 1, "tetap di wave kalah")

func test_stage_emits_stage_won_once() -> void:
	var won: Array = [0]
	var bus = EventBus.new()
	bus.subscribe("StageWon", func(_p): won[0] += 1)
	var stage = StageRunner.new(Battlefield.new(3, 20), [_strong_unit()],
		[[{"time": 0.0, "lane": 0, "enemy_kind": "goblin"}]], bus, ENEMIES)
	for _i in range(30):
		stage.step(1.0)
	assert_true(stage.is_won(), "menang")
	assert_eq(won[0], 1, "StageWon tepat sekali")

func test_stage_emits_stage_lost_once() -> void:
	var lost: Array = [0]
	var bus = EventBus.new()
	bus.subscribe("StageLost", func(_p): lost[0] += 1)
	var stage = StageRunner.new(Battlefield.new(3, 1), [],
		[[{"time": 0.0, "lane": 0, "enemy_kind": "brute"}]], bus, ENEMIES)
	for _i in range(30):
		stage.step(1.0)
	assert_true(stage.is_lost(), "kalah")
	assert_eq(lost[0], 1, "StageLost tepat sekali")

## Review Focus #5: semua unit tumbang tetapi base selamat -> stage tetap resolve
## tanpa crash (menang saat wave bersih).
func test_stage_resolves_when_all_units_die() -> void:
	var field = Battlefield.new(3, 20)
	var weak = Unit.new("grunt", {"hp": 1, "atk": 0, "atk_speed": 0.0, "range": 1.0, "armor": 0}, 0, 1.0)
	var units: Array = [weak]
	var stage = StageRunner.new(field, units,
		[[{"time": 0.0, "lane": 0, "enemy_kind": "goblin"}]], EventBus.new(), ENEMIES)
	for _i in range(40):
		stage.step(1.0)
	assert_true(units.is_empty(), "semua unit tumbang")
	assert_true(stage.is_finished(), "stage resolve tanpa crash")
	assert_true(stage.is_won(), "base selamat -> menang walau unit habis")
	assert_true(field.base_hp > 0, "base belum hancur")

func test_wave_shield_applied() -> void:
	var RunEffects = preload("res://src/domain/effects/run_effects.gd")
	var eff = RunEffects.new(["aegis_grid"], {"aegis_grid": {"effect": "wave_shield", "value": 20}})
	var unit = _strong_unit()
	var units: Array = [unit]
	var stage = StageRunner.new(Battlefield.new(3, 20), units, [[]], EventBus.new(), ENEMIES, 0.5, 1.0, eff)
	assert_eq(unit.shield, 20, "shield awal wave")

func test_judgement_events() -> void:
	var got := [0]
	var cleared := [0]
	var bus = EventBus.new()
	bus.subscribe("JudgementWave", func(_p): got[0] += 1)
	bus.subscribe("JudgementCleared", func(_p): cleared[0] += 1)
	var stage = StageRunner.new(Battlefield.new(3, 20), [_strong_unit()],
		[[{"time": 0.0, "lane": 0, "enemy_kind": "goblin"}], [{"time": 0.0, "lane": 0, "enemy_kind": "goblin"}]],
		bus, ENEMIES, 0.5, 1.0, null, null, [2])
	for _i in range(40):
		stage.step(1.0)
	assert_eq(got[0], 1, "JudgementWave sekali")
	assert_eq(cleared[0], 1, "JudgementCleared sekali")