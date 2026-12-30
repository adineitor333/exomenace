extends TestCase

const DIR := "user://test_placeholders"


func _clean() -> void:
	DirAccess.make_dir_recursive_absolute(DIR)
	for file: String in DirAccess.get_files_at(DIR):
		DirAccess.remove_absolute(DIR.path_join(file))


func test_creates_every_sprite_with_its_size() -> void:
	_clean()
	var factory := PlaceholderFactory.new()
	check_eq(factory.generate(DIR), OK, "generar")
	check_eq(factory.created.size(), PlaceholderFactory.SPRITES.size(), "sprites creados")
	for sprite: String in PlaceholderFactory.SPRITES:
		var image := Image.load_from_file(DIR.path_join(sprite + ".png"))
		check_eq(image.get_size(), PlaceholderFactory.SPRITES[sprite], sprite)
		check(not image.is_invisible(), sprite + " no debe estar vacío")
	_clean()


func test_never_overwrites_existing_art() -> void:
	_clean()
	var factory := PlaceholderFactory.new()
	factory.generate(DIR)
	var path := DIR.path_join("nave.png")
	var custom := Image.create_empty(24, 24, false, Image.FORMAT_RGBA8)
	custom.fill(Color.CYAN)
	custom.save_png(path)
	var before := FileAccess.get_file_as_bytes(path)
	DirAccess.remove_absolute(DIR.path_join("enemigo_dron.png"))
	factory.generate(DIR)
	check(FileAccess.get_file_as_bytes(path) == before, "el PNG modificado debe quedar igual")
	check_eq(factory.created, PackedStringArray(["enemigo_dron"]), "solo se crea el que falta")
	_clean()


func test_project_has_every_sprite() -> void:
	for sprite: String in PlaceholderFactory.SPRITES:
		check(ResourceLoader.exists("res://assets/sprites/%s.png" % sprite), "falta " + sprite)
