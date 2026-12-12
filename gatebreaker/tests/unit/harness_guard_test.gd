extends "res://tests/TestCase.gd"

## Regresi untuk celah harness: sebuah test yang crash (atau tidak menjalankan
## assert sama sekali) TIDAK boleh dihitung lulus.

class _EmptyCase extends "res://tests/TestCase.gd":
	func test_makes_no_assertion() -> void:
		pass

func test_empty_case_is_reported_as_failed() -> void:
	var empty_case = _EmptyCase.new()
	var result: Dictionary = empty_case.run()
	assert_true(int(result["failed"]) >= 1, "test tanpa assert harus dihitung gagal")
