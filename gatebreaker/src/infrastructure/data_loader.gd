extends RefCounted
## Memuat dan memvalidasi data JSON. Mengembalikan Result {ok, value, error}.

static func load_json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {"ok": false, "value": null, "error": "file not found: " + path}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {"ok": false, "value": null, "error": "cannot open: " + path}
	var text := file.get_as_text()
	file.close()
	var parsed = JSON.parse_string(text)
	if parsed == null:
		return {"ok": false, "value": null, "error": "invalid json: " + path}
	return {"ok": true, "value": parsed, "error": ""}

## schema contoh: {"required": ["a", "b"]}
static func validate(document, schema: Dictionary) -> Dictionary:
	if typeof(document) != TYPE_DICTIONARY:
		return {"ok": false, "value": null, "error": "document is not an object"}
	for key in schema.get("required", []):
		if not document.has(key):
			return {"ok": false, "value": null, "error": "missing required field: " + str(key)}
	return {"ok": true, "value": document, "error": ""}

## Normalisasi dokumen units menjadi {id: stats}. Menerima bentuk
## {"units":[{id,...}]} (format data saat ini) maupun yang sudah id-keyed.
## Normalisasi dokumen menjadi {id: stats} dari sebuah list berisi objek ber-`id`
## (mis. {"units":[{id,...}]}), atau mengembalikan dict apa adanya bila sudah id-keyed.
static func list_by_id(document, list_key: String) -> Dictionary:
	var result := {}
	if typeof(document) != TYPE_DICTIONARY:
		return result
	if document.has(list_key) and typeof(document[list_key]) == TYPE_ARRAY:
		for entry in document[list_key]:
			if typeof(entry) == TYPE_DICTIONARY and entry.has("id"):
				var key := str(entry["id"])
				var stats: Dictionary = entry.duplicate(true)
				stats.erase("id")
				result[key] = stats
		return result
	return document.duplicate(true)

static func units_by_id(document) -> Dictionary:
	return list_by_id(document, "units")
