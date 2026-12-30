class_name Ship
extends Node2D
## La nave: movimiento, freno e invulnerabilidad. Solo se mueve cuando GameLoop llama a tick().

const BLINK_TICKS := 4
const SPAWN := Vector2(135.0, 310.0)

@export var def: ShipDef

var braking := false
var invulnerable_ticks := 0

@onready var _hitbox: Sprite2D = $Hitbox
@onready var _sprite: Sprite2D = $Sprite


func _ready() -> void:
	reset()


func reset() -> void:
	position = SPAWN
	braking = false
	invulnerable_ticks = 0


func tick(input: PlayerInput) -> void:
	invulnerable_ticks = maxi(invulnerable_ticks - 1, 0)
	braking = input.is_active(PlayerInput.Action.BRAKE)
	input.consume(PlayerInput.Action.BRAKE)
	var speed := def.brake_speed if braking else def.speed
	position = PlayField.clamp_point(
			position + input.move.limit_length() * speed * PlayField.TICK, def.border_margin)


func is_vulnerable() -> bool:
	return invulnerable_ticks == 0


func _process(_delta: float) -> void:
	_hitbox.visible = braking
	_sprite.visible = (invulnerable_ticks / BLINK_TICKS) % 2 == 0
