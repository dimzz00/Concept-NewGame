extends "res://tests/TestCase.gd"

func test_key_art_inside_project() -> void:
	assert_true(FileAccess.file_exists("res://assets/art/key/key-art.png"), "key-art ada di res://")

func test_all_art_present() -> void:
	assert_true(FileAccess.file_exists("res://assets/art/ui/ui-menu.png"), "ui-menu ada di res://")
