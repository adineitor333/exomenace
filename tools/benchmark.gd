extends Node2D
## Mide el peor caso del GDD 6b: 1500 balas enemigas y 300 del jugador, todas vivas.
## Mide CPU por tick (mover, chocar y preparar el dibujo) y fotogramas por segundo.
## Con "-- --quit" guarda el resultado y se cierra solo.

const WARMUP_TICKS := 60
const MEASURE_TICKS := 600
const TARGET_MS := 6.0
const TARGET_FPS := 60.0
const TARGETS := 14

@onready var _bullets: BulletManager = $BulletManager
@onready var _label: Label = $Label

var _rng := RandomNumberGenerator.new()
var _ticks := 0
var _samples: PackedFloat64Array = []
var _frames := 0
var _start_usec := 0
var _hits := 0


func _ready() -> void:
	_rng.seed = 1
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	_label.text = "Midiendo..."


func _process(_delta: float) -> void:
	if _start_usec > 0:
		_frames += 1


func _physics_process(_delta: float) -> void:
	_fill()
	var start := Time.get_ticks_usec()
	_bullets.tick()
	if Collision.find_hit(_bullets.enemy, Vector2(-500, -500), 3.0) >= 0:
		_hits += 1
	for i: int in TARGETS:
		# Blancos fuera de la pantalla: se recorren todos los disparos sin gastar ninguno.
		if Collision.find_hit(_bullets.player, Vector2(-500 - i, -500), 8.0) >= 0:
			_hits += 1
	_bullets.enemy.upload()
	_bullets.player.upload()
	var elapsed := (Time.get_ticks_usec() - start) / 1000.0
	_ticks += 1
	if _ticks == WARMUP_TICKS:
		_start_usec = Time.get_ticks_usec()
	elif _ticks > WARMUP_TICKS:
		_samples.append(elapsed)
	if _samples.size() == MEASURE_TICKS:
		_finish()


func _fill() -> void:
	while _bullets.enemy.count < BulletManager.MAX_ENEMY:
		var velocity := Vector2.from_angle(_rng.randf() * TAU) * _rng.randf_range(60.0, 140.0)
		_bullets.spawn_enemy(_random_point(), velocity, 3.0,
				_rng.randi_range(0, 2) as BulletManager.EnemyType)
	while _bullets.player.count < BulletManager.MAX_PLAYER:
		_bullets.spawn_player(_random_point(), Vector2(0, -480), 3.0, 1.0,
				_rng.randi_range(0, 2) as BulletManager.PlayerType)


func _random_point() -> Vector2:
	return Vector2(_rng.randf() * PlayField.SIZE.x, _rng.randf() * PlayField.SIZE.y)


func _finish() -> void:
	set_physics_process(false)
	var fps := _frames / ((Time.get_ticks_usec() - _start_usec) / 1000000.0)
	_samples.sort()
	var total := 0.0
	for sample: float in _samples:
		total += sample
	var average := total / _samples.size()
	var p99 := _samples[int(_samples.size() * 0.99)]
	var passed := p99 < TARGET_MS and fps >= TARGET_FPS
	var report := "\n".join([
		"RENDIMIENTO: %s" % ("CUMPLE" if passed else "NO CUMPLE"),
		"Balas: %d enemigas + %d del jugador" % [_bullets.enemy.count, _bullets.player.count],
		"CPU por tick: media %.2f ms, p99 %.2f ms, peor %.2f ms" % [average, p99, _samples[-1]],
		"Objetivo: p99 por debajo de %.0f ms y %.0f FPS" % [TARGET_MS, TARGET_FPS],
		"FPS sin límite: %.0f" % fps,
		"Procesador: %s" % OS.get_processor_name(),
		"Gráfica: %s" % RenderingServer.get_video_adapter_name(),
		"Versión: %s, %s" % [Engine.get_version_info().string, "depuración" if OS.is_debug_build() else "final"],
	])
	print(report)
	var file := FileAccess.open("user://benchmark.txt", FileAccess.WRITE)
	if file != null:
		file.store_string(report + "\n")
	_label.text = report + "\n\nEsc: volver al juego"
	if "--quit" in OS.get_cmdline_user_args():
		get_tree().quit(0 if passed else 1)


func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel"):
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED)
		get_tree().change_scene_to_file("res://nodes/practice/practice.tscn")
