extends RefCounted
## Event bus generik: publisher tidak tahu subscriber.
## Presentation/audio hanya subscribe; domain hanya emit.

var _subscribers: Dictionary = {}

func subscribe(type: String, cb: Callable) -> void:
	if not _subscribers.has(type):
		_subscribers[type] = []
	_subscribers[type].append(cb)

func unsubscribe(type: String, cb: Callable) -> void:
	if _subscribers.has(type):
		_subscribers[type].erase(cb)

func emit(type: String, payload: Dictionary = {}) -> void:
	if not _subscribers.has(type):
		return
	for cb in _subscribers[type]:
		cb.call(payload)
