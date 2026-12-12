extends RefCounted
## Migrasi dokumen save ke versi skema terbaru, mengisi field wajib yang hilang.

const PlayerProfile = preload("res://src/domain/meta/player_profile.gd")

static func migrate(document: Dictionary) -> Dictionary:
	var result := document.duplicate(true)
	var version := int(result.get("save_version", 0))
	while version < PlayerProfile.CURRENT_VERSION:
		# v0 -> v1: struktur dasar (default diisi di bawah).
		version += 1
	var defaults := {
		"display_name": "",
		"intel": 0,
		"clearance_count": 0,
		"tutorial_done": false,
		"upgrades": {},
	}
	for key in defaults:
		if not result.has(key):
			result[key] = defaults[key]
	result["save_version"] = PlayerProfile.CURRENT_VERSION
	return result