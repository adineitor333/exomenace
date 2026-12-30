class_name ShotDef
extends Resource
## Valores de ajuste de un modo de disparo (GDD 2b). Se editan en data/player/.

## Proyectiles que salen a la vez.
@export var bolts := 2
@export var damage := 2.0
## Ticks entre salvas. 60 ticks son un segundo.
@export var interval_ticks := 6
@export var speed := 480.0
@export var radius := 3.0
## Apertura total del abanico, en grados. 0 = en paralelo.
@export var spread_degrees := 0.0
## Separación horizontal entre proyectiles, en píxeles.
@export var spacing := 8.0


func damage_per_second() -> float:
	return bolts * damage * PlayField.TICKS_PER_SECOND / interval_ticks
