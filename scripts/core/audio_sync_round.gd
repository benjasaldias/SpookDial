extends RefCounted
## Una ronda de Audio Sync (diseño §10.6): sobre una base que marca el tiempo, el amigo aplaude un ritmo y
## después Matías lo repite, con la barra espaciadora o con clics en el mixer (decisión de Benja).
## Lógica pura: el mixer la avanza, la muestra y la hace sonar.
##
## Todo va en corcheas, la mitad de un golpe de la base. La ronda tiene cuatro partes seguidas:
##   1. la cuenta: 2 golpes de la base (4 corcheas), solo con la base;
##   2. el amigo aplaude `beats` veces en beats × 2 corcheas, la primera siempre al comienzo;
##   3. la cuenta regresiva: otros 2 golpes, partidos en 4 corcheas, una por número («3», «2», «1» y «YA»);
##   4. Matías repite los aplausos en otras tantas corcheas.
## La cuenta era de un compás (8 corcheas) y Matías empezaba apenas terminaba el amigo: a los testers se les venía
## encima su turno (pedido de Benja tras las pruebas con personas, 28 de noviembre).
## Sale bien si cada aplauso tiene un golpe de Matías a menos de `tolerance` segundos y no sobra ningún
## golpe. Termina apenas acierta el último aplauso o apenas falla.

## En qué parte va la ronda.
enum Phase { COUNT_IN, CALL, COUNTDOWN, RESPONSE, DONE }
## Qué pasó con un golpe de Matías: no contaba (antes de su parte o al terminar), acertó o sobró.
enum Tap { IGNORED, HIT, MISS }

## Corcheas de la cuenta, antes del amigo: 2 golpes de la base.
const COUNT_IN_STEPS := 4
## Corcheas de la cuenta regresiva, entre el amigo y Matías: 2 golpes de la base, una corchea por número.
const COUNTDOWN_STEPS := 4
## Corcheas por compás: la base suena más fuerte al empezar cada compás del amigo y de Matías.
const STEPS_PER_BAR := 8
## El marcador de la fila entra tantas corcheas antes de la parte del amigo y de la de Matías, para que se vea venir.
const MARKER_LEAD := 1.0

## Aplausos del amigo: 4 u 8, según la noche (docs/02 §6).
var beats := 4
## Segundos de una corchea.
var step_seconds := 0.3
var tolerance := 0.15
## Corcheas de la parte del amigo, que son también las de la parte de Matías.
var steps := 8
## En qué corcheas aplaude el amigo, contadas desde el comienzo de su parte, de menor a mayor.
var pattern: Array[int] = []
## Segundos desde que empezó la ronda.
var elapsed := 0.0
var succeeded := false
var failed := false

## Los aplausos del patrón que Matías ya acertó.
var _hits: Array[int] = []
## La próxima corchea a la que llega la ronda, contada desde el comienzo de la cuenta.
var _next_step := 0
## La próxima corchea cuyo sonido falta lanzar (sounds_due).
var _next_sound := 0


func _init(beat_count: int, bpm: float, tap_tolerance: float, rng: RandomNumberGenerator) -> void:
	beats = beat_count
	step_seconds = 30.0 / bpm
	tolerance = tap_tolerance
	steps = beat_count * 2
	# El primer aplauso marca el comienzo; los demás caen en corcheas al azar, sin repetirse.
	var others: Array[int] = []
	for step in range(1, steps):
		others.append(step)
	for index in range(others.size() - 1, 0, -1):
		var other := rng.randi_range(0, index)
		var swap := others[index]
		others[index] = others[other]
		others[other] = swap
	pattern.append(0)
	pattern.append_array(others.slice(0, beats - 1))
	pattern.sort()


func phase() -> Phase:
	if succeeded or failed:
		return Phase.DONE
	if elapsed < call_start():
		return Phase.COUNT_IN
	if elapsed < countdown_start():
		return Phase.CALL
	if elapsed < response_start() - tolerance:
		return Phase.COUNTDOWN
	return Phase.RESPONSE


## Corcheas de toda la ronda: la cuenta, el amigo, la cuenta regresiva y Matías.
func total_steps() -> int:
	return COUNT_IN_STEPS + steps + COUNTDOWN_STEPS + steps


## La primera corchea de la parte del amigo, contada desde la cuenta.
func call_first_step() -> int:
	return COUNT_IN_STEPS


## La primera corchea de la cuenta regresiva, contada desde la cuenta.
func countdown_first_step() -> int:
	return COUNT_IN_STEPS + steps


## La primera corchea de la parte de Matías, contada desde la cuenta.
func response_first_step() -> int:
	return COUNT_IN_STEPS + steps + COUNTDOWN_STEPS


## Segundos desde el comienzo de la ronda hasta la parte del amigo.
func call_start() -> float:
	return call_first_step() * step_seconds


## Segundos desde el comienzo de la ronda hasta la cuenta regresiva.
func countdown_start() -> float:
	return countdown_first_step() * step_seconds


## Segundos desde el comienzo de la ronda hasta la parte de Matías.
func response_start() -> float:
	return response_first_step() * step_seconds


## La base suena en cada golpe, una corchea sí y otra no.
func is_beat(step: int) -> bool:
	return step % 2 == 0


## Y suena más fuerte al empezar cada compás del amigo y de Matías: marca dónde empieza cada ritmo.
func is_accent(step: int) -> bool:
	var from_call := step - call_first_step()
	if from_call >= 0 and from_call < steps:
		return from_call % STEPS_PER_BAR == 0
	var from_response := step - response_first_step()
	return from_response >= 0 and from_response < steps and from_response % STEPS_PER_BAR == 0


## En la corchea `step`, contada desde la cuenta, aplaude el amigo.
func is_clap(step: int) -> bool:
	var from_call := step - call_first_step()
	return from_call >= 0 and from_call < steps and pattern.has(from_call)


## Qué número de la cuenta regresiva empieza en la corchea `step`, contada desde la cuenta: 0 es el «3» y
## COUNTDOWN_STEPS - 1 es el «YA». -1 si no es de la cuenta regresiva.
func countdown_step(step: int) -> int:
	var from_countdown := step - countdown_first_step()
	return from_countdown if from_countdown >= 0 and from_countdown < COUNTDOWN_STEPS else -1


## El número de la cuenta regresiva que se ve ahora (0 es el «3» y COUNTDOWN_STEPS - 1 es el «YA»), o -1. El «YA» sigue a
## la vista durante la primera corchea de Matías, mientras se apaga; al terminar la ronda no se ve nada.
func countdown_index() -> int:
	if phase() == Phase.DONE:
		return -1
	var beats_in := (elapsed - countdown_start()) / step_seconds
	if beats_in < 0.0 or beats_in >= COUNTDOWN_STEPS + 1:
		return -1
	return mini(floori(beats_in), COUNTDOWN_STEPS - 1)


## Cuántas corcheas lleva a la vista el número de la cuenta regresiva: de 0 a 1, y el «YA», hasta 2. 0 si no hay.
func countdown_beats() -> float:
	var index := countdown_index()
	if index < 0:
		return 0.0
	return (elapsed - countdown_start()) / step_seconds - index


## Dónde va el marcador de la fila, en corcheas desde el comienzo de la parte del amigo o de la de Matías: llega al borde
## izquierdo de la luz `k` justo en la corchea `k`, que es cuando aplaude el amigo o cuando tiene que golpear Matías. Así
## Matías puede seguirlo en vez de recordar el ritmo (feedback de los testers, 29 de noviembre). Entra MARKER_LEAD
## corcheas antes de cada parte, desde la izquierda; INF si no se ve (en la cuenta, entre las partes y al terminar).
func marker() -> float:
	if phase() == Phase.DONE:
		return INF
	for start: float in [response_start(), call_start()]:
		var from_start := (elapsed - start) / step_seconds
		if from_start >= -MARKER_LEAD:
			return from_start if from_start < steps else INF
	return INF


## Las corcheas cuyo sonido hay que lanzar ya, `lead` segundos antes de su hora, para que se oigan a tiempo pese a la
## latencia de la salida de audio (el mixer le pasa la del sistema). Cada corchea sale una vez.
func sounds_due(lead: float) -> Array[int]:
	var due: Array[int] = []
	if phase() == Phase.DONE:
		return due
	while _next_sound < total_steps() and _next_sound * step_seconds - lead <= elapsed:
		due.append(_next_sound)
		_next_sound += 1
	return due


## Avanza `delta` segundos y devuelve las corcheas (contadas desde la cuenta) a las que llegó en este paso,
## para que se vean (los sonidos salen antes, con sounds_due). Si a Matías se le pasó un aplauso, la ronda sale mal.
func advance(delta: float) -> Array[int]:
	var reached: Array[int] = []
	if phase() == Phase.DONE:
		return reached
	elapsed += delta
	while _next_step < total_steps() and _next_step * step_seconds <= elapsed:
		reached.append(_next_step)
		_next_step += 1
	for call_step: int in pattern:
		if not _hits.has(call_step) and elapsed > _tap_time(call_step) + tolerance:
			failed = true
	return reached


## Matías golpea ahora. Antes de su parte no cuenta. En su parte, acierta si hay un aplauso sin acertar a
## menos de `tolerance` segundos; si no, el golpe sobra y la ronda sale mal.
func tap() -> Tap:
	if phase() != Phase.RESPONSE:
		return Tap.IGNORED
	for call_step: int in pattern:
		if not _hits.has(call_step) and absf(elapsed - _tap_time(call_step)) <= tolerance:
			_hits.append(call_step)
			succeeded = _hits.size() == pattern.size()
			return Tap.HIT
	failed = true
	return Tap.MISS


## Los aplausos que Matías ya acertó, contados desde el comienzo de su parte.
func hits() -> Array[int]:
	return _hits


## Cuándo tiene que golpear Matías para repetir el aplauso de la corchea `call_step`.
func _tap_time(call_step: int) -> float:
	return response_start() + call_step * step_seconds
