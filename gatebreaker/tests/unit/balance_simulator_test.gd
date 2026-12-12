extends "res://tests/TestCase.gd"

const ContentCatalog = preload("res://src/domain/content/content_catalog.gd")
const Balance = preload("res://src/infrastructure/balance.gd")
const BalanceSimulator = preload("res://src/application/balance_simulator.gd")

func _simulator():
	var catalog = ContentCatalog.new()
	catalog.load_all()
	return BalanceSimulator.new(catalog, Balance.new())

func test_same_seed_same_outcome() -> void:
	var first = _simulator().simulate(7)
	var second = _simulator().simulate(7)
	assert_eq(first["won"], second["won"], "won deterministik")
	assert_eq(first["wave"], second["wave"], "wave deterministik")
	assert_eq(first["credits"], second["credits"], "credits deterministik")

func test_batch_reports_win_rate() -> void:
	var result = _simulator().run_batch(5, 100)
	assert_eq(int(result["runs"]), 5, "5 run")
	assert_true(float(result["win_rate"]) >= 0.0 and float(result["win_rate"]) <= 1.0, "win_rate di [0,1]")
	assert_true(float(result["avg_wave"]) >= 0.0, "avg_wave >= 0")

func test_empty_batch_safe() -> void:
	var result = _simulator().run_batch(0, 1)
	assert_eq(int(result["runs"]), 0, "0 run")
	assert_eq(float(result["win_rate"]), 0.0, "win_rate 0, tidak NaN")

## Sanity floor: stage harus bisa dituntaskan bila base cukup besar. Bila test ini
## gagal, model tempur/konten rusak (bukan sekadar sulit).
func test_stage_completable_with_large_base() -> void:
	var result = _simulator().simulate(123, 8000, 100000)
	assert_true(result["won"], "stage dapat dituntaskan (sanity)")
	assert_eq(int(result["wave"]), 15, "mencapai wave terakhir")

## Sanity floor (review #5): dengan blocking, stage bisa dimenangkan pada base default.
## Ambang 0.4 sengaja dipilih agar regresi blocking tertangkap (tanpa blocking ~0.10).
func test_default_run_wins_some_seeds() -> void:
	var result = _simulator().run_batch(20, 1000)
	assert_true(float(result["win_rate"]) >= 0.4, "win_rate >= 0.4 (blocking menjaga lane)")

func test_same_seed_same_result_same_stage() -> void:
	var a = _simulator().simulate(11, 2000, 0, "stage_2")
	var b = _simulator().simulate(11, 2000, 0, "stage_2")
	assert_eq(a["won"], b["won"], "won deterministik")
	assert_eq(a["wave"], b["wave"], "wave deterministik")

func test_batch_per_stage() -> void:
	var r = _simulator().run_batch(5, 100, "stage_2")
	assert_eq(int(r["runs"]), 5, "5 run")
	assert_true(float(r["win_rate"]) >= 0.0 and float(r["win_rate"]) <= 1.0, "win_rate valid")