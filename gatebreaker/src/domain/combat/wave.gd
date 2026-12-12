extends RefCounted
## Jadwal spawn satu wave. Entri: {time: float, lane: int, enemy_kind: String}.

var _entries: Array = []
var _spawned: Array = []

func _init(entries: Array) -> void:
	_entries = entries.duplicate()
	_spawned = []
	for _i in range(_entries.size()):
		_spawned.append(false)

func total_enemies() -> int:
	return _entries.size()

## Entri yang jatuh tempo (time <= elapsed) dan belum keluar, urut waktu lalu indeks.
func spawn_due(elapsed: float) -> Array:
	var due: Array = []
	for i in range(_entries.size()):
		if _spawned[i]:
			continue
		if float(_entries[i].get("time", 0.0)) <= elapsed:
			due.append({"index": i, "entry": _entries[i]})
	due.sort_custom(func(a, b):
		var ta := float(a["entry"].get("time", 0.0))
		var tb := float(b["entry"].get("time", 0.0))
		if ta == tb:
			return int(a["index"]) < int(b["index"])
		return ta < tb)
	var result: Array = []
	for item in due:
		_spawned[int(item["index"])] = true
		result.append(item["entry"])
	return result

func is_finished(_elapsed: float) -> bool:
	for flag in _spawned:
		if not flag:
			return false
	return true