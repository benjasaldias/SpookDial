extends VBoxContainer
## La columna de un menú (el principal, la pausa o el final de la noche) con el marco de placa detrás: pixel art de
## Claude (art/ui/menu_frame.png), que trae el tema del menú como MenuFrame. El marco se dibuja `padding` píxeles
## por fuera de la columna, así que no cambia cómo se acomodan los botones ni las rutas de sus nodos.
## Desde S21aa, la pantalla de victoria lo apaga (`framed`): se ve a pantalla completa, sobre el amanecer.

## Cuánto sobresale el marco alrededor de la columna.
@export var padding := Vector2i(32, 28)
## Se dibuja el marco.
@export var framed := true:
	set(value):
		framed = value
		queue_redraw()


func _draw() -> void:
	if not framed:
		return
	var frame := get_theme_stylebox(&"panel", &"MenuFrame")
	draw_style_box(frame, Rect2(-Vector2(padding), size + Vector2(padding) * 2.0))
