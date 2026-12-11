class_name CineStormSound
extends Node
## Lo que suenan los rayos de la tormenta roja (CineStorm; Benja, 10-dic: los rayos que salen de León suenan, los
## chicos con sonidos breves y bajos y los grandes con sonidos intensos). Escucha a la tormenta: cada rayo que nace
## suena según su largo, como un chispazo (corto), un chasquido de rayo (mediano) o un trueno (largo), más fuerte y
## más grave mientras más largo es. Si en un momento nacen varios del mismo tipo, suena el más largo, y entre 2 del
## mismo tipo pasa al menos su `*_gap` (la descarga final hace nacer cientos por segundo).
## Va en el nodo Sound de la cinemática, y la pista de la escena lo maneja como a los demás sonidos: play() cuando
## empiezan los rayos y stop() en el corte a negro. Todo sale de la tormenta (sus rayos ya son siempre los mismos) y de
## su largo, así que el video suena igual cada vez.

enum Kind { ZAP, BOLT, THUNDER }

## La tormenta que se escucha.
@export var storm: CineStorm:
	set(value):
		if storm != null and storm.bolts_born.is_connected(_on_bolts_born):
			storm.bolts_born.disconnect(_on_bolts_born)
		storm = value
		if storm != null and is_inside_tree():
			storm.bolts_born.connect(_on_bolts_born)
## Los sonidos de cada tipo: se alternan, sin repetir el mismo 2 veces seguidas.
@export var zaps: Array[AudioStream] = []
@export var bolts: Array[AudioStream] = []
@export var thunders: Array[AudioStream] = []
@export var bus := &"Effects"
## Desde qué largo (en píxeles) un rayo es mediano y desde cuál es grande. Los de la descarga miden de 90 a 150.
@export var bolt_from := 30.0
@export var thunder_from := 62.0
## El largo del rayo más corto y del más largo que se oyen (más cortos suenan como el más corto).
@export var shortest := 8.0
@export var longest := 150.0
## El volumen de cada tipo: con el rayo más corto de su tipo (x) y con el más largo (y), en dB.
@export var zap_volume := Vector2(-22.0, -12.0)
@export var bolt_volume := Vector2(-14.0, -6.0)
@export var thunder_volume := Vector2(-9.0, -3.0)
## La altura de cada tipo: los rayos cortos suenan más agudos (x) y los largos, más graves (y).
@export var zap_pitch := Vector2(1.25, 0.95)
@export var bolt_pitch := Vector2(1.12, 0.9)
@export var thunder_pitch := Vector2(1.0, 0.84)
## Lo mínimo entre 2 sonidos del mismo tipo, en segundos.
@export var zap_gap := 0.05
@export var bolt_gap := 0.16
@export var thunder_gap := 0.9
## Cuántos de cada tipo pueden sonar a la vez.
@export var voices := Vector3i(3, 4, 3)

## Si suena: lo encienden play() y lo apagan stop().
var active := false
## Cuántos sonaron de cada tipo desde play() (las pruebas lo miran).
var played := [0, 0, 0]

var _players: Array = [[], [], []]
var _next_voice := [0, 0, 0]
var _last_variant := [-1, -1, -1]
var _last_time := [-INF, -INF, -INF]


func _ready() -> void:
	for kind in Kind.values():
		var count: int = [voices.x, voices.y, voices.z][kind]
		for index in count:
			var player := AudioStreamPlayer.new()
			player.name = "%s%d" % [String(Kind.keys()[kind]).capitalize(), index + 1]
			player.bus = bus
			add_child(player)
			_players[kind].append(player)
	if storm != null and not storm.bolts_born.is_connected(_on_bolts_born):
		storm.bolts_born.connect(_on_bolts_born)


## Empiezan a sonar los rayos (la pista de la escena lo llama como a cualquier sonido).
func play(_from_position := 0.0) -> void:
	active = true
	played = [0, 0, 0]
	_last_time = [-INF, -INF, -INF]


## Se callan los rayos que suenan y los que vengan.
func stop() -> void:
	active = false
	for kind_players: Array in _players:
		for player: AudioStreamPlayer in kind_players:
			player.stop()


## Si algún rayo suena todavía.
func is_playing() -> bool:
	for kind_players: Array in _players:
		for player: AudioStreamPlayer in kind_players:
			if player.playing:
				return true
	return false


## De qué tipo es un rayo de ese largo.
func kind_for(length: float) -> Kind:
	if length >= thunder_from:
		return Kind.THUNDER
	if length >= bolt_from:
		return Kind.BOLT
	return Kind.ZAP


## Qué tan largo es un rayo dentro de su tipo, de 0 (el más corto) a 1 (el más largo).
func weight(length: float) -> float:
	match kind_for(length):
		Kind.THUNDER:
			return clampf(inverse_lerp(thunder_from, longest, length), 0.0, 1.0)
		Kind.BOLT:
			return clampf(inverse_lerp(bolt_from, thunder_from, length), 0.0, 1.0)
	return clampf(inverse_lerp(shortest, bolt_from, length), 0.0, 1.0)


func _on_bolts_born(born: Array[Dictionary]) -> void:
	if not active:
		return
	# El más largo de cada tipo.
	var chosen: Array = [null, null, null]
	for bolt in born:
		var kind := kind_for(float(bolt["length"]))
		if chosen[kind] == null or float(bolt["length"]) > float(chosen[kind]["length"]):
			chosen[kind] = bolt
	# Con un trueno, un chispazo no se oiría.
	if chosen[Kind.THUNDER] != null:
		chosen[Kind.ZAP] = null
	for kind in Kind.values():
		if chosen[kind] != null:
			_sound(kind, chosen[kind])


func _sound(kind: Kind, bolt: Dictionary) -> void:
	var at := float(bolt["at"])
	var gap: float = [zap_gap, bolt_gap, thunder_gap][kind]
	var streams: Array[AudioStream] = [zaps, bolts, thunders][kind]
	if streams.is_empty() or at - float(_last_time[kind]) < gap:
		return
	_last_time[kind] = at
	# La variante y un poco de altura salen del rayo mismo: siempre las mismas.
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(Vector2i(int(bolt["slot"]), int(bolt["index"])))
	var variant := rng.randi_range(0, streams.size() - 1)
	if variant == _last_variant[kind] and streams.size() > 1:
		variant = (variant + 1) % streams.size()
	_last_variant[kind] = variant
	var amount := weight(float(bolt["length"]))
	var volume: Vector2 = [zap_volume, bolt_volume, thunder_volume][kind]
	var pitch: Vector2 = [zap_pitch, bolt_pitch, thunder_pitch][kind]
	var player: AudioStreamPlayer = _players[kind][_next_voice[kind]]
	_next_voice[kind] = (_next_voice[kind] + 1) % _players[kind].size()
	player.stream = streams[variant]
	player.volume_db = lerpf(volume.x, volume.y, amount)
	player.pitch_scale = lerpf(pitch.x, pitch.y, amount) * rng.randf_range(0.97, 1.03)
	player.play()
	played[kind] += 1
