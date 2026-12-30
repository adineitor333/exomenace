extends TestCase

const BOMB := PlayerInput.Action.BOMB


func _loop() -> GameLoop:
	var loop := (load("res://sim/game_loop.tscn") as PackedScene).instantiate() as GameLoop
	loop.automatic = false
	tree.root.add_child(loop)
	return loop


func _target(loop: GameLoop, size: Damageable.Size) -> Damageable:
	var target := Damageable.new()
	target.size = size
	target.max_hp = 100.0
	target.position = Vector2(50, 50)
	loop.add_enemy(target)
	return target


func _step(loop: GameLoop, ticks := 1) -> void:
	for i: int in ticks:
		loop.input.begin_tick()
		loop.step()


func _press(loop: GameLoop) -> void:
	loop.input.press(BOMB)
	loop.input.release(BOMB)


func test_bomb_clears_every_enemy_bullet_and_keeps_player_shots() -> void:
	var loop := _loop()
	for i: int in 200:
		loop.bullets.spawn_enemy(Vector2(i, 20), Vector2.ZERO, 3.0, BulletManager.EnemyType.RED)
	loop.bullets.spawn_player(Vector2(200, 200), Vector2.ZERO, 3.0, 1.0,
			BulletManager.PlayerType.BLUE)
	_press(loop)
	_step(loop)
	check_eq(loop.bullets.enemy.count, 0, "balas enemigas")
	check_eq(loop.bullets.player.count, 1, "disparos propios")
	loop.free()


func test_bomb_damage_depends_on_size() -> void:
	var loop := _loop()
	var small := _target(loop, Damageable.Size.SMALL)
	var large := _target(loop, Damageable.Size.LARGE)
	var boss := _target(loop, Damageable.Size.BOSS)
	_press(loop)
	_step(loop)
	check(not small.is_alive(), "el pequeño muere")
	check_near(large.hp, 75.0, "grande")
	check_near(boss.hp, 92.0, "boss")
	loop.free()


func test_bomb_respects_the_counter() -> void:
	var loop := _loop()
	var boss := _target(loop, Damageable.Size.BOSS)
	for i: int in 4:
		_press(loop)
		_step(loop, loop.bomb.cooldown_ticks)
	check_eq(RunState.bombs, 0, "no baja de cero")
	check_near(boss.hp, 84.0, "solo estallan dos")
	loop.free()


func test_holding_the_button_uses_one_bomb() -> void:
	var loop := _loop()
	loop.input.press(BOMB)
	_step(loop, 120)
	check_eq(RunState.bombs, 1, "una pulsación, una bomba")
	loop.free()


func test_double_tap_does_not_waste_a_bomb() -> void:
	var loop := _loop()
	_press(loop)
	_step(loop, 4)
	_press(loop)
	_step(loop, 60)
	check_eq(RunState.bombs, 1, "el doble toque gasta una")
	loop.free()


func test_bomb_saves_from_a_bullet_arriving_the_same_tick() -> void:
	var loop := _loop()
	loop.bullets.spawn_enemy(loop.ship.position, Vector2.ZERO, 3.0, BulletManager.EnemyType.RED)
	_press(loop)
	_step(loop)
	check_eq(RunState.integrity, 2, "la bomba llega antes que el golpe")
	loop.free()
