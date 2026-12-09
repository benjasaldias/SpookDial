extends RefCounted
## Los textos de la pantalla del final de la noche (diseño §5): si se ganó o se perdió, y por qué.
## Al perder, solo la causa: qué amigo murió, qué dial llegó a 0 o que faltó contenido (pedido de Benja, 9-dic: antes
## explicaba la consulta en que murió el amigo). El cuerpo es BBCode para un RichTextLabel.
## Desde el Plan 8, al ganar es el resumen entre noches (diseño §5): los videos y las páginas nuevas del cuaderno
## para la noche siguiente. Al ganar la última noche tiene sus propios textos. El tutorial no llega a esta pantalla:
## termina con sus tarjetas (desde el 9-dic, sin sus textos de aquí).
## `translate` recibe una clave y devuelve su texto, como TranslationServer.translate.

const FriendRequest := preload("res://scripts/core/friend_request.gd")
const NightState := preload("res://scripts/core/night_state.gd")

## Títulos (ui.csv). END_WON_TITLE lleva {time}, la hora del reloj en que terminó la noche (Plan 9.9).
const WON_TITLE_KEY := "END_WON_TITLE"
const LOST_TITLE_KEY := "END_LOST_TITLE"
const VICTORY_TITLE_KEY := "END_VICTORY_TITLE"
## El resumen al ganar (ui.csv). END_NEW_PAGES lleva {night} y {pages}. Una noche sin páginas nuevas no dice nada
## (pedido de Benja, 9-dic).
const VICTORY_KEY := "END_VICTORY"
const NEW_PAGES_KEY := "END_NEW_PAGES"
## Al terminar una dificultad, la que se desbloqueó (ui.csv; lleva {difficulty}).
const UNLOCKED_KEY := "END_UNLOCKED"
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


static func title(ending: NightState.Ending, translate: Callable) -> String:
	return _text(translate, WON_TITLE_KEY if ending == NightState.Ending.WON else LOST_TITLE_KEY)


## El título al ganar la noche `night_number`: el de una noche (con la hora en que terminó, `time`) o el de la victoria
## final.
static func won_title(night_number: int, translate: Callable, time := "06:00") -> String:
	return _text(translate, VICTORY_TITLE_KEY if night_number >= LAST_NIGHT else WON_TITLE_KEY).format({"time": time})


## El resumen al ganar la noche `night_number`: los videos y las páginas nuevas del cuaderno para la noche
## siguiente (`new_pages`, sus nombres). Al ganar la última, la victoria y las dificultades que se desbloquearon (`unlocked`, sus nombres: Difícil al terminar Normal, docs/26 §3.5).
static func summary(night_number: int, state: NightState, new_pages: Array[String], translate: Callable,
		unlocked: Array[String] = []) -> String:
	var won := _line(translate, REASON_KEYS[NightState.Ending.WON], {"received": state.videos.received,
			"quota": state.videos.quota})
	var next := outlook(night_number, new_pages, translate, unlocked)
	return won if next.is_empty() else won + "\n\n" + next


## Lo que viene después de ganar la noche `night_number`, sin los videos: las páginas nuevas del cuaderno para la noche
## siguiente (nada si no hay) o, al ganar la última, la victoria y lo que se desbloqueó. La pantalla de victoria
## (S21aa) lo muestra debajo del medallón, porque los videos ya son una de sus líneas.
static func outlook(night_number: int, new_pages: Array[String], translate: Callable,
		unlocked: Array[String] = []) -> String:
	var lines := PackedStringArray()
	if night_number >= LAST_NIGHT:
		lines.append(_line(translate, VICTORY_KEY, {}))
		for difficulty: String in unlocked:
			lines.append("")
			lines.append(_line(translate, UNLOCKED_KEY, {"difficulty": _escape(difficulty)}))
	elif not new_pages.is_empty():
		var pages := ", ".join(PackedStringArray(new_pages.map(_escape)))
		lines.append(_line(translate, NEW_PAGES_KEY, {"night": night_number + 1, "pages": pages}))
	return "\n".join(lines)


## Por qué terminó la noche: solo la causa. `fatal_request` dice qué amigo murió; `friend_names` son los nombres de los
## amigos, en orden.
static func body(ending: NightState.Ending, state: NightState, fatal_request: FriendRequest,
		friend_names: Array[String], translate: Callable) -> String:
	var friend := _escape(friend_names[fatal_request.friend_index]) if fatal_request != null else ""
	return _line(translate, REASON_KEYS[ending],
			{"received": state.videos.received, "quota": state.videos.quota, "friend": friend, "time": state.clock_text()})


## El formato de `key` con sus corchetes como texto, y los `values` ya preparados para BBCode.
static func _line(translate: Callable, key: String, values: Dictionary) -> String:
	return _escape(_text(translate, key)).format(values)


## [lb] escribe un corchete literal: así "[PROTO]" no se lee como etiqueta.
static func _escape(text: String) -> String:
	return text.replace("[", "[lb]")


static func _text(translate: Callable, key: String) -> String:
	return String(translate.call(key))
