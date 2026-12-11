class_name CinematicPlayer
extends Control
## El reproductor de las cinemáticas (docs/46): el cuadro de 180×180 a ×3 arriba, centrado sobre negro (excepción a la
## regla 10, decisión de Benja del 1 de diciembre), y el diálogo debajo, en un recuadro con la cabeza de quien habla,
## que mueve la boca mientras su línea se escribe letra a letra con su voz (como en Undertale; Benja, 9-dic). Lo que
## llega por el celular o el PC empieza con un asterisco. Los créditos suben a un lado del cuadro. Espacio, un clic o Esc
## la detienen y preguntan "¿Saltar cinemática?" con Sí y No (Benja, 10-dic): Sí la salta y No la sigue desde donde
## quedó. Al terminar avisa con `finished`. La cinemática (un CineStage) se dibuja en su SubViewport. Si no tiene
## diálogo (la final, desde la versión 3), el cuadro y los créditos bajan al centro de la pantalla.

signal finished

const CineVoice := preload("res://scripts/core/chat_voice.gd")
const SPEAKER_FONT := preload("res://fonts/departure_mono/DepartureMono-Regular.otf")
## Los textos de la pregunta de saltar (messages.csv).
const SKIP_QUESTION_KEY := "CINE_SKIP_QUESTION"
const SKIP_YES_KEY := "CINE_SKIP_YES"
const SKIP_NO_KEY := "CINE_SKIP_NO"
## Qué tan rápido se escriben las líneas: más lento que leer, para que se lean con calma.
const LETTERS_PER_SECOND := 38.0
## Los colores del texto: el de las líneas y el de lo que se susurra.
const LINE_COLOR := Color(0.93, 0.91, 0.86)
const WHISPER_COLOR := Color(0.6, 0.6, 0.64)
## Lo que va antes de una línea que llega por el celular o el PC (Benja, 9-dic).
const REMOTE_MARK := "* "
## Los estilos de las líneas que llegan por el celular o el PC.
const REMOTE_STYLES: Array[StringName] = [&"chat", &"phone"]
## La cabeza de quien habla se ve a la escala del cuadro.
const PORTRAIT_SCALE := 3
## Los tags de la cabeza: hablando y con la boca cerrada.
const TALK_TAG := &"talk_neutral"
const IDLE_TAG := &"Idle"
## El centro de la cabeza, en el recuadro del diálogo (x; la altura la centra).
const PORTRAIT_SLOT := Vector2(52, 0)
const HEADING_COLOR := Color(0.95, 0.72, 0.3)
## Cuánto baja el cuadro (y los créditos) sin diálogo: de 16 px arriba a centrado en los 720 de alto ((720 − 540) / 2).
const SILENT_DROP := 74.0

## La cinemática que se reproduce al empezar (si no, se le pasa con play()).
@export var content: PackedScene
## Quién habla: la voz, el nombre y el color de cada uno (los 3 amigos y Matías).
@export var speakers: Dictionary = {}
## La cabeza de cada uno, que mueve la boca al hablar (art/cinematics/characters/*_talk_frames.tres).
@export var portraits: Dictionary = {}

## La cinemática que se está viendo.
var stage: CineStage
## La cinemática está detenida, preguntando si se salta.
var asking := false

var _voice: CineVoice
var _voice_stream: AudioStream
var _typing := false
var _ended := false
var _credits_tween: Tween
var _portrait_frames: SpriteFrames
var _portrait_tag := &""
var _portrait_frame := 0
var _portrait_clock := 0.0

@onready var _viewport: SubViewport = $Viewport
@onready var _frame: TextureRect = $Frame
@onready var _credits: Control = $Credits
@onready var _line: RichTextLabel = $Caption/Line
@onready var _box: Panel = $Caption/Box
@onready var _portrait: TextureRect = $Caption/Portrait
@onready var _voice_player: AudioStreamPlayer = $VoicePlayer
@onready var _notify: AudioStreamPlayer = $Notify
@onready var _credits_roll: VBoxContainer = $Credits/Roll
@onready var _skip_confirm: Control = $SkipConfirm
@onready var _skip_yes: Button = $SkipConfirm/Center/Box/Buttons/Yes
@onready var _skip_no: Button = $SkipConfirm/Center/Box/Buttons/No


func _ready() -> void:
	_line.text = ""
	_box.visible = false
	_portrait.visible = false
	_skip_confirm.visible = false
	(_skip_confirm.get_node("Center/Box/Question") as Label).text = tr(SKIP_QUESTION_KEY)
	_skip_yes.text = tr(SKIP_YES_KEY)
	_skip_no.text = tr(SKIP_NO_KEY)
	_skip_yes.pressed.connect(confirm_skip)
	_skip_no.pressed.connect(resume)
	if content != null:
		play(content.instantiate())


## Reproduce `cinematic` desde el comienzo.
func play(cinematic: CineStage) -> void:
	stage = cinematic
	if stage.get_parent() != _viewport:
		_viewport.add_child(stage)
	var game_state := get_node_or_null(^"/root/GameState")
	if game_state != null:
		stage.reduce_flashes = game_state.settings.reduce_flashes
	stage.line_requested.connect(show_line)
	stage.line_cleared.connect(clear_line)
	stage.credits_requested.connect(roll_credits)
	stage.finished.connect(_on_stage_finished)
	_center_frame(not stage.speaks())
	stage.start()


## Sin diálogo, el cuadro y los créditos van centrados en la pantalla; con diálogo, arriba, con el recuadro debajo.
func _center_frame(centered: bool) -> void:
	var drop := SILENT_DROP if centered else 0.0
	for control: Control in [_frame, _credits]:
		var height := control.offset_bottom - control.offset_top
		control.offset_top = 16.0 + drop
		control.offset_bottom = control.offset_top + height


## Si el cuadro está centrado (la cinemática no tiene diálogo).
func frame_centered() -> bool:
	return _frame.offset_top > 16.0


func _process(delta: float) -> void:
	if asking:
		return
	_type(delta)
	_animate_portrait(delta)


# --- Saltar -----------------------------------------------------------------------------------------------------------

## Espacio, un clic o Esc detienen la cinemática y preguntan si se salta; con la pregunta abierta, Esc es "No".
func _unhandled_input(event: InputEvent) -> void:
	if _ended or stage == null:
		return
	var key := event as InputEventKey
	var escape := key != null and key.pressed and not key.echo and key.keycode == KEY_ESCAPE
	if asking:
		if escape:
			resume()
			get_viewport().set_input_as_handled()
		return
	var space := key != null and key.pressed and not key.echo and key.keycode == KEY_SPACE
	var mouse := event as InputEventMouseButton
	var click := mouse != null and mouse.pressed and mouse.button_index == MOUSE_BUTTON_LEFT
	if space or click or escape:
		ask_skip()
		get_viewport().set_input_as_handled()


## Detiene la cinemática donde va (la animación, sus sonidos y los créditos) y pregunta si se salta. El foco queda en
## "No", para que apretar dos veces no la salte sin querer.
func ask_skip() -> void:
	if asking or _ended or stage == null:
		return
	asking = true
	_set_frozen(true)
	_skip_confirm.visible = true
	_focus_no.call_deferred()


## El foco va a "No" un cuadro después (el clic que abrió la pregunta ya pasó), si la pregunta sigue abierta.
func _focus_no() -> void:
	if asking and _skip_no.is_inside_tree():
		_skip_no.grab_focus()


## "No": la cinemática sigue desde donde quedó.
func resume() -> void:
	if not asking:
		return
	asking = false
	_skip_confirm.visible = false
	_set_frozen(false)


## "Sí": se calla todo y termina.
func confirm_skip() -> void:
	if not asking:
		return
	asking = false
	_skip_confirm.visible = false
	_set_frozen(false)
	stage.skip()


## Congela la cinemática: su SubViewport deja de procesar (la animación, los sprites y los rayos se detienen, y los
## sonidos que suenan se pausan, porque Godot pausa los AudioStreamPlayer que no pueden procesar), igual que la voz y
## los créditos.
func _set_frozen(frozen: bool) -> void:
	_viewport.process_mode = Node.PROCESS_MODE_DISABLED if frozen else Node.PROCESS_MODE_INHERIT
	_voice_player.stream_paused = frozen
	if _credits_tween != null and _credits_tween.is_valid():
		if frozen:
			_credits_tween.pause()
		else:
			_credits_tween.play()


# --- El diálogo -------------------------------------------------------------------------------------------------------

## Escribe la línea `key` de `speaker` con su estilo (CineStage.line_requested).
func show_line(key: String, speaker: StringName, style: StringName) -> void:
	var friend: FriendData = speakers.get(speaker)
	var text := tr(key)
	if style in REMOTE_STYLES:
		text = REMOTE_MARK + text
	var color := WHISPER_COLOR if style == &"whisper" else LINE_COLOR
	var head := ""
	if friend != null:
		head = "[font_size=22][color=#%s]%s:[/color][/font_size]" % [friend.color.to_html(false), tr(friend.name_key).to_upper()]
		head = "[font=%s]%s[/font]\n" % [SPEAKER_FONT.resource_path, head]
	_line.text = head + "[color=#%s]%s[/color]" % [color.to_html(false), text]
	_line.visible_characters = _line.get_parsed_text().length() - text.length()
	_box.visible = true
	_typing = true
	_show_portrait(portraits.get(speaker))
	_voice = null
	_voice_stream = null
	if friend != null and friend.voice != null and style != &"whisper":
		_voice = CineVoice.new(friend)
		_voice_stream = friend.voice
	if style == &"chat":
		_notify.play()


## Borra la línea (CineStage.line_cleared).
func clear_line() -> void:
	_line.text = ""
	_box.visible = false
	_show_portrait(null)
	_typing = false


## La cabeza que se ve junto a la línea (o ninguna).
func _show_portrait(frames: SpriteFrames) -> void:
	_portrait_frames = frames
	_portrait.visible = frames != null
	_portrait_tag = &""
	_animate_portrait(0.0)


## La cabeza mueve la boca mientras la línea se escribe, y la cierra al terminar.
func _animate_portrait(delta: float) -> void:
	if _portrait_frames == null:
		return
	var tag := TALK_TAG if _typing and _portrait_frames.has_animation(TALK_TAG) else IDLE_TAG
	if not _portrait_frames.has_animation(tag):
		tag = _portrait_frames.get_animation_names()[0]
	if tag != _portrait_tag:
		_portrait_tag = tag
		_portrait_frame = 0
		_portrait_clock = 0.0
	else:
		_portrait_clock += delta
		var count := _portrait_frames.get_frame_count(tag)
		var speed := maxf(_portrait_frames.get_animation_speed(tag), 0.001)
		var seconds := _portrait_frames.get_frame_duration(tag, _portrait_frame) / speed
		while _portrait_clock >= seconds and count > 1:
			_portrait_clock -= seconds
			_portrait_frame = (_portrait_frame + 1) % count
			seconds = _portrait_frames.get_frame_duration(tag, _portrait_frame) / speed
	var texture := _portrait_frames.get_frame_texture(tag, _portrait_frame)
	if _portrait.texture != texture:
		_portrait.texture = texture
		var size := texture.get_size() * PORTRAIT_SCALE
		var slot: Control = _portrait.get_parent()
		_portrait.size = size
		# Centrada en su lugar, a la izquierda del recuadro.
		_portrait.position = Vector2(PORTRAIT_SLOT.x - floorf(size.x / 2.0), floorf((slot.size.y - size.y) / 2.0))


## Si la cabeza está moviendo la boca (para las pruebas).
func portrait_talking() -> bool:
	return _portrait.visible and _portrait_tag == TALK_TAG


## El texto que se ve ahora (para las pruebas).
func shown_text() -> String:
	return _line.get_parsed_text().substr(0, _line.visible_characters) if _line.visible_characters >= 0 \
			else _line.get_parsed_text()


func _type(delta: float) -> void:
	if not _typing:
		return
	var total := _line.get_parsed_text().length()
	var before := _line.visible_characters
	var after := mini(total, before + maxi(1, int(ceilf(delta * LETTERS_PER_SECOND))))
	_line.visible_characters = after
	if _voice != null:
		var parsed := _line.get_parsed_text()
		for index in range(before, after):
			var pitch := _voice.next_pitch(parsed[index])
			if pitch > 0.0:
				_voice_player.stream = _voice_stream
				_voice_player.pitch_scale = pitch
				_voice_player.play()
	if after >= total:
		_typing = false
		_line.visible_characters = -1
		_animate_portrait(0.0)


# --- Los créditos -----------------------------------------------------------------------------------------------------

## Suben los créditos `keys` durante `seconds`, a la derecha del cuadro (CineStage.credits_requested). Una clave que
## termina en _TITLE es un título.
func roll_credits(keys: PackedStringArray, seconds: float) -> void:
	for child in _credits_roll.get_children():
		child.queue_free()
	for key in keys:
		var label := Label.new()
		label.text = tr(key)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.custom_minimum_size.x = _credits_roll.size.x
		if key.ends_with("_TITLE"):
			label.add_theme_font_override(&"font", SPEAKER_FONT)
			label.add_theme_font_size_override(&"font_size", 22)
			label.add_theme_color_override(&"font_color", HEADING_COLOR)
		else:
			label.add_theme_font_size_override(&"font_size", 18)
			label.add_theme_color_override(&"font_color", LINE_COLOR.darkened(0.15))
		_credits_roll.add_child(label)
	var area: Control = _credits_roll.get_parent()
	_credits_roll.position.y = area.size.y
	_credits_roll.reset_size()
	if _credits_tween != null:
		_credits_tween.kill()
	_credits_tween = create_tween()
	# El último crédito sale por arriba justo al terminar.
	_credits_tween.tween_property(_credits_roll, ^"position:y", -_credits_roll.get_combined_minimum_size().y, seconds)


func _on_stage_finished() -> void:
	if _ended:
		return
	_ended = true
	clear_line()
	if _credits_tween != null:
		_credits_tween.kill()
	asking = false
	_skip_confirm.visible = false
	finished.emit()
