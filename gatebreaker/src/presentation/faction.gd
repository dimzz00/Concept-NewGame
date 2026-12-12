extends RefCounted
## Kode warna faksi (dok 05 §1/§2) dari nama faksi unit atau jenis musuh.

const Palette = preload("res://src/presentation/palette.gd")

static func color_for_faction(faction: String) -> Color:
	match faction:
		"Infantri":
			return Palette.get_color("accent_human")
		"Droid":
			return Palette.get_color("accent_droid")
		"Mecha":
			return Palette.get_color("accent_mecha")
		"Prism":
			return Palette.get_color("gold")
		_:
			return Palette.get_color("accent_isekai")

static func color_for_enemy() -> Color:
	return Palette.get_color("accent_isekai")
