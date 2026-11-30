extends Control
## El mixer visto desde arriba, para hacer Audio Sync (diseño §10.6). El cuerpo es pixel art de Claude
## (art/ui/mixer_body.png, de tools/make_ui_art.py), con la paleta del mixer del escritorio; encima, Godot dibuja
## lo que se mueve: las agujas, las luces, las perillas de los faders y los textos.
##
## Cada fader es el canal de un amigo, y su altura es la señal. Al elegir un canal empieza una ronda: la base
## marca el tiempo, el amigo aplaude un ritmo y Matías lo repite con la barra espaciadora o con clics en el
## mixer (decisión de Benja). El VU-metro de la izquierda muestra los golpes de Matías, y el de la derecha,
## los aplausos del amigo. Si sale bien, la señal del amigo vuelve a 100; si no, se reintenta.
## En la noche 0, cuando León pide sincronizar, parpadea lo que hay que apretar: su canal para empezar (o reintentar) y,
## en el turno de Matías, su VU-metro (Plan 9.5, docs/26 §4.2).
## Entre el amigo y Matías hay una cuenta regresiva («3», «2», «1» y «YA»), grande y blanca en el centro, y las luces del
## ritmo del amigo siguen encendidas hasta que empieza Matías (pedido de Benja tras las pruebas con personas, 28 de
## noviembre). En el turno de Matías, el ritmo del amigo queda como un fantasma en las luces y un marcador recorre la fila:
## no hay que recordarlo, basta golpear cuando el marcador pasa por una luz (feedback de los testers, 29 de noviembre).
## Se cierra con clic derecho; Esc y un clic fuera lo cierran desde el escritorio.

const AudioSyncRound := preload("res://scripts/core/audio_sync_round.gd")
const RequestManager := preload("res://scripts/desk/request_manager.gd")
const Highlight := preload("res://scripts/ui/highlight.gd")
const TutorialChat := preload("res://scripts/core/tutorial_chat.gd")
const FONT := preload("res://fonts/departure_mono/DepartureMono-Regular.otf")
const BODY_TEXTURE := preload("res://art/ui/mixer_body.png")
const FADER_CAP := preload("res://art/ui/mixer_fader_cap.png")

## Textos del mixer (ui.csv). MIXER_LISTEN y MIXER_SUCCESS llevan {friend}. Desde el 25-nov (pedido de Benja), abajo ya
## no dice "Elige un canal" ni "Espacio/clic: ritmo · Clic derecho: salir".
const TITLE_KEY := "MIXER_TITLE"
const YOU_KEY := "MIXER_YOU"
const COUNT_IN_KEY := "MIXER_COUNT_IN"
const LISTEN_KEY := "MIXER_LISTEN"
const YOUR_TURN_KEY := "MIXER_YOUR_TURN"
const SUCCESS_KEY := "MIXER_SUCCESS"
const FAIL_KEY := "MIXER_FAIL"
const NO_SYNC_KEY := "MIXER_NO_SYNC"
## MIXER_ROUND lleva {round} y {total}.
const ROUND_KEY := "MIXER_ROUND"
const FAIL_RESTART_KEY := "MIXER_FAIL_RESTART"
## Lo que dice junto a las luces de ronda (ui.csv).
const ROUNDS_KEY := "MIXER_ROUNDS"
## El último número de la cuenta regresiva (ui.csv): los otros son «3», «2» y «1».
const GO_KEY := "MIXER_GO"
## Aplausos de cada ronda. Una noche de 8 aplausos son 2 rondas de 4 seguidas (decisión de Benja, 4 de noviembre).
const ROUND_BEATS := 4

const SIZE := Vector2(440, 430)
const FONT_SIZE := 11
## Colores de lo que se mueve, de la paleta de mixer_sprite.
const SHADOW_COLOR := Color("090a17")
const NEEDLE_COLOR := Color(0.85, 0.97, 1.0)
const TEXT_COLOR := Color(0.79, 0.84, 0.95)
## El texto de la pantalla del estado, abajo.
const DISPLAY_COLOR := Color("5fc6d9")
const DIM_COLOR := Color(0.45, 0.5, 0.62)
const LIGHT_OFF := Color(0.2, 0.22, 0.34)
const CLAP_LIGHT := Color(0.38, 0.62, 1.0)
## El fantasma del ritmo del amigo en el turno de Matías: el azul de su aplauso, apagado a medias.
const GHOST_LIGHT := Color(0.29, 0.42, 0.68)
## El marcador de la posición, sobre la fila: un triángulo que apunta a la luz (filas de su ancho, de arriba abajo). Sus
## anchos son pares, como el de las luces, para que su punta quede justo en el centro de una (Benja, 30 de noviembre).
const MARKER_COLOR := Color(0.85, 0.97, 1.0)
const MARKER_ROWS: Array[int] = [10, 8, 6, 4, 2]
const MARKER_TOP := 130.0
## La latencia de audio más grande que se compensa: más que esto sería un sistema mal configurado.
const MAX_SOUND_LEAD := 0.1
const HIT_LIGHT := Color(0.49, 0.88, 0.54)
const MISS_LIGHT := Color(1.0, 0.3, 0.37)
const LED_RED := Color(1.0, 0.25, 0.3)
const LED_GREEN := Color(0.35, 0.85, 0.45)
## Dónde va cada parte, en píxeles del mixer.
const METER_PLAYER := Rect2(100, 36, 112, 72)
const METER_FRIEND := Rect2(228, 36, 112, 72)
const STEP_TOP := 140.0
const STEP_SIZE := 10.0
const STEP_GAP := 4.0
## Dónde van las luces de ronda, en la línea de la fila de corcheas.
const ROUNDS_LABEL_LEFT := 288.0
const ROUND_LIGHTS_LEFT := 334.0
const ROUND_LIGHT_GAP := 14.0
const CHANNEL_TOP := 168.0
const CHANNEL_LEFT := 92.0
const CHANNEL_SIZE := Vector2(76, 192)
const CHANNEL_GAP := 12.0
## El riel del fader, desde arriba del canal.
const FADER_TOP := 52.0
const FADER_HEIGHT := 104.0
## Cuánto baja por segundo la aguja de un VU-metro después de un golpe (de 1 a 0).
const METER_FALL := 3.0
## La cuenta regresiva: su tamaño (110 px: los números miden 80 de alto), su centro en el mixer y su color. Crece a saltos
## de 11 px, para que Departure Mono se vea nítida en cada paso, como el pixel art (y a 1080p, 110 × 1,5 también es múltiplo
## de 11).
const COUNTDOWN_SIZE := 110
const COUNTDOWN_CENTER := Vector2(220, 215)
const COUNTDOWN_COLOR := Color.WHITE
## El borde de la cuenta, en píxeles de la letra (11 px de la letra son su tamaño): uno alrededor y uno más abajo, de sombra.
const COUNTDOWN_OUTLINE: Array[Vector2i] = [Vector2i(-1, -1), Vector2i(0, -1), Vector2i(1, -1), Vector2i(-1, 0),
		Vector2i(1, 0), Vector2i(-1, 1), Vector2i(0, 1), Vector2i(1, 1), Vector2i(-1, 2), Vector2i(0, 2), Vector2i(1, 2)]

var selected_friend := 0
## La ronda en curso o la última, o null si todavía no empieza ninguna.
var sync_round: AudioSyncRound
## Cuál de las rondas va, desde 0.
var round_index := 0
## Cuántas rondas seguidas lleva pasadas. Al fallar vuelve a 0, porque se vuelve a la primera.
var _rounds_passed := 0
## La aguja de cada VU-metro, de 0 a 1: la de Matías, a la izquierda, y la del amigo, a la derecha.
var player_level := 0.0
var friend_level := 0.0

var _manager: RequestManager
var _friend_names: Array[String] = []
var _friend_colors: Array[Color] = []
## La altura que muestra cada fader, de 0 a 1. Sigue a la señal con suavidad.
var _faders: Array[float] = []
## Las luces encendidas: corchea de la parte del amigo o de Matías → su color.
var _lights := {}
## Cuánto antes se lanzan los sonidos del ritmo, para que se oigan en su corchea: la latencia de la salida de audio
## (AudioServer), hasta MAX_SOUND_LEAD. Si es 0 o más, se usa este valor (lo usan las pruebas y las grabaciones).
var sound_lead_override := -1.0
var _sound_lead := 0.0
## El LED de arriba parpadea con la base.
var _led := 0.0
## Para el parpadeo de los LED de los canales.
var _blink := 0.0
var _round_finished := false
## La opción "Reducir destellos" (diseño §19): el LED de una interferencia no parpadea.
var reduce_flashes := false
var _rest_position := Vector2.ZERO

@onready var _kick: AudioStreamPlayer = $Kick
@onready var _tick: AudioStreamPlayer = $Tick
@onready var _clap: AudioStreamPlayer = $Clap
@onready var _tap: AudioStreamPlayer = $Tap
@onready var _success: AudioStreamPlayer = $Success
@onready var _fail: AudioStreamPlayer = $Fail
@onready var _count: AudioStreamPlayer = $Count
@onready var _go: AudioStreamPlayer = $Go


func _ready() -> void:
	hide()
	_rest_position = position


## Conecta el mixer a las solicitudes, que tienen el estado de la noche. Un canal por amigo, en orden.
func setup(manager: RequestManager, friends: Array[FriendData]) -> void:
	_manager = manager
	for friend: FriendData in friends:
		_friend_names.append(tr(friend.name_key))
		_friend_colors.append(friend.color)
		_faders.append(1.0)


## Aplausos del Audio Sync de esta noche: 0 si no hay.
func beats() -> int:
	return _manager.night().audio_sync_beats


## Cuántas rondas seguidas tiene el Audio Sync de esta noche: 0 si no hay.
func rounds_total() -> int:
	return ceili(beats() / float(ROUND_BEATS))


## Cuántas luces tiene la fila: las corcheas de una ronda, aunque la noche tenga varias (decisión de Benja, 8 de
## noviembre).
func step_count() -> int:
	return mini(beats(), ROUND_BEATS) * 2


## Las luces de ronda se ven desde que se abre el mixer, si la noche tiene varias rondas (decisión de Benja, 9 de
## noviembre).
func shows_round_lights() -> bool:
	return rounds_total() > 1


## El color de la luz de la ronda `index`: verde si se pasó, azul si está en curso y apagada si falta.
func round_light(index: int) -> Color:
	if index < _rounds_passed:
		return HIT_LIGHT
	if is_playing() and index == round_index:
		return CLAP_LIGHT
	return LIGHT_OFF


## Se abre en el canal del amigo con menos señal, sin ronda: Matías la empieza cuando quiere.
func open() -> void:
	sync_round = null
	_rounds_passed = 0
	_lights.clear()
	selected_friend = _weakest_friend()
	for index in _faders.size():
		_faders[index] = _manager.state.friends[index].signal_level / 100.0
	show()
	# Sube desde el escritorio.
	position = _rest_position + Vector2(0, 24)
	modulate.a = 0.0
	var tween := create_tween().set_parallel()
	tween.tween_property(self, ^"position", _rest_position, 0.15)
	tween.tween_property(self, ^"modulate:a", 1.0, 0.15)


## Se abre en el canal del amigo `friend_index` y la ronda empieza enseguida: es lo que hace el botón
## «Sincronizar» del chat (decisión de Benja).
func open_for(friend_index: int) -> void:
	open()
	selected_friend = friend_index
	start_round(friend_index)


## Se cierra y corta la ronda.
func close() -> void:
	sync_round = null
	hide()


## Empieza una ronda en el canal del amigo `friend_index`. No hay rondas si la noche no tiene Audio Sync.
func start_round(friend_index: int) -> void:
	if beats() <= 0:
		return
	selected_friend = friend_index
	round_index = 0
	_rounds_passed = 0
	_begin_round()


## Arma la ronda `round_index`, con su cuenta y su patrón al azar. La base es la de la noche, y cada ronda va más
## rápida que la anterior (decisión de Benja, 7 de noviembre).
func _begin_round() -> void:
	var balance := _manager.catalog.balance
	var bpm := _manager.night().audio_sync_bpm * pow(balance.audio_sync_round_speedup, round_index)
	sync_round = AudioSyncRound.new(mini(beats(), ROUND_BEATS), bpm, balance.audio_sync_tolerance, _manager.rng)
	_round_finished = false
	_lights.clear()
	_sound_lead = sound_lead_override if sound_lead_override >= 0.0 \
			else clampf(AudioServer.get_output_latency(), 0.0, MAX_SOUND_LEAD)


## Hay una ronda sonando.
func is_playing() -> bool:
	return sync_round != null and sync_round.phase() != AudioSyncRound.Phase.DONE


## El color de la luz de la corchea `index` de la fila: apagada si no tiene nada.
func light(index: int) -> Color:
	return _lights.get(index, LIGHT_OFF)


## Matías golpea: suena su golpe y se levanta su VU-metro. En su parte, la luz de la corchea queda verde si
## acertó o roja si el golpe sobró.
func tap() -> void:
	if not is_playing():
		return
	_tap.play()
	player_level = 1.0
	match sync_round.tap():
		AudioSyncRound.Tap.HIT:
			_lights[sync_round.hits()[-1]] = HIT_LIGHT
		AudioSyncRound.Tap.MISS:
			_lights[_nearest_step()] = MISS_LIGHT
	if sync_round.phase() == AudioSyncRound.Phase.DONE:
		_finish_round()


## El rectángulo del canal del amigo `friend_index`, en píxeles del mixer.
func channel_rect(friend_index: int) -> Rect2:
	return Rect2(Vector2(CHANNEL_LEFT + friend_index * (CHANNEL_SIZE.x + CHANNEL_GAP), CHANNEL_TOP), CHANNEL_SIZE)


## Lo que dice el mixer abajo: qué hacer o cómo salió la ronda.
func status_text() -> String:
	var friend := _friend_names[selected_friend]
	if beats() <= 0:
		return tr(NO_SYNC_KEY)
	if sync_round == null:
		return ""
	var round_label := ""
	if rounds_total() > 1:
		round_label = tr(ROUND_KEY).format({"round": round_index + 1, "total": rounds_total()}) + " · "
	match sync_round.phase():
		AudioSyncRound.Phase.COUNT_IN:
			return round_label + tr(COUNT_IN_KEY)
		AudioSyncRound.Phase.CALL:
			return round_label + tr(LISTEN_KEY).format({"friend": friend})
		AudioSyncRound.Phase.COUNTDOWN, AudioSyncRound.Phase.RESPONSE:
			return round_label + tr(YOUR_TURN_KEY)
	if sync_round.succeeded:
		return tr(SUCCESS_KEY).format({"friend": friend})
	return tr(FAIL_RESTART_KEY if round_index > 0 else FAIL_KEY)


func _process(delta: float) -> void:
	if not visible:
		return
	player_level = maxf(player_level - delta * METER_FALL, 0.0)
	friend_level = maxf(friend_level - delta * METER_FALL, 0.0)
	_led = maxf(_led - delta * 4.0, 0.0)
	_blink += delta
	for index in _faders.size():
		var target := _manager.state.friends[index].signal_level / 100.0
		_faders[index] = lerpf(_faders[index], target, minf(delta * 8.0, 1.0))
	if is_playing():
		for step: int in sync_round.advance(delta):
			_play_step(step)
		for step: int in sync_round.sounds_due(_sound_lead):
			_sound_step(step)
		if sync_round.phase() == AudioSyncRound.Phase.DONE:
			_finish_round()
	queue_redraw()


## Clic izquierdo: durante una ronda, golpea; si no, empieza la ronda del canal clickeado.
## Clic derecho: se cierra.
func _gui_input(event: InputEvent) -> void:
	var mouse := event as InputEventMouseButton
	if mouse == null or not mouse.pressed:
		return
	accept_event()
	if mouse.button_index == MOUSE_BUTTON_RIGHT:
		close()
	elif mouse.button_index == MOUSE_BUTTON_LEFT:
		if is_playing():
			tap()
			return
		for index in _faders.size():
			if channel_rect(index).has_point(mouse.position):
				start_round(index)


## La barra espaciadora golpea durante una ronda; si no hay ninguna sonando, empieza la del canal elegido.
func _unhandled_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if not visible or key == null or not key.pressed or key.echo or key.keycode != KEY_SPACE:
		return
	get_viewport().set_input_as_handled()
	if is_playing():
		tap()
	else:
		start_round(selected_friend)


## Los sonidos de la corchea `step`: la base en cada golpe (bombo y platillo), el aplauso del amigo y cada número de la
## cuenta regresiva (el «YA», con otro). Salen _sound_lead segundos antes de su corchea, para que se oigan en ella.
func _sound_step(step: int) -> void:
	if sync_round.is_beat(step):
		if step % 4 == 0:
			_kick.volume_db = 0.0 if sync_round.is_accent(step) else -6.0
			_kick.play()
		else:
			_tick.play()
	var countdown := sync_round.countdown_step(step)
	if countdown >= 0:
		(_go if countdown == AudioSyncRound.COUNTDOWN_STEPS - 1 else _count).play()
	if sync_round.is_clap(step):
		_clap.play()


## Lo que se ve en la corchea `step`: el LED con la base y el aplauso del amigo, con su luz. Durante la cuenta regresiva
## las luces siguen encendidas. Cuando le toca a Matías, el ritmo del amigo queda como un fantasma, para seguirlo con el
## marcador.
func _play_step(step: int) -> void:
	if sync_round.is_beat(step):
		_led = 1.0
	var call_step := sync_round.call_first_step()
	var response_step := sync_round.response_first_step()
	if step == response_step:
		# El primer golpe se acepta hasta `tolerance` antes de esta corchea: si ya llegó, su luz verde se queda.
		_lights.clear()
		for clap: int in sync_round.pattern:
			_lights[clap] = GHOST_LIGHT
		for hit: int in sync_round.hits():
			_lights[hit] = HIT_LIGHT
	if sync_round.is_clap(step):
		friend_level = 1.0
		_lights[step - call_step] = CLAP_LIGHT


## Al terminar la ronda, las luces muestran el ritmo: en verde lo que acertó Matías y en rojo lo que se le
## pasó. Si salió bien y era la última, la señal del amigo vuelve a 100 y el chat avisa si estaba desconectado;
## si no era la última, empieza la siguiente. Si salió mal, la próxima vuelve a empezar en la primera.
func _finish_round() -> void:
	if _round_finished:
		return
	_round_finished = true
	for call_step: int in sync_round.pattern:
		_lights[call_step] = HIT_LIGHT if sync_round.hits().has(call_step) else MISS_LIGHT
	if sync_round.succeeded:
		_rounds_passed = round_index + 1
		_success.play()
		if round_index + 1 < rounds_total():
			# Acertó una ronda de varias: sigue la siguiente. La señal vuelve al terminar la última.
			round_index += 1
			_begin_round()
		else:
			_manager.restore_signal(selected_friend)
	else:
		_rounds_passed = 0
		_fail.play()


## Lo que hay que apretar en la noche 0, cuando León pide sincronizar: su canal sin ronda o tras fallar, y el VU-metro de
## Matías en su turno. Mientras cuenta y aplaude León, o en las demás noches, nada (un rectángulo vacío).
func guide_rect() -> Rect2:
	if _manager == null or not _manager.tutorial_wants(TutorialChat.Focus.SYNC):
		return Rect2()
	var guide := _manager.tutorial_guide()
	if guide < 0:
		return Rect2()
	if sync_round == null or (not is_playing() and not sync_round.succeeded):
		return channel_rect(guide)
	if is_playing() and sync_round.phase() == AudioSyncRound.Phase.RESPONSE:
		return METER_PLAYER
	return Rect2()


## El amigo con menos señal: el que más necesita sincronizarse.
func _weakest_friend() -> int:
	var friends := _manager.state.friends
	var weakest := 0
	for index in range(1, friends.size()):
		if friends[index].signal_level < friends[weakest].signal_level:
			weakest = index
	return weakest


func _draw() -> void:
	draw_texture(BODY_TEXTURE, Vector2.ZERO)
	_draw_text(tr(TITLE_KEY).to_upper(), Vector2(18, 26), DIM_COLOR)
	_draw_led(Vector2(410, 16), LED_RED, _led if is_playing() else 0.0)
	_draw_needle(METER_PLAYER, player_level)
	_draw_needle(METER_FRIEND, friend_level)
	_draw_text_centered(tr(YOU_KEY).to_upper(), METER_PLAYER.get_center().x, 128, TEXT_COLOR)
	_draw_text_centered(_friend_names[selected_friend].to_upper(), METER_FRIEND.get_center().x, 128,
			_friend_colors[selected_friend])
	_draw_steps()
	_draw_marker()
	_draw_round_lights()
	for index in _faders.size():
		_draw_channel(index)
	_draw_guide()
	_draw_text_centered(status_text().to_upper(), SIZE.x / 2.0, 394, DISPLAY_COLOR)
	_draw_countdown()


## La aguja de un VU-metro: se levanta con cada golpe y vuelve a caer. Sale de debajo de la tapa negra, que es
## parte del cuerpo, igual que la escala.
func _draw_needle(rect: Rect2, level: float) -> void:
	var pivot := Vector2(rect.get_center().x, rect.end.y - 8)
	var angle := deg_to_rad(lerpf(-50.0, 50.0, level))
	var direction := Vector2(sin(angle), -cos(angle))
	draw_line(pivot + direction * 9.0, pivot + direction * 45.0, NEEDLE_COLOR, 2.0)


## Una luz por corchea de la parte del amigo: se encienden con sus aplausos y, en la parte de Matías, con sus
## golpes. La que suena ahora se ve más clara, y cada golpe de la base tiene una marca debajo.
func _draw_steps() -> void:
	var count := step_count()
	if count <= 0:
		return
	var left := _steps_left()
	for index in count:
		var rect := Rect2(left + index * (STEP_SIZE + STEP_GAP), STEP_TOP, STEP_SIZE, STEP_SIZE)
		var color := light(index)
		if index == playhead():
			color = color.lightened(0.4)
		draw_rect(rect.grow(1), SHADOW_COLOR)
		draw_rect(rect, color)
		if index % 2 == 0:
			draw_rect(Rect2(rect.position + Vector2(4, 14), Vector2(2, 2)), DIM_COLOR)


## La x de la punta del marcador, en píxeles enteros del mixer (regla 10), o NAN si no se ve: el borde entre sus 2 píxeles
## del medio. En la corchea `k` llega al centro de la luz `k` (Benja, 30 de noviembre: en el borde izquierdo se sentía
## atrasada).
func marker_x() -> float:
	var offset := _marker_offset()
	return NAN if is_nan(offset) else _steps_left() + STEP_SIZE / 2.0 + offset


## La luz que destella ahora: la de la corchea que suena, desde que la punta del marcador llega a su centro hasta que llega
## al centro de la siguiente; antes y después de la fila, -1. Sale del mismo píxel que el marcador, así que nunca se
## desfasan, y cambia justo con el sonido.
func playhead() -> int:
	var offset := _marker_offset()
	if is_nan(offset) or offset < 0.0:
		return -1
	var index := floori(offset / (STEP_SIZE + STEP_GAP))
	return index if index < step_count() else -1


## Cuántos píxeles lleva la punta del marcador desde el centro de la primera luz (entero), o NAN si no se ve.
func _marker_offset() -> float:
	if not is_playing() or step_count() <= 0:
		return NAN
	var at := sync_round.marker()
	if is_inf(at):
		return NAN
	# El margen evita que el redondeo de la corchea justa deje la punta un píxel antes.
	return floorf(at * (STEP_SIZE + STEP_GAP) + 0.001)


## La luz de la corchea más cercana en la parte de Matías: donde se marca un golpe que sobró.
func _nearest_step() -> int:
	var at := (sync_round.elapsed - sync_round.response_start()) / sync_round.step_seconds
	return clampi(roundi(at), 0, step_count() - 1)


## El marcador de la posición: un triángulo claro sobre la fila que la recorre de forma continua y llega al centro de cada
## luz en su corchea.
func _draw_marker() -> void:
	var center := marker_x()
	if is_nan(center):
		return
	for row in MARKER_ROWS.size():
		var width: int = MARKER_ROWS[row]
		var top := MARKER_TOP + row
		draw_rect(Rect2(center - width / 2.0 - 1.0, top - 1.0, width + 2, 2), SHADOW_COLOR)
	for row in MARKER_ROWS.size():
		var width: int = MARKER_ROWS[row]
		draw_rect(Rect2(center - width / 2.0, MARKER_TOP + row, width, 1), MARKER_COLOR)


## Dónde empieza la fila de luces, centrada en el mixer.
func _steps_left() -> float:
	var count := step_count()
	return (SIZE.x - count * STEP_SIZE - (count - 1) * STEP_GAP) / 2.0


## El número de la cuenta regresiva que se ve ahora («3», «2», «1» o «YA»), o "" si no hay.
func countdown_text() -> String:
	if sync_round == null:
		return ""
	var index := sync_round.countdown_index()
	if index < 0:
		return ""
	if index == AudioSyncRound.COUNTDOWN_STEPS - 1:
		return tr(GO_KEY).to_upper()
	return str(AudioSyncRound.COUNTDOWN_STEPS - 1 - index)


## El tamaño de la letra de la cuenta cuando su número lleva `beats` corcheas a la vista: entra chico, crece un poco más de
## la cuenta y vuelve a su tamaño. El «YA» sigue creciendo en la corchea siguiente, mientras Matías empieza. Siempre es un
## múltiplo de 11 px, así que crece a saltos.
static func countdown_font_size(beats: float) -> int:
	var scale := 1.0
	if beats < 0.35:
		var grow := beats / 0.35
		scale = lerpf(0.4, 1.2, 1.0 - (1.0 - grow) * (1.0 - grow))
	elif beats < 0.6:
		scale = lerpf(1.2, 1.0, (beats - 0.35) / 0.25)
	elif beats >= 1.0:
		scale = lerpf(1.0, 1.3, minf(beats - 1.0, 1.0))
	return maxi(roundi(COUNTDOWN_SIZE * scale / 11.0), 1) * 11


## La cuenta regresiva, en el centro del mixer y encima de todo: blanca, con un borde oscuro de un píxel de la letra y una
## sombra debajo. Sin transparencias: las copias del borde se encimarían.
func _draw_countdown() -> void:
	var text := countdown_text()
	if text.is_empty():
		return
	var font_size := countdown_font_size(sync_round.countdown_beats())
	var pixel := floori(font_size / 11.0)
	var width := FONT.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	# Los números y las mayúsculas miden 8 de los 11 píxeles de la letra, desde la línea de base.
	var origin := Vector2(roundf(COUNTDOWN_CENTER.x - width / 2.0), COUNTDOWN_CENTER.y + pixel * 4)
	for offset: Vector2i in COUNTDOWN_OUTLINE:
		draw_string(FONT, origin + Vector2(offset * pixel), text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, SHADOW_COLOR)
	draw_string(FONT, origin, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, COUNTDOWN_COLOR)


## Una luz por ronda, junto a la fila: dice cuántas hay y cuáles se pasaron.
func _draw_round_lights() -> void:
	if not shows_round_lights():
		return
	_draw_text(tr(ROUNDS_KEY).to_upper(), Vector2(ROUNDS_LABEL_LEFT, STEP_TOP + 9.0), DIM_COLOR)
	for index in rounds_total():
		_draw_led(Vector2(ROUND_LIGHTS_LEFT + index * ROUND_LIGHT_GAP, STEP_TOP + 1.0), round_light(index), 1.0)


## El canal de un amigo: su nombre, un LED, la perilla del fader a la altura de su señal y el número. El panel y
## el riel son parte del cuerpo. El canal elegido lleva un borde de su color.
func _draw_channel(index: int) -> void:
	var rect := channel_rect(index)
	var friend := _manager.state.friends[index]
	if index == selected_friend:
		_draw_frame(rect, _friend_colors[index], 2)
	var center_x := rect.get_center().x
	_draw_text_centered(_friend_names[index].to_upper(), center_x, rect.position.y + 18, _friend_colors[index])
	# El LED: rojo fijo sin señal, rojo parpadeando si viene una interferencia y verde si está bien.
	var led_color := LED_GREEN
	var lit := 0.6
	if not friend.is_online():
		led_color = LED_RED
		lit = 1.0
	elif _manager.state.interference_warning(index):
		led_color = LED_RED
		lit = warning_led()
	_draw_led(Vector2(center_x - 4, rect.position.y + 28), led_color, lit)
	var bottom := rect.position.y + FADER_TOP + FADER_HEIGHT
	var knob_y := roundf(bottom - _faders[index] * FADER_HEIGHT)
	draw_texture(FADER_CAP, Vector2(center_x - 15, knob_y - 6))
	var value_color := TEXT_COLOR if friend.is_online() else LED_RED
	_draw_text_centered("%d" % roundi(friend.signal_level), center_x, rect.end.y - 12, value_color)


## El borde de lo que hay que apretar en el tutorial, al ritmo del parpadeo de siempre (Highlight), por fuera.
func _draw_guide() -> void:
	var rect := guide_rect()
	if rect.has_area() and Highlight.is_lit(_blink, reduce_flashes):
		_draw_frame(rect.grow(Highlight.MARGIN + Highlight.WIDTH), Highlight.DEFAULT_COLOR, Highlight.WIDTH)


## Un borde de `width` píxeles por dentro de `rect`, con píxeles enteros.
func _draw_frame(rect: Rect2, color: Color, width: int) -> void:
	draw_rect(Rect2(rect.position, Vector2(rect.size.x, width)), color)
	draw_rect(Rect2(rect.position.x, rect.end.y - width, rect.size.x, width), color)
	draw_rect(Rect2(rect.position, Vector2(width, rect.size.y)), color)
	draw_rect(Rect2(rect.end.x - width, rect.position.y, width, rect.size.y), color)


func _draw_led(top_left: Vector2, color: Color, lit: float) -> void:
	draw_rect(Rect2(top_left - Vector2.ONE, Vector2(10, 10)), SHADOW_COLOR)
	draw_rect(Rect2(top_left, Vector2(8, 8)), color.darkened(0.75).lerp(color, lit))


func _draw_text(text: String, baseline_left: Vector2, color: Color) -> void:
	draw_string(FONT, baseline_left, text, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE, color)


func _draw_text_centered(text: String, center_x: float, baseline: float, color: Color) -> void:
	var width := FONT.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE).x
	_draw_text(text, Vector2(roundf(center_x - width / 2.0), baseline), color)


## Cuánto brilla el LED de un canal al que le viene una interferencia: parpadea, o queda fijo si se reducen los
## destellos.
func warning_led() -> float:
	return 1.0 if reduce_flashes or fmod(_blink, 0.24) < 0.12 else 0.0
