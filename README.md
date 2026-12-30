# EXOMENACE

Shoot 'em up vertical con estructura roguelike. Godot 4.8 (versión estándar, sin .NET) y GDScript.

## Jugar y probar

- **Jugar:** abre la carpeta en Godot 4.8 y pulsa F5.
- **Pruebas:** `godot --headless --path . res://tests/run_tests.tscn`
- **Una sola prueba:** añade `-- texto`, por ejemplo `-- bomb`.
- **Placeholders:** `godot --headless --path . --script res://tools/generate_placeholders.gd`
- **Rendimiento:** `godot --path . res://tools/benchmark.tscn`, o F3 dentro del juego.

La primera vez que uses la línea de comandos ejecuta antes `godot --headless --path . --import`.

## Controles

| Acción | Teclado | Mando |
| --- | --- | --- |
| Mover | Flechas | Stick o cruceta |
| Disparo enfocado | Z | A |
| Disparo en abanico | X | X |
| Freno | Shift | RB |
| Bomba | C | B |
| Reiniciar | Enter | Start |

## Cambiar el arte

Sustituye cualquier PNG de `assets/sprites/` por otro con el mismo nombre y tamaño.
El generador solo crea los que faltan y nunca sobrescribe los tuyos.

## Ajustar valores

Los números de ajuste están en `data/`. Se editan desde el inspector de Godot.

## Licencias

Código: MIT (`LICENSE`). Arte y música: CC BY 4.0 (`LICENSE-ASSETS`).
