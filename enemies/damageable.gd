class_name Damageable
extends Node2D
## Cualquier cosa que recibe disparos: un círculo con vida. Los enemigos del Hito 2
## y las partes de los bosses parten de aquí.

enum Size { SMALL, LARGE, MINIBOSS, BOSS }

@export var size := Size.SMALL
@export var max_hp := 8.0
@export var radius := 7.0

var hp := 0.0


func _ready() -> void:
	revive()


func is_alive() -> bool:
	return hp > 0.0


func revive() -> void:
	hp = max_hp
	visible = true


## Un tick de comportamiento. Se llama también a los que están muertos.
func tick(_loop: GameLoop) -> void:
	pass


## Devuelve true si este daño lo ha matado.
func take_damage(amount: float) -> bool:
	if not is_alive():
		return false
	hp = maxf(hp - amount, 0.0)
	if is_alive():
		return false
	visible = false
	Events.enemy_killed.emit(self)
	return true
