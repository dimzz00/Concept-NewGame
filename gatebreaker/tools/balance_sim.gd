extends SceneTree
## CLI balancing: muat konten, jalankan batch, cetak satu baris laporan.
## Pakai: godot --headless --script res://tools/balance_sim.gd

const ContentCatalog = preload("res://src/domain/content/content_catalog.gd")
const Balance = preload("res://src/infrastructure/balance.gd")
const BalanceSimulator = preload("res://src/application/balance_simulator.gd")

func _initialize() -> void:
	var catalog = ContentCatalog.new()
	var loaded = catalog.load_all()
	if not loaded["ok"]:
		print("CONTENT_ERROR " + str(loaded["error"]))
		quit(1)
		return
	var simulator = BalanceSimulator.new(catalog, Balance.new())
	var result = simulator.run_batch(50, 1000)
	print("WIN_RATE=%.3f RUNS=%d AVG_WAVE=%.2f" % [
		float(result["win_rate"]),
		int(result["runs"]),
		float(result["avg_wave"]),
	])
	quit(0)