class_name GameLoop
extends Node2D
## Avanza la simulación a 60 ticks por segundo y llama a cada sistema en orden fijo (GDD 6b).
## Las pruebas ponen `automatic` a false y llaman a step() a mano.

var automatic := true
var input := PlayerInput.new()

@onready var ship: Ship = $Ship
@onready var shooter: Shooter = $Shooter
@onready var bullets: BulletManager = $BulletManager


func _physics_process(_delta: float) -> void:
	if not automatic:
		return
	input.begin_tick()
	input.read_devices()
	step()


## Un tick: nave, enemigos, patrones, balas, colisiones, efectos y limpieza.
func step() -> void:
	ship.tick(input)
	shooter.tick(input, ship.position, bullets)
	bullets.tick()
