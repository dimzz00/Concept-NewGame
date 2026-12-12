extends "res://tests/TestCase.gd"

const DataLoader = preload("res://src/infrastructure/data_loader.gd")
const Balance = preload("res://src/infrastructure/balance.gd")

func test_load_balance() -> void:
	var balance = Balance.new()
	assert_eq(balance.get_number("spin_cost_base", 0.0), 10.0, "spin_cost_base = 10")
	assert_eq(balance.get_number("pity_spins", 0.0), 6.0, "pity_spins = 6")

func test_missing_file_returns_error() -> void:
	var result = DataLoader.load_json("res://data/tidak_ada.json")
	assert_false(result["ok"], "file tak ada -> ok=false")
	assert_true(result["error"] != "", "ada pesan error")

func test_validate_rejects_missing_field() -> void:
	var document = {"a": 1}
	var result = DataLoader.validate(document, {"required": ["a", "b"]})
	assert_false(result["ok"], "field wajib 'b' hilang -> ok=false")
