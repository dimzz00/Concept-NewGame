extends Node
## Autoload `Game`: memuat katalog konten & balance sekali, lalu membangun sesi run
## pemain. Tipis — logika ada di SessionFactory (murni, teruji).

const ContentCatalog = preload("res://src/domain/content/content_catalog.gd")
const Balance = preload("res://src/infrastructure/balance.gd")
const SessionFactory = preload("res://src/presentation/session_factory.gd")

var catalog
var balance
var selected_stage: String = "stage_1"
var _loaded := false

func ensure_loaded() -> void:
	if _loaded:
		return
	catalog = ContentCatalog.new()
	catalog.load_all()
	balance = Balance.new()
	_loaded = true

func build_session(stage_id: String) -> Dictionary:
	ensure_loaded()
	return SessionFactory.build(catalog, balance, stage_id, int(Time.get_ticks_usec()))
