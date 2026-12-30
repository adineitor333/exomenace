extends Node2D
## Campo de pruebas del Hito 1: blancos que disparan y reaparecen.

var _firing := true

@onready var _loop: GameLoop = $GameLoop


func _ready() -> void:
	for x: float in [45.0, 105.0, 165.0, 225.0]:
		_add("enemigo_dron", Damageable.Size.SMALL, 8, 7, Vector2(x, 135),
				PracticeDummy.Attack.AIMED, 120, 25)
	_add("enemigo_torreta", Damageable.Size.LARGE, 120, 14, Vector2(34, 60),
			PracticeDummy.Attack.RING, 110)
	_add("miniboss_prensa", Damageable.Size.MINIBOSS, 1200, 26, Vector2(235, 55),
			PracticeDummy.Attack.FAN, 95)
	_add("boss_mundo_1", Damageable.Size.BOSS, 2400, 40, Vector2(135, 58),
			PracticeDummy.Attack.SPIRAL, 9)


func _add(sprite: String, size: Damageable.Size, hp: float, radius: float, at: Vector2,
		attack: PracticeDummy.Attack, interval: int, sway := 0.0) -> void:
	var dummy := PracticeDummy.new()
	dummy.size = size
	dummy.max_hp = hp
	dummy.radius = radius
	dummy.position = at
	dummy.attack = attack
	dummy.attack_interval = interval
	dummy.sway = sway
	var image := Sprite2D.new()
	image.texture = load("res://assets/sprites/%s.png" % sprite)
	image.show_behind_parent = true
	dummy.add_child(image)
	_loop.add_enemy(dummy)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"restart") and _loop.is_over:
		_loop.restart()
	var key := event as InputEventKey
	if key == null or not key.pressed or key.echo:
		return
	if key.physical_keycode == KEY_F2:
		_firing = not _firing
		for dummy: Damageable in _loop.enemies:
			(dummy as PracticeDummy).firing = _firing
	elif key.physical_keycode == KEY_F3:
		get_tree().change_scene_to_file.call_deferred("res://tools/benchmark.tscn")
