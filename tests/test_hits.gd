extends TestCase


func _loop() -> GameLoop:
	var loop := (load("res://sim/game_loop.tscn") as PackedScene).instantiate() as GameLoop
	loop.automatic = false
	tree.root.add_child(loop)
	return loop


func _target(loop: GameLoop, at: Vector2, hp := 8.0) -> Damageable:
	var target := Damageable.new()
	target.max_hp = hp
	target.position = at
	loop.add_enemy(target)
	return target


func _bullet(loop: GameLoop, offset := Vector2.ZERO) -> void:
	loop.bullets.spawn_enemy(loop.ship.position + offset, Vector2.ZERO, 3.0,
			BulletManager.EnemyType.PINK)


## Deja pasar la invulnerabilidad y da otro golpe.
func _hit_again(loop: GameLoop) -> void:
	for i: int in loop.ship.def.invulnerable_ticks:
		loop.step()
	_bullet(loop)
	loop.step()


func test_run_starts_with_the_gdd_values() -> void:
	var loop := _loop()
	check_eq([RunState.lives, RunState.integrity, RunState.bombs], [3, 2, 2], "inicio")
	loop.free()


func test_hit_takes_one_integrity() -> void:
	var loop := _loop()
	_bullet(loop)
	loop.step()
	check_eq([RunState.lives, RunState.integrity], [3, 1], "tras un golpe")
	loop.free()


func test_near_miss_does_not_hit() -> void:
	var loop := _loop()
	_bullet(loop, Vector2(6.5, 0))
	loop.step()
	check_eq(RunState.integrity, 2, "roza sin tocar la hitbox")
	loop.free()


func test_invulnerable_for_exactly_one_second() -> void:
	var loop := _loop()
	_bullet(loop)
	loop.step()
	_bullet(loop)
	for i: int in 59:
		loop.step()
	check_eq(RunState.integrity, 1, "protegida durante 59 ticks")
	loop.step()
	check_eq(RunState.lives, 2, "vulnerable en el tick 60")
	loop.free()


func test_hit_cancels_only_nearby_bullets() -> void:
	var loop := _loop()
	_bullet(loop)
	_bullet(loop, Vector2(0, -47))
	_bullet(loop, Vector2(0, -49))
	loop.step()
	check_eq(loop.bullets.enemy.count, 1, "solo queda la lejana")
	loop.free()


func test_losing_a_life_refills_integrity_and_keeps_bombs() -> void:
	var loop := _loop()
	RunState.bombs = 1
	_bullet(loop)
	loop.step()
	_hit_again(loop)
	check_eq([RunState.lives, RunState.integrity, RunState.bombs], [2, 2, 1], "tras dos golpes")
	loop.free()


func test_six_hits_end_the_run_and_restart_is_clean() -> void:
	var loop := _loop()
	_bullet(loop)
	loop.step()
	for i: int in 4:
		_hit_again(loop)
	check(not loop.is_over, "con cinco golpes sigue")
	_hit_again(loop)
	check(loop.is_over, "con seis termina")
	check_eq(RunState.lives, 0, "sin vidas")
	loop.restart()
	check(not loop.is_over, "vuelve a empezar")
	check_eq([RunState.lives, RunState.integrity, RunState.bombs], [3, 2, 2], "estado nuevo")
	check_eq(loop.bullets.enemy.count, 0, "sin balas de antes")
	check(loop.ship.is_vulnerable(), "sin invulnerabilidad de antes")
	loop.free()


func test_touching_an_enemy_is_a_hit() -> void:
	var loop := _loop()
	_target(loop, loop.ship.position)
	loop.step()
	check_eq(RunState.integrity, 1, "choque")
	loop.free()


func test_shot_damages_one_target_and_is_spent() -> void:
	var loop := _loop()
	var first := _target(loop, Vector2(100, 100))
	var second := _target(loop, Vector2(100, 100))
	loop.bullets.spawn_player(Vector2(100, 100), Vector2.ZERO, 3.0, 2.0,
			BulletManager.PlayerType.BLUE)
	loop.step()
	check_near(first.hp + second.hp, 14.0, "solo se daña uno")
	check_eq(loop.bullets.player.count, 0, "el disparo se gasta")
	loop.free()


func test_killed_enemy_stops_absorbing_shots() -> void:
	var loop := _loop()
	var target := _target(loop, Vector2(100, 100), 2.0)
	for i: int in 3:
		loop.bullets.spawn_player(Vector2(100, 100), Vector2.ZERO, 3.0, 2.0,
				BulletManager.PlayerType.BLUE)
	loop.step()
	check(not target.is_alive(), "muere")
	check_eq(loop.bullets.player.count, 2, "los demás disparos siguen")
	loop.free()
