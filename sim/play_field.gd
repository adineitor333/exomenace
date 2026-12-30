class_name PlayField
extends RefCounted
## Medidas del área de juego (GDD 6a). La simulación usa coordenadas locales: (0, 0)
## es la esquina superior izquierda del área, no de la pantalla.

const SIZE := Vector2(270.0, 360.0)
const SCREEN_OFFSET := Vector2(185.0, 0.0)
const TICKS_PER_SECOND := 60
const TICK := 1.0 / TICKS_PER_SECOND


static func clamp_point(point: Vector2, margin: float) -> Vector2:
	return point.clamp(Vector2(margin, margin), SIZE - Vector2(margin, margin))
