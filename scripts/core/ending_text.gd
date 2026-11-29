extends RefCounted
## Los textos de la pantalla del final de la noche (diseño §5): si se ganó o se perdió, y por qué.
## Si murió un amigo, explica la solicitud: la entidad, lo que observaba el amigo, la regla que se
## aplicaba, la acción correcta y la que se eligió (docs/02 §2). El cuerpo es BBCode para un RichTextLabel.
## Desde el Plan 8, al ganar es el resumen entre noches (diseño §5): los videos y las páginas nuevas del cuaderno
## para la noche siguiente. Al terminar el tutorial y al ganar la última noche tiene sus propios textos.
## `translate` recibe una clave y devuelve su texto, como TranslationServer.translate.

const FriendRequest := preload("res://scripts/core/friend_request.gd")
const NightState := preload("res://scripts/core/night_state.gd")
const RuleEvaluator := preload("res://scripts/core/rule_evaluator.gd")

## Títulos (ui.csv). END_WON_TITLE lleva {time}, la hora del reloj en que terminó la noche (Plan 9.9).
const WON_TITLE_KEY := "END_WON_TITLE"
const LOST_TITLE_KEY := "END_LOST_TITLE"
const TUTORIAL_TITLE_KEY := "END_TUTORIAL_TITLE"
const VICTORY_TITLE_KEY := "END_VICTORY_TITLE"
## El resumen al ganar (ui.csv). END_NEW_PAGES lleva {night} y {pages}; END_NO_NEW_PAGES, {night}.
const TUTORIAL_KEY := "END_TUTORIAL"
const VICTORY_KEY := "END_VICTORY"
const NEW_PAGES_KEY := "END_NEW_PAGES"
const NO_NEW_PAGES_KEY := "END_NO_NEW_PAGES"
## Al terminar una dificultad, la que se desbloqueó (ui.csv; lleva {difficulty}).
const UNLOCKED_KEY := "END_UNLOCKED"
## La nota al ganar una noche (Plan 9.9; ui.csv): END_GRADE lleva {grade}. Desde S21aa, la espera y las vidas son líneas
## de la pantalla de victoria (NightResults), no del texto.
const GRADE_KEY := "END_GRADE"
## La última noche: al ganarla, el juego termina (diseño §5).
const LAST_NIGHT := 5
## Por qué terminó la noche (ui.csv). END_WON y END_QUOTA llevan {received} y {quota}, y END_QUOTA también {time};
## END_FRIEND_DIED lleva {friend}.
const REASON_KEYS := {
	NightState.Ending.WON: "END_WON",
	NightState.Ending.FRIEND_DIED: "END_FRIEND_DIED",
	NightState.Ending.SANITY: "END_SANITY",
	NightState.Ending.TRUST: "END_TRUST",
	NightState.Ending.CONNECTION: "END_CONNECTION",
	NightState.Ending.QUOTA: "END_QUOTA",
}
## La solicitud en la que murió el amigo (ui.csv). Llevan {entity}; {number} y {rule}; {action};
## y {friend} y {action}. CHOSEN_OFFLINE: el amigo decidió solo y sin señal.
const ENTITY_KEY := "END_ENTITY"
const SITUATION_KEY := "END_SITUATION"
const RULE_KEY := "END_RULE"
const CORRECT_KEY := "END_CORRECT"
const CHOSEN_BY_PLAYER_KEY := "END_CHOSEN_BY_PLAYER"
const CHOSEN_ALONE_KEY := "END_CHOSEN_ALONE"
const CHOSEN_OFFLINE_KEY := "END_CHOSEN_OFFLINE"
## Murió por la acción letal (solo el Imbunche; decisión de Benja en F3): esa acción siempre mata (ui.csv).
const LETHAL_KEY := "END_LETHAL"
## Colores provisionales sobre fondo oscuro. Cada línea también dice qué acción es: el color no es
## la única pista (diseño §19).
const CORRECT_COLOR := "7ee08a"
const CHOSEN_COLOR := "ff6464"


static func title(ending: NightState.Ending, translate: Callable) -> String:
	return _text(translate, WON_TITLE_KEY if ending == NightState.Ending.WON else LOST_TITLE_KEY)


## El título al ganar la noche `night_number`: el del tutorial, el de una noche (con la hora en que terminó, `time`) o el
## de la victoria final.
static func won_title(night_number: int, translate: Callable, time := "06:00") -> String:
	if night_number == 0:
		return _text(translate, TUTORIAL_TITLE_KEY)
	return _text(translate, VICTORY_TITLE_KEY if night_number >= LAST_NIGHT else WON_TITLE_KEY).format({"time": time})


## El resumen al ganar la noche `night_number`: los videos y las páginas nuevas del cuaderno para la noche
## siguiente (`new_pages`, sus nombres). Al terminar el tutorial, un texto propio; al ganar la última, la victoria y las
## dificultades que se desbloquearon (`unlocked`, sus nombres: Difícil al terminar Normal, docs/26 §3.5).
static func summary(night_number: int, state: NightState, new_pages: Array[String], translate: Callable,
		unlocked: Array[String] = []) -> String:
	if night_number == 0:
		return _line(translate, TUTORIAL_KEY, {})
	return _line(translate, REASON_KEYS[NightState.Ending.WON], {"received": state.videos.received,
			"quota": state.videos.quota}) + "\n\n" + outlook(night_number, new_pages, translate, unlocked)


## Lo que viene después de ganar la noche `night_number`, sin los videos: las páginas nuevas del cuaderno para la noche
## siguiente o, al ganar la última, la victoria y lo que se desbloqueó. La pantalla de victoria (S21aa) lo muestra debajo
## del medallón, porque los videos ya son una de sus líneas.
static func outlook(night_number: int, new_pages: Array[String], translate: Callable,
		unlocked: Array[String] = []) -> String:
	var lines := PackedStringArray()
	if night_number >= LAST_NIGHT:
		lines.append(_line(translate, VICTORY_KEY, {}))
		for difficulty: String in unlocked:
			lines.append("")
			lines.append(_line(translate, UNLOCKED_KEY, {"difficulty": _escape(difficulty)}))
	elif new_pages.is_empty():
		lines.append(_line(translate, NO_NEW_PAGES_KEY, {"night": night_number + 1}))
	else:
		var pages := ", ".join(PackedStringArray(new_pages.map(_escape)))
		lines.append(_line(translate, NEW_PAGES_KEY, {"night": night_number + 1, "pages": pages}))
	return "\n".join(lines)


## El título de la nota: "Nota A" (Plan 9.9).
static func grade_title(grade: String, translate: Callable) -> String:
	return _text(translate, GRADE_KEY).format({"grade": grade})


## Por qué terminó la noche y, si murió un amigo, qué pasó en `fatal_request`.
## `friend_names` son los nombres de los amigos, en orden.
static func body(ending: NightState.Ending, state: NightState, fatal_request: FriendRequest,
		friend_names: Array[String], translate: Callable) -> String:
	var friend := _escape(friend_names[fatal_request.friend_index]) if fatal_request != null else ""
	var lines := PackedStringArray([_line(translate, REASON_KEYS[ending],
			{"received": state.videos.received, "quota": state.videos.quota, "friend": friend, "time": state.clock_text()})])
	if fatal_request != null:
		lines.append("")
		lines.append_array(_request_lines(fatal_request, friend, translate))
	return "\n".join(lines)


## La entidad, lo que observaba el amigo, la regla que se aplicaba, la acción correcta y la elegida.
static func _request_lines(request: FriendRequest, friend: String, translate: Callable) -> PackedStringArray:
	var entity := request.entity
	var lines := PackedStringArray()
	lines.append(_line(translate, ENTITY_KEY, {"entity": _escape(_text(translate, entity.name_key))}))
	lines.append(_line(translate, SITUATION_KEY, {}))
	for observation: ObservationData in entity.observations:
		var value_key: String = observation.values[request.situation[observation.id]]
		lines.append("• %s — %s" % [_escape(_text(translate, observation.question_key)), _escape(_text(translate, value_key))])
	var rule := RuleEvaluator.applicable_rule(entity, request.situation)
	lines.append(_line(translate, RULE_KEY,
			{"number": entity.rules.find(rule) + 1, "rule": _escape(_text(translate, rule.text_key))}))
	var correct := entity.find_action(rule.correct_action_id)
	lines.append(_line(translate, CORRECT_KEY, {"action": _action(correct, CORRECT_COLOR, translate)}))
	var chosen := _action(request.chosen_action, CHOSEN_COLOR, translate)
	if request.answered_by_player:
		lines.append(_line(translate, CHOSEN_BY_PLAYER_KEY, {"action": chosen}))
	elif request.decided_offline:
		lines.append(_line(translate, CHOSEN_OFFLINE_KEY, {"friend": friend, "action": chosen}))
	else:
		lines.append(_line(translate, CHOSEN_ALONE_KEY, {"friend": friend, "action": chosen}))
	if request.outcome == RuleEvaluator.Outcome.LETHAL:
		lines.append(_line(translate, LETHAL_KEY, {}))
	return lines


static func _action(action: ActionData, color: String, translate: Callable) -> String:
	return "[color=#%s]%s[/color]" % [color, _escape(_text(translate, action.label_key))]


## El formato de `key` con sus corchetes como texto, y los `values` ya preparados para BBCode.
static func _line(translate: Callable, key: String, values: Dictionary) -> String:
	return _escape(_text(translate, key)).format(values)


## [lb] escribe un corchete literal: así "[PROTO]" no se lee como etiqueta.
static func _escape(text: String) -> String:
	return text.replace("[", "[lb]")


static func _text(translate: Callable, key: String) -> String:
	return String(translate.call(key))
