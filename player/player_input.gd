class_name PlayerInput
extends RefCounted
## Entrada de un tick. El juego la lee de los mandos y las pruebas la escriben a mano.
## Cada pulsación se recuerda unos ticks hasta que la simulación la usa (GDD 2e).
## El movimiento no lleva buffer: se lee en cada tick.

enum Action { FOCUS, FAN, BRAKE, BOMB }

const BUFFER_TICKS := 6
const ACTION_NAMES: Array[StringName] = [&"shot_focus", &"shot_fan", &"brake", &"bomb"]

var move := Vector2.ZERO

var _held: Array[bool] = [false, false, false, false]
## Ticks que le quedan a cada pulsación pendiente. 0 significa que no hay ninguna.
var _buffer: Array[int] = [0, 0, 0, 0]
## Orden de llegada, para saber cuál se pulsó la última.
var _order: Array[int] = [0, 0, 0, 0]
var _press_count := 0


## Se llama una vez por tick, antes de leer los mandos.
func begin_tick() -> void:
	for i: int in _buffer.size():
		_buffer[i] = maxi(_buffer[i] - 1, 0)


func read_devices() -> void:
	move = Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	for i: int in ACTION_NAMES.size():
		if Input.is_action_just_pressed(ACTION_NAMES[i]):
			press(i as Action)
		_held[i] = Input.is_action_pressed(ACTION_NAMES[i])


func press(action: Action) -> void:
	_press_count += 1
	_held[action] = true
	_buffer[action] = BUFFER_TICKS
	_order[action] = _press_count


func release(action: Action) -> void:
	_held[action] = false


func is_pending(action: Action) -> bool:
	return _buffer[action] > 0


func is_active(action: Action) -> bool:
	return _held[action] or _buffer[action] > 0


func consume(action: Action) -> void:
	_buffer[action] = 0


func pressed_after(action: Action, other: Action) -> bool:
	return _order[action] > _order[other]


func clear() -> void:
	move = Vector2.ZERO
	_held.fill(false)
	_buffer.fill(0)
