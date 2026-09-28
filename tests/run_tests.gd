extends SceneTree
## Ejecutor de tests headless:
##   godot --headless --path . -s tests/run_tests.gd
## Sale con código 1 si algún test falla.


func _init() -> void:
	var total := 0
	var failed := 0
	var dir := DirAccess.open("res://tests")
	var files := Array(dir.get_files())
	files.sort()
	for file: String in files:
		if not (file.begins_with("test_") and file.ends_with(".gd")) or file == "test_case.gd":
			continue
		var script: GDScript = load("res://tests/" + file)
		if script == null or not script.can_instantiate():
			total += 1
			failed += 1
			print("  FALLO %s: no se pudo cargar" % file)
			continue
		for method in script.get_script_method_list():
			var name: String = method["name"]
			if not name.begins_with("test_"):
				continue
			var t: RefCounted = script.new()
			var start := Time.get_ticks_msec()
			t.call(name)
			total += 1
			var ms := Time.get_ticks_msec() - start
			if t.failures.is_empty():
				print("  ok    %s::%s (%d ms)" % [file, name, ms])
			else:
				failed += 1
				print("  FALLO %s::%s" % [file, name])
				for f in t.failures:
					print("        - " + f)
	print("%d tests, %d fallos" % [total, failed])
	quit(1 if failed > 0 or total == 0 else 0)
