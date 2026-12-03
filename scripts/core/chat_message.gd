extends RefCounted
## Un mensaje del chat, separado en piezas para la estática y las frases clickeables (docs/02 §3–4).
## Las piezas se muestran seguidas: los espacios y los signos también son piezas.

const FriendRequest := preload("res://scripts/core/friend_request.gd")

## Quién escribe: un amigo, Matías o el juego (sus avisos, como el de daño).
enum Sender { FRIEND, PLAYER, SYSTEM }
## Un aviso del juego trae una mala noticia, en rojo, o una buena, en verde.
enum Tone { DANGER, GOOD }

## Lo que se ve en lugar de una palabra tapada. Siempre igual, para no revelar cuántas letras tenía.
const COVER_TEXT := "▒▒▒"
## Una frase entre asteriscos, un espacio o una palabra con sus signos pegados.
const PIECE_PATTERN := "\\*[^*]+\\*|\\s+|[^\\s*]+"
## Con `emphasis`, además, las palabras entre virgulillas (~STATUS~) van en azul y las que van entre acentos
## circunflejos (^primera^), en rojo.
const EMPHASIS_PATTERN := "\\*[^*]+\\*|~[^~]+~|\\^[^^]+\\^|\\s+|[^\\s*~^]+"


## Una pieza del mensaje: una palabra, un espacio o una frase clickeable.
class Token:
	var text: String
	## id de la característica o del señuelo; vacío si la pieza no se puede clickear.
	var clue_id: StringName
	var covered := false
	## Es el audio del mensaje: se clickea para escucharlo.
	var is_audio := false
	## Es parte de una observación, lo que decide la fila de la tabla: el chat la muestra en azul (decisión de Benja,
	## 11 de noviembre).
	var is_observation := false
	## Una palabra destacada en amarillo, que no se clickea: lo que el tutorial llama "características" (pedido de
	## Benja, 27 de noviembre).
	var is_emphasis := false
	## Una palabra en rojo, que no se clickea: lo que el tutorial quiere que no se pase por alto, como "primera" (pedido
	## de Benja, 3 de diciembre).
	var is_alert := false
	## Sirve para resolver la consulta aunque no se destaque: el lugar del mensaje inicial y la respuesta "nada" (Plan
	## 9.13). La estática de aviso no la tapa.
	var is_key := false

	func _init(token_text: String, token_clue_id: StringName = &"") -> void:
		text = token_text
		clue_id = token_clue_id

	func is_clue() -> bool:
		return not clue_id.is_empty()

	## Sirve para resolver la consulta: una frase clickeable, una observación, el audio o lo que va marcado como clave
	## (Plan 9.13). La estática de aviso nunca lo tapa.
	func matters() -> bool:
		return is_clue() or is_observation or is_audio or is_key

	## La estática tapa frases clickeables y palabras con letras o números, pero no espacios ni signos sueltos.
	func can_be_covered() -> bool:
		if is_clue():
			return true
		for character: String in text:
			if character.to_upper() != character.to_lower() or character.is_valid_int():
				return true
		return false


var sender: Sender
## Solo cuenta en los avisos del juego.
var tone := Tone.DANGER
var tokens: Array[Token] = []
## La solicitud a la que pertenece el mensaje: de ella salen el estado de cada frase clickeable.
var request: FriendRequest
## El audio que manda el amigo, o null (decisión de Benja, 7 de noviembre).
var audio: AudioStream
## Qué se oye en el audio, para la opción "Subtítulos de los audios".
var audio_caption := ""
## Pide ayuda (Plan 9.8): el mensaje inicial de una consulta, las respuestas, un accidente y la pregunta de una decisión.
## El chat lo marca con "▲" y la barra en rojo, para distinguirlo del vlog.
var urgent := false
## Es lo primero de una emergencia: el chat pone antes una línea "▲ LEÓN PIDE AYUDA".
var opens_help := false
## Aparece de golpe, entero y sin voz: las líneas de la historia que se dijeron durante una interferencia (noche 4).
var instant := false
## Abre el chat de quien lo escribe, si el chat está abierto (el último mensaje de la noche 5).
var opens_chat := false
## Lo reemplaza: al llegar este mensaje, el chat borra los que tienen la misma marca en esa conversación. Vacío, no
## reemplaza nada. El tutorial lo usa para dejar a la vista un solo intento fallido por ronda (decisión de Benja, 3 de
## diciembre).
var slot := &""


func _init(message_sender: Sender, message_request: FriendRequest) -> void:
	sender = message_sender
	request = message_request


## Agrega una oración. Con `clue_id`, su frase entre asteriscos se vuelve clickeable;
## sin `clue_id`, los asteriscos se quitan y la frase queda como texto normal. Con `observation`, sus piezas quedan
## marcadas como una observación. Con `emphasis` (las líneas del tutorial), lo que va entre asteriscos se destaca en
## amarillo, lo que va entre virgulillas, en azul, y lo que va entre acentos circunflejos, en rojo, sin clickearse. Con
## `key`, sus piezas sirven para resolver la consulta (Token.is_key).
func add_fragment(text: String, clue_id: StringName = &"", observation := false, emphasis := false, key := false) -> void:
	if not tokens.is_empty():
		tokens.append(Token.new(" "))
	var pattern := EMPHASIS_PATTERN if emphasis else PIECE_PATTERN
	for piece: RegExMatch in RegEx.create_from_string(pattern).search_all(text):
		var piece_text := piece.get_string()
		var token: Token
		var marked := piece_text.length() > 2 and (piece_text.begins_with("*")
				or (emphasis and (piece_text.begins_with("~") or piece_text.begins_with("^"))))
		if marked:
			token = Token.new(piece_text.substr(1, piece_text.length() - 2), &"" if emphasis else clue_id)
		else:
			token = Token.new(piece_text)
		token.is_observation = observation or (marked and emphasis and piece_text.begins_with("~"))
		token.is_emphasis = marked and emphasis and piece_text.begins_with("*")
		token.is_alert = marked and emphasis and piece_text.begins_with("^")
		token.is_key = key
		tokens.append(token)


## Agrega un audio: una sola pieza con `label`, que la estática tapa entera o no tapa.
func add_audio(stream: AudioStream, label: String, caption: String) -> void:
	audio = stream
	audio_caption = caption
	if not tokens.is_empty():
		tokens.append(Token.new(" "))
	var token := Token.new(label)
	token.is_audio = true
	tokens.append(token)


## La estática tapó algo que sirve: una frase clickeable, una palabra de una observación, el audio o una clave (la
## respuesta de "nada", desde el Plan 9.13). Un mensaje sin nada de eso pierde información con cualquier palabra tapada.
## Así se sabe si vale la pena volver a preguntar (decisión de Benja, 11 de noviembre).
func lost_information() -> bool:
	var informative := false
	for token: Token in tokens:
		if token.matters():
			informative = true
			if token.covered:
				return true
	if informative:
		return false
	return tokens.any(func(token: Token) -> bool: return token.covered)


## El texto como se ve, con la estática.
func plain_text() -> String:
	var text := ""
	for token: Token in tokens:
		text += COVER_TEXT if token.covered else token.text
	return text
