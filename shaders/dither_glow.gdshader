shader_type canvas_item;
// Un degradado de pixel art (S21aa): en pocas bandas y con una trama ordenada (Bayer de 4×4) en el borde de cada banda,
// con píxeles del tamaño de los del arte. Vertical (el amanecer, más claro abajo) o radial (el resplandor detrás del
// medallón, más claro al centro). Lo usa la pantalla de victoria.

// El color donde el degradado es más fuerte (abajo, o al centro) y donde se apaga.
uniform vec4 inner_color : source_color = vec4(0.42, 0.36, 0.42, 0.5);
uniform vec4 outer_color : source_color = vec4(0.0, 0.0, 0.0, 0.0);
// Radial: más fuerte al centro del rectángulo. Si no, vertical: más fuerte abajo.
uniform bool radial = false;
// El tamaño del rectángulo en píxeles del arte: la trama va en esos píxeles, no en los de la pantalla.
uniform vec2 art_size = vec2(1280.0, 720.0);
// Cuántas bandas tiene el degradado.
uniform float steps = 6.0;
// Vertical: desde qué altura (0 arriba, 1 abajo) empieza a aclararse.
uniform float start : hint_range(0.0, 1.0) = 0.35;
// Más alto, el color se queda más cerca del centro (o de abajo).
uniform float power = 1.4;
// Cuánto se ve, de 0 a 1: la pantalla lo sube de a poco.
uniform float strength : hint_range(0.0, 1.0) = 1.0;

const float BAYER[16] = float[16](0.0, 8.0, 2.0, 10.0, 12.0, 4.0, 14.0, 6.0, 3.0, 11.0, 1.0, 9.0, 15.0, 7.0, 13.0, 5.0);

void fragment() {
	vec2 pixel = floor(UV * art_size);
	float t;
	if (radial) {
		vec2 offset = (pixel + 0.5) / art_size - 0.5;
		t = 1.0 - clamp(length(offset) * 2.0, 0.0, 1.0);
	} else {
		t = clamp((UV.y - start) / max(1.0 - start, 0.001), 0.0, 1.0);
	}
	t = pow(t, power) * strength;
	int index = (int(mod(pixel.y, 4.0)) * 4) + int(mod(pixel.x, 4.0));
	float threshold = (BAYER[index] + 0.5) / 16.0;
	float level = clamp(floor(t * steps + threshold) / steps, 0.0, 1.0);
	COLOR = mix(outer_color, inner_color, level);
}
