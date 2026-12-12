extends "res://tests/TestCase.gd"

const EventBus = preload("res://src/core/event_bus.gd")

func test_emit_invokes_subscriber() -> void:
	var bus = EventBus.new()
	var received: Array = []
	bus.subscribe("UnitSummoned", func(payload): received.append(payload))
	bus.emit("UnitSummoned", {"unit": "grunt"})
	assert_eq(received.size(), 1, "subscriber dipanggil sekali")
	assert_eq(received[0]["unit"], "grunt", "payload diteruskan")

func test_unsubscribe_stops_delivery() -> void:
	var bus = EventBus.new()
	var count: Array = [0]
	var cb := func(_payload): count[0] += 1
	bus.subscribe("WaveCleared", cb)
	bus.emit("WaveCleared")
	bus.unsubscribe("WaveCleared", cb)
	bus.emit("WaveCleared")
	assert_eq(count[0], 1, "setelah unsubscribe tidak lagi dipanggil")

func test_unknown_type_never_throws() -> void:
	var bus = EventBus.new()
	bus.emit("tidak_ada")
	bus.unsubscribe("tidak_ada", func(_p): pass)
	assert_true(true, "emit/unsubscribe tipe tak dikenal tidak error")
