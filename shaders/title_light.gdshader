// La luz del arte del título (S22, 30 de noviembre, pedido de Benja): el cuarto a oscuras, iluminado solo por la
// pantalla del PC (azul y potente) y por la ventana (tenue, blanca azulina). Cada sprite se ilumina según dónde está en
// el cuarto y después se reduce a la paleta del título (art/ui/title_palette.png: una fila por luz, de lo más oscuro a
// lo más claro) con una trama de Bayer en los píxeles del arte: la oscuridad baja de a poco sin salirse del pixel art.
// TitleArt (scripts/ui/title_art.gd) le pasa las luces a todos los sprites; cada sprite dice cómo se ilumina (mode) y
// cuánto le llega de cada luz (facing_screen y facing_window).
shader_type canvas_item;

// 0: lo iluminado por el cuarto. 1: el exterior, iluminado por la luna. 2: una silueta con brillo propio en lo rojo (la
// criatura y sus ojos). 3: lo que brilla (la pantalla y sus entradas), con el resto del sprite iluminado como el modo
// 0. 4: una silueta a contraluz (Matías): sus colores, con el borde iluminado por la pantalla que tiene detrás.
uniform int mode = 0;
uniform float facing_screen = 1.0;
uniform float facing_window = 1.0;
// La parte del sprite que brilla, en sus píxeles (x, y, ancho, alto). Sin ancho, nada (modo 3).
uniform vec4 emissive_rect = vec4(0.0);
// Cuánto más oscuro o claro es este sprite que los demás antes de iluminarlo (1, igual).
uniform float albedo_scale = 1.0;

uniform sampler2D palette : filter_nearest;
// Dónde está el cuarto en la pantalla: el arte se mide en sus píxeles, aunque el cuarto esté escalado.
uniform vec2 room_origin = vec2(0.0);
uniform float room_scale = 1.0;
// La pantalla del PC, en píxeles del cuarto (x, y, ancho, alto), y la ventana.
uniform vec4 screen_rect = vec4(510.0, 438.0, 260.0, 130.0);
uniform float screen_power = 1.6;
uniform float screen_radius = 110.0;
uniform vec4 window_rect = vec4(273.0, 121.0, 251.0, 297.0);
uniform float window_power = 0.5;
uniform float window_radius = 150.0;
uniform float ambient = 0.03;
// El resplandor de la pantalla en el aire del cuarto: aclara alrededor aunque lo de atrás sea negro, y se apaga de a poco
// con la distancia. No toca las siluetas (Matías y la criatura) ni lo que se ve por la ventana.
uniform float halo_power = 0.22;
uniform float halo_radius = 150.0;
// Cuánto se aclara el color del sprite antes de iluminarlo: los sprites de Benja son de noche, oscuros.
uniform float albedo_gain = 4.0;
uniform float outdoor_gain = 4.0;
// Qué tan claro brilla la pantalla: su fondo y cuánto suma lo dibujado en ella.
uniform float emissive_floor = 0.72;
uniform float emissive_gain = 3.0;
// El borde de luz de una silueta a contraluz: cuántos píxeles y qué tan fuerte.
uniform float rim_power = 1.4;
uniform float rim_falloff = 0.45;
uniform vec4 eye_color : source_color = vec4(0.96, 0.08, 0.08, 1.0);

varying vec2 world;
varying vec2 local;

const float BAYER[16] = float[16](0.0, 8.0, 2.0, 10.0, 12.0, 4.0, 14.0, 6.0, 3.0, 11.0, 1.0, 9.0, 15.0, 7.0, 13.0, 5.0);


void vertex() {
	local = VERTEX;
	world = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}


float bayer(ivec2 pixel) {
	ivec2 cell = ivec2(pixel.x & 3, pixel.y & 3);
	return (BAYER[cell.y * 4 + cell.x] + 0.5) / 16.0;
}


// La luz de un rectángulo que brilla, en el píxel `p`: baja con el cuadrado de la distancia, desde su borde.
float area_light(vec2 p, vec4 rect, float power, float radius) {
	vec2 nearest = clamp(p, rect.xy, rect.xy + rect.zw);
	float d = length(p - nearest) / radius;
	return power / (1.0 + d * d);
}


float luminance(vec3 c) {
	return dot(c, vec3(0.2126, 0.7152, 0.0722));
}


int palette_size() {
	return textureSize(palette, 0).x;
}


// El color de la paleta para un brillo de 0 a 1 en la fila `row`, con la trama en el píxel `pixel`.
vec3 shade(float value, int row, ivec2 pixel) {
	int last = palette_size() - 1;
	int level = clamp(int(floor(value * float(last) + bayer(pixel))), 0, last);
	return texelFetch(palette, ivec2(level, row), 0).rgb;
}


// Lo mismo, sin trama: el color más cercano (lo que brilla se ve parejo).
vec3 shade_flat(float value, int row) {
	int last = palette_size() - 1;
	int level = clamp(int(round(value * float(last))), 0, last);
	return texelFetch(palette, ivec2(level, row), 0).rgb;
}


void fragment() {
	vec4 albedo = texture(TEXTURE, UV);
	vec2 room = (world - room_origin) / room_scale;
	ivec2 pixel = ivec2(floor(room));
	float base = clamp(luminance(albedo.rgb) * albedo_gain * albedo_scale, 0.0, 1.0);
	float from_screen = area_light(room, screen_rect, screen_power, screen_radius) * facing_screen;
	float from_window = area_light(room, window_rect, window_power, window_radius) * facing_window;
	vec3 color;
	bool lit = true;
	if (mode == 1) {
		// El exterior: la luna lo ilumina parejo, en la fila de la ventana.
		color = shade(clamp(luminance(albedo.rgb) * outdoor_gain, 0.0, 1.0), 1, pixel);
		lit = false;
	} else if (mode == 2) {
		// La criatura: negra contra el cielo, salvo lo rojo (los ojos), que brilla.
		bool red = albedo.r > 0.5 && albedo.g < 0.25;
		color = red ? eye_color.rgb : texelFetch(palette, ivec2(0, 0), 0).rgb;
		lit = false;
	} else if (mode == 3 && emissive_rect.z > 0.0 && all(greaterThanEqual(local, emissive_rect.xy))
			&& all(lessThan(local, emissive_rect.xy + emissive_rect.zw))) {
		float glow = emissive_floor + (1.0 - emissive_floor) * clamp(luminance(albedo.rgb) * emissive_gain, 0.0, 1.0);
		color = shade_flat(glow, 0);
		lit = false;
	} else if (mode == 4) {
		// A contraluz: sus colores, y en el borde, la luz de la pantalla que tiene detrás.
		float edge = 0.0;
		for (int ring = 1; ring <= 3; ring++) {
			float r = float(ring);
			float around = texture(TEXTURE, UV + vec2(r, 0.0) * TEXTURE_PIXEL_SIZE).a
					* texture(TEXTURE, UV - vec2(r, 0.0) * TEXTURE_PIXEL_SIZE).a
					* texture(TEXTURE, UV + vec2(0.0, r) * TEXTURE_PIXEL_SIZE).a
					* texture(TEXTURE, UV - vec2(0.0, r) * TEXTURE_PIXEL_SIZE).a;
			if (around < 0.5) {
				edge = pow(rim_falloff, r - 1.0);
				break;
			}
		}
		float rim = edge * rim_power * area_light(room, screen_rect, 1.0, screen_radius);
		// El borde no llega al color más claro: ese es de la pantalla.
		int last = palette_size() - 2;
		int level = clamp(int(floor(rim * float(last) + bayer(pixel))), 0, last);
		color = level > 1 ? texelFetch(palette, ivec2(level, 0), 0).rgb : albedo.rgb;
		lit = false;
	}
	if (lit) {
		float light = from_screen + from_window + ambient;
		float value = base * light + area_light(room, screen_rect, halo_power, halo_radius);
		// La luz de la ventana es de otro color: donde pesa más, la trama elige su fila.
		float moon = from_window / max(from_screen + from_window, 0.0001);
		int row = moon > bayer(pixel + ivec2(2, 1)) ? 1 : 0;
		color = shade(value, row, pixel);
	}
	COLOR = vec4(color, albedo.a < 0.5 ? 0.0 : 1.0);
}
