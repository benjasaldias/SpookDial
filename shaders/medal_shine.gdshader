shader_type canvas_item;
// El medallón de la pantalla de victoria (S21aa): sale de la oscuridad hasta su metal (`light`, en escalones, como
// pixel art) y un brillo lo cruza en diagonal (`sweep`), en píxeles del sprite y solo sobre el metal, no sobre el
// contorno negro.

// De 0 (negro) a 1 (su color).
uniform float light : hint_range(0.0, 1.0) = 1.0;
// Cuántos escalones tiene la subida de la luz.
uniform float light_steps = 5.0;
// Dónde va el brillo en la diagonal, de 0 (arriba a la izquierda) a 1 (abajo a la derecha). Fuera de ese rango, no se
// ve.
uniform float sweep = -1.0;
// El ancho del brillo, en fracción de la diagonal.
uniform float sweep_width = 0.05;
uniform vec4 shine_color : source_color = vec4(1.0, 0.98, 0.9, 1.0);
uniform float shine_amount : hint_range(0.0, 1.0) = 0.65;

void fragment() {
	vec4 color = COLOR;
	vec2 size = 1.0 / TEXTURE_PIXEL_SIZE;
	vec2 texel = floor(UV * size);
	float diagonal = (texel.x + texel.y) / (size.x + size.y);
	float lit = clamp(ceil(light * light_steps) / light_steps, 0.0, 1.0);
	float metal = step(0.06, max(color.r, max(color.g, color.b)));
	float band = 1.0 - step(sweep_width, abs(diagonal - sweep));
	color.rgb = mix(color.rgb, shine_color.rgb, band * metal * shine_amount);
	color.rgb *= lit;
	COLOR = color;
}
