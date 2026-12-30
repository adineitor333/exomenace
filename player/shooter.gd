class_name Shooter
extends Node
## Decide qué disparo sale en cada tick y lo pide al BulletManager (GDD 2b).
## Si se mantienen los dos botones, manda el último pulsado.

const MUZZLE := Vector2(0, -10)

@export var focus: ShotDef
@export var fan: ShotDef

var _cooldown := 0


func reset() -> void:
	_cooldown = 0


func tick(input: PlayerInput, ship_position: Vector2, bullets: BulletManager) -> void:
	_cooldown = maxi(_cooldown - 1, 0)
	if _cooldown > 0:
		return
	var use_focus := input.is_active(PlayerInput.Action.FOCUS)
	var use_fan := input.is_active(PlayerInput.Action.FAN)
	if use_focus and use_fan:
		use_focus = input.pressed_after(PlayerInput.Action.FOCUS, PlayerInput.Action.FAN)
	if use_focus:
		_fire(focus, ship_position, bullets)
		input.consume(PlayerInput.Action.FOCUS)
	elif use_fan:
		_fire(fan, ship_position, bullets)
		input.consume(PlayerInput.Action.FAN)


func _fire(shot: ShotDef, ship_position: Vector2, bullets: BulletManager) -> void:
	_cooldown = shot.interval_ticks
	for i: int in shot.bolts:
		# De -0,5 a 0,5 a lo ancho de la salva.
		var t := 0.0 if shot.bolts == 1 else float(i) / (shot.bolts - 1) - 0.5
		var direction := Vector2.UP.rotated(deg_to_rad(shot.spread_degrees * t))
		var offset := Vector2(t * shot.spacing * (shot.bolts - 1), 0)
		bullets.spawn_player(ship_position + MUZZLE + offset, direction * shot.speed,
				shot.radius, shot.damage, BulletManager.PlayerType.BLUE)
