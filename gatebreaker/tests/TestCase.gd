extends RefCounted
## Kelas dasar test tanpa dependensi addon.
## Subclass: extends "res://tests/TestCase.gd", lalu tulis metode `func test_*()`.

var passed := 0
var failed := 0
var failures: Array = []

func assert_true(condition, message := "") -> void:
	if condition:
		passed += 1
	else:
		failed += 1
		failures.append("assert_true failed: " + message)

func assert_false(condition, message := "") -> void:
	assert_true(not condition, message)

func assert_eq(actual, expected, message := "") -> void:
	if actual == expected:
		passed += 1
	else:
		failed += 1
		failures.append("assert_eq failed: got %s, expected %s : %s" % [str(actual), str(expected), message])

func assert_almost_eq(actual, expected, epsilon := 0.0001, message := "") -> void:
	if absf(float(actual) - float(expected)) <= epsilon:
		passed += 1
	else:
		failed += 1
		failures.append("assert_almost_eq failed: got %s, expected %s (±%s) : %s" % [str(actual), str(expected), str(epsilon), message])

func run() -> Dictionary:
	passed = 0
	failed = 0
	failures = []
	for method in get_method_list():
		var method_name: String = method["name"]
		if method_name.begins_with("test_"):
			var assertions_before := passed + failed
			call(method_name)
			# Sebuah test yang crash sebelum assert apa pun akan menjalankan nol
			# assert; perlakukan sebagai gagal, bukan lulus diam-diam.
			if passed + failed == assertions_before:
				failed += 1
				failures.append("%s menjalankan 0 assert (crash sebelum assert?)" % method_name)
	return {"passed": passed, "failed": failed, "failures": failures}
