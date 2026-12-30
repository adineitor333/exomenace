extends SceneTree
## godot --headless --path . --script res://tools/generate_placeholders.gd


func _init() -> void:
	var factory := PlaceholderFactory.new()
	var error := factory.generate("res://assets/sprites")
	print("Creados: %d. Respetados: %d." % [factory.created.size(), factory.skipped.size()])
	quit(0 if error == OK else 1)
