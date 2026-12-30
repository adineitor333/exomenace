class_name PracticeDummy
extends Damageable
## Blanco del campo de pruebas. Provisional: los enemigos de verdad llegan en T08 y T09.

enum Attack { AIMED, RING, FAN, SPIRAL }

const RESPAWN_TICKS := 150
const BAR_COLOR := Color("c9b458")

@export var attack := Attack.AIMED
@export var attack_interval := 90
@export var bullet_speed := 90.0
@export var sway := 0.0

var firing := true

var _home := Vector2.ZERO
var _age := 0
var _dead_ticks := 0


func _ready() -> void:
	super()
	_home = position


func revive() -> void:
	super()
	_dead_ticks = 0


func tick(loop: GameLoop) -> void:
	_age += 1
	position.x = _home.x + sin(_age / 60.0) * sway
	if not is_alive():
		_dead_ticks += 1
		if _dead_ticks >= RESPAWN_TICKS:
			revive()
		return
	if firing and _age % attack_interval == 0:
		_attack(loop)


func _attack(loop: GameLoop) -> void:
	var aim := position.angle_to_point(loop.ship.position)
	match attack:
		Attack.AIMED:
			_fire(loop, aim, BulletManager.EnemyType.PINK)
		Attack.RING:
			for i: int in 12:
				_fire(loop, TAU * i / 12.0, BulletManager.EnemyType.ORANGE)
		Attack.FAN:
			for i: int in 5:
				_fire(loop, aim + deg_to_rad(12.0 * (i - 2)), BulletManager.EnemyType.RED)
		Attack.SPIRAL:
			for i: int in 2:
				_fire(loop, _age * 0.035 + PI * i, BulletManager.EnemyType.PINK)


func _fire(loop: GameLoop, angle: float, type: BulletManager.EnemyType) -> void:
	loop.bullets.spawn_enemy(position, Vector2.from_angle(angle) * bullet_speed, 3.0, type)


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	var width := radius * 2.0
	var at := Vector2(-radius, -radius - 6.0)
	draw_rect(Rect2(at, Vector2(width, 2)), Color("2a303a"))
	draw_rect(Rect2(at, Vector2(ceilf(width * hp / max_hp), 2)), BAR_COLOR)
