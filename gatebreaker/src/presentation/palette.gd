extends RefCounted
## Token warna UI (dok 05 §2). Sumber tunggal warna agar view tak hardcode hex.

const TOKENS := {
	"bg_dark": "#0E1116",
	"panel": "#1A2029",
	"panel_hi": "#232C38",
	"accent_human": "#FF9E3D",
	"accent_droid": "#35D0FF",
	"accent_mecha": "#9B6BFF",
	"accent_isekai": "#FF3D7F",
	"toxic": "#7CFF3A",
	"danger": "#E5383B",
	"success": "#4CE0A0",
	"gold": "#FFC93C",
	"text_primary": "#E9EEF4",
	"text_muted": "#93A1B0",
}

static func get_color(token: String) -> Color:
	return Color(TOKENS.get(token, TOKENS["text_primary"]))

static func has_token(token: String) -> bool:
	return TOKENS.has(token)
