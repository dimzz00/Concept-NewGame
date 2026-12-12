extends RefCounted
## Repositori save JSON, atomik & aman:
## - tulis ke <path>.tmp, verifikasi sukses tulis, lalu rename menimpa <path>;
## - bila tulis/rename gagal, file lama TIDAK disentuh dan tmp dibersihkan;
## - save korup dikarantina ke <path>.corrupt dan pemain dipulihkan ke profil default.

const PlayerProfile = preload("res://src/domain/meta/player_profile.gd")
const SaveMigrations = preload("res://src/infrastructure/save_migrations.gd")

const DEFAULT_PATH := "user://save.json"

var _path: String

func _init(path: String = DEFAULT_PATH) -> void:
	_path = path

func save(profile) -> Dictionary:
	var tmp := _path + ".tmp"
	var file := FileAccess.open(tmp, FileAccess.WRITE)
	if file == null:
		return {"ok": false, "value": null, "error": "cannot write tmp", "recovered": false}
	file.store_string(JSON.stringify(profile.to_dict()))
	file.flush()
	var write_error := file.get_error()
	file.close()
	if write_error != OK:
		_remove_if_exists(tmp)
		return {"ok": false, "value": null, "error": "write failed", "recovered": false}
	var dir := DirAccess.open(_path.get_base_dir())
	if dir == null:
		_remove_if_exists(tmp)
		return {"ok": false, "value": null, "error": "cannot open save dir", "recovered": false}
	var err := dir.rename(_path.get_file() + ".tmp", _path.get_file())
	if err != OK:
		_remove_if_exists(tmp)
		return {"ok": false, "value": null, "error": "rename failed", "recovered": false}
	return {"ok": true, "value": null, "error": "", "recovered": false}

func load_profile() -> Dictionary:
	if not FileAccess.file_exists(_path):
		return {"ok": true, "value": PlayerProfile.new(), "error": "", "recovered": false}
	var text := FileAccess.get_file_as_string(_path)
	var parsed = JSON.parse_string(text)
	if parsed == null or typeof(parsed) != TYPE_DICTIONARY:
		_quarantine_corrupt()
		return {"ok": true, "value": PlayerProfile.new(), "error": "", "recovered": true}
	var migrated: Dictionary = SaveMigrations.migrate(parsed)
	var profile = PlayerProfile.new()
	profile.from_dict(migrated)
	return {"ok": true, "value": profile, "error": "", "recovered": false}

func _remove_if_exists(path: String) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)

func _quarantine_corrupt() -> void:
	var corrupt_path := _path + ".corrupt"
	if FileAccess.file_exists(corrupt_path):
		DirAccess.remove_absolute(corrupt_path)
	var dir := DirAccess.open(_path.get_base_dir())
	if dir == null:
		return
	dir.rename(_path.get_file(), _path.get_file() + ".corrupt")