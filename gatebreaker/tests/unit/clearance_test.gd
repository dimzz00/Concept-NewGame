extends "res://tests/TestCase.gd"

const PlayerProfile = preload("res://src/domain/meta/player_profile.gd")
const Clearance = preload("res://src/domain/meta/clearance.gd")

func test_intel_gain_formula() -> void:
	assert_eq(Clearance.intel_gain(4_000_000), 2, "sqrt(4) = 2")
	assert_eq(Clearance.intel_gain(1_000_000), 1, "sqrt(1) = 1")

func test_small_credits_give_zero_but_still_counts() -> void:
	var profile = PlayerProfile.new()
	var gained = Clearance.apply(profile, 500_000)
	assert_eq(gained, 0, "di bawah 1e6 -> Intel 0")
	assert_eq(profile.intel, 0, "Intel tetap 0")
	assert_eq(profile.clearance_count, 1, "clearance tetap dihitung")

func test_apply_adds_intel() -> void:
	var profile = PlayerProfile.new()
	profile.intel = 3
	var gained = Clearance.apply(profile, 4_000_000)
	assert_eq(gained, 2, "dapat 2 Intel")
	assert_eq(profile.intel, 5, "Intel ditambahkan")
	assert_eq(profile.clearance_count, 1, "clearance naik")