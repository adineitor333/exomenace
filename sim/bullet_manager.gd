class_name BulletManager
extends Node
## Dueño de las balas enemigas y de los disparos del jugador (GDD 6b).
## Los dos grupos son nodos separados porque la nave se dibuja entre medias (GDD 6c).

enum EnemyType { PINK, ORANGE, RED }
enum PlayerType { BLUE, GREEN, PURPLE }

const MAX_ENEMY := 1500
const MAX_PLAYER := 300

const ENEMY_SPRITES: Array[Texture2D] = [
	preload("res://assets/sprites/bala_enemiga_rosa.png"),
	preload("res://assets/sprites/bala_enemiga_naranja.png"),
	preload("res://assets/sprites/bala_enemiga_roja.png"),
]
const PLAYER_SPRITES: Array[Texture2D] = [
	preload("res://assets/sprites/bala_jugador_azul.png"),
	preload("res://assets/sprites/bala_jugador_verde.png"),
	preload("res://assets/sprites/bala_jugador_morada.png"),
]

@export var enemy: BulletPool
@export var player: BulletPool

var _limit_warned := false


func _ready() -> void:
	enemy.setup(MAX_ENEMY, ENEMY_SPRITES)
	player.setup(MAX_PLAYER, PLAYER_SPRITES)


func spawn_enemy(at: Vector2, velocity: Vector2, radius: float, type: EnemyType) -> bool:
	var spawned := enemy.spawn(at, velocity, radius, 1.0, type)
	if not spawned and not _limit_warned:
		_limit_warned = true
		print("Aviso: tope de %d balas enemigas; el patrón no emite." % MAX_ENEMY)
	return spawned


func spawn_player(at: Vector2, velocity: Vector2, radius: float, damage: float,
		type: PlayerType, depth := 0) -> bool:
	return player.spawn(at, velocity, radius, damage, type, depth)


func tick() -> void:
	enemy.move()
	player.move()


func clear() -> void:
	enemy.clear()
	player.clear()
	_limit_warned = false
