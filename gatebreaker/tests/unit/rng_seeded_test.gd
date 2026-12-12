extends "res://tests/TestCase.gd"

const RngSeeded = preload("res://src/core/rng_seeded.gd")

func test_same_seed_same_sequence() -> void:
	var a = RngSeeded.new(42)
	var b = RngSeeded.new(42)
	for i in range(10):
		assert_eq(a.next_int(100), b.next_int(100), "urutan ke-%d harus sama" % i)

func test_weighted_respects_zero_total() -> void:
	var r = RngSeeded.new(1)
	assert_eq(r.weighted_index([0.0, 0.0, 0.0]), -1, "total bobot 0 harus mengembalikan -1")

func test_weighted_picks_deterministically() -> void:
	var r = RngSeeded.new(7)
	assert_eq(r.weighted_index([0.0, 1.0, 0.0]), 1, "hanya ember ke-1 yang berbobot")
