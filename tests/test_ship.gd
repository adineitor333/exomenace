extends TestCase


func _ship() -> Ship:
	var ship := (load("res://player/ship.tscn") as PackedScene).instantiate() as Ship
	tree.root.add_child(ship)
	return ship


func test_ship_never_leaves_play_area() -> void:
	var ship := _ship()
	var input := PlayerInput.new()
	for direction: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		input.move = direction
		for i: int in 300:
			ship.tick(input)
			var inside := Rect2(Vector2.ZERO, PlayField.SIZE).encloses(
					Rect2(ship.position - Vector2(12, 12), Vector2(24, 24)))
			if not inside:
				check(false, "la nave se sale en %s" % ship.position)
				break
	ship.free()


func test_speed_with_and_without_brake() -> void:
	var ship := _ship()
	var input := PlayerInput.new()
	ship.position = Vector2(135, 180)
	input.move = Vector2.UP
	for i: int in 60:
		ship.tick(input)
	check_near(ship.position.y, 180.0 - 150.0, "un segundo sin freno", 0.01)
	ship.position = Vector2(135, 180)
	input.press(PlayerInput.Action.BRAKE)
	for i: int in 60:
		ship.tick(input)
	check_near(ship.position.y, 180.0 - 60.0, "un segundo con freno", 0.01)
	ship.free()


func test_diagonal_is_not_faster() -> void:
	var ship := _ship()
	var input := PlayerInput.new()
	ship.position = Vector2(135, 180)
	input.move = Vector2(1, 1)
	ship.tick(input)
	check_near(ship.position.distance_to(Vector2(135, 180)), 150.0 / 60.0, "diagonal")
	ship.free()


func test_brake_shows_hitbox() -> void:
	var ship := _ship()
	var input := PlayerInput.new()
	var hitbox := ship.get_node("Hitbox") as Sprite2D
	ship.tick(input)
	ship._process(0.0)
	check(not hitbox.visible, "sin freno no se ve")
	input.press(PlayerInput.Action.BRAKE)
	ship.tick(input)
	ship._process(0.0)
	check(hitbox.visible, "con freno se ve")
	input.release(PlayerInput.Action.BRAKE)
	ship.tick(input)
	ship._process(0.0)
	check(not hitbox.visible, "al soltar se oculta")
	ship.free()
