extends Control
## Medan 3 lane: unit (kiri/base) & musuh (kanan) digambar sebagai token warna.
## Token placeholder (art final menyusul) — dok 05 §2.

const Palette = preload("res://src/presentation/palette.gd")
const Faction = preload("res://src/presentation/faction.gd")

var _lanes: Array = []
var _lane_length: float = 10.0

func refresh(lanes: Array, lane_length: float) -> void:
	_lanes = lanes
	_lane_length = maxf(0.001, lane_length)
	queue_redraw()

func _draw() -> void:
	var n := _lanes.size()
	if n == 0:
		return
	var lane_h := size.y / float(n)
	var token := 24.0
	for i in range(n):
		var top := lane_h * float(i)
		draw_rect(Rect2(0.0, top, size.x, lane_h - 4.0), Palette.get_color("panel"), true)
		var lane: Dictionary = _lanes[i]
		for u in lane["units"]:
			var px := _to_screen_x(float(u["x"]))
			draw_rect(Rect2(px - token * 0.5, top + lane_h * 0.5 - token * 0.5, token, token), Palette.get_color("accent_human"), true)
		for e in lane["enemies"]:
			var px := _to_screen_x(float(e["x"]))
			draw_rect(Rect2(px - token * 0.5, top + lane_h * 0.5 - token * 0.5, token, token), Faction.color_for_enemy(), true)

## x dunia: 0 = base (kiri), lane_length = sisi musuh (kanan).
func _to_screen_x(world_x: float) -> float:
	var t: float = clampf(world_x / _lane_length, 0.0, 1.0)
	return lerpf(12.0, size.x - 12.0, t)
