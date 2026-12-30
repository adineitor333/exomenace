extends CanvasLayer
## Panel provisional del campo de pruebas. El HUD definitivo llega en T14.

const HELP := """Flechas: mover
Z: enfocado
X: abanico
Shift: freno
C: bomba

F2: fuego enemigo sí/no
F3: medir rendimiento"""

@export var loop: GameLoop

@onready var _status: Label = $Status
@onready var _help: Label = $Help
@onready var _flash: ColorRect = $Flash
@onready var _game_over: Label = $GameOver


func _ready() -> void:
	_help.text = HELP
	Events.bomb_used.connect(_flash_bomb)


func _process(_delta: float) -> void:
	_status.text = "Vidas: %d\nIntegridad: %d/%d\nBombas: %d\n\nBalas: %d\nFPS: %d" % [
		RunState.lives, RunState.integrity, RunState.max_integrity, RunState.bombs,
		loop.bullets.enemy.count, Engine.get_frames_per_second()]
	_game_over.visible = loop.is_over


## Destello suave que confirma la bomba. La explosión de verdad llega en T16.
func _flash_bomb() -> void:
	_flash.color.a = 0.3
	create_tween().tween_property(_flash, "color:a", 0.0, 0.3)
