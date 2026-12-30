class_name TestCase
extends RefCounted
## Base de las pruebas. Cada método que empieza por "test_" se ejecuta solo.

var tree: SceneTree
var failures: PackedStringArray = []


func check(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)


func check_eq(actual: Variant, expected: Variant, message: String) -> void:
	check(actual == expected, "%s: esperado %s, obtenido %s" % [message, expected, actual])


func check_near(actual: float, expected: float, message: String, tolerance := 0.001) -> void:
	check(absf(actual - expected) <= tolerance,
			"%s: esperado %s, obtenido %s" % [message, expected, actual])
