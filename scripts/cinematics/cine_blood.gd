@tool
class_name CineBlood
extends Node2D
## La sangre que sigue cayendo desde la cara de Matías en los créditos (docs/46; Benja, 9-dic): un hilo por ojo, que
## baja desde el mentón hasta el borde del cuadro con una gota más gruesa en la punta, y después gotas que siguen
## bajando por él. Se dibuja en los píxeles de la cara (es hija del nodo que la amplía), con el rojo de su sprite.
##
## Todo sale de `time`, que avanza el AnimationPlayer: el mismo momento dibuja siempre lo mismo.

## El reloj: lo avanza el AnimationPlayer.
@export var time := 0.0:
	set(value):
		time = value
		queue_redraw()
## Dónde empieza cada hilo (bajo el mentón, en la columna de cada ojo) y cuándo empieza a caer.
@export var starts: PackedVector2Array = []
@export var start_times: PackedFloat32Array = []
## Hasta dónde baja (el borde del cuadro, en los píxeles de la cara).
@export var bottom := 40.0
## Cuántos píxeles por segundo baja la punta.
@export var speed := 2.2
## Cada cuánto baja una gota por el hilo, y a qué velocidad.
@export var drop_every := 1.7
@export var drop_speed := 7.0
@export var blood_color := Color("#881d1d")
@export var drop_color := Color("#ad2727")
@export var dark_color := Color("#5c1212")


func _draw() -> void:
	for index in starts.size():
		var start := starts[index].round()
		var begin := start_times[index] if index < start_times.size() else 0.0
		var elapsed := time - begin
		if elapsed <= 0.0:
			continue
		var length := minf(_length(elapsed), bottom - start.y)
		var tip := floorf(length)
		# El hilo: más oscuro arriba, donde ya se secó un poco.
		for row in int(tip):
			var color := dark_color if row < tip - 8.0 and row % 5 == 2 else blood_color
			draw_rect(Rect2(start + Vector2(0, row), Vector2.ONE), color)
		if start.y + tip < bottom:
			# La punta: una gota más gruesa que baja.
			draw_rect(Rect2(start + Vector2(0, tip), Vector2.ONE), drop_color)
			draw_rect(Rect2(start + Vector2(0, tip + 1), Vector2.ONE), blood_color)
			draw_rect(Rect2(start + Vector2(1 if index % 2 == 0 else -1, tip), Vector2.ONE), dark_color)
		# Las gotas que siguen bajando por el hilo.
		var phase := index * 0.6
		var drops_from := maxf(0.0, elapsed - phase)
		var count := int(drops_from / drop_every) + 1
		for drop in range(maxi(0, count - 6), count):
			var y := (drops_from - drop * drop_every) * drop_speed
			if y < 0.0 or y > tip - 1.0:
				continue
			draw_rect(Rect2(start + Vector2(0, floorf(y)), Vector2(1, 2)), drop_color)


## Cuánto bajó la punta tras `elapsed` segundos: a pulsos, como la sangre (nunca se devuelve).
func _length(elapsed: float) -> float:
	return speed * (elapsed + 0.3 * sin(elapsed * 1.7))
