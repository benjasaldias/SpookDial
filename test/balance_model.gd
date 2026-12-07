extends RefCounted
## El modelo de "jugar bien" para la prueba de equilibrio (Plan 9.1, docs/24): Benja pidió que toda noche se pueda
## ganar. No es contenido del juego.
## Quien juega bien ya conoce a las entidades: a cada solicitud le dedica 12 s de atención (14 s en Difícil, donde no
## marca ni espera a Matías, pero lee y busca la página en el índice; Plan 9.4) y le hace 2 preguntas, que le quitan
## 10 s al temporizador; un accidente le toma 4 s, espantar a la Mano 4 s (antes de que agarre) y descargar un
## video 10 s. Atiende de a una tarea, la que vence primero. Cuando llega la criatura, cierra la cortina a los 3 s y la
## revisa 2 veces, 1 s cada vez. Nunca se equivoca ni pierde un video, y quiere terminar con Sanity sobre 10.
## Los valores al azar se toman en su peor caso: la criatura se queda lo más posible.
## En Extremo (Plan 9.6, docs/30) solo llega quien terminó Difícil: un experto que resuelve cada consulta en 11 s.
## El modelo no cuenta como tareas las sincronizaciones ni el scroll del celular: la holgura (free_time_ratio) revisa que
## quepan en el tiempo libre de la noche.
## Desde el Plan 9.7 (docs/31), juega la historia de la noche con el StoryRunner real: leer las líneas no es una tarea
## (es opcional), pero cada decisión sí, como un accidente, y ocupa a su amigo. Quien juega bien elige la buena opción que
## más Trust cuesta, y su castigo vale: Trust y los segundos menos de la próxima consulta de cada castigado. Mientras la
## historia cuenta algo, la próxima ola espera, como en el juego.
## Desde el Plan 9.9 (docs/33), la noche no termina a una hora: el modelo la corre hasta que se completa (la ola final
## llegó entera, no queda nada abierto salvo la Mano, los videos llegaron y la historia terminó) y end_pause s más, como
## el juego. Sanity, la batería y la holgura se miden con lo que dura.
## Desde S21m (la noche 2, docs/38), un amigo inconsciente por la historia no recibe consultas, y cuando la historia deja a
## un amigo sin señal, lo que falta de la ola se atrasa hurt_respite segundos y quien juega bien lo sincroniza enseguida
## (una tarea de sync_seconds) mientras Trust baja por él. Al empezar una ola, la historia va antes que las consultas, como
## en el juego.

const PacingDirector := preload("res://scripts/core/pacing_director.gd")
const RequestGenerator := preload("res://scripts/core/request_generator.gd")
const StoryRunner := preload("res://scripts/core/story_runner.gd")
const AudioSyncRound := preload("res://scripts/core/audio_sync_round.gd")

const REQUEST_ATTENTION := 12.0
## En Difícil se identifica leyendo (decisión de Benja, D3). Antes del Plan 9.14 (docs/43), con 15 s la noche 5 de Difícil ya no
## se podía ganar; desde entonces, lo que aguanta cada noche lo mide tolerance().
const READING_ATTENTION := 14.0
## En Extremo juega un experto (docs/30). Antes del Plan 9.14, con 12 s las noches 4 y 5 de Extremo ya no se podían ganar.
const EXPERT_ATTENTION := 11.0
## Se sincroniza a un amigo cuando su señal baja de 30 (mucha estática), y se recupera hasta 100.
const SYNC_RECOVERY := 70.0
## Lo que toma abrir el mixer y empezar la ronda, además de la ronda.
const SYNC_OVERHEAD := 2.0
## Corcheas de una ronda de Audio Sync: la cuenta (4), los 4 aplausos del amigo (8), la cuenta regresiva (4) y la
## respuesta (8). Son 24, como antes del 28 de noviembre (la cuenta era de 8 y no había cuenta regresiva).
const SYNC_ROUND_STEPS := AudioSyncRound.COUNT_IN_STEPS + AudioSyncRound.COUNTDOWN_STEPS + 16
const QUESTIONS := 2
const INCIDENT_ATTENTION := 4.0
## El mensaje único de Matías: leerlo y presionar su botón.
const SINGLE_ATTENTION := 1.0
const HAND_ATTENTION := 4.0
const VIDEO_ATTENTION := 10.0
const CREATURE_REACTION := 3.0
const CREATURE_CHECKS := 2
const CHECK_SECONDS := 1.0
const SANITY_MARGIN := 10.0
const FRIENDS := 3
## Cada cuánto avanza la simulación.
const STEP := 0.1
## Lo que cuenta como sobrevivir una noche al medir cuánto aguanta (survives, Plan 9.14): Trust en 30 o más. "Jugar bien"
## pide 75 (test_balance.gd), pero con menos de 75 la noche igual se gana.
const SURVIVE_TRUST := 30.0
## Entre cuántos segundos por consulta se busca lo que aguanta una noche (tolerance).
const TOLERANCE_FROM := 8.0
const TOLERANCE_TO := 30.0
## Un tope de seguridad, en segundos: ninguna noche jugada bien dura tanto. Si una llega aquí, no se completó.
const MAX_NIGHT_SECONDS := 1200.0


## Los segundos por consulta de quien juega bien en `difficulty`: guiado (Normal), leyendo (Difícil) o un experto que
## lee (Extremo).
static func attention_for(difficulty: DifficultyData) -> float:
	if difficulty.highlights:
		return REQUEST_ATTENTION
	return EXPERT_ATTENTION if difficulty.id == &"extreme" else READING_ATTENTION


## Lo que dura sincronizar a un amigo: sus rondas de Audio Sync (4 aplausos cada una, cada ronda más rápida) más lo que
## toma abrir el mixer.
static func sync_seconds(night: NightData, balance: BalanceData) -> float:
	var total := SYNC_OVERHEAD
	for index in maxi(night.audio_sync_beats / 4, 1):
		var bpm := night.audio_sync_bpm * pow(balance.audio_sync_round_speedup, index)
		total += SYNC_ROUND_STEPS * 30.0 / bpm
	return total


## Lo que dura la noche de quien juega bien: la más larga de `seeds` semillas (Plan 9.9: ya no tiene hora de término).
static func night_length(night: NightData, balance: BalanceData, attention: float, seeds := 5) -> float:
	var longest := 0.0
	for seed_value in seeds:
		longest = maxf(longest, float(simulate(night, balance, seed_value + 1, attention)["end"]))
	return longest


## Los segundos que quien juega bien necesita fuera de las tareas en una noche de `length` s: sincronizar a los amigos
## (lo que pierden de señal con el tiempo, a su ritmo promedio, y con las interferencias) y scrollear para reponer Sanity.
static func free_time_needed(night: NightData, balance: BalanceData, length: float) -> float:
	var loss := night.total_interferences() * balance.interference_damage
	if night.signal_decays:
		var decay := (night.signal_decay_interval.x + night.signal_decay_interval.y) / 2.0
		loss += FRIENDS * length / decay
	var scroll := scroll_battery(night, balance, length) / 100.0 * balance.phone_battery_seconds
	return loss / SYNC_RECOVERY * sync_seconds(night, balance) + scroll


## La holgura de la noche con `attention` segundos por consulta: el menor tiempo libre (sin tareas abiertas, desde la
## primera ola hasta que la noche termina) entre `seeds` semillas, dividido por lo que se necesita fuera de las tareas en
## la noche más larga. Con 1 o más, cabe.
static func free_time_ratio(night: NightData, balance: BalanceData, attention: float, seeds: int) -> float:
	var free := INF
	var length := 0.0
	for seed_value in seeds:
		var result := simulate(night, balance, seed_value + 1, attention)
		length = maxf(length, result["end"])
		var first: float = result["waves"][0][0] if not result["waves"].is_empty() else 0.0
		var idle := 0.0
		for second in result["load"].size():
			if second >= first and result["load"][second] == 0:
				idle += 1.0
		free = minf(free, idle)
	var needed := free_time_needed(night, balance, length)
	return INF if needed <= 0.0 else free / needed


## La batería que gasta quien juega bien en una noche de `length` s, en %: la que hace falta para reponer Sanity, más un
## flash por cada visita de la Mano. Tiene que ser 100 o menos.
static func battery_needed(night: NightData, balance: BalanceData, length: float) -> float:
	return scroll_battery(night, balance, length) + night.total_hands() * balance.flash_cost


## La batería que hace falta para reponer Sanity en una noche de `length` s, en %.
static func scroll_battery(night: NightData, balance: BalanceData, length: float) -> float:
	var to_recover := maxf(sanity_loss(night, balance, length) - (100.0 - SANITY_MARGIN), 0.0)
	return to_recover / balance.scroll_sanity_per_second / balance.phone_battery_seconds * 100.0


## Cuánta Sanity pierde quien juega bien en una noche de `length` s: con el tiempo, con los screamers y con la criatura
## (con la cortina abierta hasta cerrarla, cerrada mientras se queda y abierta en cada revisión).
static func sanity_loss(night: NightData, balance: BalanceData, length: float) -> float:
	var loss := length / night.sanity_drain_interval
	loss += (night.total_scares() - night.total_creatures()) * balance.scare_sanity
	loss += night.total_creatures() * balance.jumpscare_sanity
	var open := (CREATURE_REACTION + CREATURE_CHECKS * CHECK_SECONDS) * balance.creature_sanity
	loss += night.total_creatures() * (open + balance.creature_stay.y * balance.closed_curtains_sanity)
	return loss


## Si quien dedica `attention` s a cada consulta sobrevive la noche en `seeds` semillas (Plan 9.14, docs/43): ninguna
## tarea vence, Trust queda en SURVIVE_TRUST o más y la holgura alcanza. No es "jugar bien": mide cuánto le perdona una
## noche a un jugador más lento. `balance` es el de la dificultad (DifficultyData.balance_for), con sus castigos.
static func survives(night: NightData, balance: BalanceData, attention: float, seeds: int,
		friends: Array[FriendData] = []) -> bool:
	for seed_value in seeds:
		var result := simulate(night, balance, seed_value + 1, attention, friends)
		if result["missed"] > 0 or result["trust"] < SURVIVE_TRUST:
			return false
	return free_time_ratio(night, balance, attention, seeds) >= 1.0


## Cuántos segundos por consulta aguanta la noche (Plan 9.14): el mayor, de a 1 s desde TOLERANCE_FROM hasta TOLERANCE_TO,
## con el que todavía sobrevive (survives). 0 si ni con TOLERANCE_FROM.
static func tolerance(night: NightData, balance: BalanceData, seeds: int, friends: Array[FriendData] = []) -> float:
	var best := 0.0
	var attention := TOLERANCE_FROM
	while attention <= TOLERANCE_TO and survives(night, balance, attention, seeds, friends):
		best = attention
		attention += 1.0
	return best


## La espera promedio por pedido de ayuda (consultas, accidentes y decisiones) de una noche simulada, como la de la nota
## (Plan 9.9).
static func average_wait(result: Dictionary) -> float:
	var total := 0.0
	var count := 0
	for task: Dictionary in result["tasks"]:
		if task["kind"] in ["request", "incident", "decision"]:
			total += task["end"] - task["arrival"]
			count += 1
	return total / count if count > 0 else 0.0


## La hora del reloj a los `seconds` de la noche, como en el celular: "04:52".
static func clock(seconds: float, balance: BalanceData) -> String:
	var minutes := int(seconds / balance.night_seconds * 360.0)
	return "%02d:%02d" % [floori(minutes / 60.0), minutes % 60]


## Corre la noche con el director real y quien juega bien, que dedica `attention` segundos a cada consulta
## (attention_for), hasta que se completa. Devuelve "missed" (las tareas que vencieron sin atender),
## "trust" (Trust al final: baja por las solicitudes que esperan más de la cuenta y por las decisiones de la historia),
## "requests" (cuántas llegaron), "tasks" (cada una con su tipo, su llegada, su fin y su plazo), "waves" y "calms" (las
## horas en que empezó cada una), "interferences", "videos", "scares" ([hora, es la criatura]), "load" (cuántas tareas
## había abiertas, cada segundo), "story" (los índices de los momentos de la historia enteros, saltados y cortados:
## "finished", "skipped" y "cut"), "story_hold" (lo más que esperó una ola a la historia, en segundos) y "end" (a qué hora
## terminó la noche: end_pause s después de completarse).
## `friends`: los amigos del catálogo, para la historia (sin ellos, los de data/catalog.tres).
## En qué idioma se leen las líneas de la historia, que duran según su largo (desde F6, la prueba también corre en
## inglés).
static var text_locale := "es"


static func simulate(night: NightData, balance: BalanceData, seed_value: int,
		attention := REQUEST_ATTENTION, friends: Array[FriendData] = []) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var previous_locale := TranslationServer.get_locale()
	var story_needs := {}
	if night.story != null:
		# Las líneas duran lo que se tarda en leer su texto: en español, salvo que se pida otro idioma (text_locale).
		TranslationServer.set_locale(text_locale)
		story_needs = StoryRunner.story_needs(night.story, Callable(TranslationServer, "translate"), balance.incident_seconds)
	var director := PacingDirector.new(night, balance, rng, story_needs)
	var result := {"missed": 0, "trust": 100.0, "requests": 0, "tasks": [], "waves": [], "calms": [],
			"interferences": [], "videos": [], "scares": [], "load": [],
			"story": {"finished": [], "skipped": [], "cut": []}, "story_hold": 0.0, "end": 0.0}
	var story: StoryRunner = null
	if night.story != null:
		if friends.is_empty():
			friends = (load("res://data/catalog.tres") as ContentCatalog).friends
		story = StoryRunner.new(night.story, friends, Callable(TranslationServer, "translate"), balance.incident_seconds)
	## Los segundos que la historia le quitó a la próxima consulta de cada amigo.
	var penalty: Array[float] = [0.0, 0.0, 0.0]
	## Los amigos que la historia dejó sin señal y todavía no se sincronizan.
	var offline: Array[bool] = [false, false, false]
	var sync := sync_seconds(night, balance)
	var open: Array[Dictionary] = []
	var busy: Array[bool] = []
	busy.resize(FRIENDS)
	busy.fill(false)
	var pending_videos: Array[float] = []
	var time := 0.0
	var next_sample := 0.0
	## Desde qué hora está completa la noche, o -1.
	var complete_at := -1.0
	## Segundos sin nada que jugar: lo de después de una ola espera call_delay, como en el juego (F3). La noche empieza
	## con la espera cumplida, como RequestManager.
	var idle := balance.call_delay
	while time < MAX_NIGHT_SECONDS:
		var active := open.filter(func(task: Dictionary) -> bool: return task["kind"] == "request").size()
		# La ola termina cuando no queda nada de ella abierto: accidentes, decisiones y videos (F3; la Mano no cuenta).
		var other := open.filter(func(task: Dictionary) -> bool: return task["kind"] in ["incident", "decision", "single", "video"]).size()
		if story != null:
			director.story_hold = story.holds()
			var waiting := director.phase in [PacingDirector.Phase.SILENCE, PacingDirector.Phase.CALM] \
					and director.wave_index < director.waves.size() and time >= director.next_at
			if director.story_hold and waiting:
				result["story_hold"] = maxf(result["story_hold"], time - director.next_at)
		var beat := director.advance(time, active, other)
		if beat.wave_started >= 0:
			result["waves"].append([time, beat.finale_started])
			# Al empezar una ola, la historia va antes que las consultas (S21m).
			if story != null:
				_advance_story(story, open, busy, offline, time, director, idle >= balance.call_delay, balance, sync, 0.0)
		if beat.calm_started:
			result["calms"].append(time)
		result["interferences"].append_array(beat.interferences)
		pending_videos.append_array(beat.videos)
		for video_time: float in pending_videos.duplicate():
			if video_time <= time:
				pending_videos.erase(video_time)
				result["videos"].append(video_time)
				open.append(_task("video", time, time + balance.video_accept_seconds + VIDEO_ATTENTION, VIDEO_ATTENTION, -1))
		# Un amigo sin señal baja Trust, como en el juego (NightState).
		result["trust"] = maxf(result["trust"] - STEP * offline.count(true) / balance.offline_trust_interval, 0.0)
		var trust: float = result["trust"]
		while director.request_due(time) and _free_friend(busy, story) >= 0 and active < night.max_simultaneous:
			director.request_started(time)
			var friend := _free_friend(busy, story)
			busy[friend] = true
			active += 1
			result["requests"] += 1
			var deadline := time + RequestGenerator.decision_time(night, trust) - QUESTIONS * balance.question_cost
			deadline -= penalty[friend]
			penalty[friend] = 0.0
			open.append(_task("request", time, deadline, attention, friend))
		if director.incident_due(time) and _free_friend(busy, story) >= 0:
			director.incident_started()
			var friend := _free_friend(busy, story)
			busy[friend] = true
			open.append(_task("incident", time, time + balance.incident_seconds, INCIDENT_ATTENTION, friend))
		if director.hand_due(time):
			director.hand_started()
			open.append(_task("hand", time, time + balance.hand_approach_seconds, HAND_ATTENTION, -1))
		while director.scare_due(time):
			result["scares"].append([time, director.next_is_jumpscare()])
			director.scare_started(time)
		if story != null:
			_advance_story(story, open, busy, offline, time, director, idle >= balance.call_delay, balance, sync)
		var closed_before: int = result["tasks"].size()
		_work(open, busy, result, balance, time)
		if story != null:
			_resolve_decisions(story, result, closed_before, friends, penalty)
			for task: Dictionary in result["tasks"].slice(closed_before):
				if task["kind"] == "sync":
					offline[task["sync_friend"]] = false
		var playing := open.any(func(task: Dictionary) -> bool: return task["kind"] != "hand")
		idle = 0.0 if playing else idle + STEP
		if time >= next_sample:
			result["load"].append(open.size())
			next_sample += 1.0
		if _complete(director, open, pending_videos, story):
			if complete_at < 0.0:
				complete_at = time
			if time >= complete_at + balance.end_pause:
				break
		else:
			complete_at = -1.0
		time += STEP
	result["end"] = time
	if story != null:
		TranslationServer.set_locale(previous_locale)
		result["story"] = {"finished": story.finished_beats, "skipped": story.skipped_beats, "cut": story.cut_beats}
	return result


## La noche está completa, como en RequestManager.night_complete(): la ola final llegó entera, no queda nada abierto
## (salvo la Mano, que no la detiene), ningún video espera llegar y la historia terminó.
static func _complete(director: PacingDirector, open: Array[Dictionary], pending_videos: Array[float],
		story: StoryRunner) -> bool:
	if director.phase != PacingDirector.Phase.DONE or not pending_videos.is_empty():
		return false
	if open.any(func(task: Dictionary) -> bool: return task["kind"] != "hand"):
		return false
	return story == null or story.is_done()


## El primer amigo libre y despierto, o -1.
static func _free_friend(busy: Array[bool], story: StoryRunner) -> int:
	for friend in busy.size():
		if not busy[friend] and (story == null or not story.is_unconscious(friend)):
			return friend
	return -1


## La historia avanza `delta` segundos: con consultas, accidentes o decisiones abiertas está ocupada; se puede leer sin eso,
## sin videos por descargar y `rested` (pasaron call_delay segundos desde lo último que se jugó). Una decisión llega como
## un accidente (15 s, 4 s de atención) y ocupa a su amigo, que tiene que estar libre, despierto y con señal. Cuando la
## historia deja a un amigo sin señal, quien juega bien lo sincroniza enseguida: una tarea de `sync` segundos (S21m).
static func _advance_story(story: StoryRunner, open: Array[Dictionary], busy: Array[bool], offline: Array[bool],
		time: float, director: PacingDirector, rested: bool, balance: BalanceData, sync: float, delta := STEP) -> void:
	var playing := open.filter(func(task: Dictionary) -> bool: return task["kind"] != "hand")
	var engaged := playing.any(func(task: Dictionary) -> bool: return task["kind"] != "video")
	var is_free := func(friend: int) -> bool:
		return not busy[friend] and not offline[friend] and not story.is_unconscious(friend)
	var is_online := func(friend: int) -> bool: return not offline[friend]
	var is_playing := func(friend: int) -> bool: return busy[friend]
	for item: StoryRunner.Item in story.advance(delta, time, director, engaged, playing.is_empty() and rested, is_free,
			is_online, is_playing):
		if item.command == StoryRunner.Command.SIGNAL_CUT and not offline[item.friend]:
			offline[item.friend] = true
			var task := _task("sync", time, time + balance.incident_seconds + sync, sync, -1)
			task["sync_friend"] = item.friend
			open.append(task)
			# Lo que falta de la ola se atrasa, como con un amigo herido (decisión de Benja en S21m).
			director.friend_hurt()
		if item.command != StoryRunner.Command.DECISION:
			continue
		busy[item.friend] = true
		# El mensaje único de Matías: 1 s de atención y no cuenta como pedido de ayuda.
		var kind := "single" if item.decision.single else "decision"
		var attention := SINGLE_ATTENTION if item.decision.single else INCIDENT_ATTENTION
		var task := _task(kind, time, time + item.decision.time(BalanceData.new().incident_seconds), attention, item.friend)
		task["decision"] = item.decision
		open.append(task)


## Las decisiones que terminaron en este paso: quien juega bien eligió la buena opción que más Trust cuesta; si venció,
## la de sin respuesta. Su castigo vale (Trust nunca baja de 1 por la historia), y la historia sigue.
static func _resolve_decisions(story: StoryRunner, result: Dictionary, closed_before: int, friends: Array[FriendData],
		penalty: Array[float]) -> void:
	for task: Dictionary in result["tasks"].slice(closed_before):
		if task["kind"] not in ["decision", "single"]:
			continue
		var decision: StoryDecisionData = task["decision"]
		var option := decision.no_answer if task["work"] > 0.0 else worst_good_option(decision)
		var trust: float = result["trust"]
		result["trust"] = clampf(trust + option.trust_change, minf(trust, 1.0), 100.0)
		for friend: FriendData in option.penalized:
			var index := friends.find(friend)
			if index >= 0:
				penalty[index] += option.penalty_seconds
		story.decided(option)


## La buena opción de una decisión que más Trust cuesta (la peor de las buenas): quien juega bien no se equivoca, pero se
## prueba lo más caro que puede elegir.
static func worst_good_option(decision: StoryDecisionData) -> StoryOptionData:
	var worst: StoryOptionData = null
	for option: StoryOptionData in decision.options:
		if option.good and (worst == null or option.trust_change < worst.trust_change):
			worst = option
	return worst


static func _task(kind: String, arrival: float, deadline: float, work: float, friend: int) -> Dictionary:
	return {"kind": kind, "arrival": arrival, "deadline": deadline, "work": work, "friend": friend, "end": -1.0}


## Atiende la tarea que vence primero. Las que vencen sin atender cuentan como perdidas.
static func _work(open: Array[Dictionary], busy: Array[bool], result: Dictionary, balance: BalanceData,
		time: float) -> void:
	if open.is_empty():
		return
	open.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["deadline"] < b["deadline"])
	var task: Dictionary = open[0]
	task["work"] -= STEP
	if task["work"] <= 0.0:
		_close(task, open, busy, result, balance, time + STEP)
	for late: Dictionary in open.duplicate():
		if time > late["deadline"]:
			result["missed"] += 1
			_close(late, open, busy, result, balance, time)


static func _close(task: Dictionary, open: Array[Dictionary], busy: Array[bool], result: Dictionary,
		balance: BalanceData, time: float) -> void:
	task["end"] = time
	open.erase(task)
	if task["friend"] >= 0:
		busy[task["friend"]] = false
	result["tasks"].append(task)
	if task["kind"] != "request":
		return
	# Lo que esperó, con lo que le quitaron las preguntas: más allá del plazo de gracia, Trust baja.
	var waited: float = time - task["arrival"] + QUESTIONS * balance.question_cost
	var slow := maxf(waited - balance.slow_answer_grace, 0.0) * balance.slow_answer_trust
	result["trust"] = maxf(result["trust"] - slow, 0.0)
