extends TestCase


func _pool(capacity: int) -> BulletPool:
	var pool := BulletPool.new()
	pool.rotate_sprites = true
	pool.setup(capacity, BulletManager.ENEMY_SPRITES)
	return pool


func test_bullet_moves_at_its_speed() -> void:
	var pool := _pool(4)
	pool.spawn(Vector2(100, 100), Vector2(60, -30), 3.0, 1.0, 0)
	for i: int in 60:
		pool.move()
	check(pool.positions[0].is_equal_approx(Vector2(160, 70)), "posición %s" % pool.positions[0])
	pool.free()


func test_full_pool_rejects_new_bullets() -> void:
	var pool := _pool(2)
	check(pool.spawn(Vector2.ZERO, Vector2.ZERO, 3.0, 1.0, 0), "primera")
	check(pool.spawn(Vector2.ZERO, Vector2.ZERO, 3.0, 1.0, 0), "segunda")
	check(not pool.spawn(Vector2.ZERO, Vector2.ZERO, 3.0, 1.0, 0), "la tercera no cabe")
	check_eq(pool.count, 2, "cuenta")
	pool.free()


func test_remove_moves_last_bullet_with_all_its_data() -> void:
	var pool := _pool(4)
	pool.spawn(Vector2(10, 10), Vector2(1, 0), 1.0, 1.0, 0, 0)
	pool.spawn(Vector2(20, 20), Vector2(2, 0), 2.0, 2.0, 1, 1)
	pool.spawn(Vector2(30, 30), Vector2(0, 3), 3.0, 3.0, 2, 2)
	pool.remove(0)
	check_eq(pool.count, 2, "cuenta")
	check_eq(pool.positions[0], Vector2(30, 30), "posición")
	check_eq(pool.velocities[0], Vector2(0, 3), "velocidad")
	check_eq(pool.radii[0], 3.0, "radio")
	check_eq(pool.damages[0], 3.0, "daño")
	check_eq(pool.types[0], 2, "tipo")
	check_eq(pool.depths[0], 2, "profundidad")
	check_eq(pool._buffer[BulletPool.X], 30.0, "x dibujada")
	check_eq(pool._buffer[BulletPool.FRAME], 2.0, "imagen dibujada")
	check_eq(pool._buffer[5], -1.0, "giro dibujado")
	pool.free()


func test_bullets_leaving_the_area_disappear() -> void:
	var pool := _pool(8)
	for direction: Vector2 in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
		pool.spawn(PlayField.SIZE / 2, direction * 140.0, 3.0, 1.0, 0)
	pool.spawn(PlayField.SIZE / 2, Vector2.ZERO, 3.0, 1.0, 1)
	for i: int in 200:
		pool.move()
	check_eq(pool.count, 1, "solo queda la quieta")
	check_eq(pool.types[0], 1, "es la quieta")
	pool.free()


func test_drawn_position_follows_simulation_after_removals() -> void:
	var pool := _pool(300)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for i: int in 300:
		pool.spawn(Vector2(rng.randf() * 270, rng.randf() * 360),
				Vector2.from_angle(rng.randf() * TAU) * 140.0, 3.0, 1.0, 0)
	for i: int in 90:
		pool.move()
	check(pool.count > 0 and pool.count < 300, "han salido algunas")
	for i: int in pool.count:
		var o := i * BulletPool.STRIDE
		check_eq(Vector2(pool._buffer[o + BulletPool.X], pool._buffer[o + BulletPool.Y]),
				pool.positions[i], "bala %d" % i)
	pool.free()


func test_find_hit_uses_both_radii() -> void:
	var pool := _pool(2)
	pool.spawn(Vector2(100, 100), Vector2.ZERO, 3.0, 1.0, 0)
	check_eq(Collision.find_hit(pool, Vector2(106.1, 100), 3.0), -1, "a 6,1 px no toca")
	check_eq(Collision.find_hit(pool, Vector2(105.9, 100), 3.0), 0, "a 5,9 px toca")
	pool.free()
