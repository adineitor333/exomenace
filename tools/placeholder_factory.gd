class_name PlaceholderFactory
extends RefCounted
## Dibuja los sprites provisionales con formas simples.
## Solo crea los archivos que faltan: nunca sobrescribe uno existente.

const OUTLINE := Color("15181f")
const STEEL := Color("8b95a3")
const STEEL_DARK := Color("4e5866")
const STEEL_LIGHT := Color("c9d1db")
const HAZARD := Color("c9b458")
const GLASS := Color("d7f0ee")

const ENEMY_PINK := Color("ff3d9a")
const ENEMY_ORANGE := Color("ff8a1f")
const ENEMY_RED := Color("ff2d2d")
const PLAYER_BLUE := Color("4db4ff")
const PLAYER_GREEN := Color("4de37a")
const PLAYER_PURPLE := Color("a874ff")

## Nombre de archivo y tamaño de cada sprite (GDD 6c).
const SPRITES: Dictionary[String, Vector2i] = {
	"nave": Vector2i(24, 24),
	"nave_hitbox": Vector2i(8, 8),
	"enemigo_dron": Vector2i(16, 16),
	"enemigo_kamikaze": Vector2i(16, 16),
	"enemigo_artillero": Vector2i(16, 16),
	"enemigo_carguero": Vector2i(32, 32),
	"enemigo_torreta": Vector2i(32, 32),
	"miniboss_prensa": Vector2i(64, 64),
	"miniboss_soldadora": Vector2i(64, 64),
	"boss_mundo_1": Vector2i(128, 96),
	"bala_enemiga_rosa": Vector2i(8, 8),
	"bala_enemiga_naranja": Vector2i(8, 8),
	"bala_enemiga_roja": Vector2i(8, 8),
	"bala_jugador_azul": Vector2i(8, 8),
	"bala_jugador_verde": Vector2i(8, 8),
	"bala_jugador_morada": Vector2i(8, 8),
	"objeto_disparo_potenciado": Vector2i(16, 16),
	"objeto_teledirigido": Vector2i(16, 16),
	"objeto_division": Vector2i(16, 16),
	"objeto_carga_adhesiva": Vector2i(16, 16),
	"objeto_options": Vector2i(16, 16),
	"objeto_propulsor": Vector2i(16, 16),
	"objeto_botin": Vector2i(16, 16),
	"objeto_blindaje": Vector2i(16, 16),
	"objeto_escudo": Vector2i(16, 16),
	"objeto_metralla": Vector2i(16, 16),
	"objeto_fundicion": Vector2i(16, 16),
	"objeto_reciclaje": Vector2i(16, 16),
}

var created: PackedStringArray = []
var skipped: PackedStringArray = []

var _img: Image


func generate(directory: String) -> Error:
	created.clear()
	skipped.clear()
	DirAccess.make_dir_recursive_absolute(directory)
	for sprite: String in SPRITES:
		var path := directory.path_join(sprite + ".png")
		if FileAccess.file_exists(path):
			skipped.append(sprite)
			continue
		var error := draw(sprite).save_png(path)
		if error != OK:
			return error
		created.append(sprite)
	return OK


func draw(sprite: String) -> Image:
	var size := SPRITES[sprite]
	_img = Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)
	call("_draw_" + sprite)
	return _img


# --- Utilidades de dibujo -------------------------------------------------

func _rect(x: int, y: int, w: int, h: int, color: Color) -> void:
	_img.fill_rect(Rect2i(x, y, w, h), color)


## Polígono relleno con contorno de un píxel hacia dentro.
func _poly(points: PackedVector2Array, color: Color, outline := OUTLINE) -> void:
	for y: int in _img.get_height():
		for x: int in _img.get_width():
			if not Geometry2D.is_point_in_polygon(Vector2(x + 0.5, y + 0.5), points):
				continue
			var border := false
			for offset: Vector2 in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
				if not Geometry2D.is_point_in_polygon(Vector2(x + 0.5, y + 0.5) + offset, points):
					border = true
					break
			_img.set_pixel(x, y, outline if border else color)


func _disc(cx: float, cy: float, radius: float, color: Color) -> void:
	_ring(cx, cy, radius, 0.0, color)


func _ring(cx: float, cy: float, outer: float, inner: float, color: Color) -> void:
	for y: int in _img.get_height():
		for x: int in _img.get_width():
			var distance := Vector2(x + 0.5, y + 0.5).distance_to(Vector2(cx, cy))
			if distance <= outer and distance >= inner:
				_img.set_pixel(x, y, color)


## Copia la mitad izquierda en la derecha.
func _mirror() -> void:
	var w := _img.get_width()
	for y: int in _img.get_height():
		for x: int in w / 2:
			_img.set_pixel(w - 1 - x, y, _img.get_pixel(x, y))


func _rivets(points: Array[Vector2i]) -> void:
	for p: Vector2i in points:
		_img.set_pixelv(p, STEEL_LIGHT)


# --- Nave y enemigos ------------------------------------------------------

func _draw_nave() -> void:
	_poly([Vector2(1, 21), Vector2(1, 14), Vector2(9, 9), Vector2(12, 9), Vector2(12, 21)], STEEL_DARK)
	_poly([Vector2(9, 23), Vector2(9, 6), Vector2(11, 0), Vector2(13, 0), Vector2(13, 23)], STEEL_LIGHT)
	_rect(3, 16, 5, 2, HAZARD)
	_rect(2, 11, 2, 5, STEEL)
	_rivets([Vector2i(7, 13), Vector2i(4, 19)])
	_mirror()
	_rect(11, 6, 2, 5, GLASS)
	_rect(10, 21, 4, 2, Color("7fe0ff"))


func _draw_nave_hitbox() -> void:
	_disc(4, 4, 4, OUTLINE)
	_disc(4, 4, 3, Color.WHITE)


func _draw_enemigo_dron() -> void:
	_poly([Vector2(1, 3), Vector2(6, 3), Vector2(9, 5), Vector2(9, 13), Vector2(6, 13), Vector2(1, 9)], STEEL)
	_mirror()
	_rect(6, 6, 4, 4, OUTLINE)
	_rect(7, 7, 2, 2, HAZARD)


func _draw_enemigo_kamikaze() -> void:
	_poly([Vector2(1, 1), Vector2(6, 3), Vector2(9, 3), Vector2(9, 16), Vector2(7, 16), Vector2(3, 8)], STEEL_DARK)
	_mirror()
	_rect(6, 5, 4, 2, HAZARD)
	_rect(7, 9, 2, 5, STEEL_LIGHT)


func _draw_enemigo_artillero() -> void:
	_poly([Vector2(1, 2), Vector2(9, 1), Vector2(9, 11), Vector2(3, 11), Vector2(1, 8)], STEEL)
	_mirror()
	_rect(6, 6, 4, 10, OUTLINE)
	_rect(7, 7, 2, 8, STEEL_LIGHT)
	_rivets([Vector2i(3, 5), Vector2i(12, 5)])


func _draw_enemigo_carguero() -> void:
	_poly([Vector2(4, 1), Vector2(17, 1), Vector2(17, 31), Vector2(7, 31), Vector2(4, 26)], STEEL_DARK)
	_rect(1, 6, 4, 8, STEEL)
	_rect(1, 17, 4, 8, STEEL)
	_mirror()
	for y: int in [5, 13, 21]:
		_rect(8, y, 16, 6, OUTLINE)
		_rect(9, y + 1, 14, 4, HAZARD if y == 13 else STEEL)


func _draw_enemigo_torreta() -> void:
	_poly([Vector2(1, 10), Vector2(10, 1), Vector2(17, 1), Vector2(17, 31), Vector2(10, 31), Vector2(1, 22)], STEEL)
	_mirror()
	_disc(16, 16, 10, OUTLINE)
	_disc(16, 16, 9, STEEL_DARK)
	_disc(16, 16, 4, HAZARD)
	_rivets([Vector2i(5, 11), Vector2i(26, 11), Vector2i(5, 20), Vector2i(26, 20)])


func _draw_miniboss_prensa() -> void:
	_poly([Vector2(2, 4), Vector2(33, 4), Vector2(33, 24), Vector2(2, 24)], STEEL_DARK)
	_poly([Vector2(5, 24), Vector2(14, 24), Vector2(14, 60), Vector2(5, 60)], STEEL)
	_mirror()
	_poly([Vector2(17, 20), Vector2(47, 20), Vector2(47, 42), Vector2(17, 42)], STEEL)
	for x: int in range(19, 45, 6):
		_rect(x, 36, 3, 4, HAZARD)
	_disc(32, 28, 5, OUTLINE)
	_disc(32, 28, 3, GLASS)
	_rivets([Vector2i(6, 8), Vector2i(57, 8), Vector2i(6, 19), Vector2i(57, 19)])


func _draw_miniboss_soldadora() -> void:
	_poly([Vector2(6, 10), Vector2(20, 2), Vector2(33, 2), Vector2(33, 40), Vector2(14, 40), Vector2(6, 30)], STEEL)
	_rect(1, 14, 7, 12, STEEL_DARK)
	_mirror()
	_poly([Vector2(25, 36), Vector2(39, 36), Vector2(35, 62), Vector2(29, 62)], STEEL_DARK)
	_rect(30, 56, 4, 5, GLASS)
	_disc(32, 20, 11, OUTLINE)
	_disc(32, 20, 9, STEEL_DARK)
	_disc(32, 20, 5, HAZARD)


func _draw_boss_mundo_1() -> void:
	_poly([Vector2(2, 20), Vector2(30, 10), Vector2(40, 30), Vector2(30, 80), Vector2(10, 90), Vector2(2, 60)], STEEL_DARK)
	_poly([Vector2(30, 4), Vector2(65, 4), Vector2(65, 90), Vector2(48, 90), Vector2(30, 60)], STEEL)
	_disc(20, 40, 11, OUTLINE)
	_disc(20, 40, 9, HAZARD)
	_rect(36, 12, 22, 3, STEEL_DARK)
	_rect(36, 18, 22, 3, STEEL_DARK)
	_rivets([Vector2i(8, 26), Vector2i(8, 60), Vector2i(26, 74), Vector2i(40, 60)])
	_mirror()
	_disc(64, 48, 16, OUTLINE)
	_disc(64, 48, 14, STEEL_DARK)
	_disc(64, 48, 8, GLASS)


# --- Balas ----------------------------------------------------------------

func _enemy_bullet(color: Color) -> void:
	_disc(4, 4, 4, color)
	_disc(4, 4, 2, Color.WHITE)


func _draw_bala_enemiga_rosa() -> void:
	_enemy_bullet(ENEMY_PINK)


func _draw_bala_enemiga_naranja() -> void:
	_enemy_bullet(ENEMY_ORANGE)


func _draw_bala_enemiga_roja() -> void:
	_enemy_bullet(ENEMY_RED)


## Los disparos del jugador apuntan hacia arriba; el juego los gira.
func _player_bullet(color: Color) -> void:
	_rect(2, 0, 4, 8, Color(color, 0.7))
	_rect(3, 1, 2, 5, Color(color.lightened(0.6), 0.85))


func _draw_bala_jugador_azul() -> void:
	_player_bullet(PLAYER_BLUE)


func _draw_bala_jugador_verde() -> void:
	_player_bullet(PLAYER_GREEN)


func _draw_bala_jugador_morada() -> void:
	_player_bullet(PLAYER_PURPLE)


# --- Iconos de objeto -----------------------------------------------------

func _plate() -> void:
	_rect(0, 0, 16, 16, OUTLINE)
	_rect(1, 1, 14, 14, STEEL_DARK)
	_rivets([Vector2i(1, 1), Vector2i(14, 1), Vector2i(1, 14), Vector2i(14, 14)])


func _draw_objeto_disparo_potenciado() -> void:
	_plate()
	_rect(4, 7, 2, 6, PLAYER_BLUE)
	_rect(7, 3, 2, 10, PLAYER_GREEN)
	_rect(10, 7, 2, 6, PLAYER_PURPLE)


func _draw_objeto_teledirigido() -> void:
	_plate()
	_ring(8, 8, 5, 4, GLASS)
	_rect(7, 2, 2, 12, GLASS)
	_rect(2, 7, 12, 2, GLASS)


func _draw_objeto_division() -> void:
	_plate()
	_rect(7, 8, 2, 5, GLASS)
	for i: int in 5:
		_rect(6 - i, 7 - i, 2, 2, GLASS)
		_rect(8 + i, 7 - i, 2, 2, GLASS)


func _draw_objeto_carga_adhesiva() -> void:
	_plate()
	_disc(8, 9, 4, HAZARD)
	_rect(7, 2, 2, 4, GLASS)


func _draw_objeto_options() -> void:
	_plate()
	_disc(4.5, 8, 2.5, PLAYER_BLUE)
	_disc(11.5, 8, 2.5, PLAYER_BLUE)


func _draw_objeto_propulsor() -> void:
	_plate()
	for i: int in 4:
		_rect(7 - i, 3 + i, 2 + i * 2, 1, GLASS)
		_rect(7 - i, 8 + i, 2 + i * 2, 1, GLASS)


func _draw_objeto_botin() -> void:
	_plate()
	_disc(8, 8, 5, HAZARD)
	_rect(7, 5, 2, 6, OUTLINE)


func _draw_objeto_blindaje() -> void:
	_plate()
	_rect(3, 4, 10, 8, STEEL_LIGHT)
	_rect(7, 4, 2, 8, STEEL_DARK)


func _draw_objeto_escudo() -> void:
	_plate()
	_ring(8, 8, 6, 4, PLAYER_BLUE)


func _draw_objeto_metralla() -> void:
	_plate()
	_rect(7, 7, 2, 2, HAZARD)
	for p: Vector2i in [Vector2i(3, 3), Vector2i(11, 3), Vector2i(3, 11), Vector2i(11, 11)]:
		_rect(p.x, p.y, 2, 2, GLASS)


func _draw_objeto_fundicion() -> void:
	_plate()
	_rect(3, 8, 10, 5, STEEL_LIGHT)
	_rect(5, 4, 6, 4, HAZARD)


func _draw_objeto_reciclaje() -> void:
	_plate()
	_ring(8, 8, 5, 3, PLAYER_GREEN)
	_rect(8, 2, 5, 4, STEEL_DARK)
	_rect(8, 3, 3, 3, PLAYER_GREEN)
