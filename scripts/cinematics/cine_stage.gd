class_name CineStage
extends Node2D
## Una cinemática (docs/46): los escenarios, los personajes y un AnimationPlayer con una animación por escena, que se
## reproducen en orden (`sequence`). Se ve dentro del reproductor (CinematicPlayer), que muestra el cuadro de 180×180
## a ×3 y el texto debajo; si se lanza sola (F6 en el editor), se mete sola en uno.
## La pista de métodos de cada animación llama a say() y clear_line() para el diálogo, y a roll_credits() en los
## créditos: este nodo se lo pasa al reproductor con sus señales.

## Una línea del guion: la clave de messages.csv, quién la dice (leon, gonzalo, agustin, matias o vacío) y cómo
## (talk: hablada; chat: en la pantalla de Matías; phone: por el celular; whisper: en un susurro, sin voz).
signal line_requested(key: String, speaker: StringName, style: StringName)
## La línea de abajo se borra.
signal line_cleared
## Empiezan los créditos: suben durante `seconds`.
signal credits_requested(keys: PackedStringArray, seconds: float)
## Terminó la última escena (o se saltó).
signal finished

const PLAYER_SCENE := "res://scenes/cinematics/cinematic_player.tscn"

## Las animaciones del AnimationPlayer, en el orden en que se ven.
@export var sequence: PackedStringArray = []
@export var animation_player: AnimationPlayer
## Las claves de los créditos (messages.csv), en orden.
@export var credit_keys: PackedStringArray = []
## Con "Reducir destellos" (diseño §19): lo que destella (las chispas, los rayos) se ve más suave.
## Se aplica al empezar: lo que está en el grupo cine_flash queda más tenue y destella más lento.
var reduce_flashes := false
## Qué tan visible queda lo que destella con "Reducir destellos".
const GENTLE_FLASH_ALPHA := 0.45

## La animación que se está viendo (su índice en `sequence`), o -1.
var current := -1
var _done := false


func _ready() -> void:
	if get_parent() == get_tree().root and get_tree().current_scene == self:
		# Lanzada sola: se mete en un reproductor y empieza.
		_wrap_in_player.call_deferred()
		return
	if animation_player != null and not animation_player.animation_finished.is_connected(_on_animation_finished):
		animation_player.animation_finished.connect(_on_animation_finished)


func _wrap_in_player() -> void:
	var player: Node = load(PLAYER_SCENE).instantiate()
	var tree := get_tree()
	tree.root.remove_child(self)
	tree.root.add_child(player)
	tree.current_scene = player
	player.call(&"play", self)
	player.connect(&"finished", tree.quit)


## Empieza desde la primera escena.
func start() -> void:
	if animation_player != null and not animation_player.animation_finished.is_connected(_on_animation_finished):
		animation_player.animation_finished.connect(_on_animation_finished)
	_done = false
	current = -1
	if reduce_flashes:
		for node in get_tree().get_nodes_in_group(&"cine_flash"):
			if node is CanvasItem:
				(node as CanvasItem).modulate.a *= GENTLE_FLASH_ALPHA
			if node is AnimatedSprite2D:
				(node as AnimatedSprite2D).speed_scale = 0.5
	_next()


## Salta lo que queda: se calla todo y avisa que terminó.
func skip() -> void:
	if _done:
		return
	if animation_player != null:
		animation_player.stop()
	hush()
	_finish()


## Si alguna escena dice una línea (llama a say()). Sin diálogo, el reproductor centra el cuadro.
func speaks() -> bool:
	if animation_player == null:
		return false
	for animation_name in animation_player.get_animation_list():
		var animation := animation_player.get_animation(animation_name)
		for track in animation.get_track_count():
			if animation.track_get_type(track) != Animation.TYPE_METHOD:
				continue
			for key in animation.track_get_key_count(track):
				if animation.method_track_get_name(track, key) == &"say":
					return true
	return false


## Los segundos que dura la cinemática entera.
func total_length() -> float:
	var total := 0.0
	for animation_name in sequence:
		total += animation_player.get_animation(animation_name).length
	return total


func _next() -> void:
	current += 1
	if current >= sequence.size():
		_finish()
		return
	animation_player.play(sequence[current])


func _on_animation_finished(animation_name: StringName) -> void:
	if _done or current < 0 or current >= sequence.size() or animation_name != StringName(sequence[current]):
		return
	_next()


func _finish() -> void:
	if _done:
		return
	_done = true
	line_cleared.emit()
	finished.emit()


# --- Lo que llama la pista de métodos ---------------------------------------------------------------------------------

## Muestra una línea del guion bajo el cuadro.
func say(key: String, speaker: StringName = &"", style: StringName = &"talk") -> void:
	line_requested.emit(key, speaker, style)


## Calla todos los sonidos y borra la línea de abajo: cada escena empieza así, antes de poner los suyos.
func hush() -> void:
	for node in find_children("*", "AudioStreamPlayer", true, false):
		(node as AudioStreamPlayer).stop()
	line_cleared.emit()


## Borra la línea de abajo.
func clear_line() -> void:
	line_cleared.emit()


## Empiezan los créditos, que suben durante `seconds`.
func roll_credits(seconds: float) -> void:
	credits_requested.emit(credit_keys, seconds)
