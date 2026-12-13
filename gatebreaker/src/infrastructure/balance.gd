extends RefCounted
## Akses angka balancing dari data/balance.json. Semua angka gameplay lewat sini
## agar tidak ada magic number di kode.

const DataLoader = preload("res://src/infrastructure/data_loader.gd")

var _document: Dictionary = {}

func _init(path: String = "res://data/balance.json") -> void:
	var result = DataLoader.load_json(path)
	if result["ok"]:
		_document = result["value"]

func get_number(path: String, default_value: float) -> float:
	var node = _document
	for part in path.split("/"):
		if typeof(node) != TYPE_DICTIONARY or not node.has(part):
			return default_value
		node = node[part]
	if typeof(node) == TYPE_FLOAT or typeof(node) == TYPE_INT:
		return float(node)
	return default_value

func get_array(path: String, default_value: Array) -> Array:
	var node = _document
	for part in path.split("/"):
		if typeof(node) != TYPE_DICTIONARY or not node.has(part):
			return default_value
		node = node[part]
	if typeof(node) == TYPE_ARRAY:
		return node.duplicate()
	return default_value
