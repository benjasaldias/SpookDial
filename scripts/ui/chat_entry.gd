extends Node2D
## Entrada de un amigo en la pantalla del PC (243×26).
## El arte pone el fondo; Godot pone el nombre, la señal, la vida, el estado y el temporizador.
## Titila mientras se anuncia una interferencia (diseño §10.1). Con "Reducir destellos" (diseño §19), la alerta
## queda fija en lugar de parpadear, y el aviso de una interferencia atenúa la entrada en lugar de hacerla titilar.
## En alerta pita con la alarma de su amigo, cada una con su propio ritmo desde el instante en que entra en alerta
## (pedido de Benja, Plan 9.8): la luz se enciende en rojo la primera mitad de cada medio segundo, y pita al encenderse.
## Un "•" junto al nombre dice que su chat tiene mensajes sin leer (Plan 9.8).
## Mientras dura la llamada grupal de la historia (Plan 9.7), muestra su ícono en lugar del temporizador.

signal pressed

enum State { IDLE, WARNING, DISCONNECTED, SELECTED, STUNNED }

const SIZE := Vector2(243, 26)
const STATE_MODULATE := {
	State.IDLE: Color(1, 1, 1),
	State.WARNING: Color(1, 1, 1),
	State.DISCONNECTED: Color(0.45, 0.45, 0.5),
	State.SELECTED: Color(1.3, 1.3, 1.3),
	State.STUNNED: Color(0.7, 0.6, 0.6),
}
## Lo que dice el temporizador mientras el amigo está aturdido (ui.csv). Lleva {seconds}.
const STUNNED_KEY := "ENTRY_STUNNED"
## Lo que dice mientras el amigo está inconsciente por la historia (ui.csv; S21m, la noche 2).
const UNCONSCIOUS_KEY := "ENTRY_UNCONSCIOUS"
## Las marcas de vida son provisionales, hasta el arte de las entradas.
const HEALTH_PIP_SIZE := Vector2(6, 10)
const HEALTH_COLOR := Color(0.85, 0.9, 0.95)
## Las barras de señal también son provisionales (docs/06 §3): 5 barras que crecen de a 2 px.
const SIGNAL_BARS := 5
## Los 6 cuadros de las barras de señal, de 0 a 5 barras llenas.
const SIGNAL_SHEET := preload("res://art/ui/signal_bars.png")
const SIGNAL_FRAME := Vector2(19, 12)
## Lo que dice el temporizador cuando el amigo mandó un video (lleva {seconds}) y cuando está sin señal (ui.csv).
const VIDEO_KEY := "ENTRY_VIDEO"
const OFFLINE_KEY := "ENTRY_OFFLINE"
## Cada cuánto titila la entrada mientras se anuncia una interferencia.
const FLICKER_SECONDS := 0.12
## Qué tan atenuada queda la entrada al titilar, o mientras dura el aviso si se reducen los destellos.
const DIM_ALPHA := 0.35
## En alerta, cada cuántos segundos se enciende la luz y pita (2 veces por segundo; la animación del sprite iba a 5).
const ALARM_PERIOD := 0.5
## Lo que va junto al nombre si su chat tiene mensajes sin leer.
const UNREAD_MARK := " •"
## El ícono de la llamada grupal (pixel art de Claude, art/ui/), a la derecha y en el color de la terminal.
const CALL_ICON := preload("res://art/ui/chat_call.png")
const CALL_ICON_COLOR := Color(0.25, 0.76, 0.79)
const CALL_ICON_MARGIN := 6
const Highlight := preload("res://scripts/ui/highlight.gd")

@export var display_name := "":
	set(value):
		display_name = value
		if is_node_ready():
			_show_name()

var state: State = State.IDLE
## La vida que muestra, de `max_health`. -1 hasta la primera vez.
var health := -1
var max_health := -1
## Las barras de señal que muestra, de 0 a 5. -1 hasta la primera vez.
var signal_bars := -1
## Se anuncia una interferencia: la entrada titila.
var interference_warning := false
## La opción "Reducir destellos" (diseño §19).
var reduce_flashes := false:
	set(value):
		reduce_flashes = value
		if is_node_ready():
			set_state(state)
			_highlight.reduce_flashes = value

## El pitido de su amigo, o null.
var alarm: AudioStream:
	set(value):
		alarm = value
		if _alarm_player != null:
			_alarm_player.stream = value
## No pita: el escritorio la calla durante Audio Sync y mientras suena un audio de un amigo.
var muted := false
## Recibe clics. En la noche 0, solo las de los amigos que León va usando (Plan 9.5).
var enabled := true
## Parpadea un borde a su alrededor: en la noche 0, la entrada que hay que abrir.
var highlighted := false:
	set(value):
		highlighted = value
		if _highlight != null:
			_highlight.active = value

var _flicker_time := 0.0
## Cuánto lleva en alerta, y el último parpadeo en que pitó (-1 al entrar en alerta).
var _alarm_time := 0.0
var _alarm_cycle := -1
## Su chat tiene mensajes sin leer.
var _unread := false
var _alarm_player: AudioStreamPlayer
var _highlight: Highlight
var _call_icon: Sprite2D

@onready var _background: AnimatedSprite2D = $Background
@onready var _name_label: Label = $NameLabel
@onready var _signal_box: HBoxContainer = $Signal
@onready var _health_box: HBoxContainer = $Health
@onready var _timer_label: Label = $TimerLabel


func _ready() -> void:
	_show_name()
	_alarm_player = AudioStreamPlayer.new()
	_alarm_player.name = "Alarm"
	_alarm_player.bus = &"Effects"
	_alarm_player.stream = alarm
	add_child(_alarm_player)
	_highlight = Highlight.new()
	_highlight.name = "Highlight"
	_highlight.target_size = SIZE
	_highlight.active = highlighted
	add_child(_highlight)
	_call_icon = Sprite2D.new()
	_call_icon.name = "CallIcon"
	_call_icon.texture = CALL_ICON
	_call_icon.centered = false
	_call_icon.modulate = CALL_ICON_COLOR
	_call_icon.position = Vector2(SIZE.x - CALL_ICON_MARGIN - CALL_ICON.get_width(),
			floorf((SIZE.y - CALL_ICON.get_height()) / 2.0))
	_call_icon.visible = false
	add_child(_call_icon)
	set_state(State.IDLE)
	set_seconds_left(-1)


func _process(delta: float) -> void:
	advance_alarm(delta)
	if not interference_warning:
		return
	_flicker_time += delta
	var dim := reduce_flashes or fmod(_flicker_time, FLICKER_SECONDS * 2.0) < FLICKER_SECONDS
	modulate.a = DIM_ALPHA if dim else 1.0


func set_state(new_state: State) -> void:
	if new_state == State.WARNING and state != State.WARNING:
		# Entra en alerta: pita ahora y su ritmo empieza aquí.
		_alarm_time = 0.0
		_alarm_cycle = -1
	state = new_state
	if new_state == State.WARNING:
		# La luz la mueve advance_alarm, al ritmo del pitido.
		_background.animation = &"warning"
		_background.pause()
		_background.frame = 0
	else:
		_background.play(&"idle")
	_background.modulate = STATE_MODULATE[new_state]


## En alerta, avanza `delta` segundos su alarma: la luz encendida la primera mitad de cada medio segundo (fija con
## "Reducir destellos") y un pitido al empezar cada uno, salvo que esté callada. Devuelve si pitó.
func advance_alarm(delta: float) -> bool:
	if state != State.WARNING:
		return false
	var cycle := floori(_alarm_time / ALARM_PERIOD)
	var lit := reduce_flashes or fmod(_alarm_time, ALARM_PERIOD) < ALARM_PERIOD / 2.0
	_background.frame = 0 if lit else 1
	_alarm_time += delta
	if cycle == _alarm_cycle:
		return false
	_alarm_cycle = cycle
	if muted or alarm == null:
		return false
	_alarm_player.play()
	return true


## Su chat tiene mensajes sin leer: un "•" junto al nombre, que nunca parpadea.
func set_unread(unread: bool) -> void:
	if unread == _unread:
		return
	_unread = unread
	_show_name()


func _show_name() -> void:
	_name_label.text = display_name + (UNREAD_MARK if _unread else "")


## Muestra los segundos restantes. Con un valor negativo, oculta el temporizador.
func set_seconds_left(seconds: int) -> void:
	_timer_label.visible = seconds >= 0
	_timer_label.text = str(seconds)


## Muestra cuánto le queda de aturdimiento, en lugar del temporizador.
func show_stun(seconds: int) -> void:
	_timer_label.visible = true
	_timer_label.text = tr(STUNNED_KEY).format({"seconds": seconds})


## El amigo está inconsciente por la historia (S21m): lo dice en lugar del temporizador.
func show_unconscious() -> void:
	_timer_label.visible = true
	_timer_label.text = tr(UNCONSCIOUS_KEY)


## El amigo mandó un video: cuánto le queda para empezar o terminar la descarga, en lugar del temporizador.
func show_video(seconds: int) -> void:
	_timer_label.visible = true
	_timer_label.text = tr(VIDEO_KEY).format({"seconds": seconds})


## Está en la llamada grupal: su ícono, en lugar del temporizador.
func set_call(active: bool) -> void:
	_call_icon.visible = active
	if active:
		_timer_label.visible = false


## El amigo está sin señal.
func show_offline() -> void:
	_timer_label.visible = true
	_timer_label.text = tr(OFFLINE_KEY)


## Titila mientras se anuncia una interferencia; al pasar, queda encendida.
func set_interference_warning(active: bool) -> void:
	interference_warning = active
	if not active:
		_flicker_time = 0.0
		modulate.a = 1.0


## Una barra por cada 20 de señal: llenas hasta su nivel y vacías (solo el borde) arriba de él, y sin señal una x,
## para que no dependa del color. Es un cuadro de art/ui/signal_bars.png (pixel art de Claude), uno por cada
## cantidad de barras llenas.
func set_signal(level: float) -> void:
	var bars := ceili(clampf(level, 0.0, 100.0) / (100.0 / SIGNAL_BARS))
	if bars == signal_bars:
		return
	signal_bars = bars
	if _signal_box.get_child_count() == 0:
		var picture := TextureRect.new()
		picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
		picture.size_flags_vertical = Control.SIZE_SHRINK_END
		picture.texture = AtlasTexture.new()
		(picture.texture as AtlasTexture).atlas = SIGNAL_SHEET
		_signal_box.add_child(picture)
	var atlas := (_signal_box.get_child(0) as TextureRect).texture as AtlasTexture
	atlas.region = Rect2(bars * SIGNAL_FRAME.x, 0, SIGNAL_FRAME.x, SIGNAL_FRAME.y)


## Una marca por punto de vida: llena si lo tiene y vacía (solo el borde) si lo perdió, para que no
## dependa del color (diseño §19). Solo se rehacen si la vida cambió.
func set_health(current: int, maximum: int) -> void:
	if current == health and maximum == max_health:
		return
	health = current
	max_health = maximum
	for pip: Node in _health_box.get_children():
		_health_box.remove_child(pip)
		pip.queue_free()
	for index in maximum:
		var pip := Panel.new()
		pip.custom_minimum_size = HEALTH_PIP_SIZE
		pip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pip.add_theme_stylebox_override(&"panel", _pip_style(index < current))
		_health_box.add_child(pip)


func _unhandled_input(event: InputEvent) -> void:
	var mouse := event as InputEventMouseButton
	if mouse and mouse.pressed and mouse.button_index == MOUSE_BUTTON_LEFT \
			and accepts_click_at(get_local_mouse_position()):
		pressed.emit()
		get_viewport().set_input_as_handled()


## Un clic en `local` (en su espacio) la abre: está habilitada y el clic cae sobre ella.
func accepts_click_at(local: Vector2) -> bool:
	return enabled and Rect2(Vector2.ZERO, SIZE).has_point(local)


static func _pip_style(full: bool) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = HEALTH_COLOR
	style.draw_center = full
	style.border_color = HEALTH_COLOR
	style.set_border_width_all(1)
	return style
