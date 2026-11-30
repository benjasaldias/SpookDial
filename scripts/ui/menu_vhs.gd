extends ColorRect
## El fondo del menú visto como una cinta VHS vieja, con sus glitches y lo que respira cerca de la ventana (pedido de
## Benja, 27 de noviembre). Cubre la pantalla entre el cuarto y el menú: su shader (shaders/vhs.gdshader) lee el
## cuarto ya dibujado y le pone la estática, así que los botones no se ven afectados. MenuHaunt decide cuándo pasa
## cada cosa; aquí se mueve el shader y suenan los sonidos:
## - ClipSound: el sonido de VHS. En cada glitch corto suena un trozo al azar, que se corta de golpe al arreglarse.
## - BurstSound: el glitch largo. Suena una de sus ráfagas entera, con la imagen descompuesta a tirones.
## - GhostBreath y BreathStinger: las presencias. Suena una respiración entera, con su eco, que se acerca y se aleja:
##   su volumen sube y baja suave y pasa de un lado al otro de la pantalla. Nunca se corta de golpe.
## El volumen de cada sonido es su Volume dB en el Inspector (el de las presencias, en su momento más cerca). Con
## "Reducir destellos", los glitches se ven más suaves.

const MenuHaunt := preload("res://scripts/core/menu_haunt.gd")

## Desde dónde y hasta dónde pasa una presencia, en x (fuera de la pantalla), y a qué altura.
const PRESENCE_SIDES := Vector2(-300.0, 1580.0)
const PRESENCE_Y := 300.0
## Con "Reducir destellos", qué tanto se descompone la imagen en un glitch, en vez de 1.
const GENTLE_GLITCH := 0.35
## El volumen más bajo de una presencia, en decibeles, antes de no oírse.
const SILENT_DB := -60.0

@export_group("Glitch corto")
## Segundos entre dos glitches cortos (x: lo menos, y: lo más).
@export var glitch_gap := Vector2(4.0, 10.0)
## Qué tanto se descompone la imagen en un glitch (corto o largo), de 0 a 1. Desde el 30-nov, 0,6 en el menú (pedido de
## Benja: el filtro era invasivo).
@export_range(0.0, 1.0, 0.05) var glitch_strength := 1.0
## Cuánto dura un glitch corto, en segundos (y su trozo del sonido de VHS).
@export var glitch_seconds := Vector2(0.08, 0.26)
## Los tramos del sonido de VHS donde suena algo (x: desde, y: hasta, en segundos): de ahí sale cada trozo.
@export var clip_regions := PackedVector2Array([Vector2(0.0, 0.3), Vector2(1.0, 1.27)])

@export_group("Glitch largo")
## Segundos entre dos glitches largos.
@export var burst_gap := Vector2(18.0, 35.0)
## Las ráfagas del sonido de glitch (x: desde, y: hasta, en segundos), separadas por silencios: suena una al azar.
@export var burst_segments := PackedVector2Array([Vector2(0.0, 1.72), Vector2(1.84, 3.72), Vector2(3.95, 5.72),
		Vector2(5.95, 7.72), Vector2(7.95, 9.72), Vector2(9.95, 11.54)])

@export_group("Respiración")
## Segundos entre dos presencias, desde que termina una.
@export var presence_gap := Vector2(15.0, 30.0)
## Los respiros de la respiración fantasma, cada uno con su eco hasta antes del siguiente (x: desde, y: hasta). Cada
## tramo empieza 1 s antes del respiro, para que se oiga acercarse.
@export var ghost_segments := PackedVector2Array([Vector2(0.0, 6.6), Vector2(6.0, 18.5), Vector2(17.9, 27.7),
		Vector2(27.1, 39.2), Vector2(38.6, 50.6), Vector2(50.0, 62.0)])
## Segundos que tarda la respiración fantasma en acercarse del todo; después se aleja hasta el final de su tramo.
@export var ghost_rise := 2.5
## El breath stinger, hasta que su eco casi no se oye.
@export var stinger_segments := PackedVector2Array([Vector2(0.0, 6.0)])
## Segundos que tarda el stinger en acercarse: menos que la respiración, porque su golpe está al principio.
@export var stinger_rise := 1.2
## Qué tan seguido es el stinger y no la respiración fantasma, de 0 a 1.
@export_range(0.0, 1.0, 0.05) var stinger_chance := 0.35

## La opción "Reducir destellos" (diseño §19).
var reduce_flashes := false
var haunt: MenuHaunt
## Elige cuándo pasa cada cosa. Las pruebas le dan una semilla.
var rng := RandomNumberGenerator.new()

## Los sonidos de presencia, en el orden de MenuHaunt (la respiración fantasma y el stinger), y el volumen de cada uno
## en su momento más cerca (su Volume dB en la escena).
var _presences: Array[AudioStreamPlayer2D] = []
var _presence_db: Array[float] = []

@onready var _clip: AudioStreamPlayer = $ClipSound
@onready var _burst: AudioStreamPlayer = $BurstSound


func _ready() -> void:
	for player: AudioStreamPlayer2D in [$GhostBreath, $BreathStinger]:
		_presences.append(player)
		_presence_db.append(player.volume_db)
	_set_glitch(0.0)


## Empieza a contar. Con `random_seed` distinta de 0, siempre lo mismo.
func setup(random_seed := 0) -> void:
	if random_seed != 0:
		rng.seed = random_seed
	else:
		rng.randomize()
	haunt = MenuHaunt.new(rng)
	haunt.glitch_gap = glitch_gap
	haunt.glitch_seconds = glitch_seconds
	haunt.clip_regions = clip_regions
	haunt.burst_gap = burst_gap
	haunt.burst_segments = burst_segments
	haunt.presence_gap = presence_gap
	haunt.presence_rises = PackedFloat32Array([ghost_rise, stinger_rise])
	haunt.presence_segments = [ghost_segments, stinger_segments]
	haunt.presence_weights = PackedFloat32Array([1.0 - stinger_chance, stinger_chance])
	haunt.start()


## Avanza `delta` segundos: los glitches, sus sonidos y la presencia.
func advance(delta: float) -> void:
	if haunt == null:
		return
	for event: MenuHaunt.Event in haunt.advance(delta):
		match event:
			MenuHaunt.Event.GLITCH_STARTED:
				_clip.play(haunt.clip_from)
			MenuHaunt.Event.GLITCH_ENDED:
				_clip.stop()
			MenuHaunt.Event.BURST_STARTED:
				_burst.play(haunt.burst_segment.x)
			MenuHaunt.Event.BURST_ENDED:
				_burst.stop()
			MenuHaunt.Event.PRESENCE_STARTED:
				_start_presence()
			MenuHaunt.Event.PRESENCE_ENDED:
				for player: AudioStreamPlayer2D in _presences:
					player.stop()
	_set_glitch(haunt.glitch_level())
	_follow_presence()


## La presencia que suena, o null.
func presence_player() -> AudioStreamPlayer2D:
	return _presences[haunt.presence_sound] if haunt != null and haunt.has_presence() else null


func _start_presence() -> void:
	var player := presence_player()
	player.volume_db = SILENT_DB
	player.position = Vector2(_presence_x(), PRESENCE_Y)
	player.play(haunt.presence_segment.x)


## El volumen y el lado de la presencia siguen a MenuHaunt: sube y baja suave, y cruza de un lado al otro.
func _follow_presence() -> void:
	var player := presence_player()
	if player == null:
		return
	var level := haunt.presence_level()
	player.volume_db = maxf(_presence_db[haunt.presence_sound] + linear_to_db(maxf(level, 0.0001)), SILENT_DB)
	player.position = Vector2(_presence_x(), PRESENCE_Y)


func _presence_x() -> float:
	var progress := smoothstep(0.0, 1.0, haunt.presence_progress())
	var from := PRESENCE_SIDES.x if haunt.presence_from_left else PRESENCE_SIDES.y
	var to := PRESENCE_SIDES.y if haunt.presence_from_left else PRESENCE_SIDES.x
	return lerpf(from, to, progress)


func _set_glitch(level: float) -> void:
	var shader := material as ShaderMaterial
	if shader == null:
		return
	shader.set_shader_parameter(&"glitch", level * glitch_strength * (GENTLE_GLITCH if reduce_flashes else 1.0))
	if haunt != null:
		shader.set_shader_parameter(&"glitch_seed", haunt.glitch_seed)
