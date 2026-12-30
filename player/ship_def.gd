class_name ShipDef
extends Resource
## Valores de ajuste de la nave (GDD 2b y 2c). Se editan en data/player/ship.tres.

@export_group("Movimiento")
@export var speed := 150.0
@export var brake_speed := 60.0
## Distancia mínima entre el centro de la nave y el borde del área de juego.
@export var border_margin := 12.0

@export_group("Vida")
@export var hitbox_radius := 3.0
@export var lives := 3
@export var integrity := 2
@export var bombs := 2
@export var invulnerable_ticks := 60
## Chocar contra el cuerpo de un enemigo cuenta como un golpe.
@export var contact_hits := true
## Al recibir un golpe se cancelan las balas enemigas dentro de este radio.
@export var hit_cancel_radius := 48.0
