extends TestCase


func test_internal_resolution() -> void:
	check_eq(ProjectSettings.get_setting("display/window/size/viewport_width"), 640, "ancho")
	check_eq(ProjectSettings.get_setting("display/window/size/viewport_height"), 360, "alto")


func test_integer_scaling() -> void:
	check_eq(ProjectSettings.get_setting("display/window/stretch/mode"), "viewport", "modo")
	check_eq(ProjectSettings.get_setting("display/window/stretch/scale_mode"), "integer", "escala")
