class_name Collision
extends RefCounted
## Choques entre círculos (GDD 6b).


## Índice de una bala que toca el círculo, o -1.
static func find_hit(pool: BulletPool, center: Vector2, radius: float) -> int:
	var positions := pool.positions
	var radii := pool.radii
	for i: int in pool.count:
		var reach := radii[i] + radius
		if positions[i].distance_squared_to(center) <= reach * reach:
			return i
	return -1


static func find_touching(targets: Array[Damageable], center: Vector2, radius: float) -> Damageable:
	for target: Damageable in targets:
		var reach := target.radius + radius
		if target.is_alive() and target.position.distance_squared_to(center) <= reach * reach:
			return target
	return null


## Aplica los disparos que tocan un blanco. Cada disparo se gasta en el primero que toca.
static func apply_shots(shots: BulletPool, targets: Array[Damageable]) -> void:
	var positions := shots.positions
	var radii := shots.radii
	for target: Damageable in targets:
		if not target.is_alive():
			continue
		var center := target.position
		for i: int in range(shots.count - 1, -1, -1):
			var reach := radii[i] + target.radius
			if positions[i].distance_squared_to(center) > reach * reach:
				continue
			var damage := shots.damages[i]
			shots.remove(i)
			if target.take_damage(damage):
				break
