@tool
class_name CineStorm
extends Node2D
## La tormenta roja que sale de León mientras levita (docs/46; Benja, 9-dic: rayos de tormenta, no láseres). Cada rayo
## es un zigzag de píxeles con ramas que nace en su cuerpo, sale en cualquier dirección y dura unos pocos cuadros:
## primero blanco, después rojo y al final se apaga. Al empezar son pocos y cortos; al final, muchos y largos, y en la
## descarga (`burst`) salen todos a la vez hasta los bordes.
##
## Todo sale de `time`, que avanza el AnimationPlayer: el mismo momento dibuja siempre los mismos rayos (las capturas y
## el video salen iguales). Va como hijo del personaje (León) y sigue su `lift`. Su luz (`light`, un CineLight) se
## enciende con los rayos que se ven. Los rayos salen de detrás de él: donde se ve su sprite (su `silhouette()`) no se
## dibuja nada, ni el fogonazo, para que no le tapen las animaciones (Benja, 9-dic).
## Cada rayo que nace mientras corre el reloj se avisa con `bolts_born`, con su largo: CineStormSound lo hace sonar
## (Benja, 10-dic).

## Nacieron rayos desde el último cambio de `time`: cada uno con `at` (cuándo nació) y `length` (su largo, en píxeles).
signal bolts_born(bolts: Array[Dictionary])

## Cada cuánto puede nacer un rayo, en segundos.
const SLOT := 1.0 / 60.0
## Lo que dura un rayo, en segundos.
const LIFE_MIN := 0.06
const LIFE_MAX := 0.16
## Cuántos rayos más nacen en cada SLOT con la descarga entera.
const BURST_PER_SLOT := 4.0
## Si el reloj salta más que esto (una captura que va a otro momento, una escena que empieza), los rayos del salto no
## se avisan: no nacieron mientras se veía.
const BIRTH_WINDOW := 0.25

## El reloj de la tormenta: lo avanza el AnimationPlayer.
@export var time := 0.0:
	set(value):
		var before := time
		time = value
		if value > before and value - before <= BIRTH_WINDOW and not Engine.is_editor_hint():
			var born := births(before, value)
			if not born.is_empty():
				bolts_born.emit(born)
		_update()
## Cuántos rayos nacen por segundo.
@export var rate := 0.0:
	set(value):
		rate = value
		_update()
## El largo de los rayos más largos, en píxeles (los demás, entre la mitad y este).
@export var reach := 20.0:
	set(value):
		reach = value
		_update()
## La descarga final, de 0 a 1: rayos largos en todas direcciones, que llegan a los bordes.
@export_range(0.0, 1.0) var burst := 0.0:
	set(value):
		burst = value
		_update()
## Un fogonazo rojo sobre todo el cuadro, de 0 a 1 (el instante de la descarga).
@export_range(0.0, 1.0) var flash := 0.0:
	set(value):
		flash = value
		_update()
## De dónde salen, sobre los pies del personaje: el pecho.
@export var chest := 10
@export var storm_seed := 7
## La luz roja que encienden los rayos.
@export var light: CineLight
## La energía de la luz con un rayo recién nacido (se suman, hasta `light_max`).
@export var light_per_bolt := 0.35
@export var light_max := 2.4
## Los colores: el centro de un rayo nuevo, su cuerpo y su resplandor (se suman a lo de atrás).
@export var core_color := Color(1.0, 0.86, 0.82)
@export var bolt_color := Color(1.0, 0.16, 0.12)
@export var glow_color := Color(0.42, 0.02, 0.03)
@export var flash_color := Color(0.75, 0.1, 0.08)

var _bolts: Array[Dictionary] = []
## Lo que se ve del personaje, en las coordenadas de la tormenta: un byte por píxel de `_hide_rect`, 1 donde está él.
var _hide_rect := Rect2i()
var _hide := PackedByteArray()


func _ready() -> void:
	if material == null:
		var add := CanvasItemMaterial.new()
		add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		material = add
	_update()


## De dónde salen los rayos ahora (el pecho, más lo que flota el personaje).
func origin() -> Vector2:
	var lift := 0
	var parent := get_parent()
	if parent != null and parent.get(&"lift") != null:
		lift = int(parent.get(&"lift"))
	return Vector2(0, -chest - lift)


## Los rayos que se ven en el momento `at`: cada uno con sus puntos, sus ramas, su edad (de 0 a 1) y si destella.
func bolts_at(at: float) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	if rate <= 0.0 and burst <= 0.0:
		return result
	var first := maxi(0, floori((at - LIFE_MAX) / SLOT))
	var last := floori(at / SLOT)
	for slot in range(first, last + 1):
		var picker := RandomNumberGenerator.new()
		picker.seed = hash(Vector2i(storm_seed, slot))
		var expected := rate * SLOT + burst * BURST_PER_SLOT
		var count := int(expected) + (1 if picker.randf() < fmod(expected, 1.0) else 0)
		for index in count:
			var life := picker.randf_range(LIFE_MIN, LIFE_MAX)
			var long_roll := picker.randf()
			var age := at - slot * SLOT
			if age < 0.0 or age > life:
				continue
			var shape := RandomNumberGenerator.new()
			shape.seed = hash(Vector3i(storm_seed, slot, index))
			# En la descarga, casi todos son largos: llegan a los bordes del cuadro.
			result.append(_bolt(shape, age / life, burst > 0.0 and long_roll < 0.85))
	return result


## Los rayos que nacen después de `from` y hasta `to`: cuándo nace cada uno (`at`) y su largo (`length`), los mismos
## que dibuja bolts_at().
func births(from: float, to: float) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	if rate <= 0.0 and burst <= 0.0:
		return result
	for slot in range(floori(from / SLOT) + 1, floori(to / SLOT) + 1):
		var picker := RandomNumberGenerator.new()
		picker.seed = hash(Vector2i(storm_seed, slot))
		var expected := rate * SLOT + burst * BURST_PER_SLOT
		var count := int(expected) + (1 if picker.randf() < fmod(expected, 1.0) else 0)
		for index in count:
			picker.randf_range(LIFE_MIN, LIFE_MAX)
			var long_roll := picker.randf()
			var shape := RandomNumberGenerator.new()
			shape.seed = hash(Vector3i(storm_seed, slot, index))
			var heading := _heading(shape, burst > 0.0 and long_roll < 0.85)
			result.append({"at": slot * SLOT, "length": heading.y, "slot": slot, "index": index})
	return result


## Hacia dónde sale un rayo (x, en radianes) y su largo (y, en píxeles): lo primero que se saca de su `rng`.
func _heading(rng: RandomNumberGenerator, long_one: bool) -> Vector2:
	# Hacia cualquier lado, un poco más hacia arriba (el techo de la caverna).
	var angle := rng.randf_range(0.0, TAU)
	if rng.randf() < 0.35:
		angle = -PI / 2.0 + rng.randf_range(-1.1, 1.1)
	var length := rng.randf_range(0.5, 1.0) * reach
	if long_one:
		length = rng.randf_range(90.0, 150.0)
	return Vector2(angle, length)


func _bolt(rng: RandomNumberGenerator, age: float, long_one: bool) -> Dictionary:
	var heading := _heading(rng, long_one)
	var angle := heading.x
	var length := heading.y
	var trunk := _zigzag(rng, Vector2.from_angle(angle) * rng.randf_range(2.0, 4.0), angle, length)
	var branches: Array[PackedVector2Array] = []
	for branch in rng.randi_range(0 if length < 18.0 else 1, 3 if length > 50.0 else 2):
		var from := rng.randi_range(1, maxi(1, trunk.size() - 2))
		if from >= trunk.size():
			continue
		var side := (1.0 if rng.randf() < 0.5 else -1.0) * rng.randf_range(0.5, 1.1)
		branches.append(_zigzag(rng, trunk[from], angle + side, length * rng.randf_range(0.2, 0.45)))
	# Algunos se apagan un instante y vuelven (el parpadeo de un rayo de verdad).
	var stutter := rng.randf() < 0.4
	return {"trunk": trunk, "branches": branches, "age": age, "stutter": stutter}


## Un zigzag desde `start` hacia `angle`: tramos de 3 a 8 píxeles, cada uno torcido al azar (a veces de golpe) pero
## volviendo a su rumbo.
func _zigzag(rng: RandomNumberGenerator, start: Vector2, angle: float, length: float) -> PackedVector2Array:
	var points := PackedVector2Array([start.round()])
	var at := start
	var heading := angle
	var travelled := 0.0
	while travelled < length:
		var step := rng.randf_range(3.0, 8.0)
		var kink := 1.25 if rng.randf() < 0.8 else 1.9
		heading = lerp_angle(heading + rng.randf_range(-kink, kink), angle, 0.4)
		at += Vector2.from_angle(heading) * step
		points.append(at.round())
		travelled += step
	return points


func _update() -> void:
	if not is_inside_tree():
		return
	_bolts = bolts_at(time)
	if light != null:
		var energy := 0.0
		for bolt in _bolts:
			energy += light_per_bolt * (1.0 - float(bolt["age"]))
		energy = minf(energy + flash * light_max, light_max) * modulate.a
		light.energy = energy
		light.position = origin()
	queue_redraw()


## Lo que tapa el personaje: su silueta de ahora, que se lee al dibujar (cuando ya cambió su cuadro y su `lift`).
func _read_silhouette() -> void:
	_hide_rect = Rect2i()
	_hide = PackedByteArray()
	var parent := get_parent()
	if parent == null or not parent.has_method(&"silhouette") or (_bolts.is_empty() and flash <= 0.0):
		return
	var shape: Dictionary = parent.call(&"silhouette")
	var rect: Rect2i = shape["rect"]
	rect.position -= Vector2i(position.round())
	_hide_rect = rect
	_hide = shape["mask"]


## Si el píxel `at` (en las coordenadas de la tormenta) queda detrás del personaje.
func hidden(at: Vector2) -> bool:
	var local := Vector2i(at.floor()) - _hide_rect.position
	if local.x < 0 or local.y < 0 or local.x >= _hide_rect.size.x or local.y >= _hide_rect.size.y:
		return false
	return _hide[local.y * _hide_rect.size.x + local.x] == 1


func _draw() -> void:
	_read_silhouette()
	var center := origin()
	if flash > 0.0:
		_draw_around(Rect2i(Vector2i(center) - Vector2i(400, 400), Vector2i(800, 800)), flash_color * flash)
	for bolt in _bolts:
		var age := float(bolt["age"])
		if bool(bolt["stutter"]) and age > 0.35 and age < 0.5:
			continue
		var core := core_color if age < 0.35 else (bolt_color if age < 0.75 else glow_color)
		var body := bolt_color if age < 0.75 else glow_color
		var fade := 1.0 if age < 0.75 else 0.6
		_draw_path(bolt["trunk"], center, core, body * fade, glow_color * fade)
		for branch: PackedVector2Array in bolt["branches"]:
			_draw_path(branch, center, body * fade, glow_color * fade, Color(0, 0, 0, 0))


## Un tramo de rayo, píxel a píxel: el resplandor a los lados, el cuerpo y el centro encima.
func _draw_path(points: PackedVector2Array, center: Vector2, core: Color, body: Color, glow: Color) -> void:
	var pixels := PackedVector2Array()
	for index in range(1, points.size()):
		_line_pixels(points[index - 1], points[index], pixels)
	# Solo lo que asoma de detrás del personaje.
	var shown := PackedVector2Array()
	for pixel in pixels:
		if not hidden(center + pixel):
			shown.append(center + pixel)
	if glow.a > 0.0:
		for pixel in shown:
			for side: Vector2 in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
				if not hidden(pixel + side):
					draw_rect(Rect2(pixel + side, Vector2.ONE), glow)
	for pixel in shown:
		draw_rect(Rect2(pixel, Vector2.ONE), body)
	# El centro, más claro, solo en los primeros píxeles que se ven de cada tramo (donde el rayo es más grueso).
	var bright := mini(shown.size(), maxi(6, shown.size() * 2 / 3))
	for index in bright:
		draw_rect(Rect2(shown[index], Vector2.ONE), core)


## Pinta `rect` de `color`, menos donde está el personaje.
func _draw_around(rect: Rect2i, color: Color) -> void:
	var hole := rect.intersection(_hide_rect)
	if hole.size.x <= 0 or hole.size.y <= 0:
		draw_rect(Rect2(rect), color)
		return
	draw_rect(Rect2(rect.position.x, rect.position.y, rect.size.x, hole.position.y - rect.position.y), color)
	draw_rect(Rect2(rect.position.x, hole.end.y, rect.size.x, rect.end.y - hole.end.y), color)
	draw_rect(Rect2(rect.position.x, hole.position.y, hole.position.x - rect.position.x, hole.size.y), color)
	draw_rect(Rect2(hole.end.x, hole.position.y, rect.end.x - hole.end.x, hole.size.y), color)
	# Dentro del rectángulo del personaje, fila por fila, los tramos que no son él.
	# (Las coordenadas son negativas a la izquierda del personaje: un tramo abierto se marca aparte, no con -1.)
	for y in range(hole.position.y, hole.end.y):
		var in_run := false
		var run_from := 0
		for x in range(hole.position.x, hole.end.x + 1):
			var free := x < hole.end.x and not hidden(Vector2(x, y))
			if free and not in_run:
				in_run = true
				run_from = x
			elif not free and in_run:
				draw_rect(Rect2(run_from, y, x - run_from, 1), color)
				in_run = false


## Los píxeles de una línea de `from` a `to` (Bresenham), sin repetir el primero.
func _line_pixels(from: Vector2, to: Vector2, into: PackedVector2Array) -> void:
	var x0 := int(from.x)
	var y0 := int(from.y)
	var x1 := int(to.x)
	var y1 := int(to.y)
	var dx := absi(x1 - x0)
	var dy := -absi(y1 - y0)
	var sx := 1 if x0 < x1 else -1
	var sy := 1 if y0 < y1 else -1
	var err := dx + dy
	var first := true
	while true:
		if not first or into.is_empty():
			into.append(Vector2(x0, y0))
		first = false
		if x0 == x1 and y0 == y1:
			break
		var e2 := 2 * err
		if e2 >= dy:
			err += dy
			x0 += sx
		if e2 <= dx:
			err += dx
			y0 += sy
