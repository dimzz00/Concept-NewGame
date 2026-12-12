extends RefCounted
## Kode warna faksi (dok 05 §1/§2) dari nama faksi unit (data units.json: lowercase)
## atau jenis musuh.

const Palette = preload("res://src/presentation/palette.gd")

static func color_for_faction(faction: String) -> Color:
	match faction.to_lower():
		"infantry":
			return Palette.get_color("accent_human")
		"droid":
			return Palette.get_color("accent_droid")
		"mecha":
			return Palette.get_color("accent_mecha")
		"prism":
			return Palette.get_color("gold")
		_:
			return Palette.get_color("accent_isekai")

static func color_for_enemy() -> Color:
	return Palette.get_color("accent_isekai")