class_name BombDef
extends Resource
## Valores de ajuste de la bomba (GDD 2c). Se editan en data/combat/bomb.tres.

## Fracción de la vida máxima que quita a cada tamaño de enemigo.
@export_range(0.0, 1.0, 0.01) var small_fraction := 1.0
@export_range(0.0, 1.0, 0.01) var large_fraction := 0.25
@export_range(0.0, 1.0, 0.01) var miniboss_fraction := 0.08
@export_range(0.0, 1.0, 0.01) var boss_fraction := 0.08
## Ticks hasta poder lanzar otra, para no gastar dos por accidente.
@export var cooldown_ticks := 30


func damage_to(target: Damageable) -> float:
	match target.size:
		Damageable.Size.SMALL:
			return target.max_hp * small_fraction
		Damageable.Size.LARGE:
			return target.max_hp * large_fraction
		Damageable.Size.MINIBOSS:
			return target.max_hp * miniboss_fraction
	return target.max_hp * boss_fraction
