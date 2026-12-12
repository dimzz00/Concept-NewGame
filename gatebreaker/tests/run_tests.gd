extends SceneTree
## Runner test headless.
## - Watchdog: bila `_initialize` gagal di tengah (mis. sebuah test tidak bisa
##   dikompilasi), main loop tetap keluar lewat batas waktu — tidak menggantung.
## - Skrip test yang tidak dapat diinstansiasi dihitung GAGAL, bukan lulus diam-diam.

func _initialize() -> void:
	create_timer(30.0).timeout.connect(_on_watchdog)
	var passed := 0
	var failed := 0
	var dir := DirAccess.open("res://tests/unit")
	if dir == null:
		print("TOTAL passed=0 failed=1")
		print("  - cannot open res://tests/unit")
		quit(1)
		return
	dir.list_dir_begin()
	var entry := dir.get_next()
	while entry != "":
		if entry.ends_with("_test.gd"):
			var path: String = "res://tests/unit/" + entry
			var test_name: String = entry.get_basename()
			var script = load(path)
			if script == null or not (script is GDScript) or not script.can_instantiate():
				print("FAIL " + test_name)
				print("   - skrip tidak dapat diinstansiasi (parse error?)")
				failed += 1
			else:
				var instance = script.new()
				var result: Dictionary = instance.run()
				if int(result["failed"]) == 0:
					print("PASS " + test_name)
				else:
					print("FAIL " + test_name)
					for msg in result["failures"]:
						print("   - " + str(msg))
				passed += int(result["passed"])
				failed += int(result["failed"])
		entry = dir.get_next()
	dir.list_dir_end()
	print("TOTAL passed=%d failed=%d" % [passed, failed])
	quit(1 if failed > 0 else 0)

func _on_watchdog() -> void:
	print("TOTAL passed=0 failed=1")
	print("  - watchdog timeout: _initialize tidak selesai (test gagal dikompilasi?)")
	quit(2)
