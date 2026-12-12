extends Node
## Autoload `Game`: konten + balance + profil pemain (save) + meta (clearance/upgrade).
## Konstruksi run sebenarnya ada di `RunBuilder` (dipanggil `SessionFactory`).

const ContentCatalog = preload("res://src/domain/content/content_catalog.gd")
const Balance = preload("res://src/infrastructure/balance.gd")
const SessionFactory = preload("res://src/presentation/session_factory.gd")
const PlayerProfile = preload("res://src/domain/meta/player_profile.gd")
const JsonSaveRepository = preload("res://src/infrastructure/json_save_repository.gd")
const Clearance = preload("res://src/domain/meta/clearance.gd")
const MetaUpgrade = preload("res://src/domain/meta/meta_upgrade.gd")

var catalog
var balance
var profile
var selected_stage: String = "stage_1"
var _repo
var _loaded := false

func _load_content() -> void:
	if catalog == null:
		catalog = ContentCatalog.new()
		catalog.load_all()
	if balance == null:
		balance = Balance.new()

func ensure_loaded() -> void:
	if _loaded:
		return
	_load_content()
	_repo = JsonSaveRepository.new()
	profile = _repo.load_profile()["value"]
	_loaded = true

## Untuk test/DI: pakai profil & repo tertentu (mis. path sementara).
func configure(p_profile, p_repo) -> void:
	_load_content()
	profile = p_profile
	_repo = p_repo
	_loaded = true

func save_profile() -> Dictionary:
	if _repo == null or profile == null:
		return {"ok": false, "error": "no repo"}
	var r: Dictionary = _repo.save(profile)
	if not r.get("ok", false):
		push_warning("save failed: " + str(r.get("error", "")))
	return r

func meta_bonuses() -> Dictionary:
	ensure_loaded()
	var bonuses := {"base_hp_add": 0, "energy_cap_add": 0, "start_credits_add": 0}
	var ups: Dictionary = catalog.meta_upgrades()
	var meta = MetaUpgrade.new(ups)
	for id in ups:
		var level: int = meta.level_of(profile, id)
		if level <= 0:
			continue
		var eff := str(ups[id].get("effect", ""))
		var val := int(ups[id].get("value", 0)) * level
		match eff:
			"base_hp_add":
				bonuses["base_hp_add"] += val
			"energy_cap_add":
				bonuses["energy_cap_add"] += val
			"start_credits_add":
				bonuses["start_credits_add"] += val
	return bonuses

func build_session(stage_id: String) -> Dictionary:
	ensure_loaded()
	return SessionFactory.build(catalog, balance, stage_id, int(Time.get_ticks_usec()), meta_bonuses())

func purchase_upgrade(id: String) -> Dictionary:
	ensure_loaded()
	var meta = MetaUpgrade.new(catalog.meta_upgrades())
	var r = meta.purchase(profile, id)
	if r["ok"]:
		save_profile()
	return r

func clearance(total_credits: int) -> int:
	ensure_loaded()
	var divisor := int(balance.get_number("intel_credit_divisor", 1000000))
	var gained := Clearance.apply(profile, total_credits, divisor, 1)
	save_profile()
	return gained
