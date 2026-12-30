class_name Ship
extends Node2D
## La nave: movimiento y freno. Solo se mueve cuando GameLoop llama a tick().

const SPAWN := Vector2(135.0, 310.0)

@export var def: ShipDef

var braking := false

@onready var _hitbox: Sprite2D = $Hitbox


func _ready() -> void:
	reset()


func reset() -> void:
	position = SPAWN
	braking = false


func tick(input: PlayerInput) -> void:
	braking = input.is_active(PlayerInput.Action.BRAKE)
	input.consume(PlayerInput.Action.BRAKE)
	var speed := def.brake_speed if braking else def.speed
	position = PlayField.clamp_point(
			position + input.move.limit_length() * speed * PlayField.TICK, def.border_margin)


func _process(_delta: float) -> void:
	_hitbox.visible = braking
