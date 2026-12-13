extends "res://tests/TestCase.gd"

const ContentCatalog = preload("res://src/domain/content/content_catalog.gd")
const Balance = preload("res://src/infrastructure/balance.gd")
const SymbolPool = preload("res://src/application/symbol_pool.gd")

func test_pool_has_units_cores_items_void() -> void:
	var catalog = ContentCatalog.new()
	catalog.load_all()
	var ids := []
	for s in SymbolPool.build(catalog, Balance.new()):
		ids.append(s.id)
	assert_true(ids.has("unit_grunt"), "unit ada")
	assert_true(ids.has("void"), "void ada")
	assert_true(ids.has("core_overclock"), "core ber-effect ada")
	assert_true(ids.has("item_credit_chip"), "item ber-effect ada")
	assert_false(ids.has("item_reroll_token"), "item tanpa effect tidak masuk")