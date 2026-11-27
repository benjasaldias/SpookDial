extends Node
## El viento del cuarto (pedido de Benja, 26 de noviembre). Cada tanto, una ráfaga (WindGusts) mueve en loop las
## cortinas abiertas (su animación Wind) y la luz de la luna sobre el escritorio (IdleWind, o EnemyWind si hay sombra).
## El escritorio tiene solo 4 cuadros, así que se reparten parejo en cada vuelta de las cortinas y van al mismo ritmo.
## Mientras sopla, suena el viento en loop, bajo, que sube al empezar y se apaga al terminar.
## Con las cortinas cerradas no hay viento: no se mueven ni suena, y la ráfaga que tocaba se pierde. Durante una ronda
## de Audio Sync o un audio de un amigo el viento no se oye, para no tapar lo que hay que escuchar (las cortinas
## siguen moviéndose).
## Es el único que elige qué animación muestran las cortinas y el escritorio: ScreamerManager le dice si las cortinas
## están cerradas (closed) y si hay sombra (shadow).

const WindGusts := preload("res://scripts/core/wind_gusts.gd")

## Las animaciones de Benja (art/sprites/curtains_sprite.aseprite y desk_sprite.aseprite).
const CURTAINS_OPEN := &"Open"
const CURTAINS_CLOSED := &"Closed"
const CURTAINS_WIND := &"Wind"
const DESK_CLEAN := &"Idle"
const DESK_SHADOW := &"Enemy"
const DESK_CLEAN_WIND := &"IdleWind"
const DESK_SHADOW_WIND := &"EnemyWind"
## Segundos que tarda el sonido en apagarse si se corta de golpe (se cerraron las cortinas o empezó un audio).
const CUT_FADE_SECONDS := 0.4
## Segundos que se saltan al empezar y al terminar el archivo de sonido: ahí casi no se oye.
const SOUND_EDGE_SECONDS := 0.5
## El volumen más bajo, en decibeles, antes de detener el sonido.
const SILENT_DB := -60.0

@export var curtains: AnimatedSprite2D
@export var desk_surface: AnimatedSprite2D

## Las cortinas están cerradas: no hay viento.
var closed := false:
	set(value):
		closed = value
		if closed and gusts != null:
			gusts.stop()
		refresh()

## Algo en la ventana hace sombra sobre el escritorio.
var shadow := false:
	set(value):
		shadow = value
		refresh()

## Las ráfagas; null hasta setup().
var gusts: WindGusts
## Elige cuándo sopla, cuánto dura y desde dónde suena. Las pruebas le dan una semilla.
var rng := RandomNumberGenerator.new()

## Qué tan fuerte suena ahora, de 0 a 1.
var _level := 0.0
## El volumen del sonido en la escena (el volumen con la ráfaga en su punto más fuerte).
var _full_db := 0.0

@onready var _sound: AudioStreamPlayer = $WindSound


func _ready() -> void:
	_full_db = _sound.volume_db
	refresh()


## Empieza a contar las ráfagas con los valores de `balance`. Con `random_seed` distinta de 0, siempre las mismas.
func setup(balance: BalanceData, random_seed := 0) -> void:
	if random_seed != 0:
		rng.seed = random_seed
	else:
		rng.randomize()
	gusts = WindGusts.new(balance, rng, cycle_seconds())


## Segundos que dura una vuelta de la animación del viento de las cortinas.
func cycle_seconds() -> float:
	return _length(curtains.sprite_frames, CURTAINS_WIND)


## Hay una ráfaga.
func is_blowing() -> bool:
	return gusts != null and gusts.blowing


## Se oye el viento.
func is_sounding() -> bool:
	return _sound.playing and _level > 0.0


## Avanza `delta` segundos. Con `busy` (una ronda de Audio Sync o un audio de un amigo), el viento no se oye.
func advance(delta: float, busy: bool) -> void:
	if gusts == null:
		return
	var was_blowing := gusts.blowing
	gusts.advance(delta, not closed)
	if gusts.blowing and not was_blowing:
		_start_sound()
	refresh()
	_advance_sound(delta, busy)


## Muestra las cortinas y el escritorio como van: cerradas, quietas o con el viento en su punto de la vuelta.
func refresh() -> void:
	if curtains == null or desk_surface == null:
		return
	var blowing := is_blowing() and not closed
	if closed:
		_show(curtains, CURTAINS_CLOSED, 0)
	elif blowing:
		_show(curtains, CURTAINS_WIND, _frame_at(curtains.sprite_frames, CURTAINS_WIND, gusts.cycle_time()))
	else:
		_show(curtains, CURTAINS_OPEN, 0)
	if blowing:
		var animation := DESK_SHADOW_WIND if shadow else DESK_CLEAN_WIND
		var count := desk_surface.sprite_frames.get_frame_count(animation)
		_show(desk_surface, animation, mini(floori(gusts.cycle_progress() * count), count - 1))
	else:
		_show(desk_surface, DESK_SHADOW if shadow else DESK_CLEAN, 0)


## El sonido empieza en un punto al azar del archivo, para que cada ráfaga suene distinta.
func _start_sound() -> void:
	var last := _sound.stream.get_length() - gusts.length - SOUND_EDGE_SECONDS
	_level = 0.0
	_sound.volume_db = SILENT_DB
	_sound.play(rng.randf_range(SOUND_EDGE_SECONDS, maxf(last, SOUND_EDGE_SECONDS)))


## El volumen sigue a la ráfaga, sin saltos: si se corta, se apaga en CUT_FADE_SECONDS. Apagado y sin ráfaga, se
## detiene.
func _advance_sound(delta: float, busy: bool) -> void:
	var target := 0.0 if busy or closed else gusts.loudness()
	_level = move_toward(_level, target, delta / CUT_FADE_SECONDS)
	if _level <= 0.0 and not gusts.blowing:
		_sound.stop()
		return
	_sound.volume_db = maxf(_full_db + linear_to_db(_level), SILENT_DB)


## Pone `animation` en el cuadro `frame`, sin tocar lo que ya está así.
func _show(sprite: AnimatedSprite2D, animation: StringName, frame: int) -> void:
	if sprite.animation != animation:
		sprite.animation = animation
	if sprite.frame != frame:
		sprite.frame = frame


## El cuadro de `animation` que se ve a los `seconds` segundos de empezar, con la duración de cada cuadro que le dio
## Benja en Aseprite.
static func _frame_at(frames: SpriteFrames, animation: StringName, seconds: float) -> int:
	var speed := frames.get_animation_speed(animation)
	var end := 0.0
	for index in frames.get_frame_count(animation):
		end += frames.get_frame_duration(animation, index) / speed
		if seconds < end:
			return index
	return frames.get_frame_count(animation) - 1


static func _length(frames: SpriteFrames, animation: StringName) -> float:
	var speed := frames.get_animation_speed(animation)
	var total := 0.0
	for index in frames.get_frame_count(animation):
		total += frames.get_frame_duration(animation, index) / speed
	return total
