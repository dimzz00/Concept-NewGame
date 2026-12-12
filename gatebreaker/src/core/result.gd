extends RefCounted
## Result: hasil operasi yang bisa gagal, tanpa melempar exception.
## Konvensi: Dictionary {"ok": bool, "value": Variant, "error": String}.

static func ok(value = null) -> Dictionary:
	return {"ok": true, "value": value, "error": ""}

static func err(message: String) -> Dictionary:
	return {"ok": false, "value": null, "error": message}
