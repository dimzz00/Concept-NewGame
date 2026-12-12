extends "res://tests/TestCase.gd"

const Symbol = preload("res://src/domain/slot/symbol.gd")
const LineEvaluator = preload("res://src/domain/slot/line_evaluator.gd")

func _board_of(kind: String, id: String) -> Array:
	var board: Array = []
	for _i in range(9):
		board.append(Symbol.new(id, kind, 1.0, "common"))
	return board

func test_detects_row() -> void:
	var board: Array = _board_of("void", "void")
	board[0] = Symbol.new("unit_grunt", "unit", 1.0, "common")
	board[1] = Symbol.new("unit_grunt", "unit", 1.0, "common")
	board[2] = Symbol.new("unit_grunt", "unit", 1.0, "common")
	var result = LineEvaluator.evaluate(board)
	assert_true(result["line_count"] >= 1, "baris atas 3 sama -> ada garis")

func test_all_wildcard_is_jackpot() -> void:
	var board: Array = _board_of("wild", "gate_wild")
	var result = LineEvaluator.evaluate(board)
	assert_true(result["jackpot"], "semua wildcard -> jackpot")

func test_no_line_when_all_void() -> void:
	var board: Array = _board_of("void", "void")
	var result = LineEvaluator.evaluate(board)
	assert_eq(result["line_count"], 0, "semua void -> tidak ada garis")
