class_name ErrorCatcher
extends Logger
## Recoge los errores del motor para que un error de script haga fallar la prueba.

var _mutex := Mutex.new()
var _errors: PackedStringArray = []


func _log_error(_function: String, file: String, line: int, code: String, rationale: String,
		_editor_notify: bool, error_type: int, _backtraces: Array[ScriptBacktrace]) -> void:
	if error_type == ERROR_TYPE_WARNING:
		return
	_mutex.lock()
	_errors.append("%s (%s:%d)" % [rationale if rationale != "" else code, file, line])
	_mutex.unlock()


func take() -> PackedStringArray:
	_mutex.lock()
	var result := _errors.duplicate()
	_errors.clear()
	_mutex.unlock()
	return result
