class_name BulletPool
extends MultiMeshInstance2D
## Un grupo de balas guardadas como datos, sin nodos (GDD 6b).
## Las balas vivas ocupan siempre los índices 0..count-1. Al borrar una, la última ocupa
## su hueco: quien recorra las balas y borre debe ir de la última a la primera.

## Floats por bala en el búfer del MultiMesh: 8 de transformación y 4 de datos propios.
const STRIDE := 12
const X := 3
const Y := 7
const FRAME := 8
const SPRITE_SIZE := 8
## Una bala desaparece cuando se ha salido del todo del área de juego.
const OFFSCREEN_MARGIN := 8.0

const SHADER := preload("res://sim/bullet.gdshader")

## Gira cada sprite hacia donde va la bala. Las balas enemigas son redondas y, giradas a
## esta resolución, se ven dentadas.
@export var rotate_sprites := false

var capacity := 0
var count := 0
var positions: PackedVector2Array = []
## En píxeles por segundo.
var velocities: PackedVector2Array = []
var radii: PackedFloat32Array = []
var damages: PackedFloat32Array = []
var types: PackedInt32Array = []
## Saltos desde el disparo que la originó (GDD 4b).
var depths: PackedInt32Array = []

var _buffer: PackedFloat32Array = []


## `sprites` es la lista de imágenes de 8 × 8. El tipo de cada bala es su índice.
func setup(new_capacity: int, sprites: Array[Texture2D]) -> void:
	capacity = new_capacity
	count = 0
	positions.resize(capacity)
	velocities.resize(capacity)
	radii.resize(capacity)
	damages.resize(capacity)
	types.resize(capacity)
	depths.resize(capacity)
	_buffer.resize(capacity * STRIDE)

	var quad := QuadMesh.new()
	quad.size = Vector2(SPRITE_SIZE, -SPRITE_SIZE)
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_2D
	multimesh.use_custom_data = true
	multimesh.mesh = quad
	multimesh.instance_count = capacity
	multimesh.visible_instance_count = 0
	texture = _build_atlas(sprites)
	var shader_material := ShaderMaterial.new()
	shader_material.shader = SHADER
	shader_material.set_shader_parameter("frames", float(sprites.size()))
	material = shader_material


## Devuelve false si no queda sitio.
func spawn(at: Vector2, velocity: Vector2, radius: float, damage: float, type: int,
		depth := 0) -> bool:
	if count >= capacity:
		return false
	var i := count
	count += 1
	positions[i] = at
	velocities[i] = velocity
	radii[i] = radius
	damages[i] = damage
	types[i] = type
	depths[i] = depth
	# Los sprites se dibujan mirando hacia arriba.
	var up := Vector2.UP
	if rotate_sprites and velocity != Vector2.ZERO:
		up = velocity.normalized()
	var o := i * STRIDE
	_buffer[o] = -up.y
	_buffer[o + 1] = -up.x
	_buffer[o + X] = at.x
	_buffer[o + 4] = up.x
	_buffer[o + 5] = -up.y
	_buffer[o + Y] = at.y
	_buffer[o + FRAME] = type
	return true


func remove(i: int) -> void:
	count -= 1
	if i == count:
		return
	positions[i] = positions[count]
	velocities[i] = velocities[count]
	radii[i] = radii[count]
	damages[i] = damages[count]
	types[i] = types[count]
	depths[i] = depths[count]
	var to := i * STRIDE
	var from := count * STRIDE
	for offset: int in FRAME + 1:
		_buffer[to + offset] = _buffer[from + offset]


func clear() -> void:
	count = 0


## Mueve todas las balas un tick y borra las que se han salido.
func move() -> void:
	var area := Rect2(Vector2.ZERO, PlayField.SIZE).grow(OFFSCREEN_MARGIN)
	var tick := PlayField.TICK
	var o := count * STRIDE
	for i: int in range(count - 1, -1, -1):
		o -= STRIDE
		var p := positions[i] + velocities[i] * tick
		if area.has_point(p):
			positions[i] = p
			_buffer[o + X] = p.x
			_buffer[o + Y] = p.y
		else:
			remove(i)


## Borra las balas cuyo centro está dentro del círculo. Devuelve cuántas eran.
func cancel_in_radius(center: Vector2, radius: float) -> int:
	var limit := radius * radius
	var before := count
	for i: int in range(count - 1, -1, -1):
		if positions[i].distance_squared_to(center) <= limit:
			remove(i)
	return before - count


func cancel_all() -> int:
	var cancelled := count
	count = 0
	return cancelled


func _process(_delta: float) -> void:
	upload()


## Envía el estado a la tarjeta gráfica. No cambia la simulación.
func upload() -> void:
	if count > 0:
		multimesh.buffer = _buffer
	multimesh.visible_instance_count = count


func _build_atlas(sprites: Array[Texture2D]) -> ImageTexture:
	var atlas := Image.create_empty(
			SPRITE_SIZE * sprites.size(), SPRITE_SIZE, false, Image.FORMAT_RGBA8)
	for i: int in sprites.size():
		var image := sprites[i].get_image()
		if image.is_compressed():
			image.decompress()
		image.convert(Image.FORMAT_RGBA8)
		atlas.blit_rect(image, Rect2i(0, 0, SPRITE_SIZE, SPRITE_SIZE), Vector2i(i * SPRITE_SIZE, 0))
	return ImageTexture.create_from_image(atlas)
