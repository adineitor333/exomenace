shader_type canvas_item;
// Elige la imagen de cada bala dentro de la tira de sprites.

uniform float frames = 1.0;

void vertex() {
	UV.x = (UV.x + INSTANCE_CUSTOM.x) / frames;
}
