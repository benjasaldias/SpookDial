shader_type canvas_item;

// La imagen de una cinta VHS vieja sobre el fondo del menú (pedido de Benja, 27 de noviembre), más suave que la
// estática de la referencia. Lee lo que ya se dibujó debajo (el cuarto) y le suma grano, líneas, colores un poco
// corridos, un temblor leve de las líneas y una franja de tracking que baja. Con glitch > 0, la imagen se descompone:
// franjas corridas, un salto, más estática y los colores separados. MenuVhs mueve glitch y glitch_seed; lo demás se
// ajusta en el Inspector (el nodo Vhs del menú, Material > Shader Parameters).

uniform sampler2D screen_texture : hint_screen_texture, filter_nearest;
// La grilla del efecto: un píxel del arte con el zoom ×2 del menú (1280×720 / 2).
uniform vec2 grid = vec2(640.0, 360.0);
// Cuántas veces por segundo cambia la estática, como los cuadros de una cinta.
uniform float frames_per_second : hint_range(1.0, 60.0) = 24.0;
// Qué tan visible es el grano (0: nada).
uniform float noise : hint_range(0.0, 1.0) = 0.1;
// Qué tan claro es el grano: con 1, la estática va del negro al blanco; con menos, no aclara tanto lo oscuro.
uniform float noise_brightness : hint_range(0.0, 1.0) = 0.6;
// Qué tan oscuras son las líneas horizontales.
uniform float scanlines : hint_range(0.0, 1.0) = 0.12;
// Cuántos píxeles del arte se corren el rojo y el azul.
uniform float color_shift : hint_range(0.0, 4.0) = 0.6;
// Cuántos píxeles del arte tiemblan las líneas.
uniform float wobble : hint_range(0.0, 4.0) = 0.6;
// La franja de tracking que baja: su alto (fracción de la pantalla), su velocidad (pantallas por segundo) y su fuerza.
uniform float band_height : hint_range(0.0, 0.5) = 0.04;
uniform float band_speed : hint_range(0.0, 1.0) = 0.05;
uniform float band_strength : hint_range(0.0, 1.0) = 0.5;
// Qué tanto se oscurecen las esquinas.
uniform float vignette : hint_range(0.0, 1.0) = 0.3;
// Cuánto parpadea el brillo.
uniform float flicker : hint_range(0.0, 0.3) = 0.04;
// La imagen se descompone (0: nada, 1: del todo). La mueve MenuVhs.
uniform float glitch : hint_range(0.0, 1.0) = 0.0;
// Cambia con cada glitch, para que ninguno se vea igual.
uniform float glitch_seed = 0.0;

// Un número al azar entre 0 y 1 para cada punto (el hash de Dave Hoskins, sin senos: no se repite en ninguna tarjeta).
float hash(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

void fragment() {
	vec2 uv = SCREEN_UV;
	float frame = floor(TIME * frames_per_second);
	float row = floor(uv.y * grid.y);
	float px = 1.0 / grid.x;

	// El temblor: cada línea se corre un poco, distinto en cada cuadro.
	float shift = (hash(vec2(row, frame)) - 0.5) * wobble * px;

	// La franja de tracking: baja por la pantalla, y ahí las líneas se corren más y hay más estática.
	float band_y = fract(TIME * band_speed) * (1.0 + 2.0 * band_height) - band_height;
	float in_band = 0.0;
	if (band_height > 0.0) {
		in_band = 1.0 - smoothstep(0.0, band_height, abs(uv.y - band_y));
	}
	shift += in_band * band_strength * (hash(vec2(row, frame + 7.0)) - 0.3) * 8.0 * px;

	// El glitch: franjas de alto al azar que se corren mucho, y la imagen salta un poco hacia arriba o abajo.
	if (glitch > 0.0) {
		float stripes = mix(8.0, 40.0, hash(vec2(glitch_seed, frame)));
		float stripe = floor(uv.y * stripes);
		if (hash(vec2(stripe, glitch_seed + frame)) < 0.45 * glitch) {
			shift += (hash(vec2(stripe + 3.0, glitch_seed + frame)) - 0.5) * 0.12 * glitch;
		}
		uv.y = fract(uv.y + (hash(vec2(frame, glitch_seed)) - 0.5) * 0.03 * glitch);
	}

	vec2 base = vec2(uv.x + shift, uv.y);
	float split = (color_shift + glitch * 6.0) * px;
	vec3 color;
	color.r = texture(screen_texture, base + vec2(split, 0.0)).r;
	color.g = texture(screen_texture, base).g;
	color.b = texture(screen_texture, base - vec2(split, 0.0)).b;

	// La estática: un grano que cambia en cada cuadro, estirado a lo ancho como el de una cinta.
	vec2 cell = vec2(floor(uv.x * grid.x / 3.0), floor(uv.y * grid.y));
	float grain = hash(cell + frame * vec2(17.0, 31.0)) * noise_brightness;
	float amount = clamp(noise + in_band * band_strength * 0.2 + glitch * 0.3, 0.0, 1.0);
	color = mix(color, vec3(grain), amount);

	// Las líneas (fijas, aunque la imagen salte), el brillo que parpadea y las esquinas.
	color *= 1.0 - scanlines * step(0.5, fract(SCREEN_UV.y * grid.y));
	color *= 1.0 - flicker * hash(vec2(frame, 1.0));
	vec2 centered = SCREEN_UV - 0.5;
	color *= 1.0 - vignette * dot(centered, centered) * 2.0;

	COLOR = vec4(color, 1.0);
}
