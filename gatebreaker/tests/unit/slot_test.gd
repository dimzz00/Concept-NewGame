extends "res://tests/TestCase.gd"

const RngSeeded = preload("res://src/core/rng_seeded.gd")
const Symbol = preload("res://src/domain/slot/symbol.gd")
const Slot = preload("res://src/domain/slot/slot.gd")
const LineEvaluator = preload("res://src/domain/slot/line_evaluator.gd")

func _standard_symbols() -> Array:
	return [
		Symbol.new("unit_grunt", "unit", 40.0, "common"),
		Symbol.new("void", "void", 60.0, "common"),
	]

func test_spin_returns_nine_cells() -> void:
	var slot = Slot.new(RngSeeded.new(1), _standard_symbols(), 6)
	assert_eq(slot.spin().size(), 9, "papan 3x3 = 9 sel")

func test_spin_deterministic_with_seed() -> void:
	var a = Slot.new(RngSeeded.new(42), _standard_symbols(), 6)
	var b = Slot.new(RngSeeded.new(42), _standard_symbols(), 6)
	var board_a: Array = a.spin()
	var board_b: Array = b.spin()
	for i in range(9):
		assert_eq(board_a[i].id, board_b[i].id, "sel ke-%d harus identik" % i)

func test_pity_forces_unit_after_threshold() -> void:
	var symbols: Array = [
		Symbol.new("unit_rare", "unit", 0.001, "rare"),
		Symbol.new("void", "void", 100.0, "common"),
	]
	var slot = Slot.new(RngSeeded.new(9), symbols, 2)
	var found_unit := false
	for _spin_index in range(3):
		for cell in slot.spin():
			if cell.kind == "unit":
				found_unit = true
	assert_true(found_unit, "pity menjamin unit dalam <= 3 spin")

func test_empty_symbols_returns_void() -> void:
	var slot = Slot.new(RngSeeded.new(1), [], 6)
	var board: Array = slot.spin()
	assert_eq(board.size(), 9, "tetap 9 sel")
	for cell in board:
		assert_eq(cell.kind, "void", "papan kosong -> semua void")

## Spec (dok. 03 §4.1, 04 §3.3): pity menghitung spin tanpa GARIS unit.
func test_pity_yields_unit_line_after_threshold() -> void:
	var symbols: Array = [
		Symbol.new("unit_rare", "unit", 0.001, "rare"),
		Symbol.new("void", "void", 100.0, "common"),
	]
	var slot = Slot.new(RngSeeded.new(9), symbols, 2)
	var found_unit_line := false
	for _spin_index in range(3):
		var board: Array = slot.spin()
		var evaluation = LineEvaluator.evaluate(board)
		for line in evaluation["lines"]:
			if line["kind"] == "unit":
				found_unit_line = true
	assert_true(found_unit_line, "pity wajib memberi garis unit dalam <= 3 spin")

## Dok 07 §B2: lock/reroll/weight/wildcard bekerja per-sel reel; arus balik
## harus aman dari mutasi pool master.
func test_returned_cells_are_independent_instances() -> void:
	var symbols: Array = [Symbol.new("unit_grunt", "unit", 1.0, "common")]
	var slot = Slot.new(RngSeeded.new(1), symbols, 6)
	var board: Array = slot.spin()
	assert_true(board[0] != board[1], "dua sel tidak boleh berbagi instance Symbol yang sama")
	var original_id: String = board[0].id
	board[0].id = "MUTATED"
	var next_board: Array = slot.spin()
	assert_eq(next_board[0].id, original_id, "mutasi sel tidak boleh merusak pool simbol")

func test_add_weight_zero_removes_from_pool() -> void:
	var symbols: Array = [
		Symbol.new("unit_grunt", "unit", 10.0, "common"),
		Symbol.new("core_x", "core", 10.0, "core"),
		Symbol.new("void", "void", 10.0, "common"),
	]
	var slot = Slot.new(RngSeeded.new(7), symbols, 6)
	slot.add_weight("core", 0.0)
	var saw_core := false
	for _i in range(50):
		for s in slot.spin():
			if s.kind == "core":
				saw_core = true
	assert_false(saw_core, "core bobot 0 -> tak muncul")

func test_boost_pity_triggers() -> void:
	var symbols: Array = [Symbol.new("unit_grunt", "unit", 1.0, "common"), Symbol.new("void", "void", 99.0, "common")]
	var slot = Slot.new(RngSeeded.new(1), symbols, 3)
	slot.boost_pity(3)
	assert_true(slot.pity_active(), "pity aktif setelah boost")
