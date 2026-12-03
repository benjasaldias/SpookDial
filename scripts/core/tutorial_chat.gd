extends RefCounted
## La conversación de León en la noche 0 (pedido de Benja, 11 de noviembre; rehecha en el Plan 9.5 tras el primer
## testeo, docs/26 §4). León enseña en su chat, con chistes y sin entidades reales, describiendo a Gonzalo:
## 1. hay que preguntarle qué ve, y cada pregunta cuesta 5 s;
## 2. marcar lo amarillo (el polerón es un señuelo);
## 3. lo azul no se clickea, pero decide la fila de la tabla;
## 4. preguntar qué oye y escuchar el audio: las tripas de Gonzalo;
## 5. preguntar por el ambiente, marcar la otra y abrir la página con el nombre;
## 6. elegir la mejor decisión.
## Desde el 3 de diciembre (decisión de Benja, Plan 9.13, docs/42), son 3 rondas en que León y Agustín molestan a
## Gonzalo, cada una con otra fila de su página: la primera (León), la última (Agustín, en su chat) y la segunda (León).
## Las rondas 2 y 3 llegan con Gonzalo ya identificado: se abre su página, se pregunta qué ve y qué oye, se escucha el
## audio y se responde. Si Matías se equivoca, el amigo explica por qué no es la fila que creyó, y cada error nuevo
## reemplaza al anterior de esa ronda. Al final de la ronda 3, León pide la de la calavera, que manda un video.
## Las rondas son los datos de la noche 0 (TutorialRequestData): su situación, lo que dice cada amigo y las correcciones.
## Después Gonzalo escribe en su chat y muestra qué pasa si nadie contesta: 10 s reales y decide solo, sin efecto
## (decisión de Benja, D6). De vuelta con León, su señal baja y un mensaje llega tapado por la estática; después se le
## corta, hay que sincronizarlo y se despide.
## Cada paso dice qué parpadea (Focus) y qué se desbloquea del escritorio (Unlock): en la noche 0 solo funciona lo que
## León va enseñando (decisión de Benja, S21j).
## Lógica pura: RequestManager le cuenta lo que hace el jugador y cumple, en orden, lo que devuelve cada método.

const RuleEvaluator := preload("res://scripts/core/rule_evaluator.gd")

## Los pasos. BEST es elegir la correcta en cualquier ronda; ROUND_CALL a ROUND_LISTEN son de las rondas 2 y 3: esperar
## que se abra el chat de su amigo, abrir la página, preguntar qué ve, qué oye y escuchar el audio.
enum Step { ASK_SIGHT, MARK, ASK_SOUND, LISTEN, ASK_AMBIENT, MARK_SECOND, OPEN_PAGE, BEST, ROUND_CALL, ROUND_PAGE,
		ROUND_SIGHT, ROUND_SOUND, ROUND_LISTEN, WORST, DOWNLOAD, DEMO_CALL, DEMO, DEMO_DONE, SIGNAL, DONE }
## Lo que parpadea y es lo único que se puede usar en el chat (y, en el escritorio, la entrada que hay que abrir).
## HELPER_ENTRY es la entrada del ayudante (Agustín), para su ronda.
enum Focus { NONE, ASK_SIGHT, ASK_SOUND, ASK_ENVIRONMENT, CLUES, AUDIO, ENTITY_NAME, ANSWERS, DOWNLOAD, DEMO_ENTRY,
		GUIDE_ENTRY, SYNC, HELPER_ENTRY }
## Lo que se desbloquea del escritorio: el cuaderno, la entrada (y la pestaña) del amigo de la demostración, el mixer y la
## del ayudante (Agustín, para su ronda; Plan 9.13). La entrada de León está desbloqueada desde el principio; el celular y
## las cortinas, nunca.
enum Unlock { NOTEBOOK, DEMO_FRIEND, MIXER, HELPER_FRIEND }
## Quién escribe en un chat: el guía (León), el ayudante (Agustín, el de una ronda que no es de León) o el amigo de la
## demostración (Gonzalo).
enum Role { GUIDE, HELPER, DEMO }
## Lo que hace el juego, en orden:
## - LINE: León escribe la línea `value` (clave de ui.csv); DEMO_LINE: la escribe el amigo de la demostración;
## - FOCUS y UNLOCK: cambia lo que parpadea o se desbloquea algo;
## - SEND_VIDEO: León manda un video; START_DEMO: llega la solicitud de la demostración; DEMO_HURT: el aviso de daño
##   del amigo de la demostración, sin efecto;
## - SET_SIGNAL: la señal de León pasa a `value`; STATIC_LINE: León escribe `value` con estática fija; CUT_SIGNAL: se
##   queda sin señal;
## - OPEN_GUIDE_CHAT: se abre el chat de León; PAUSE: espera `value` segundos; FINISH: terminó;
## - ROUND_LINE: escribe la línea `value` el amigo de la ronda en curso; CORRECTION: la escribe como corrección, que
##   reemplaza a la anterior de esa ronda (con la respuesta equivocada de Matías; retry_slot()); START_ROUND: llega la
##   solicitud de la ronda siguiente, y su amigo pasa a ser el de la ronda en curso (Plan 9.13).
enum Command { LINE, DEMO_LINE, FOCUS, UNLOCK, SEND_VIDEO, START_DEMO, DEMO_HURT, SET_SIGNAL, STATIC_LINE, CUT_SIGNAL,
		OPEN_GUIDE_CHAT, PAUSE, FINISH, ROUND_LINE, CORRECTION, START_ROUND }

## Las líneas de León (ui.csv), en el orden en que pueden aparecer.
const HELLO_KEY := "TUTORIAL_LEON_HELLO"
const INTRO_KEY := "TUTORIAL_LEON_INTRO"
const ASK_INTRO_KEY := "TUTORIAL_LEON_ASK_INTRO"
const GUESS_KEY := "TUTORIAL_LEON_GUESS"
const COST_KEY := "TUTORIAL_LEON_COST"
const MARK_KEY := "TUTORIAL_LEON_MARK"
const DECOY_KEY := "TUTORIAL_LEON_DECOY"
const BLUE_KEY := "TUTORIAL_LEON_BLUE"
const ASK_SOUND_KEY := "TUTORIAL_LEON_ASK_SOUND"
const LISTEN_KEY := "TUTORIAL_LEON_LISTEN"
const HEARD_KEY := "TUTORIAL_LEON_HEARD"
const AMBIENT_KEY := "TUTORIAL_LEON_AMBIENT"
const NAME_KEY := "TUTORIAL_LEON_NAME"
const DECIDE_KEY := "TUTORIAL_LEON_DECIDE"
const BEST_KEY := "TUTORIAL_LEON_BEST"
const RETRY_KEY := "TUTORIAL_LEON_RETRY"
const BEST_OK_KEY := "TUTORIAL_LEON_BEST_OK"
const WORST_KEY := "TUTORIAL_LEON_WORST"
const WORST_RETRY_KEY := "TUTORIAL_LEON_WORST_RETRY"
const WORST_OK_KEY := "TUTORIAL_LEON_WORST_OK"
const DOWNLOAD_KEY := "TUTORIAL_LEON_DOWNLOAD"
const VIDEO_OK_KEY := "TUTORIAL_LEON_VIDEO_OK"
const GONZALO_KEY := "TUTORIAL_LEON_GONZALO"
const NO_ANSWER_KEY := "TUTORIAL_LEON_NO_ANSWER"
const STATIC_KEY := "TUTORIAL_LEON_STATIC"
const STATIC_EXPLAIN_KEY := "TUTORIAL_LEON_STATIC_EXPLAIN"
const SIGNAL_CUT_KEY := "TUTORIAL_LEON_SIGNAL_CUT"
const BACK_KEY := "TUTORIAL_LEON_BACK"
const READY_KEY := "TUTORIAL_LEON_READY"
## Lo que dice el amigo de las rondas 2 y 3 después de abrir la página, y después de escuchar el audio (ui.csv).
const ROUND_ASK_KEY := "TUTORIAL_ROUND_ASK"
const ROUND_DECIDE_KEY := "TUTORIAL_ROUND_DECIDE"
## Lo que escribe Gonzalo en la demostración (ui.csv): pide ayuda, y al llegar a 0 cuenta qué hizo solo.
const GONZALO_HELP_KEY := "TUTORIAL_GONZALO_HELP"
const GONZALO_ALONE_KEY := "TUTORIAL_GONZALO_ALONE"
const GONZALO_HURT_KEY := "TUTORIAL_GONZALO_HURT"
## Lo que dice el título de las respuestas en su chat, que no se pueden usar (ui.csv).
const GONZALO_WATCH_KEY := "TUTORIAL_GONZALO_WATCH"
const ALL_KEYS: Array[String] = [HELLO_KEY, INTRO_KEY, ASK_INTRO_KEY, GUESS_KEY, COST_KEY, MARK_KEY, DECOY_KEY,
		BLUE_KEY, ASK_SOUND_KEY, LISTEN_KEY, HEARD_KEY, AMBIENT_KEY, NAME_KEY, DECIDE_KEY, BEST_KEY, RETRY_KEY, BEST_OK_KEY, WORST_KEY,
		WORST_RETRY_KEY, WORST_OK_KEY, DOWNLOAD_KEY, VIDEO_OK_KEY, GONZALO_KEY, NO_ANSWER_KEY, STATIC_KEY,
		STATIC_EXPLAIN_KEY, SIGNAL_CUT_KEY, BACK_KEY, READY_KEY, GONZALO_HELP_KEY, GONZALO_ALONE_KEY,
		GONZALO_HURT_KEY, GONZALO_WATCH_KEY, ROUND_ASK_KEY, ROUND_DECIDE_KEY]

## La señal de León mientras enseña la estática: con 30 se ven las barritas en rojo y ámbar.
const STATIC_SIGNAL := 30.0
## Segundos que se ve el mixer después de sincronizar, antes de volver al chat de León.
const SYNC_PAUSE := 1.2
## Segundos entre la despedida y las tarjetas.
const END_PAUSE := 2.5


## Una cosa que hace el juego: una orden y su valor.
class Item:
	var command: Command
	var value: Variant

	func _init(item_command: Command, item_value: Variant = null) -> void:
		command = item_command
		value = item_value


## Lo que pasa después de algo que hizo el jugador: lo que se hace en orden, con las pausas de León entre sus líneas,
## y lo que vale enseguida.
class Reply:
	var items: Array[Item] = []
	## La respuesta del jugador cuenta: la solicitud termina (enseguida).
	var accept_answer := false
	## Empieza a correr el tiempo de la demostración (enseguida).
	var run_demo := false
	## La respuesta de Matías no cuenta: su mensaje y la corrección reemplazan al intento anterior de la ronda (enseguida).
	var rejected := false

	func say(key: String) -> Reply:
		return then(Command.LINE, key)

	func then(command: Command, value: Variant = null) -> Reply:
		items.append(Item.new(command, value))
		return self

	## Las líneas del guía y del amigo de la ronda, con la de estática fija y las correcciones, en orden.
	func lines() -> Array[String]:
		var keys: Array[String] = []
		for item: Item in items:
			if item.command in [Command.LINE, Command.STATIC_LINE, Command.ROUND_LINE, Command.CORRECTION]:
				keys.append(item.value)
		return keys

	## Las líneas del amigo de la demostración, en orden.
	func demo_lines() -> Array[String]:
		var keys: Array[String] = []
		for item: Item in items:
			if item.command == Command.DEMO_LINE:
				keys.append(item.value)
		return keys

	func has(command: Command) -> bool:
		return items.any(func(item: Item) -> bool: return item.command == command)

	## El valor de la última orden `command`, o null.
	func value_of(command: Command) -> Variant:
		for index in range(items.size() - 1, -1, -1):
			if items[index].command == command:
				return items[index].value
		return null


var step := Step.ASK_SIGHT
## Las rondas, en orden: la primera es la de León que enseña todo (Plan 9.13). Sin rondas (las pruebas viejas), hay una
## sola, que pide la correcta y después la calavera, sin correcciones propias.
var rounds: Array[TutorialRequestData] = []
## La ronda en curso (0 a rounds.size() − 1).
var round_index := 0

## León ya bromeó con un señuelo.
var _decoy_joked := false
## La página de la entidad de la ronda ya se abrió en el cuaderno de su amigo, antes de que la pidiera.
var _page_open := false


func _init(tutorial_rounds: Array[TutorialRequestData] = []) -> void:
	rounds = tutorial_rounds


## Empieza: León saluda y pide que le pregunten qué ve.
func start() -> Reply:
	step = Step.ASK_SIGHT
	return Reply.new().say(HELLO_KEY).say(INTRO_KEY).say(ASK_INTRO_KEY).say(GUESS_KEY) \
			.then(Command.FOCUS, Focus.ASK_SIGHT)


## El jugador preguntó por `category`.
func question_asked(category: ClueCategory.Kind) -> Reply:
	match [step, category]:
		[Step.ASK_SIGHT, ClueCategory.Kind.SIGHT]:
			step = Step.MARK
			return Reply.new().say(COST_KEY).say(MARK_KEY).then(Command.FOCUS, Focus.CLUES)
		[Step.ASK_SOUND, ClueCategory.Kind.SOUND]:
			step = Step.LISTEN
			return Reply.new().say(LISTEN_KEY).then(Command.FOCUS, Focus.AUDIO)
		[Step.ASK_AMBIENT, ClueCategory.Kind.ENVIRONMENT]:
			step = Step.MARK_SECOND
			return Reply.new().then(Command.FOCUS, Focus.CLUES)
		[Step.ROUND_SIGHT, ClueCategory.Kind.SIGHT]:
			step = Step.ROUND_SOUND
			return Reply.new().then(Command.FOCUS, Focus.ASK_SOUND)
		[Step.ROUND_SOUND, ClueCategory.Kind.SOUND]:
			step = Step.ROUND_LISTEN
			return Reply.new().then(Command.FOCUS, Focus.AUDIO)
	return Reply.new()


## El jugador marcó una frase: un señuelo o una característica. `marked` son las características marcadas.
func clue_marked(is_decoy: bool, marked: int) -> Reply:
	var reply := Reply.new()
	if is_decoy:
		if not _decoy_joked:
			_decoy_joked = true
			reply.say(DECOY_KEY)
		return reply
	if step == Step.MARK and marked >= 1:
		step = Step.ASK_SOUND
		reply.say(BLUE_KEY).say(ASK_SOUND_KEY).then(Command.FOCUS, Focus.ASK_SOUND)
	elif step == Step.MARK_SECOND and marked >= 2:
		# Matías piensa: no hay nada que apretar hasta que aparezca el nombre.
		reply.then(Command.FOCUS, Focus.NONE)
	return reply


## Se escuchó el audio que mandó León.
func audio_played() -> Reply:
	if step == Step.ROUND_LISTEN:
		step = Step.BEST
		return Reply.new().then(Command.ROUND_LINE, ROUND_DECIDE_KEY).then(Command.FOCUS, Focus.ANSWERS)
	if step != Step.LISTEN:
		return Reply.new()
	step = Step.ASK_AMBIENT
	return Reply.new().say(HEARD_KEY).say(AMBIENT_KEY).then(Command.FOCUS, Focus.ASK_ENVIRONMENT)


## Apareció el nombre de Gonzalo: el cuaderno se desbloquea y hay que abrir su página.
func identified() -> Reply:
	if step != Step.MARK_SECOND:
		return Reply.new()
	step = Step.OPEN_PAGE
	return Reply.new().then(Command.UNLOCK, Unlock.NOTEBOOK).say(NAME_KEY).then(Command.FOCUS, Focus.ENTITY_NAME)


## Se abrió la página de Gonzalo en el cuaderno del amigo de la ronda. En las rondas 2 y 3, si se abrió antes de que el
## amigo la pidiera, después no la pide.
func page_opened() -> Reply:
	match step:
		Step.OPEN_PAGE:
			step = Step.BEST
			return Reply.new().say(DECIDE_KEY).say(BEST_KEY).then(Command.FOCUS, Focus.ANSWERS)
		Step.ROUND_CALL:
			_page_open = true
		Step.ROUND_PAGE:
			step = Step.ROUND_SIGHT
			return Reply.new().then(Command.ROUND_LINE, ROUND_ASK_KEY).then(Command.FOCUS, Focus.ASK_SIGHT)
	return Reply.new()


## El jugador respondió con `action_id`, de resultado `outcome`. Primero cuenta solo la correcta y, si la ronda lo pide,
## después solo la de mayor riesgo. Cualquier otra no cuenta: el amigo explica por qué no es la fila que Matías creyó (la
## corrección de esa acción en la ronda, o una genérica) y pide intentarlo de nuevo.
func answered(outcome: RuleEvaluator.Outcome, action_id: StringName = &"") -> Reply:
	var data := current_round()
	match step:
		Step.BEST:
			if outcome != RuleEvaluator.Outcome.CORRECT:
				return _retry(data.corrections.get(action_id, RETRY_KEY) if data != null else RETRY_KEY)
			var reply := Reply.new().then(Command.ROUND_LINE, data.done_key if data != null else BEST_OK_KEY)
			if data == null or data.asks_risky:
				step = Step.WORST
				return reply.then(Command.ROUND_LINE, WORST_KEY)
			reply.accept_answer = true
			return _next_round(reply)
		Step.WORST:
			if outcome != RuleEvaluator.Outcome.RISKY:
				return _retry(data.risky_corrections.get(action_id, WORST_RETRY_KEY) if data != null else WORST_RETRY_KEY)
			step = Step.DOWNLOAD
			var reply := Reply.new().then(Command.ROUND_LINE, WORST_OK_KEY).then(Command.ROUND_LINE, DOWNLOAD_KEY)
			reply.then(Command.SEND_VIDEO).then(Command.FOCUS, Focus.DOWNLOAD)
			reply.accept_answer = true
			return reply
	return Reply.new()


## La ronda en curso, o null sin rondas.
func current_round() -> TutorialRequestData:
	return rounds[round_index] if round_index < rounds.size() else null


## Quién pide ayuda en la ronda `index`: el guía (el amigo de la primera) o el ayudante.
func round_role(index: int) -> Role:
	return Role.GUIDE if rounds[index].friend == rounds[0].friend else Role.HELPER


## La marca del intento fallido en curso: la ronda y si se pedía la correcta o la calavera. La respuesta equivocada de
## Matías y la corrección la llevan, y un error nuevo con la misma marca los reemplaza.
func retry_slot() -> StringName:
	return StringName("tutorial_try_%d_%s" % [round_index, "risky" if step == Step.WORST else "best"])


## La respuesta no cuenta: el amigo de la ronda escribe `key` como corrección.
func _retry(key: String) -> Reply:
	var reply := Reply.new().then(Command.CORRECTION, key)
	reply.rejected = true
	return reply


## Terminó la ronda: llega la siguiente (el amigo de esta manda a Matías al chat del otro, si es otro) o, si era la
## última, Gonzalo pide ayuda para la demostración.
func _next_round(reply: Reply) -> Reply:
	round_index += 1
	if round_index >= rounds.size():
		step = Step.DEMO_CALL
		return reply.say(GONZALO_KEY).then(Command.START_DEMO).then(Command.UNLOCK, Unlock.DEMO_FRIEND) \
				.then(Command.FOCUS, Focus.DEMO_ENTRY)
	var data := rounds[round_index]
	if not data.call_key.is_empty():
		reply.then(Command.ROUND_LINE, data.call_key)
	reply.then(Command.START_ROUND)
	var helper := round_role(round_index) == Role.HELPER
	if helper:
		reply.then(Command.UNLOCK, Unlock.HELPER_FRIEND)
	reply.then(Command.FOCUS, Focus.HELPER_ENTRY if helper else Focus.GUIDE_ENTRY)
	step = Step.ROUND_CALL
	_page_open = false
	return reply


## Se descargó el video: León lo celebra y sigue la ronda siguiente o, si no quedan, Gonzalo le escribe.
func video_received() -> Reply:
	if step != Step.DOWNLOAD:
		return Reply.new()
	return _next_round(Reply.new().say(VIDEO_OK_KEY))


## El jugador está mirando el chat de `role`. Al abrir el del amigo de la ronda que llega, él cuenta qué pasó y pide abrir
## la página (o, si ya está abierta, que le pregunten). Al abrir el de Gonzalo, su tiempo empieza a correr; al volver con
## León después, León explica y sigue con la estática.
func chat_opened(role: Role) -> Reply:
	var reply := Reply.new()
	if step == Step.ROUND_CALL and role == round_role(round_index):
		var data := current_round()
		for key: String in data.intro_keys:
			reply.then(Command.ROUND_LINE, key)
		if _page_open:
			step = Step.ROUND_SIGHT
			reply.then(Command.ROUND_LINE, ROUND_ASK_KEY).then(Command.FOCUS, Focus.ASK_SIGHT)
		else:
			step = Step.ROUND_PAGE
			reply.then(Command.ROUND_LINE, data.page_key).then(Command.FOCUS, Focus.ENTITY_NAME)
	elif step == Step.DEMO_CALL and role == Role.DEMO:
		step = Step.DEMO
		reply.run_demo = true
		reply.then(Command.FOCUS, Focus.NONE)
	elif step == Step.DEMO_DONE and role == Role.GUIDE:
		step = Step.SIGNAL
		reply.say(NO_ANSWER_KEY).then(Command.SET_SIGNAL, STATIC_SIGNAL).then(Command.STATIC_LINE, STATIC_KEY)
		reply.say(STATIC_EXPLAIN_KEY).say(SIGNAL_CUT_KEY).then(Command.CUT_SIGNAL)
		reply.then(Command.UNLOCK, Unlock.MIXER).then(Command.FOCUS, Focus.SYNC)
	return reply


## Se le acabó el tiempo a Gonzalo: cuenta qué hizo solo, sale el aviso de daño (sin efecto) y hay que volver con León.
func demo_timed_out() -> Reply:
	if step != Step.DEMO:
		return Reply.new()
	step = Step.DEMO_DONE
	return Reply.new().then(Command.DEMO_LINE, GONZALO_ALONE_KEY).then(Command.DEMO_LINE, GONZALO_HURT_KEY) \
			.then(Command.DEMO_HURT).then(Command.FOCUS, Focus.GUIDE_ENTRY)


## Volvió la señal: se ve el mixer un momento, se abre el chat de León, se despide y termina.
func signal_restored() -> Reply:
	if step != Step.SIGNAL:
		return Reply.new()
	step = Step.DONE
	return Reply.new().then(Command.FOCUS, Focus.NONE).then(Command.PAUSE, SYNC_PAUSE).then(Command.OPEN_GUIDE_CHAT) \
			.say(BACK_KEY).say(READY_KEY).then(Command.PAUSE, END_PAUSE).then(Command.FINISH)
