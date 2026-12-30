extends Node
## Bus de señales de baja frecuencia para la interfaz y el audio (GDD 6b).
## Impactos, roces y cancelaciones no van aquí: son demasiado frecuentes.

@warning_ignore_start("unused_signal")
signal ship_hit
signal life_lost
signal game_over
signal bomb_used
signal enemy_killed(enemy: Damageable)
@warning_ignore_restore("unused_signal")
