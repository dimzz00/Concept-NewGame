extends RefCounted
## Profil pemain (data dinamis yang disimpan). Versi skema ada di CURRENT_VERSION.

const CURRENT_VERSION: int = 1

var display_name: String = ""
var intel: int = 0
var clearance_count: int = 0
var tutorial_done: bool = false
var upgrades: Dictionary = {}
var save_version: int = CURRENT_VERSION

func to_dict() -> Dictionary:
	return {
		"display_name": display_name,
		"intel": intel,
		"clearance_count": clearance_count,
		"tutorial_done": tutorial_done,
		"upgrades": upgrades.duplicate(true),
		"save_version": save_version,
	}

func from_dict(data: Dictionary) -> void:
	display_name = str(data.get("display_name", ""))
	intel = int(data.get("intel", 0))
	clearance_count = int(data.get("clearance_count", 0))
	tutorial_done = bool(data.get("tutorial_done", false))
	var raw_upgrades = data.get("upgrades", {})
	upgrades = {}
	if typeof(raw_upgrades) == TYPE_DICTIONARY:
		for key in raw_upgrades:
			upgrades[str(key)] = int(raw_upgrades[key])
	save_version = int(data.get("save_version", CURRENT_VERSION))