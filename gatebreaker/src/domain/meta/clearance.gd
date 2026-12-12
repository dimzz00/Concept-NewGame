extends RefCounted
## Clearance (prestige): memberi Intel dari total kredit run dan menaikkan hitungan
## clearance. Formula (dok 04 §11): floor(sqrt(total_credits / 1e6)).

static func intel_gain(total_credits: int) -> int:
	if total_credits <= 0:
		return 0
	return int(floor(sqrt(float(total_credits) / 1_000_000.0)))

static func apply(profile, total_credits: int) -> int:
	var gained := intel_gain(total_credits)
	profile.intel += gained
	profile.clearance_count += 1
	return gained