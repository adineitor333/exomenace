class_name GameLoop
extends Node2D
## Avanza la simulación a 60 ticks por segundo y llama a cada sistema en orden fijo (GDD 6b).
## Las pruebas ponen `automatic` a false y llaman a step() a mano.

var automatic := true
var is_over := false
var input := PlayerInput.new()
var enemies: Array[Damageable] = []

@export var bomb: BombDef

var _bomb_cooldown := 0

@onready var ship: Ship = $Ship
@onready var shooter: Shooter = $Shooter
@onready var bullets: BulletManager = $BulletManager
@onready var _enemy_layer: Node2D = $Enemies


func _ready() -> void:
	restart()


func restart() -> void:
	RunState.start_run(ship.def)
	is_over = false
	_bomb_cooldown = 0
	input.clear()
	ship.reset()
	shooter.reset()
	bullets.clear()
	for enemy: Damageable in enemies:
		enemy.revive()


func add_enemy(enemy: Damageable) -> void:
	_enemy_layer.add_child(enemy)
	enemies.append(enemy)


func _physics_process(_delta: float) -> void:
	if not automatic:
		return
	input.begin_tick()
	input.read_devices()
	step()


## Un tick: nave, enemigos, patrones, balas, colisiones, efectos y limpieza.
func step() -> void:
	if is_over:
		return
	ship.tick(input)
	shooter.tick(input, ship.position, bullets)
	_tick_bomb()
	for enemy: Damageable in enemies:
		enemy.tick(self)
	bullets.tick()
	Collision.apply_shots(bullets.player, enemies)
	_check_ship_hit()


func _tick_bomb() -> void:
	_bomb_cooldown = maxi(_bomb_cooldown - 1, 0)
	if _bomb_cooldown > 0 or RunState.bombs <= 0 or not input.is_pending(PlayerInput.Action.BOMB):
		return
	input.consume(PlayerInput.Action.BOMB)
	_bomb_cooldown = bomb.cooldown_ticks
	RunState.bombs -= 1
	bullets.enemy.cancel_all()
	for enemy: Damageable in enemies:
		enemy.take_damage(bomb.damage_to(enemy))
	Events.bomb_used.emit()


func _check_ship_hit() -> void:
	if not ship.is_vulnerable():
		return
	var radius := ship.def.hitbox_radius
	var hit := Collision.find_hit(bullets.enemy, ship.position, radius) >= 0
	if not hit and ship.def.contact_hits:
		hit = Collision.find_touching(enemies, ship.position, radius) != null
	if hit:
		_hit_ship()


func _hit_ship() -> void:
	ship.invulnerable_ticks = ship.def.invulnerable_ticks
	bullets.enemy.cancel_in_radius(ship.position, ship.def.hit_cancel_radius)
	var result := RunState.take_hit()
	Events.ship_hit.emit()
	if result == RunState.HitResult.INTEGRITY_LOST:
		return
	Events.life_lost.emit()
	if result == RunState.HitResult.GAME_OVER:
		is_over = true
		Events.game_over.emit()
