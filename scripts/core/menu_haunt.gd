extends RefCounted
## Lo que pasa en el fondo del menú (pedido de Benja, 27 de noviembre). La imagen es la de una cinta VHS vieja
## (shaders/vhs.gdshader) y, cada tanto, pasa una de 3 cosas:
## - Un glitch corto: la imagen se descompone un instante y suena un trozo al azar del sonido de VHS, que se corta de
##   golpe cuando la imagen se arregla.
## - Un glitch largo: suena una de las ráfagas del sonido de glitch, y mientras suena la imagen se descompone a tirones.
## - Una presencia: algo respira cerca de la ventana. Su volumen sube y baja suave, como si se acercara y se alejara, y
##   nunca se corta de golpe, porque la respiración tiene eco.
## Los dos glitches no se juntan: el que toca mientras suena el otro espera. La presencia va aparte.
## Lógica pura: MenuVhs la avanza, mueve el shader y hace sonar cada cosa.

enum Event { GLITCH_STARTED, GLITCH_ENDED, BURST_STARTED, BURST_ENDED, PRESENCE_STARTED, PRESENCE_ENDED }

## Cuánto dura un tirón (y cada pausa entre tirones) durante un glitch largo, en segundos.
const BURST_FLICKER := Vector2(0.04, 0.16)
## Qué tanto se descompone la imagen entre dos tirones de un glitch largo.
const BURST_REST_LEVEL := 0.25
## La primera espera de cada cosa es esta fracción de su espera más corta (al abrir el menú pasa algo pronto).
const FIRST_WAIT := Vector2(0.25, 0.75)

## Segundos entre dos glitches cortos (x: lo menos, y: lo más) y cuánto dura cada uno.
var glitch_gap := Vector2(4.0, 10.0)
var glitch_seconds := Vector2(0.08, 0.26)
## De dónde puede salir el trozo del sonido de VHS, en segundos del archivo (x: desde, y: hasta): solo donde suena algo.
var clip_regions := PackedVector2Array()
## Segundos entre dos glitches largos, y las ráfagas del sonido (x: desde, y: hasta), separadas por silencios.
var burst_gap := Vector2(18.0, 35.0)
var burst_segments := PackedVector2Array()
## Segundos entre dos presencias (desde que termina una).
var presence_gap := Vector2(15.0, 30.0)
## Los tramos de cada sonido de presencia (uno por respiración, con su eco), qué tan seguido sale cada sonido y cuántos
## segundos tarda en acercarse del todo (presence_rise si no lo dice).
var presence_segments: Array[PackedVector2Array] = []
var presence_weights := PackedFloat32Array()
var presence_rises := PackedFloat32Array()
var presence_rise := 2.5

var rng: RandomNumberGenerator

## El glitch corto en curso: los segundos que le quedan (0 si no hay) y desde dónde suena su trozo.
var glitch_left := 0.0
var clip_from := 0.0
## El glitch largo en curso: los segundos que le quedan (0 si no hay) y su ráfaga.
var burst_left := 0.0
var burst_segment := Vector2.ZERO
## La presencia en curso: cuál sonido (-1 si no hay), su tramo, cuánto lleva y si viene desde la izquierda.
var presence_sound := -1
var presence_segment := Vector2.ZERO
var presence_time := 0.0
var presence_from_left := true
## Cambia con cada glitch, para que ninguno se vea igual.
var glitch_seed := 0.0

var _glitch_wait := 0.0
var _burst_wait := 0.0
var _presence_wait := 0.0
var _flicker_left := 0.0
var _flicker_on := false


func _init(random: RandomNumberGenerator) -> void:
	rng = random


## Empieza a contar. Llamarla después de dar los valores.
func start() -> void:
	_glitch_wait = _first_wait(glitch_gap)
	_burst_wait = _first_wait(burst_gap)
	_presence_wait = _first_wait(presence_gap)


## Avanza `delta` segundos. Devuelve lo que empezó y terminó, en orden.
func advance(delta: float) -> Array[Event]:
	var events: Array[Event] = []
	_advance_glitch(delta, events)
	_advance_burst(delta, events)
	_advance_presence(delta, events)
	return events


## Qué tanto se descompone la imagen ahora, de 0 a 1.
func glitch_level() -> float:
	if glitch_left > 0.0:
		return 1.0
	if burst_left > 0.0:
		return 1.0 if _flicker_on else BURST_REST_LEVEL
	return 0.0


## Hay una presencia.
func has_presence() -> bool:
	return presence_sound >= 0


## Cuánto dura la presencia en curso.
func presence_length() -> float:
	return presence_segment.y - presence_segment.x


## Segundos que tarda en acercarse del todo la presencia en curso.
func rise_seconds() -> float:
	if presence_sound >= 0 and presence_sound < presence_rises.size():
		return presence_rises[presence_sound]
	return presence_rise


## Qué tan cerca está la presencia, de 0 a 1: sube suave en rise_seconds() y después baja suave hasta 0 al terminar
## su tramo.
func presence_level() -> float:
	if not has_presence():
		return 0.0
	var length := presence_length()
	var rise := minf(rise_seconds(), length * 0.5)
	var coming := smoothstep(0.0, rise, presence_time)
	var leaving := 1.0 - smoothstep(rise, length, presence_time)
	return clampf(coming * leaving, 0.0, 1.0)


## Qué parte de su camino lleva la presencia, de 0 a 1 (para moverla de un lado al otro).
func presence_progress() -> float:
	return clampf(presence_time / presence_length(), 0.0, 1.0) if has_presence() else 0.0


func _advance_glitch(delta: float, events: Array[Event]) -> void:
	if glitch_left > 0.0:
		glitch_left -= delta
		if glitch_left <= 0.0:
			glitch_left = 0.0
			events.append(Event.GLITCH_ENDED)
		return
	_glitch_wait -= delta
	if _glitch_wait > 0.0:
		return
	if burst_left > 0.0:
		# Durante un glitch largo no hay cortos: el que toca, después.
		_glitch_wait = _wait(glitch_gap)
		return
	var length := rng.randf_range(glitch_seconds.x, glitch_seconds.y)
	var regions: Array[Vector2] = []
	for region: Vector2 in clip_regions:
		if region.y - region.x >= length:
			regions.append(region)
	if regions.is_empty() and not clip_regions.is_empty():
		# Ningún tramo alcanza: el glitch dura lo que el tramo más largo.
		var longest := clip_regions[0]
		for region: Vector2 in clip_regions:
			if region.y - region.x > longest.y - longest.x:
				longest = region
		regions.append(longest)
		length = longest.y - longest.x
	if regions.is_empty():
		clip_from = 0.0
	else:
		var region := regions[rng.randi_range(0, regions.size() - 1)]
		clip_from = rng.randf_range(region.x, region.y - length)
	glitch_left = length
	glitch_seed = rng.randf_range(0.0, 1000.0)
	_glitch_wait = _wait(glitch_gap)
	events.append(Event.GLITCH_STARTED)


func _advance_burst(delta: float, events: Array[Event]) -> void:
	if burst_left > 0.0:
		burst_left -= delta
		_flicker_left -= delta
		if _flicker_left <= 0.0:
			_flicker_on = not _flicker_on
			_flicker_left = rng.randf_range(BURST_FLICKER.x, BURST_FLICKER.y)
		if burst_left <= 0.0:
			burst_left = 0.0
			_flicker_on = false
			_burst_wait = _wait(burst_gap)
			events.append(Event.BURST_ENDED)
		return
	_burst_wait -= delta
	if _burst_wait > 0.0 or burst_segments.is_empty() or glitch_left > 0.0:
		return
	burst_segment = burst_segments[rng.randi_range(0, burst_segments.size() - 1)]
	burst_left = burst_segment.y - burst_segment.x
	glitch_seed = rng.randf_range(0.0, 1000.0)
	_flicker_on = true
	_flicker_left = rng.randf_range(BURST_FLICKER.x, BURST_FLICKER.y)
	events.append(Event.BURST_STARTED)


func _advance_presence(delta: float, events: Array[Event]) -> void:
	if has_presence():
		presence_time += delta
		if presence_time >= presence_length():
			presence_sound = -1
			presence_time = 0.0
			_presence_wait = _wait(presence_gap)
			events.append(Event.PRESENCE_ENDED)
		return
	_presence_wait -= delta
	if _presence_wait > 0.0:
		return
	var sound := _pick_sound()
	if sound < 0:
		_presence_wait = _wait(presence_gap)
		return
	var segments := presence_segments[sound]
	presence_sound = sound
	presence_segment = segments[rng.randi_range(0, segments.size() - 1)]
	presence_time = 0.0
	presence_from_left = rng.randf() < 0.5
	events.append(Event.PRESENCE_STARTED)


## Un sonido de presencia al azar, según su peso, entre los que tienen tramos; -1 si ninguno.
func _pick_sound() -> int:
	var total := 0.0
	for index in presence_segments.size():
		if not presence_segments[index].is_empty():
			total += _weight(index)
	if total <= 0.0:
		return -1
	var roll := rng.randf() * total
	for index in presence_segments.size():
		if presence_segments[index].is_empty():
			continue
		roll -= _weight(index)
		if roll < 0.0:
			return index
	for index in range(presence_segments.size() - 1, -1, -1):
		if not presence_segments[index].is_empty():
			return index
	return -1


func _weight(index: int) -> float:
	return presence_weights[index] if index < presence_weights.size() else 1.0


func _wait(gap: Vector2) -> float:
	return rng.randf_range(gap.x, gap.y)


func _first_wait(gap: Vector2) -> float:
	return gap.x * rng.randf_range(FIRST_WAIT.x, FIRST_WAIT.y)
