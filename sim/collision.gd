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
