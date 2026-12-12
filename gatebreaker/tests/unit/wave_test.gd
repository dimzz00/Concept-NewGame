extends "res://tests/TestCase.gd"

const Wave = preload("res://src/domain/combat/wave.gd")

func _entries() -> Array:
	# sengaja tidak urut waktu: goblin(0), orc(2), wyvern(1)
	return [
		{"time": 0.0, "lane": 0, "enemy_kind": "goblin"},
		{"time": 2.0, "lane": 1, "enemy_kind": "orc"},
		{"time": 1.0, "lane": 2, "enemy_kind": "wyvern"},
	]

func test_spawn_due_returns_due_entries_in_order() -> void:
	var wave = Wave.new(_entries())
	var due: Array = wave.spawn_due(2.0)
	assert_eq(due.size(), 3, "semua entri jatuh tempo")
	assert_eq(due[0]["enemy_kind"], "goblin", "time 0 dulu")
	assert_eq(due[1]["enemy_kind"], "wyvern", "time 1 kedua")
	assert_eq(due[2]["enemy_kind"], "orc", "time 2 terakhir")

func test_spawn_due_does_not_repeat() -> void:
	var wave = Wave.new(_entries())
	assert_eq(wave.spawn_due(2.0).size(), 3, "pertama mengeluarkan semua")
	assert_eq(wave.spawn_due(2.0).size(), 0, "kedua tidak menduplikasi")

func test_is_finished() -> void:
	var wave = Wave.new(_entries())
	assert_false(wave.is_finished(0.0), "belum selesai di awal")
	wave.spawn_due(2.0)
	assert_true(wave.is_finished(2.0), "selesai setelah semua keluar")