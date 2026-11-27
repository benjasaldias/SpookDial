extends RefCounted
## Las ráfagas de viento (pedido de Benja, 26 de noviembre): cada tanto, el viento mueve las cortinas abiertas unas
## vueltas enteras de su animación, y entre una ráfaga y la siguiente pasan unos segundos al azar (wind_gap y
## wind_loops, en balance.tres). Con las cortinas cerradas no sopla: la ráfaga en curso se corta y la que tocaba se
## salta. Lógica pura: lleva el tiempo, y Wind (scripts/desk/wind.gd) lo muestra y lo hace sonar.

## Segundos que tarda el viento en subir al empezar una ráfaga…
const FADE_IN_SECONDS := 1.0
## …y en apagarse al final, mientras las cortinas vuelven a su lugar.
const FADE_OUT_SECONDS := 1.5

## Hay una ráfaga.
var blowing := false
## Segundos desde que empezó la ráfaga.
var time := 0.0
## Segundos que dura la ráfaga: vueltas enteras de la animación, así que termina con las cortinas en su lugar.
var length := 0.0

var _balance: BalanceData
var _rng: RandomNumberGenerator
## Segundos que dura una vuelta de la animación del viento de las cortinas.
var _cycle: float
## Segundos que faltan para la próxima ráfaga.
var _wait := 0.0


func _init(balance: BalanceData, rng: RandomNumberGenerator, cycle_seconds: float) -> void:
	_balance = balance
	_rng = rng
	_cycle = cycle_seconds
	_wait = _next_gap()


## Avanza `delta` segundos. Sin `allowed` (las cortinas cerradas) no sopla: la ráfaga en curso se corta, y si tocaba
## una, se salta y se espera la siguiente.
func advance(delta: float, allowed: bool) -> void:
	if blowing:
		time += delta
		if not allowed or time >= length:
			stop()
		return
	_wait -= delta
	if _wait > 0.0:
		return
	if allowed:
		blowing = true
		time = 0.0
		length = _rng.randi_range(_balance.wind_loops.x, _balance.wind_loops.y) * _cycle
	else:
		_wait = _next_gap()


## Corta la ráfaga, si hay una, y empieza la espera de la siguiente.
func stop() -> void:
	if not blowing:
		return
	blowing = false
	_wait = _next_gap()


## En qué parte de su vuelta va la ráfaga, en segundos desde el comienzo de la vuelta.
func cycle_time() -> float:
	return fposmod(time, _cycle)


## En qué parte de su vuelta va la ráfaga, de 0 (empieza) a 1 (termina).
func cycle_progress() -> float:
	return cycle_time() / _cycle


## Qué tan fuerte suena el viento, de 0 a 1: sube al empezar la ráfaga y baja antes de que termine.
func loudness() -> float:
	if not blowing:
		return 0.0
	return clampf(minf(time / FADE_IN_SECONDS, (length - time) / FADE_OUT_SECONDS), 0.0, 1.0)


func _next_gap() -> float:
	return _rng.randf_range(_balance.wind_gap.x, _balance.wind_gap.y)
