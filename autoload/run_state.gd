extends Node
## Lo que se conserva entre nodos (GDD 3b). Por ahora: vidas, integridad y bombas.

enum HitResult { INTEGRITY_LOST, LIFE_LOST, GAME_OVER }

var lives := 0
var integrity := 0
var max_integrity := 0
var bombs := 0


func start_run(def: ShipDef) -> void:
	lives = def.lives
	max_integrity = def.integrity
	integrity = max_integrity
	bombs = def.bombs


## Quita 1 de integridad. Al llegar a 0 se pierde una vida y la integridad se rellena.
func take_hit() -> HitResult:
	integrity -= 1
	if integrity > 0:
		return HitResult.INTEGRITY_LOST
	lives -= 1
	if lives <= 0:
		lives = 0
		integrity = 0
		return HitResult.GAME_OVER
	integrity = max_integrity
	return HitResult.LIFE_LOST
