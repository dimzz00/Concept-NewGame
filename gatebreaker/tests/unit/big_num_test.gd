extends "res://tests/TestCase.gd"

func test_format_thousands() -> void:
	assert_eq(BigNum.of(1234.0).format(), "1.2K", "1234 -> 1.2K")

func test_format_millions() -> void:
	assert_eq(BigNum.of(5600000.0).format(), "5.6M", "5.6e6 -> 5.6M")

func test_add_across_magnitudes() -> void:
	var sum = BigNum.of(1.0e6).add(BigNum.of(5.0e5))
	assert_almost_eq(sum.mantissa, 1.5, 0.0001, "mantissa ternormalisasi")
	assert_eq(sum.exponent, 6, "eksponen kelipatan 3")
	assert_almost_eq(sum.to_float(), 1.5e6, 1.0, "nilai total ~1.5e6")

func test_no_precision_loss_large() -> void:
	assert_true(BigNum.of(1.23e18).format().contains("e18"), "di atas T pakai notasi ilmiah")
