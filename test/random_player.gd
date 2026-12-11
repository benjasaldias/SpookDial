extends RefCounted
## Un jugador al azar (sesión F1, docs/35): juega una noche entera en el escritorio de verdad, con la escena cargada y los
## cuadros corriendo, tocando lo mismo que tocaría una persona: las entradas del PC, las preguntas y las respuestas del
## chat, el cuaderno, el mixer, el celular, las cortinas y la pausa. Elige respuestas buenas, malas o ninguna, pregunta de
## más, abre y cierra paneles en cualquier momento, deja pasar el tiempo y sincroniza a veces.
## Mientras juega comprueba que la noche termina, que no hay errores de script, que los medidores quedan en su rango y
## que la historia nunca mata a un amigo ni hace perder (regla 9). Todo es repetible: la misma semilla, la misma noche y el
## mismo estilo dan la misma partida, si el motor corre con `--fixed-fps` (el tiempo de cada cuadro es fijo).
## Es una corutina: hay que correrla desde un SceneTree que deje pasar cuadros (test/play_random.gd).

const DESK := preload("res://scenes/desk/desk.tscn")
const ErrorTap := preload("res://test/error_tap.gd")
const FriendRequest := preload("res://scripts/core/friend_request.gd")
const GameSettings := preload("res://scripts/core/game_settings.gd")
const NightState := preload("res://scripts/core/night_state.gd")
const PacingDirector := preload("res://scripts/core/pacing_director.gd")
const RuleEvaluator := preload("res://scripts/core/rule_evaluator.gd")
const TutorialChat := preload("res://scripts/core/tutorial_chat.gd")

## Cómo juega: IDEAL responde todo bien y a tiempo; TORPE lo hace con errores y descuidos; CAOTICO toca de todo; AUSENTE casi
## no hace nada; SABOTEADOR juega como el ideal mientras el azar le aturde amigos, le corta la señal y los hiere, para
## cruzar los estados que casi nunca se cruzan solos (un amigo aturdido justo cuando llega una decisión, un accidente con el
## amigo ya herido, un video para un amigo sin señal).
enum Style { IDEAL, CLUMSY, CHAOTIC, IDLE, SABOTEUR }
const STYLE_NAMES: Array[String] = ["ideal", "torpe", "caotico", "ausente", "saboteador"]
## Cómo termina una partida que no terminó por la noche misma.
const ENDED_NONE := -1
const ENDED_MENU := -2
const ENDED_TUTORIAL := -3

## Tope de tiempo de juego de una noche, en segundos (15 minutos): si pasa, la noche no termina.
const MAX_GAME_SECONDS := 900.0
## Tope de cuadros por noche, por si el tiempo del juego no avanza.
const MAX_FRAMES := 120000
## Segundos de juego sin ningún cambio en la noche que se consideran un atasco, y desde cuándo se anota como "silencio
## largo" (algo que ver en las pruebas con personas).
const STALL_SECONDS := 200.0
const QUIET_NOTE_SECONDS := 110.0
## Segundos de juego que la noche puede quedar sin avanzar (sin pausa ni llamada por abrir) antes de darla por congelada.
const FREEZE_SECONDS := 20.0
## Cuadros que sigue jugando después de que la noche terminó, para tocar la pantalla final y los paneles abiertos.
const AFTER_END_FRAMES := 80
## Cada cuánto, en cuadros, se revisa el peso de lo que quedó vivo al cambiar de noche.
const BASELINE_SLACK := 8
## Los guardados de una partida de prueba (play_game): aparte de los de verdad.
const FLOW_SAVE := "user://f1_save.cfg"
const FLOW_PROGRESS := "user://f1_progress.cfg"

## Lo que pasó en una partida.
class Result:
	var night := 0
	var difficulty := &""
	var seed_value := 0
	var style := 0
	## NightState.Ending o uno de los ENDED_* de arriba.
	var ending := ENDED_NONE
	var game_seconds := 0.0
	var frames := 0
	## Lo que falló: errores de script, atascos, medidores fuera de rango, la regla 9. Si hay alguno, la prueba falla.
	var problems: Array[String] = []
	## Lo que conviene mirar y no es una falla.
	var notes: Array[String] = []
	## Cómo quedó la noche al final, para entender por qué terminó así.
	var final_report := ""
	## Cuántas veces pasó cada cosa que interesa (cobertura de la prueba): clave → veces.
	var counts := {}

	func label() -> String:
		return "noche %d %s semilla %d %s" % [night, difficulty, seed_value, STYLE_NAMES[style]]

	func ok() -> bool:
		return problems.is_empty()

## El texto de cómo terminó una partida (un NightState.Ending o uno de los ENDED_*).
static func ending_name(ending: int) -> String:
	match ending:
		ENDED_NONE:
			return "SIN TERMINAR"
		ENDED_MENU:
			return "volvió al menú o cambió de noche"
		ENDED_TUTORIAL:
			return "tutorial terminado"
	return NightState.Ending.keys()[ending]


## Las opciones `nombre=valor` de la línea de comandos, después de `--`.
static func parse_options(arguments: PackedStringArray) -> Dictionary:
	var options := {}
	for argument in arguments:
		var parts := argument.split("=", true, 1)
		if parts.size() == 2:
			options[parts[0]] = parts[1]
	return options


## Quién recibe los errores de script que imprime Godot.
var error_tap: ErrorTap

var _catalog: ContentCatalog
var _tree: SceneTree
var _rng := RandomNumberGenerator.new()
var _style := Style.IDEAL
var _result: Result

var _desk: Node2D
var _requests: Node
var _night: Node
var _chat: Control
var _notebook: Control
var _mixer: Control
var _phone: Control
var _pause_menu: Control
var _end_screen: Control
var _tutorial_cards: Control
var _entries: Array[Node] = []
var _friend_count := 3

var _ended := false
var _after_end := 0
var _dt := 0.05
var _think_left := 0.0
var _chaos_left := 0.0
## El amigo cuya barra de descarga mantiene apretada el jugador, o -1.
var _holding := -1
var _elapsed_prev := 0.0
var _frozen_for := 0.0
var _call_wait := 0.0
var _scroll_left := 0.0
var _tap_round: RefCounted
var _taps: Array[float] = []
var _frame_finished := 0
var _last_sig := ""
var _last_change := 0.0
var _quiet_noted := false
var _longest_quiet := 0.0
var _trust_before := 100.0
var _decision_open := false
var _tutorial_idle := 0.0
var _seen_flags := {}
var _seen_videos: Array[int] = [0, 0]
var _seen_round: RefCounted
## Se juega una partida entera con el GameState de verdad (play_game): el escritorio se cambia solo.
var _flow := false
var _inject_left := 5.0


func _init(catalog: ContentCatalog, tree: SceneTree, tap: ErrorTap) -> void:
	_catalog = catalog
	_tree = tree
	error_tap = tap


## Juega la noche `night_number` de `difficulty` con la semilla `seed_value` y el estilo `style`, y devuelve cómo salió.
func play(night_number: int, difficulty: DifficultyData, seed_value: int, style: Style) -> Result:
	_begin(night_number, difficulty, seed_value, style)
	var nodes_before := _tree.root.get_child_count()
	_flow = false
	var desk: Node2D = DESK.instantiate()
	var manager: Node = desk.get_node("RequestManager")
	manager.night_number = night_number
	manager.difficulty = difficulty
	manager.random_seed = seed_value
	_tree.root.add_child(desk)
	_attach(desk)
	await _run_night()
	_stop(nodes_before)
	await _tree.process_frame
	for line: String in error_tap.take():
		_problem("error de script: " + line)
	return _result


## Juega una partida de punta a punta con el GameState de verdad (el menú, las noches en orden, reintentar, volver al menú y
## seguir), hasta `nights` noches. Usa archivos de guardado aparte, para no tocar los de Benja. Devuelve una `Result` por
## noche jugada.
func play_game(difficulty: DifficultyData, seed_value: int, style: Style, nights: int) -> Array[Result]:
	var results: Array[Result] = []
	var game: Node = _tree.root.get_node("GameState")
	var real_save = game.save
	var real_progress = game.progress
	var real_difficulty = game.difficulty
	var real_night = game.night_number
	DirAccess.remove_absolute(ProjectSettings.globalize_path(FLOW_SAVE))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(FLOW_PROGRESS))
	game.save = real_save.get_script().new(FLOW_SAVE)
	game.progress = real_progress.get_script().new(FLOW_PROGRESS)
	_flow = true
	# Una lista, no un número: la función de abajo captura las variables por valor.
	var game_seed := [seed_value]
	var seeder := func(node: Node) -> void:
		# Cada escritorio nuevo empieza con su semilla, antes de su _ready: así la partida se repite.
		if node.name == &"RequestManager" and node.get("random_seed") != null:
			game_seed[0] += 1
			node.set("random_seed", game_seed[0])
	_tree.node_added.connect(seeder)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value * 31 + style
	var nodes_before := _tree.root.get_child_count()
	game.new_game(difficulty)
	var guard := 0
	while results.size() < nights and guard < 400:
		guard += 1
		await _tree.process_frame
		await _tree.process_frame
		var scene := _tree.current_scene
		if scene == null:
			continue
		# Al cambiar de escena nada de la noche anterior sigue puesto: ni la pausa ni el tiempo de juego.
		if _tree.paused and not scene.has_node("Overlay/PauseMenu"):
			_flow_problem(results, "el juego quedó en pausa en el menú")
			_tree.paused = false
		if scene.has_node("RequestManager") and _tree.paused:
			_flow_problem(results, "la noche nueva empezó en pausa")
			_tree.paused = false
		if scene.has_node("Center/Box/NewGame"):
			await _menu_step(scene, rng, game)
		elif scene is CinematicPlayer:
			# Al ganar la noche 5 se ve la cinemática final (10-dic): se salta con su pregunta, como lo haría el jugador.
			(scene as CinematicPlayer).ask_skip()
			(scene as CinematicPlayer).confirm_skip()
		elif scene.has_node("RequestManager"):
			_begin(scene.get_node("RequestManager").night_number, game.current_difficulty(),
					scene.get_node("RequestManager").random_seed, style)
			_attach(scene)
			await _run_night()
			for line: String in error_tap.take():
				_problem("error de script: " + line)
			results.append(_result)
			# Si la noche no terminó con un cambio de escritorio (se acabó el tope o el tutorial esperaba), vuelve al menú.
			if is_instance_valid(scene) and _tree.current_scene == scene:
				scene.menu_requested.emit()
	_tree.node_added.disconnect(seeder)
	if results.size() < nights:
		_flow_problem(results, "la partida se atascó: jugó %d de las %d noches pedidas" % [results.size(), nights])
	Engine.time_scale = 1.0
	_tree.paused = false
	var last := _tree.current_scene
	if last != null:
		_tree.current_scene = null
		last.free()
	await _tree.process_frame
	game.save = real_save
	game.progress = real_progress
	game.difficulty = real_difficulty
	game.night_number = real_night
	# El tutorial es un modo aparte (25-nov): la partida pudo terminar en él o con el menú por abrirse en la lista.
	game.tutorial_mode = false
	game.menu_opens_choice = false
	game.finale_pending = false
	DirAccess.remove_absolute(ProjectSettings.globalize_path(FLOW_SAVE))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(FLOW_PROGRESS))
	if _tree.root.get_child_count() > nodes_before + 1:
		var leftover := Result.new()
		leftover.problems.append("al terminar la partida quedaron %d nodos de más en la raíz" % (_tree.root.get_child_count() - nodes_before))
		results.append(leftover)
	return results


## Una falla de la partida que no es de una noche en particular: queda como una noche sin jugar, con su problema.
func _flow_problem(results: Array[Result], text: String) -> void:
	var failed := Result.new()
	failed.problems.append(text)
	results.append(failed)


## En el menú: Continuar, o Nueva partida con una dificultad que se puede elegir (y confirmar si borra una partida).
func _menu_step(menu: Node, rng: RandomNumberGenerator, game: Node) -> void:
	var continue_button: Button = menu.get_node("Center/Box/Continue")
	if continue_button.visible and rng.randf() < 0.6:
		continue_button.pressed.emit()
		return
	menu.get_node("Center/Box/NewGame").pressed.emit()
	var buttons: Array[Button] = []
	for child: Node in menu.get_node("Center/Box/Difficulty/Options").get_children():
		if child is Button and not (child as Button).disabled:
			buttons.append(child)
	if buttons.is_empty():
		return
	buttons[rng.randi_range(0, buttons.size() - 1)].button_pressed = true
	menu.get_node("Center/Box/Difficulty/Buttons/Start").pressed.emit()
	if menu.get_node("Center/Box/Confirm").visible:
		menu.get_node("Center/Box/Confirm/Buttons/Yes").pressed.emit()


## Prepara el resultado y el azar de una noche nueva.
func _begin(night_number: int, difficulty: DifficultyData, seed_value: int, style: Style) -> void:
	_result = Result.new()
	_result.night = night_number
	_result.difficulty = difficulty.id
	_result.seed_value = seed_value
	_result.style = style
	_style = style
	_rng.seed = seed_value * 7919 + night_number * 104729 + style * 13 + 1
	error_tap.take()


## Corre los cuadros de la noche del escritorio `_desk` hasta que termina (y un poco más) o se pasa del tope.
func _run_night() -> void:
	var frames := 0
	while not (_ended and _after_end >= AFTER_END_FRAMES) and frames < MAX_FRAMES:
		Engine.time_scale = [0.5, 1.0, 1.0, 1.0, 2.0, 3.0][_rng.randi_range(0, 5)]
		# De vez en cuando, un tirón: un cuadro que tarda segundos (la ventana arrastrada, una pausa del sistema).
		if _style not in [Style.IDEAL, Style.SABOTEUR] and _rng.randf() < 0.003:
			Engine.time_scale = [10.0, 30.0, 100.0][_rng.randi_range(0, 2)]
		await _tree.process_frame
		frames += 1
		_dt = _tree.root.get_process_delta_time()
		# En una partida, el escritorio se va solo (al volver al menú o pasar de noche): ahí termina la noche.
		if _flow and (not is_instance_valid(_desk) or _tree.current_scene != _desk):
			_end(ENDED_MENU if _result.ending == ENDED_NONE else _result.ending)
			break
		_observe()
		if _ended:
			_after_end += 1
		_act()
		if _result.game_seconds > MAX_GAME_SECONDS and not _ended:
			if _result.night == 0 and _style == Style.IDLE:
				# El tutorial espera al jugador, sin tiempo ni consecuencias: que nadie juegue no es una falla.
				_note("el tutorial esperó a un jugador ausente")
			else:
				_problem("la noche no terminó en %d s de juego" % int(MAX_GAME_SECONDS))
			break
		if _result.problems.size() > 6:
			break
	_result.frames = frames
	if frames >= MAX_FRAMES and not _ended and not (_result.night == 0 and _style == Style.IDLE):
		_problem("la noche no terminó en %d cuadros (el tiempo de juego quedó en %.1f s)" % [MAX_FRAMES, _result.game_seconds])
	_result.final_report = _report()
	_finish_checks()


## Arma las referencias al escritorio `desk`, con las opciones del jugador al azar, y se conecta a lo que pasa en él.
func _attach(desk: Node2D) -> void:
	_ended = false
	_after_end = 0
	_think_left = 0.0
	_chaos_left = 0.0
	_holding = -1
	_elapsed_prev = 0.0
	_frozen_for = 0.0
	_call_wait = 0.0
	_scroll_left = 0.0
	_tap_round = null
	_taps.clear()
	_last_sig = ""
	_last_change = 0.0
	_quiet_noted = false
	_longest_quiet = 0.0
	_decision_open = false
	_tutorial_idle = 0.0
	_seen_flags = {}
	_seen_videos = [0, 0]
	_seen_round = null
	_desk = desk
	_requests = _desk.get_node("RequestManager")
	_night = _desk.get_node("NightManager")
	_chat = _desk.get_node("UI/ChatPanel")
	_notebook = _desk.get_node("UI/NotebookPanel")
	_mixer = _desk.get_node("UI/MixerView")
	_phone = _desk.get_node("UI/PhoneView")
	_pause_menu = _desk.get_node("Overlay/PauseMenu")
	_end_screen = _desk.get_node("Overlay/EndScreen")
	_tutorial_cards = _desk.get_node("Overlay/TutorialCards")
	_entries = _desk.get_node("DeskPlane/Entries").get_children()
	_friend_count = _entries.size()
	var settings := GameSettings.new()
	settings.reduce_flashes = _rng.randf() < 0.3
	settings.still_camera = _rng.randf() < 0.3
	settings.slow_timers = _rng.randf() < 0.3
	settings.audio_captions = _rng.randf() < 0.3
	_desk.apply_settings(settings)
	var night_number: int = _requests.night_number
	_night.night_ended.connect(_on_night_ended)
	_requests.request_finished.connect(func(_friend: int, _request: FriendRequest) -> void: _frame_finished += 1)
	if not _flow:
		_desk.retry_requested.connect(func() -> void: _end(ENDED_MENU))
		_desk.next_night_requested.connect(func() -> void: _end(ENDED_TUTORIAL if night_number == 0 else ENDED_MENU))
		_desk.menu_requested.connect(func() -> void: _end(ENDED_MENU))
	_trust_before = _requests.state.trust
	_requests.request_finished.connect(func(_friend: int, request: FriendRequest) -> void:
		_count("consulta resuelta por el jugador" if request.answered_by_player else "consulta resuelta sola")
		_count("consulta: " + RuleEvaluator.Outcome.keys()[request.outcome].to_lower()))
	_requests.incident_solved.connect(func(_friend: int) -> void: _count("accidente resuelto bien"))


func _end(how: int) -> void:
	if not _ended:
		_ended = true
		_result.ending = how


func _on_night_ended(ending: NightState.Ending, fatal_request: FriendRequest) -> void:
	_end(ending)
	if ending == NightState.Ending.FRIEND_DIED and fatal_request == null:
		_problem("murió un amigo sin una consulta que lo explique (un accidente o la historia lo mató)")
	if ending == NightState.Ending.WON and _result.night == 0:
		_problem("el tutorial terminó como una noche ganada")


## Quita el escritorio y comprueba que no quedó nada vivo de la noche.
func _stop(nodes_before: int) -> void:
	Engine.time_scale = 1.0
	_tree.paused = false
	if is_instance_valid(_desk):
		_desk.free()
	_desk = null
	if _tree.root.get_child_count() > nodes_before:
		_problem("al quitar el escritorio quedaron %d nodos en la raíz" % (_tree.root.get_child_count() - nodes_before))


# ---------------------------------------------------------------------------------------------------------------------
# Lo que se comprueba
# ---------------------------------------------------------------------------------------------------------------------

func _problem(text: String) -> void:
	if _result.problems.has(text):
		return
	_result.problems.append(text)


func _count(key: String) -> void:
	_result.counts[key] = int(_result.counts.get(key, 0)) + 1


func _note(text: String) -> void:
	if not _result.notes.has(text):
		_result.notes.append(text)


## Cada cuadro: el tiempo avanza solo cuando toca, los medidores están en su rango, y la noche no se atasca.
func _observe() -> void:
	var state: NightState = _requests.state
	_result.game_seconds = state.elapsed
	if not is_instance_valid(_desk):
		return
	# Medidores en su rango.
	for pair: Array in [["Sanity", state.sanity], ["Trust", state.trust], ["batería", state.battery]]:
		var value: float = pair[1]
		if is_nan(value) or value < -0.001 or value > 100.001:
			_problem("%s fuera de rango: %s" % [pair[0], value])
	for index in state.friends.size():
		var friend := state.friends[index]
		if friend.health < 0 or friend.health > friend.max_health:
			_problem("la vida del amigo %d fuera de rango: %d" % [index, friend.health])
		if friend.stun_left < 0.0 or is_nan(friend.stun_left):
			_problem("el aturdimiento del amigo %d fuera de rango: %s" % [index, friend.stun_left])
		if friend.signal_level < 0.0 or friend.signal_level > 100.001 or is_nan(friend.signal_level):
			_problem("la señal del amigo %d fuera de rango: %s" % [index, friend.signal_level])
	var connection := state.connection()
	if connection < 0.0 or connection > 100.001:
		_problem("Connection fuera de rango: %s" % connection)
	if state.videos.received < 0 or state.videos.lost < 0 or state.videos.unreleased < 0:
		_problem("la cuenta de videos quedó negativa")
	if state.asked < 0 or state.waited < 0.0:
		_problem("la cuenta de pedidos de ayuda quedó negativa")
	# La pausa congela la noche.
	if _tree.paused and absf(state.elapsed - _elapsed_prev) > 0.000001:
		_problem("la noche avanzó mientras estaba en pausa")
	# La historia nunca hace perder: una decisión que se resuelve no deja a Trust bajo 1.
	var decision_now := _decision_pending()
	if _decision_open and not decision_now and _frame_finished == 0 and not _ended:
		if state.trust < minf(_trust_before, 1.0) - 0.5:
			_problem("una decisión de la historia dejó a Trust en %.2f (antes %.2f)" % [state.trust, _trust_before])
	_decision_open = decision_now
	_trust_before = state.trust
	_cover(state)
	# Congelada: el tiempo no avanza sin que haya una razón.
	if not _ended:
		_watch_freeze(state)
		_watch_stall(state)
	_elapsed_prev = state.elapsed
	_frame_finished = 0


## Lo que ya pasó en la partida, para saber si la prueba toca los cruces que importan: cuenta cuando algo empieza.
func _cover(state: NightState) -> void:
	var hand_now: bool = _desk.get_node("Hands").is_present()
	var near_now: bool = _desk.get_node("Screamers").is_creature_near()
	var flags := {"mano": hand_now, "criatura": near_now, "pausa": _tree.paused, "mixer": _mixer.visible and _mixer.is_playing(),
			"llamada": _requests.call_active(), "descarga": _holding >= 0, "celular": _phone.visible,
			"cuaderno": _notebook.visible, "chat": _chat.visible}
	for key: String in flags:
		if flags[key] and not _seen_flags.get(key, false):
			_count("empieza " + key)
		_seen_flags[key] = flags[key]
	for index in _friend_count:
		var friend := state.friends[index]
		var incident = _requests.incidents[index]
		var tag := "decisión" if incident != null and incident.decision != null else "accidente"
		if incident != null:
			if friend.is_stunned():
				_count("%s abierto con el amigo aturdido (cuadros)" % tag)
			if not friend.is_online():
				_count("%s abierto con el amigo sin señal (cuadros)" % tag)
		var key := "amigo %d aturdido" % index
		if friend.is_stunned() and not _seen_flags.get(key, false):
			_count("amigo aturdido")
			if incident != null:
				_count("amigo aturdido con un %s abierto" % tag)
		_seen_flags[key] = friend.is_stunned()
		key = "amigo %d sin señal" % index
		if not friend.is_online() and not _seen_flags.get(key, false):
			_count("amigo sin señal")
		_seen_flags[key] = not friend.is_online()
		if not friend.can_send() and not state.videos.pending.is_empty():
			_count("video por llegar con un amigo que no puede enviar (cuadros)")
		if friend.health == 1:
			_count("amigo con 1 de vida (cuadros)")
		key = "incidente %d" % index
		if incident != null and not _seen_flags.get(key, false):
			_count("decisión" if incident.decision != null else "accidente")
		_seen_flags[key] = incident != null
	if state.videos.received > _seen_videos[0]:
		_count("video recibido")
	if state.videos.lost > _seen_videos[1]:
		_count("video perdido")
	_seen_videos = [state.videos.received, state.videos.lost]
	var round_data: RefCounted = _mixer.sync_round
	if round_data != null and round_data != _seen_round:
		_count("ronda de Audio Sync")
	if round_data != null and round_data.succeeded and not _seen_flags.get("ronda ok", false):
		_count("ronda de Audio Sync acertada")
	_seen_flags["ronda ok"] = round_data != null and round_data.succeeded
	_seen_round = round_data
	if _requests.story != null:
		_count("cuadros con historia")
		if _requests.story.is_done():
			_count("cuadros con la historia terminada")
		# La noche 2 (S21m): un amigo inconsciente y la historia que espera a que Matías sincronice a uno.
		if not _requests.story.unconscious.is_empty():
			_count("cuadros con un amigo inconsciente")
		if _requests.story._awaiting:
			_count("cuadros esperando que sincronicen a un amigo")
		if _requests.story.flags.has(&"gonzalo_found"):
			_count("cuadros con Gonzalo encontrado (noche 2)")
	if _requests.director.phase == PacingDirector.Phase.FINALE:
		_count("cuadros en la ola final")


func _decision_pending() -> bool:
	for incident: RefCounted in _requests.incidents:
		if incident != null and incident.decision != null:
			return true
	return false


## La noche no avanza (el tiempo del juego no cambia) sin estar en pausa ni esperando que se abra la llamada.
func _watch_freeze(state: NightState) -> void:
	var waiting: bool = _requests.waiting_for_call
	if waiting and _chat.visible and _chat.is_call_mode() and not _tree.paused:
		_call_wait += _dt
		if _call_wait > 2.0:
			_problem("la llamada está a la vista y la noche sigue esperando que se abra")
	else:
		_call_wait = 0.0
	if _tree.paused or waiting or _night.is_paused():
		_frozen_for = 0.0
		return
	if absf(state.elapsed - _elapsed_prev) < 0.000001:
		_frozen_for += _dt
		if _frozen_for > FREEZE_SECONDS:
			_problem("el tiempo de la noche no avanza hace %d s sin pausa ni llamada pendiente" % int(_frozen_for))
			_frozen_for = 0.0
	else:
		_frozen_for = 0.0


## El atasco: la noche no se completa y, en MUCHO tiempo, no cambió nada de lo que la mueve. Un calma larga o una espera
## de un temporizador no cambian la firma, así que el umbral es alto.
func _watch_stall(state: NightState) -> void:
	if _requests.night().is_tutorial():
		return
	var sig := _signature()
	if sig != _last_sig:
		_last_sig = sig
		_last_change = state.elapsed
		_quiet_noted = false
		return
	var quiet := state.elapsed - _last_change
	_longest_quiet = maxf(_longest_quiet, quiet)
	if quiet > QUIET_NOTE_SECONDS and not _quiet_noted:
		_quiet_noted = true
		_note("silencio largo: %d s sin que cambie nada (%s)" % [int(quiet), _waiting_for()])
	if quiet > STALL_SECONDS and not _tree.paused and not _requests.waiting_for_call:
		_problem("atasco: %d s sin que cambie nada en la noche (%s)\n%s" % [int(quiet), _waiting_for(), _report()])
		_last_change = state.elapsed


## Una cadena que cambia cuando pasa algo en la noche.
func _signature() -> String:
	var state: NightState = _requests.state
	var director: PacingDirector = _requests.director
	var parts: Array = [director.phase, director.wave_index, director.pending.size(), director.waves_started,
			director.calms_started, _requests.active_count(), state.videos.received, state.videos.lost,
			state.videos.offers.size(), state.videos.pending.size(), state.videos.unreleased, state.asked]
	for index in _friend_count:
		var friend := state.friends[index]
		parts.append_array([_requests.incidents[index] != null, _requests.requests[index] != null, friend.health,
				friend.is_stunned(), friend.is_online()])
	if _requests.story != null:
		parts.append_array([_requests.story.beat_index, _requests.story.step_index, _requests.story.deciding,
				_requests.story.together])
	parts.append_array([_requests.call_active(), int(_requests.state.finished)])
	return str(parts)


## Qué espera la noche, en una frase, para el informe de un atasco.
func _waiting_for() -> String:
	var state: NightState = _requests.state
	var director: PacingDirector = _requests.director
	var reasons: Array[String] = []
	reasons.append("director %s, ola %d de %d, próxima a las %.0f (ahora %.0f)" % [
			PacingDirector.Phase.keys()[director.phase], director.wave_index, director.waves.size(), director.next_at,
			state.elapsed])
	if _requests.story != null:
		var story = _requests.story
		reasons.append("historia: momento %d de %d, paso %d, decide=%s, juntos=%s, espera=%.1f" % [story.beat_index,
				story.data.beats.size(), story.step_index, story.deciding, story.together, story._wait])
	if not state.videos.is_settled():
		reasons.append("videos: sin soltar %d, por llegar %d, por descargar %d" % [state.videos.unreleased,
				state.videos.pending.size(), state.videos.offers.size()])
	for index in _friend_count:
		var friend := state.friends[index]
		if not friend.can_send() and (not state.videos.pending.is_empty() or _requests.incidents[index] != null):
			reasons.append("amigo %d no puede (vida %d, aturdido %.0f, señal %.0f)" % [index, friend.health,
					friend.stun_left, friend.signal_level])
	return "; ".join(reasons)


## Cómo quedó la noche: lo que tenía abierto y lo que le faltaba.
func _report() -> String:
	if not is_instance_valid(_desk):
		return _result.final_report
	var state: NightState = _requests.state
	var lines: Array[String] = []
	lines.append("  hora %.1f s, Sanity %.0f, Trust %.0f, Connection %.0f, batería %.0f" % [state.elapsed, state.sanity,
			state.trust, state.connection(), state.battery])
	lines.append("  " + _waiting_for())
	for index in _friend_count:
		var friend := state.friends[index]
		lines.append("  amigo %d: vida %d/%d, aturdido %.1f, señal %.0f, consulta %s, accidente %s%s" % [index, friend.health,
				friend.max_health, friend.stun_left, friend.signal_level, _requests.requests[index] != null,
				_requests.incidents[index] != null,
				" (decisión)" if _requests.incidents[index] != null and _requests.incidents[index].decision != null else ""])
	if _requests.tutorial_chat != null:
		lines.append("  tutorial: paso %s, foco %s, ocupado %s, mixer visible %s, chat visible %s (amigo %d)" % [
				TutorialChat.Step.keys()[_requests.tutorial_chat.step], TutorialChat.Focus.keys()[_requests.tutorial_focus],
				_requests.tutorial_busy(), _mixer.visible, _chat.visible, _chat.selected_friend])
	lines.append("  night_complete=%s, cuota %d/%d, videos: recibidos %d, perdidos %d" % [_requests.night_complete(),
			state.videos.received, state.videos.quota, state.videos.received, state.videos.lost])
	return "\n".join(lines)


## Al final de la partida: lo que debía cumplirse si la noche terminó sola.
func _finish_checks() -> void:
	if _result.ending == ENDED_NONE:
		return
	if _result.night == 0:
		return
	if _result.ending == NightState.Ending.WON and is_instance_valid(_desk) and not _requests.state.videos.is_quota_met():
		_problem("se ganó la noche sin cumplir la cuota de videos")
	if _result.ending == NightState.Ending.WON and is_instance_valid(_desk) and not _requests.state.finished:
		_problem("se ganó la noche sin que estuviera completa")
	if _style in [Style.IDEAL, Style.SABOTEUR] and _result.ending != NightState.Ending.WON and _result.ending > 0:
		_note("el jugador ideal no ganó: terminó con %s" % NightState.Ending.keys()[_result.ending])
	if _longest_quiet > 0.0:
		_result.notes.append("el rato más largo sin cambios fue de %d s" % int(_longest_quiet))


# ---------------------------------------------------------------------------------------------------------------------
# Lo que hace el jugador
# ---------------------------------------------------------------------------------------------------------------------

func _act() -> void:
	if not is_instance_valid(_desk) or not _desk.is_inside_tree():
		return
	_play_mixer()
	_keep_holding()
	if _scroll_left > 0.0:
		_scroll_left -= _dt
		_phone.scroll_by(30.0)
		if _scroll_left <= 0.0 and _rng.randf() < 0.7:
			_desk.close_modes()
	if _ended:
		_after_end_actions()
		return
	if _tree.paused:
		if _rng.randf() < 0.04:
			_pause_menu.resume()
		return
	_open_the_call()
	if _style == Style.IDLE:
		_chaos(0.2)
		return
	if _requests.night().is_tutorial():
		_act_tutorial()
		return
	_think_left -= _dt
	if _think_left <= 0.0:
		match _style:
			Style.IDEAL, Style.SABOTEUR:
				_think_left = _rng.randf_range(0.4, 2.0)
			Style.CLUMSY:
				_think_left = _rng.randf_range(1.0, 6.0)
			_:
				_think_left = _rng.randf_range(0.1, 1.0)
		_work()
	match _style:
		Style.IDEAL:
			_chaos(0.04)
		Style.SABOTEUR:
			_chaos(0.04)
			_inject()
		Style.CLUMSY:
			_chaos(0.3)
		Style.CHAOTIC:
			_chaos(2.0)


## La noche con historia empieza cuando se abre la llamada: las 3 entradas parpadean y el jugador abre una.
func _open_the_call() -> void:
	if not _requests.waiting_for_call:
		return
	var delay := 0.5 if _style != Style.IDLE else 12.0
	if _rng.randf() < _dt / delay:
		_press_entry(_rng.randi_range(0, _friend_count - 1))


## Lo que haría quien juega bien o regular: atiende lo que está abierto, de lo más urgente a lo menos.
func _work() -> void:
	var state: NightState = _requests.state
	var clumsy := _style not in [Style.IDEAL, Style.SABOTEUR]
	if clumsy and _rng.randf() < 0.25:
		return
	if _desk.get_node("Hands").is_present() and state.has_battery():
		_flash()
		return
	for index in _friend_count:
		if _requests.incidents[index] != null:
			_answer_incident(index, clumsy)
			return
	var urgent := -1
	for index in _friend_count:
		var request = _requests.requests[index]
		if request != null and state.friends[index].is_online() and (urgent < 0 or request.time_left < _requests.requests[urgent].time_left):
			urgent = index
	if urgent >= 0:
		_handle_request(urgent, clumsy)
		return
	for index in _friend_count:
		if state.videos.offer_for(index) != null:
			_start_holding(index)
			return
	var weakest := 0
	for index in range(1, _friend_count):
		if state.friends[index].signal_level < state.friends[weakest].signal_level:
			weakest = index
	if _requests.night().audio_sync_beats > 0 and state.friends[weakest].signal_level < (40.0 if not clumsy else 20.0):
		_sync(weakest)
		return
	if state.sanity < 45.0 and state.has_battery():
		_scroll_phone()
		return
	if state.creature_outside and not state.curtains_closed and _rng.randf() < 0.7:
		_curtains()
	elif not state.creature_outside and state.curtains_closed and _rng.randf() < 0.5:
		_curtains()


## Responde el accidente o la decisión del amigo: la buena opción, o una al azar.
func _answer_incident(friend: int, clumsy: bool) -> void:
	var incident = _requests.incidents[friend]
	if not _requests.state.friends[friend].is_online():
		if _rng.randf() < 0.6:
			_sync(friend)
		return
	_open_chat(friend)
	_chat._update_status()
	var pick := _rng.randi_range(0, incident.options.size() - 1)
	# El saboteador a veces se equivoca justo en esto: un accidente mal contestado hiere (y no debe matar).
	var careless := _style == Style.SABOTEUR and _rng.randf() < 0.4
	if not careless and (not clumsy or _rng.randf() < 0.5):
		for index in incident.options.size():
			if incident.is_correct(index):
				pick = index
				break
	var button: Button = _chat._answer_buttons[pick]
	if button.visible and not button.disabled:
		button.pressed.emit()


## Una consulta: pregunta algo, marca frases, abre la página y responde (bien o no).
func _handle_request(friend: int, clumsy: bool) -> void:
	var request: FriendRequest = _requests.requests[friend]
	_open_chat(friend)
	_chat._update_status()
	var asks := _rng.randi_range(0, 3 if clumsy else 2)
	for _index in asks:
		_ask(friend, _rng.randi_range(0, ClueCategory.Kind.size() - 1) as ClueCategory.Kind)
	if _rng.randf() < 0.5:
		_click_random_clue(friend)
	# La página: la de la entidad, o la de otra si se equivoca al identificarla.
	var entity: EntityData = request.entity
	if clumsy and _rng.randf() < 0.3:
		var known: Array[EntityData] = _requests.catalog.known_entities(_requests.night_number, _requests.difficulty)
		entity = known[_rng.randi_range(0, known.size() - 1)]
	_desk.notebook_memory.open_page(friend, entity)
	_chat._update_status()
	var want := RuleEvaluator.Outcome.CORRECT
	if clumsy:
		want = _rng.randi_range(0, 2) as RuleEvaluator.Outcome
	var index := _action_index(request, entity, want)
	if clumsy and _rng.randf() < 0.1:
		return
	var button: Button = _chat._answer_buttons[index]
	if button.visible and not button.disabled:
		button.pressed.emit()


## El número del botón de la página `entity` cuyo resultado para la consulta es `want` (o uno al azar).
func _action_index(request: FriendRequest, entity: EntityData, want: RuleEvaluator.Outcome) -> int:
	for index in entity.actions.size():
		if RuleEvaluator.outcome(request.entity, request.situation, entity.actions[index]) == want:
			return index
	return _rng.randi_range(0, maxi(entity.actions.size() - 1, 0))


## El saboteador: de vez en cuando le pasa algo a un amigo sin que Matías haya hecho nada, de lo que el juego mismo puede
## hacer (una interferencia, una herida, un aturdimiento) y a la hora que menos conviene.
func _inject() -> void:
	_inject_left -= _dt
	if _inject_left > 0.0:
		return
	_inject_left = _rng.randf_range(1.0, 12.0)
	var state: NightState = _requests.state
	# Casi siempre a un amigo que está en medio de algo: una consulta, un accidente o una decisión, un video por descargar.
	var busy: Array[int] = []
	for index in _friend_count:
		if _requests.requests[index] != null or _requests.incidents[index] != null \
				or state.videos.offer_for(index) != null:
			busy.append(index)
	var target := busy[_rng.randi_range(0, busy.size() - 1)] if not busy.is_empty() and _rng.randf() < 0.7 \
			else _rng.randi_range(0, _friend_count - 1)
	var friend := state.friends[target]
	if not friend.is_alive():
		return
	match _rng.randi_range(0, 5):
		0, 1:
			friend.stun_left = maxf(friend.stun_left, _requests.balance.stun_seconds)
		2:
			friend.signal_level = 0.0
		3:
			friend.signal_level = _rng.randf_range(5.0, 35.0)
		4:
			friend.health = maxi(friend.health - 1, 1)
		5:
			state.sanity = minf(state.sanity, _rng.randf_range(10.0, 35.0))
	_count("sabotaje")


## Acciones sueltas al azar, a razón de `rate` por segundo: lo que pasa cuando alguien toca sin pensar.
func _chaos(rate: float) -> void:
	_chaos_left -= _dt
	if _chaos_left > 0.0:
		return
	_chaos_left = _rng.randf_range(0.0, 2.0 / maxf(rate, 0.01))
	_random_action()
	# A veces, varias seguidas en un mismo cuadro: dedos rápidos.
	while _style == Style.CHAOTIC and _rng.randf() < 0.35:
		_random_action()


func _random_action() -> void:
	# Una acción anterior del mismo cuadro pudo cambiar de escena (volver al menú): el escritorio ya no está.
	if not _desk.is_inside_tree():
		return
	var friend := _rng.randi_range(0, _friend_count - 1)
	match _rng.randi_range(0, 26):
		0, 1:
			_press_entry(friend)
		2:
			_desk.close_panels()
		3:
			_desk.close_modes()
		4:
			_escape()
		5:
			_click_outside()
		6:
			_chat._on_panel_gui_input(_mouse_event(MOUSE_BUTTON_RIGHT))
		7:
			var notebook: Node = _desk.get_node("DeskPlane/Notebook")
			if notebook.enabled:
				notebook.clicked.emit()
		8, 9:
			_ask(friend, _rng.randi_range(0, ClueCategory.Kind.size() - 1) as ClueCategory.Kind)
		10:
			_click_random_clue(friend)
		11:
			_click_audio(friend)
		12:
			_press_answer(friend)
		13:
			_sync(friend)
		14:
			_desk.open_mixer()
		15:
			_mixer.tap()
		16:
			_desk.open_phone()
		17:
			_scroll_phone()
		18:
			_flash()
		19, 20:
			_curtains()
		21:
			_start_holding(friend)
		22:
			_stop_holding()
		23:
			_escape()
		24:
			_desk._unhandled_input(_action_event(&"ui_cancel"))
		25:
			# Volver al menú corta la noche: en una noche suelta casi nunca (así sigue jugando), en una partida más.
			if _rng.randf() < (0.1 if _flow else 0.01):
				_pause_menu.menu_pressed.emit()
		26:
			_pick_page(friend)


## Pasa un rato más después de que la noche terminó: toca la pantalla final y los paneles que siguen abiertos.
func _after_end_actions() -> void:
	if _rng.randf() < 0.3:
		_random_action()
	if _after_end == AFTER_END_FRAMES - 4 and _end_screen.visible:
		# Solo los botones que la pantalla final muestra: reintentar al perder, la noche siguiente al ganar, y el menú.
		var buttons: Array[Signal] = [_end_screen.menu_pressed]
		if _end_screen.get_node("Center/Box/Buttons/Retry").visible:
			buttons.append(_end_screen.retry_pressed)
		if _end_screen.get_node("Center/Box/Buttons/Next").visible:
			buttons.append(_end_screen.next_pressed)
		buttons[_rng.randi_range(0, buttons.size() - 1)].emit()


# ---------------------------------------------------------------------------------------------------------------------
# Los controles, como los usaría una persona
# ---------------------------------------------------------------------------------------------------------------------

func _press_entry(friend: int) -> void:
	var entry: Node = _entries[friend]
	if entry.enabled:
		entry.pressed.emit()


func _open_chat(friend: int) -> void:
	if _chat.visible and _chat.selected_friend == friend and not _chat.is_call_mode():
		return
	_press_entry(friend)


func _ask(friend: int, category: ClueCategory.Kind) -> void:
	_open_chat(friend)
	_chat._update_status()
	var button: Button = _chat._question_buttons[category]
	if button.visible and not button.disabled:
		button.pressed.emit()


func _view_with_request(friend: int) -> Node:
	var request = _requests.requests[friend]
	if request == null:
		return null
	for view: Node in _chat.message_views(friend):
		if view.message.request == request:
			return view
	return null


func _click_random_clue(friend: int) -> void:
	var request = _requests.requests[friend]
	var view := _view_with_request(friend)
	if request == null or view == null or request.clues.is_empty():
		return
	_open_chat(friend)
	var clue: TraitData = request.clues[_rng.randi_range(0, request.clues.size() - 1)]
	if view.links_enabled:
		_chat._on_clue_clicked(view, clue.id)


func _click_audio(friend: int) -> void:
	_open_chat(friend)
	# Como en el chat: solo el audio de una consulta abierta se puede apretar (el último, el de la ronda en curso).
	var views: Array = _chat.message_views(friend)
	views.reverse()
	for view: Node in views:
		var request = view.message.request
		if view.message.audio != null and view.audio_enabled and (request == null or not request.finished):
			_chat._on_audio_clicked(view)
			return


func _press_answer(friend: int) -> void:
	_open_chat(friend)
	_chat._update_status()
	var index := _rng.randi_range(0, _chat._answer_buttons.size() - 1)
	var button: Button = _chat._answer_buttons[index]
	if button.visible and not button.disabled:
		button.pressed.emit()


## Abre una página del cuaderno al azar para ese amigo (lo que hace al elegirla en el índice).
func _pick_page(friend: int) -> void:
	var known: Array[EntityData] = _requests.catalog.known_entities(_requests.night_number, _requests.difficulty)
	if known.is_empty() or not _requests.is_unlocked(TutorialChat.Unlock.NOTEBOOK):
		return
	_desk.notebook_memory.open_page(friend, known[_rng.randi_range(0, known.size() - 1)])


func _sync(friend: int) -> void:
	if _requests.night().audio_sync_beats <= 0 or (_mixer.visible and _mixer.is_playing()):
		return
	if _chat.visible and not _chat.is_call_mode() and _chat.selected_friend == friend:
		var button: Button = _chat._sync_button
		if button.visible and not button.disabled:
			button.pressed.emit()
		return
	if _requests.is_unlocked(TutorialChat.Unlock.MIXER):
		_desk.open_mixer_for(friend)


## Las corcheas del mixer: el jugador golpea cuando le toca (con más o menos pulso, según cómo juegue).
func _play_mixer() -> void:
	if not (_mixer.visible and _mixer.is_playing()):
		_tap_round = null
		return
	var round_data = _mixer.sync_round
	if round_data != _tap_round:
		_tap_round = round_data
		_taps.clear()
		# En el tutorial el ritmo sale a la primera: lo que se prueba ahí es el orden de León, no el pulso del jugador.
		var jitter := 0.04 if _style in [Style.IDEAL, Style.SABOTEUR] or _requests.is_tutorial() \
				else (0.12 if _style == Style.CLUMSY else 0.3)
		for step: int in round_data.pattern:
			_taps.append(round_data.response_start() + step * round_data.step_seconds + _rng.randf_range(-jitter, jitter))
		if _style == Style.CHAOTIC and _rng.randf() < 0.3:
			_taps.append(round_data.response_start() + _rng.randf_range(0.0, 3.0))
			_taps.sort()
	while not _taps.is_empty() and round_data.elapsed >= _taps[0]:
		_taps.pop_front()
		_mixer.tap()


func _scroll_phone() -> void:
	if _requests.is_tutorial():
		return
	_desk.open_phone()
	_scroll_left = _rng.randf_range(2.0, 6.0)


func _flash() -> void:
	if _requests.is_tutorial():
		return
	_desk.open_phone()
	if _requests.state.has_battery():
		_phone.flash_pressed.emit()
	if _rng.randf() < 0.8:
		_desk.close_modes()


func _curtains() -> void:
	var curtains: Node = _desk.get_node("WallPlane/Curtains")
	if curtains.enabled:
		curtains.clicked.emit()


func _escape() -> void:
	_desk._unhandled_input(_action_event(&"ui_cancel"))


func _click_outside() -> void:
	_desk._unhandled_input(_mouse_event(MOUSE_BUTTON_LEFT))


func _action_event(action: StringName) -> InputEventAction:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = true
	return event


func _mouse_event(button: MouseButton) -> InputEventMouseButton:
	var event := InputEventMouseButton.new()
	event.button_index = button
	event.pressed = true
	return event


## Mantiene apretada la barra de descarga del amigo: el chat lo sigue con el botón y la posición del mouse.
func _start_holding(friend: int) -> void:
	if _requests.state.videos.offer_for(friend) == null:
		return
	_open_chat(friend)
	_holding = friend


func _stop_holding() -> void:
	_holding = -1
	_chat._mouse_held = false
	_chat._mouse_position = Vector2(-1, -1)


func _keep_holding() -> void:
	if _holding < 0:
		return
	if _requests.state.videos.offer_for(_holding) == null:
		_stop_holding()
		return
	var hold: Control = _chat.get_node("%Hold")
	_chat._mouse_held = true
	_chat._mouse_position = hold.get_global_transform_with_canvas() * (hold.size / 2.0)


# ---------------------------------------------------------------------------------------------------------------------
# El tutorial (noche 0): León enseña, y el jugador a veces lo sigue y a veces toca cualquier cosa
# ---------------------------------------------------------------------------------------------------------------------

func _act_tutorial() -> void:
	if _tutorial_cards.visible:
		if _rng.randf() < 0.08:
			_tutorial_cards._next.pressed.emit()
		return
	_chaos(0.6 if _style == Style.CHAOTIC else 0.15)
	_tutorial_idle += _dt
	if _tutorial_idle < _rng.randf_range(0.3, 1.5):
		return
	_tutorial_idle = 0.0
	var obey := {Style.IDEAL: 0.95, Style.CLUMSY: 0.7, Style.CHAOTIC: 0.5}.get(_style, 0.5) as float
	if _rng.randf() > obey:
		return
	if not _requests.tutorial_chat:
		return
	var focus: int = _requests.tutorial_focus
	if _requests.tutorial_busy():
		return
	var guide: int = _requests.tutorial_guide()
	var demo: int = _requests.tutorial_demo_friend()
	# Lo que se pregunta, marca, escucha y responde es del amigo de la ronda: León o Agustín (Plan 9.13).
	var asker: int = _requests.tutorial_round_friend()
	match focus:
		TutorialChat.Focus.ASK_SIGHT:
			_ask(asker, ClueCategory.Kind.SIGHT)
		TutorialChat.Focus.ASK_SOUND:
			_ask(asker, ClueCategory.Kind.SOUND)
		TutorialChat.Focus.ASK_ENVIRONMENT:
			_ask(asker, ClueCategory.Kind.ENVIRONMENT)
		TutorialChat.Focus.CLUES:
			_tutorial_clues(asker)
		TutorialChat.Focus.AUDIO:
			_click_audio(asker)
		TutorialChat.Focus.ENTITY_NAME:
			_open_chat(asker)
			_chat._update_status()
			var button: Button = _chat._entity_button
			if button.visible and not button.disabled:
				button.pressed.emit()
		TutorialChat.Focus.ANSWERS:
			_tutorial_answer(asker)
		TutorialChat.Focus.DOWNLOAD:
			_start_holding(asker)
		TutorialChat.Focus.DEMO_ENTRY:
			_press_entry(demo)
		TutorialChat.Focus.GUIDE_ENTRY:
			_press_entry(guide)
		TutorialChat.Focus.HELPER_ENTRY:
			_press_entry(_requests.tutorial_helper())
		TutorialChat.Focus.SYNC:
			_sync(guide)


func _tutorial_clues(friend: int) -> void:
	var request = _requests.requests[friend]
	var view := _view_with_request(friend)
	if request == null or view == null:
		return
	_open_chat(friend)
	# Los señuelos primero a veces: León bromea y sigue esperando una característica.
	var pool: Array = request.traits
	if _rng.randf() < 0.3 and not request.decoys.is_empty():
		pool = request.decoys
	var clue: TraitData = pool[_rng.randi_range(0, pool.size() - 1)]
	if view.links_enabled:
		_chat._on_clue_clicked(view, clue.id)


func _tutorial_answer(friend: int) -> void:
	var request: FriendRequest = _requests.requests[friend]
	if request == null:
		return
	_open_chat(friend)
	_chat._update_status()
	var want := RuleEvaluator.Outcome.CORRECT if _requests.tutorial_chat.step == TutorialChat.Step.BEST \
			else RuleEvaluator.Outcome.RISKY
	if _rng.randf() < 0.2:
		want = RuleEvaluator.Outcome.WRONG
	var index := _action_index(request, request.entity, want)
	var button: Button = _chat._answer_buttons[index]
	if button.visible and not button.disabled:
		button.pressed.emit()
