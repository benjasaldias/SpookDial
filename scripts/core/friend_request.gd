extends RefCounted
## Una solicitud de un amigo (docs/02 §2): la entidad, la situación y lo que el jugador va descubriendo.
## El mensaje inicial saluda, dice qué le pasa al amigo y, a veces, dónde está y una pista; lo demás se pregunta
## (docs/02 §3; decisión de Benja, 11 de noviembre).
## Lógica pura: RequestManager la avanza en el tiempo y el chat la muestra.

const Consequence := preload("res://scripts/core/consequence.gd")
const RuleEvaluator := preload("res://scripts/core/rule_evaluator.gd")

enum Identification { PENDING, THINKING, REVEALED }
## Estado de una frase clickeable en esta solicitud.
enum ClueState { UNMARKED, MARKED, DECOY }

## Segundos del temporizador que cuesta una pregunta por defecto (docs/02 §3.2); el del juego es el de
## BalanceData.question_cost, que el generador copia a `question_cost`.
const QUESTION_COST := 5.0
## Segundos que cuesta volver a preguntar lo que la estática tapó, por defecto (decisión de Benja, 3 de diciembre); el del
## juego es BalanceData.reask_cost, que el generador copia a `reask_cost`.
const REASK_COST := 2.0
## Segundos que Matías piensa antes de que aparezca el nombre de la entidad, por defecto (docs/02 §3.1); el del juego
## es BalanceData.thinking_seconds, que el generador copia a `thinking_seconds`.
const THINKING_SECONDS := 2.0

var friend_index := 0
var entity: EntityData
var place_key := ""
## El mensaje inicial dice dónde está (decisión de Benja, 11 de noviembre). Los señuelos son del lugar igual.
var says_place := true
## id de observación → valor en esta solicitud.
var situation: Dictionary = {}
## Las 2 características que la distinguen. Para identificar la entidad hay que marcar las dos.
var traits: Array[TraitData] = []
## Con qué forma dice el amigo cada característica: id → clave de messages.csv (decisión de Benja, 11 de noviembre).
var trait_forms: Dictionary = {}
var decoys: Array[DecoyData] = []
## Las características y los señuelos, en el orden en que el amigo los cuenta. Salen al preguntar su
## categoría; cada pregunta repite los de esa categoría.
var clues: Array[TraitData] = []
## La pista opcional del mensaje inicial: una de las 2 características, o null si esta vez no trae.
var hint: TraitData
## Con qué saludo pide ayuda (clave de messages.csv); vacío si el catálogo no tiene saludos.
var greeting_key := ""
## Lo que le pasa ("Me perdí."; clave de messages.csv); vacío si el catálogo no tiene frases.
var predicament_key := ""
## Segundos que cuesta una pregunta.
var question_cost := QUESTION_COST
## Segundos que cuesta volver a preguntar una categoría cuya respuesta tapó la estática.
var reask_cost := REASK_COST
## Segundos que Matías piensa antes de que aparezca el nombre.
var thinking_seconds := THINKING_SECONDS
## Segundos que quedan para responder.
var time_left := 0.0
## En el tutorial, el temporizador espera: solo las preguntas le quitan tiempo (decisión de Benja).
var timer_paused := false
## Cuántas preguntas hizo Matías (el tutorial dice qué hacer según esto).
var questions_asked := 0
## Segundos que lleva abierta, con lo que costaron las preguntas. Con el temporizador en espera (el tutorial)
## no corre.
var open_seconds := 0.0
var identification := Identification.PENDING
var thinking_left := 0.0
var finished := false
## Al terminar: la acción elegida, si la eligió el jugador (false: el amigo decidió solo) y el resultado.
var chosen_action: ActionData
var answered_by_player := false
## El amigo decidió solo y sin señal: eligió mal (decisión de Benja).
var decided_offline := false
var outcome := RuleEvaluator.Outcome.WRONG
## Lo que le pasó al amigo (Plan 5). Es null hasta que RequestManager la resuelve, al terminar.
var consequence: Consequence

var _clue_states := {}  # id de una frase clickeable → ClueState
## Las categorías que ya se preguntaron → si la estática tapó algo de su respuesta (decisión de Benja, 11 de noviembre).
var _answers := {}


## La clave del texto con que el amigo cuenta `clue`: la forma elegida para una característica o, para un señuelo, su
## texto de siempre.
func text_key_for(clue: TraitData) -> String:
	return trait_forms.get(clue.id, clue.text_key)


func clue_state(clue_id: StringName) -> ClueState:
	return _clue_states.get(clue_id, ClueState.UNMARKED)


func marked_count() -> int:
	var count := 0
	for trait_data: TraitData in traits:
		if clue_state(trait_data.id) == ClueState.MARKED:
			count += 1
	return count


## Clic en una frase: una característica queda marcada y un señuelo, en rojo, sin costo (decisión de Benja, 11 de
## noviembre, tras el primer testeo). Al marcar las 2 características, Matías empieza a pensar. Devuelve el estado de la
## frase.
func click_clue(clue_id: StringName) -> ClueState:
	if finished:
		return clue_state(clue_id)
	if _has_clue(traits, clue_id):
		_clue_states[clue_id] = ClueState.MARKED
		if identification == Identification.PENDING and marked_count() == traits.size():
			identification = Identification.THINKING
			thinking_left = thinking_seconds
	elif _has_clue(decoys, clue_id):
		_clue_states[clue_id] = ClueState.DECOY
	return clue_state(clue_id)


## Ya está identificada: sus características quedan marcadas y el nombre se ve (las rondas 2 y 3 del tutorial, Plan 9.13).
func reveal() -> void:
	for trait_data: TraitData in traits:
		_clue_states[trait_data.id] = ClueState.MARKED
	identification = Identification.REVEALED


## Con lo que cuesta una pregunta o menos ya no se puede preguntar: el amigo no alcanza a mirar (decisión de
## Benja).
func can_ask() -> bool:
	return not finished and time_left > question_cost


## Ya se preguntó por `category`.
func was_asked(category: ClueCategory.Kind) -> bool:
	return _answers.has(category)


## La última respuesta a `category` salió con algo tapado por la estática.
func answer_covered(category: ClueCategory.Kind) -> bool:
	return _answers.get(category, false)


## Se puede preguntar por `category`: hay tiempo, y no se preguntó o la estática tapó algo de su respuesta, que hay que
## volver a preguntar para recuperarlo (decisiones de Benja, 15 de octubre y 11 de noviembre).
func can_ask_about(category: ClueCategory.Kind) -> bool:
	return can_ask() and (not was_asked(category) or answer_covered(category))


## Guarda la respuesta a `category`: si `covered`, la estática tapó algo que sirve.
func record_answer(category: ClueCategory.Kind, covered: bool) -> void:
	_answers[category] = covered


## Lo que cuesta preguntar por `category`: volver a preguntar lo que la estática tapó cuesta `reask_cost`, para no
## castigar tanto la mala señal (decisión de Benja, 3 de diciembre); lo demás, `question_cost`.
func cost_of(category: ClueCategory.Kind) -> float:
	return reask_cost if was_asked(category) and answer_covered(category) else question_cost


## Descuenta el costo de preguntar por `category` (sin categoría, el de una pregunta nueva). Devuelve false si ya no se
## puede preguntar. Con el costo de una pregunta nueva o menos no se puede, tampoco volver a preguntar (decisión de Benja,
## 26 de octubre).
func pay_question(category: int = -1) -> bool:
	if not can_ask():
		return false
	var cost := question_cost if category < 0 else cost_of(category as ClueCategory.Kind)
	time_left -= cost
	questions_asked += 1
	open_seconds += cost
	return true


## Avanza `delta` segundos. Devuelve true si en este paso apareció el nombre de la entidad. Con el
## temporizador en espera, solo avanza lo que piensa Matías.
func advance(delta: float) -> bool:
	if finished:
		return false
	if not timer_paused:
		time_left = maxf(time_left - delta, 0.0)
		open_seconds += delta
	if identification != Identification.THINKING:
		return false
	thinking_left -= delta
	if thinking_left > 0.0:
		return false
	identification = Identification.REVEALED
	return true


func is_out_of_time() -> bool:
	return not finished and time_left <= 0.0


## Matías la deja esperando más de `grace` segundos, y Trust baja (decisión de Benja, 4 de noviembre). En el
## tutorial, con el temporizador en espera, nunca.
func is_slow(grace: float) -> bool:
	return not finished and not timer_paused and open_seconds > grace


## Termina la solicitud con `action`. `by_player` es false si el amigo decidió solo.
func finish(action: ActionData, by_player: bool) -> void:
	finished = true
	chosen_action = action
	answered_by_player = by_player
	outcome = RuleEvaluator.outcome(entity, situation, action)


## Sin respuesta a tiempo, el amigo elige al azar entre las 4 acciones (docs/02 §2). Si estaba sin señal,
## elige mal: al azar entre las 3 que no son la correcta (decisión de Benja).
func decide_alone(rng: RandomNumberGenerator, offline := false) -> void:
	var choices: Array = entity.actions
	if offline:
		var correct_id := RuleEvaluator.applicable_rule(entity, situation).correct_action_id
		choices = entity.actions.filter(func(action: ActionData) -> bool: return action.id != correct_id)
	decided_offline = offline
	finish(choices[rng.randi_range(0, choices.size() - 1)], false)


static func _has_clue(clues: Array, clue_id: StringName) -> bool:
	for clue: TraitData in clues:
		if clue.id == clue_id:
			return true
	return false
