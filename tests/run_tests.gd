extends Node
## Ejecuta las pruebas de tests/test_*.gd y sale con código 1 si alguna falla.
## Filtro opcional: godot --headless res://tests/run_tests.tscn -- bomb


func _ready() -> void:
	await get_tree().process_frame
	var catcher := ErrorCatcher.new()
	OS.add_logger(catcher)
	var filter := ""
	if not OS.get_cmdline_user_args().is_empty():
		filter = OS.get_cmdline_user_args()[0]
	var total := 0
	var failed := 0
	for file: String in DirAccess.get_files_at("res://tests"):
		if not file.begins_with("test_") or not file.ends_with(".gd") or file == "test_case.gd":
			continue
		var script := load("res://tests/" + file) as GDScript
		if script == null or not script.can_instantiate():
			printerr("FALLO %s: el script no compila" % file)
			failed += 1
			continue
		for method: Dictionary in script.get_script_method_list():
			var method_name: String = method.name
			var label := "%s.%s" % [file.get_basename(), method_name]
			if not method_name.begins_with("test_") or (filter != "" and not label.contains(filter)):
				continue
			var case := script.new() as TestCase
			case.tree = get_tree()
			@warning_ignore("redundant_await")
			await case.call(method_name)
			total += 1
			case.failures.append_array(catcher.take())
			if case.failures.is_empty():
				print("ok    ", label)
			else:
				failed += 1
				for failure: String in case.failures:
					printerr("FALLO %s: %s" % [label, failure])
	OS.remove_logger(catcher)
	print("%d pruebas, %d fallos" % [total, failed])
	get_tree().quit(1 if failed > 0 or total == 0 else 0)
