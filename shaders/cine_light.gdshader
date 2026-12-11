// La luz de las cinemáticas (docs/46), a partir de la del arte del título (shaders/title_light.gdshader): escenas a
// oscuras, con pocas fuentes de luz (la pantalla del PC, una vela, las linternas, el fuego del altar, las velas del
// túnel y la luz gris de las ventanas). Cada sprite se ilumina con las luces que tiene cerca y la luz baja a escalones,
// con una trama de Bayer en los píxeles del arte: la oscuridad entra de a poco sin salirse del pixel art.
// Las luces son nodos CineLight (scripts/cinematics/cine_light.gd) que se mueven, tiemblan y se prenden desde el
// AnimationPlayer; CineLighting (scripts/cinematics/cine_lighting.gd) le pasa las que se ven a este material.
shader_type canvas_item;

const int MAX_LIGHTS = 16;

// 0: lo iluminado (casi todo). 1: el aire (un rectángulo negro detrás de todo, que muestra solo el resplandor de las
// luces: así el fuego brilla aunque lo de atrás sea negro).
uniform int mode = 0;
uniform int light_count = 0;
// Cada luz: dónde está (en píxeles del mundo), su radio y su energía.
uniform vec4 light_shape[MAX_LIGHTS];
// Su color y cuánto resplandor deja en el aire.
uniform vec4 light_color[MAX_LIGHTS];
// Hacia dónde alumbra (x, y), el coseno de la mitad de su cono (menor que -1: en todas direcciones) y qué tan suave
// es el borde del cono.
uniform vec4 light_cone[MAX_LIGHTS];
// La luz que hay en todas partes: casi nada de noche, el gris de la lluvia de día.
uniform vec3 ambient = vec3(0.02, 0.022, 0.035);
// En cuántos escalones baja la luz, y el tope (lo más cerca de la llama se quema un poco).
uniform float levels = 6.0;
uniform float max_light = 1.5;
// Qué tan claro u oscuro es este material antes de iluminarlo.
uniform float albedo_scale = 1.0;

varying vec2 world;

const float BAYER[16] = float[16](0.0, 8.0, 2.0, 10.0, 12.0, 4.0, 14.0, 6.0, 3.0, 11.0, 1.0, 9.0, 15.0, 7.0, 13.0, 5.0);


void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}


float bayer(ivec2 pixel) {
	ivec2 cell = ivec2(pixel.x & 3, pixel.y & 3);
	return (BAYER[cell.y * 4 + cell.x] + 0.5) / 16.0;
}


// La luz que llega al punto `p`. Con `halo`, solo el resplandor en el aire.
vec3 light_at(vec2 p, bool halo) {
	vec3 total = vec3(0.0);
	for (int i = 0; i < MAX_LIGHTS; i++) {
		if (i >= light_count) {
			break;
		}
		vec4 shape = light_shape[i];
		vec2 d = p - shape.xy;
		float dist = length(d) / max(shape.z, 0.001);
		if (dist >= 1.0) {
			continue;
		}
		// Baja suave hasta 0 en el radio: casi como el cuadrado de la distancia, pero sin cola infinita.
		float falloff = 1.0 - dist * dist;
		falloff *= falloff;
		vec4 cone = light_cone[i];
		if (cone.z > -1.5) {
			float facing = dot(d / max(length(d), 0.0001), cone.xy);
			// Cerca de la linterna, la luz se derrama un poco hacia todos lados: alumbra la mano y la cara de quien
			// la lleva.
			float near = clamp(1.0 - length(d) / 12.0, 0.0, 1.0) * 0.7;
			falloff *= max(smoothstep(cone.z - cone.w, cone.z, facing), near);
		}
		float energy = shape.w * (halo ? light_color[i].a : 1.0);
		total += light_color[i].rgb * energy * falloff;
	}
	return total;
}


// La luz `light`, bajada a escalones con la trama en el píxel `pixel`: el color de la luz se conserva y su fuerza se
// redondea al escalón de arriba o al de abajo según la trama.
vec3 stepped(vec3 light, ivec2 pixel) {
	float strength = max(light.r, max(light.g, light.b));
	if (strength <= 0.0001) {
		return vec3(0.0);
	}
	vec3 tint = light / strength;
	float level = floor(min(strength, max_light) * levels + bayer(pixel)) / levels;
	return tint * level;
}


void fragment() {
	vec4 albedo = texture(TEXTURE, UV) * COLOR;
	ivec2 pixel = ivec2(floor(world));
	if (mode == 1) {
		COLOR = vec4(stepped(light_at(world, true), pixel), albedo.a);
	} else {
		vec3 light = ambient + light_at(world, false);
		COLOR = vec4(albedo.rgb * albedo_scale * stepped(light, pixel), albedo.a);
	}
}
