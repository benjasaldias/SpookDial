extends Control
## Los puntos que unen el nombre y el valor de una línea del resumen de la victoria (S21aa), como en Cuphead: un cuadrado
## de `dot` píxeles cada `gap`, a la altura de la base del texto.

@export var dot := 2
@export var gap := 7
@export var color := Color(0.3, 0.34, 0.47, 1.0)
## A qué altura van, como fracción del alto de la línea.
@export_range(0.0, 1.0) var baseline := 0.68


func _ready() -> void:
	resized.connect(queue_redraw)


func _draw() -> void:
	var y := floorf(size.y * baseline)
	var x := float(gap - dot)
	while x + dot <= size.x - (gap - dot):
		draw_rect(Rect2(x, y, dot, dot), color)
		x += gap
