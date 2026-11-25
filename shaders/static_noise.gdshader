shader_type canvas_item;
// La estática de la interferencia breve de la historia (noche 4, S21r): ruido gris en bloques que cambia varias veces por
// segundo y tapa la conversación, con una banda clara que baja, como en un televisor. Va en un ColorRect sobre las
// conversaciones del chat. Con "Reducir destellos" (speed = 0), queda quieta.

// Lado de cada bloque de ruido, en píxeles de la pantalla.
uniform float block = 3.0;
// Cuántas veces por segundo cambia el ruido.
uniform float speed = 18.0;
uniform float opacity : hint_range(0.0, 1.0) = 0.94;

float noise(vec2 cell, float frame) {
	return fract(sin(dot(cell + frame * vec2(17.0, 31.0), vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
	vec2 cell = floor(FRAGCOORD.xy / block);
	float frame = floor(TIME * speed);
	float gray = mix(0.06, 0.7, noise(cell, frame));
	float band = step(0.92, fract(FRAGCOORD.y / 120.0 - TIME * 0.6 * sign(speed)));
	COLOR = vec4(vec3(gray + band * 0.15), opacity);
}
