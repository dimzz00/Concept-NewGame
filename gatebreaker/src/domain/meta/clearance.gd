extends RefCounted
## Clearance (prestige): memberi Intel dari total kredit run dan menaikkan hitungan
## clearance. Formula (dok 04 §11): floor(sqrt(total_credits / divisor)).

static func intel_gain(total_credits: int, divisor: int = 1_000_000) -> int:
	if total_credits <= 0 or divisor <= 0:
		return 0
	return int(floor(sqrt(float(total_credits) / float(divisor))))

static func apply(profile, total_credits: int, divisor: int = 1_000_000, min_gain: int = 0) -> int:
	var gained := maxi(min_gain, intel_gain(total_credits, divisor))
	profile.intel += gained
	profile.clearance_count += 1
	return gained