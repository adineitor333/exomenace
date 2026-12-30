extends TestCase

const FOCUS := PlayerInput.Action.FOCUS
const FAN := PlayerInput.Action.FAN


func _loop() -> GameLoop:
	var loop := (load("res://sim/game_loop.tscn") as PackedScene).instantiate() as GameLoop
	loop.automatic = false
	tree.root.add_child(loop)
	return loop


func _step(loop: GameLoop, ticks := 1) -> void:
	for i: int in ticks:
		loop.input.begin_tick()
		loop.step()


func test_nothing_is_fired_without_input() -> void:
	var loop := _loop()
	_step(loop, 30)
	check_eq(loop.bullets.player.count, 0, "disparos")
	loop.free()


func test_focus_goes_straight_up() -> void:
	var loop := _loop()
	loop.input.press(FOCUS)
	_step(loop)
	check_eq(loop.bullets.player.count, loop.shooter.focus.bolts, "proyectiles")
	for i: int in loop.bullets.player.count:
		check_near(loop.bullets.player.velocities[i].x, 0.0, "sin desvío")
		check(loop.bullets.player.velocities[i].y < 0.0, "hacia arriba")
	loop.free()


func test_fan_opens_symmetrically() -> void:
	var loop := _loop()
	loop.input.press(FAN)
	_step(loop)
	var shots := loop.bullets.player
	check_eq(shots.count, loop.shooter.fan.bolts, "proyectiles")
	check_near(shots.velocities[0].x, -shots.velocities[shots.count - 1].x, "simetría", 0.01)
	check(shots.velocities[0].x < -100.0, "abre hacia la izquierda")
	loop.free()


func test_last_pressed_wins_and_the_other_returns_on_release() -> void:
	var loop := _loop()
	var focus := loop.shooter.focus
	var fan := loop.shooter.fan
	loop.input.press(FOCUS)
	_step(loop)
	loop.input.press(FAN)
	loop.bullets.clear()
	_step(loop, focus.interval_ticks)
	check_eq(loop.bullets.player.count, fan.bolts, "manda el abanico")
	loop.input.release(FAN)
	loop.bullets.clear()
	_step(loop, fan.interval_ticks)
	check_eq(loop.bullets.player.count, focus.bolts, "vuelve el enfocado")
	loop.free()


func test_short_tap_during_cooldown_is_remembered() -> void:
	var loop := _loop()
	loop.input.press(FOCUS)
	_step(loop, 2)
	loop.bullets.clear()
	loop.input.press(FAN)
	loop.input.release(FAN)
	_step(loop, loop.shooter.focus.interval_ticks - 1)
	check_eq(loop.bullets.player.count, loop.shooter.fan.bolts, "el toque corto dispara")
	loop.free()


func test_press_is_forgotten_after_the_buffer() -> void:
	var input := PlayerInput.new()
	input.press(PlayerInput.Action.BOMB)
	input.release(PlayerInput.Action.BOMB)
	for i: int in PlayerInput.BUFFER_TICKS - 1:
		input.begin_tick()
	check(input.is_pending(PlayerInput.Action.BOMB), "se recuerda")
	input.begin_tick()
	check(not input.is_pending(PlayerInput.Action.BOMB), "se olvida")


func test_balance_focus_beats_fan() -> void:
	var focus := load("res://data/player/shot_focus.tres") as ShotDef
	var fan := load("res://data/player/shot_fan.tres") as ShotDef
	check_near(focus.damage_per_second(), 40.0, "daño del enfocado (GDD 5a)")
	check(fan.damage_per_second() < focus.damage_per_second(),
			"el abanico hace menos daño aunque acierte entero")


func test_cadence() -> void:
	var loop := _loop()
	loop.input.press(FOCUS)
	var fired := 0
	for i: int in 60:
		loop.bullets.clear()
		_step(loop)
		fired += loop.bullets.player.count
	check_eq(fired, 20, "10 salvas de 2 en un segundo")
	loop.free()
