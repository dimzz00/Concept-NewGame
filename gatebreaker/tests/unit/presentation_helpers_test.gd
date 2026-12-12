extends "res://tests/TestCase.gd"

const Palette = preload("res://src/presentation/palette.gd")
const Faction = preload("res://src/presentation/faction.gd")
const Fmt = preload("res://src/presentation/fmt.gd")

func test_palette_tokens_match_spec() -> void:
	assert_eq(Palette.get_color("bg_dark").to_html(false), "0e1116", "bg_dark")
	assert_eq(Palette.get_color("danger").to_html(false), "e5383b", "danger")

func test_palette_unknown_falls_back() -> void:
	assert_eq(Palette.get_color("nope").to_html(false), "e9eef4", "fallback text_primary")

func test_faction_colors() -> void:
	assert_eq(Faction.color_for_faction("Mecha").to_html(false), "9b6bff", "mecha ungu")
	assert_eq(Faction.color_for_faction("Infantri").to_html(false), "ff9e3d", "infantri amber")
	assert_eq(Faction.color_for_faction("???").to_html(false), "ff3d7f", "default isekai")

func test_fmt_short() -> void:
	assert_eq(Fmt.short(0), "0", "nol")
	assert_eq(Fmt.short(999), "999", "di bawah 1000")
	assert_eq(Fmt.short(1200), "1.2K", "ribuan")
