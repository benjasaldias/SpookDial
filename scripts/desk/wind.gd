extends Node
## El viento del cuarto (pedido de Benja, 26 de noviembre). Cada tanto, una ráfaga (WindGusts) mueve en loop las
## cortinas abiertas (su animación Wind) y la luz de la luna sobre el escritorio (IdleWind, o EnemyWind si hay sombra).
## El escritorio tiene solo 4 cuadros, así que se reparten parejo en cada vuelta de las cortinas y van al mismo ritmo.
## Mientras sopla, suena el viento en loop, bajo, que sube al empezar y se apaga al terminar.
## El viento es de afuera (decisión de Benja, 27 de noviembre): con las cortinas cerradas sigue soplando, pero las
## cortinas y la luz quedan quietas y el sonido se oye apagado (un pasa bajos en el canal Wind). Si se
## abren a mitad de una ráfaga, se mueven de nuevo y se oye claro. Durante una ronda de Audio Sync o un audio de un
## amigo el viento no se oye, para no tapar lo que hay que escuchar (las cortinas siguen moviéndose). Qué tan apagado
## suena se ajusta en el Inspector (muffled_cutoff_hz y muffled_db).
## Es el único que elige qué animación muestran las cortinas y el escritorio: ScreamerManager le dice si las cortinas
## están cerradas (closed) y si hay sombra (shadow). También lo usa el menú, con las cortinas siempre abiertas.

const WindGusts := preload("res://scripts/core/wind_gusts.gd")

## Las animaciones de Benja (art/sprites/curtains_sprite.aseprite y desk_sprite.aseprite).
const CURTAINS_OPEN := &"Open"
const CURTAINS_CLOSED := &"Closed"
const CURTAINS_WIND := &"Wind"
const DESK_CLEAN := &"Idle"
const DESK_SHADOW := &"Enemy"
const DESK_CLEAN_WIND := &"IdleWind"
const DESK_SHADOW_WIND := &"EnemyWind"
## Segundos que tarda el sonido en apagarse si se corta de golpe (empezó un audio o una ronda de Audio Sync).
const CUT_FADE_SECONDS := 0.4
## Segundos que tarda el sonido en quedar apagado (o claro) al cerrar (o abrir) las cortinas.
const MUFFLE_SECONDS := 0.3
## El corte del pasa bajos con las cortinas abiertas: deja pasar todo.
const OPEN_CUTOFF_HZ := 20500.0
## Segundos que se saltan al empezar y al terminar el archivo de sonido: ahí casi no se oye.
const SOUND_EDGE_SECONDS := 0.5
## El volumen más bajo, en decibeles, antes de detener el sonido.
const SILENT_DB := -60.0

@export var curtains: AnimatedSprite2D
@export var desk_surface: AnimatedSprite2D
## El corte del pasa bajos con las cortinas cerradas, en Hz: deja solo el rumor grave. El viento es casi un aullido
## entre 350 y 500 Hz, así que un corte más alto casi no se nota (en 400 Hz, el aullido baja 5 dB; en 200 Hz, 14 dB y
## todo el viento unos 10 dB, como el ambiente del cuarto).
@export_range(50.0, 2000.0, 10.0) var muffled_cutoff_hz := 200.0
## Lo que baja además el volumen con las cortinas cerradas, en decibeles (el pasa bajos ya lo baja).
@export_range(-20.0, 0.0, 0.5) var muffled_db := 0.0

## Las cortinas están cerradas: quietas, y el viento se oye apagado.
var closed := false:
	set(value):
		closed = value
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
## Qué tan apagado suena ahora, de 0 (claro) a 1 (con las cortinas cerradas).
var _muffle := 0.0
## El volumen del sonido en la escena (el volumen con la ráfaga en su punto más fuerte).
var _full_db := 0.0
## El pasa bajos del canal del sonido (Wind, en default_bus_layout.tres), o null si el canal no lo tiene.
var _filter: AudioEffectLowPassFilter

@onready var _sound: AudioStreamPlayer = $WindSound


func _ready() -> void:
	_full_db = _sound.volume_db
	var bus := AudioServer.get_bus_index(_sound.bus)
	if bus >= 0 and AudioServer.get_bus_effect_count(bus) > 0:
		_filter = AudioServer.get_bus_effect(bus, 0) as AudioEffectLowPassFilter
	_apply_muffle()
	refresh()


## Empieza a contar las ráfagas con los valores de `balance`. Con `random_seed` distinta de 0, siempre las mismas. Con
## `blow_now`, la primera empieza enseguida (en el menú).
func setup(balance: BalanceData, random_seed := 0, blow_now := false) -> void:
	if random_seed != 0:
		rng.seed = random_seed
	else:
		rng.randomize()
	gusts = WindGusts.new(balance, rng, cycle_seconds())
	if blow_now:
		gusts.start_now()


## Segundos que dura una vuelta de la animación del viento de las cortinas.
func cycle_seconds() -> float:
	return _length(curtains.sprite_frames, CURTAINS_WIND)


## Hay una ráfaga.
func is_blowing() -> bool:
	return gusts != null and gusts.blowing


## Se oye el viento.
func is_sounding() -> bool:
	return _sound.playing and _level > 0.0


## Qué tan apagado suena, de 0 (claro, con las cortinas abiertas) a 1 (con las cortinas cerradas).
func muffle() -> float:
	return _muffle


## Avanza `delta` segundos. Con `busy` (una ronda de Audio Sync o un audio de un amigo), el viento no se oye.
func advance(delta: float, busy: bool) -> void:
	if gusts == null:
		return
	var was_blowing := gusts.blowing
	gusts.advance(delta)
	if gusts.blowing and not was_blowing:
		_start_sound()
	refresh()
	_advance_sound(delta, busy)


## Muestra las cortinas y el escritorio como van: cerradas, quietas o con el viento en su punto de la vuelta.
func refresh() -> void:
	if curtains == null or desk_surface == null:
		return
	var moving := is_blowing() and not closed
	if closed:
		_show(curtains, CURTAINS_CLOSED, 0)
	elif moving:
		_show(curtains, CURTAINS_WIND, _frame_at(curtains.sprite_frames, CURTAINS_WIND, gusts.cycle_time()))
	else:
		_show(curtains, CURTAINS_OPEN, 0)
	if moving:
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


## El volumen sigue a la ráfaga, sin saltos: si se corta, se apaga en CUT_FADE_SECONDS. Las cortinas cerradas lo
## apagan en MUFFLE_SECONDS. Sin volumen y sin ráfaga, se detiene.
func _advance_sound(delta: float, busy: bool) -> void:
	_level = move_toward(_level, 0.0 if busy else gusts.loudness(), delta / CUT_FADE_SECONDS)
	_muffle = move_toward(_muffle, 1.0 if closed else 0.0, delta / MUFFLE_SECONDS)
	_apply_muffle()
	if _level <= 0.0 and not gusts.blowing:
		_sound.stop()
		return
	_sound.volume_db = maxf(_full_db + linear_to_db(_level) + muffled_db * _muffle, SILENT_DB)


## El corte del pasa bajos según `_muffle`, parejo al oído (en escala logarítmica).
func _apply_muffle() -> void:
	if _filter != null:
		_filter.cutoff_hz = exp(lerpf(log(OPEN_CUTOFF_HZ), log(muffled_cutoff_hz), _muffle))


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
