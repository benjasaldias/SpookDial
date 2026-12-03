extends "res://test/test_case.gd"

const ChatMessage := preload("res://scripts/core/chat_message.gd")


func _message(text: String, clue_id: StringName = &"") -> ChatMessage:
	var message := ChatMessage.new(ChatMessage.Sender.FRIEND, null)
	message.add_fragment(text, clue_id)
	return message


func _texts(message: ChatMessage) -> Array:
	return message.tokens.map(func(token: ChatMessage.Token) -> String: return token.text)


func test_una_oracion_se_separa_en_palabras_y_espacios() -> bool:
	var message := _message("Hola,  mundo")
	check_eq(_texts(message), ["Hola,", "  ", "mundo"], "piezas")
	check_eq(message.plain_text(), "Hola,  mundo", "texto")
	return true


func test_la_frase_entre_asteriscos_es_clickeable() -> bool:
	var message := _message("Lleva *ropa de fibra vegetal*, como de paja", &"plant_fiber_clothes")
	check_eq(_texts(message), ["Lleva", " ", "ropa de fibra vegetal", ",", " ", "como", " ", "de", " ", "paja"], "piezas")
	var clue: ChatMessage.Token = message.tokens[2]
	check_eq(clue.clue_id, &"plant_fiber_clothes", "id de la frase")
	check(clue.is_clue(), "es clickeable")
	check(not (message.tokens[0] as ChatMessage.Token).is_clue(), "una palabra normal no lo es")
	check_eq(message.plain_text(), "Lleva ropa de fibra vegetal, como de paja", "sin asteriscos")
	return true


func test_sin_id_los_asteriscos_se_quitan() -> bool:
	var message := _message("Un *olor* raro")
	check_eq(message.plain_text(), "Un olor raro", "texto")
	for token: ChatMessage.Token in message.tokens:
		check(not token.is_clue(), "nada clickeable: <%s>" % token.text)
	return true


func test_las_oraciones_se_unen_con_un_espacio() -> bool:
	var message := _message("Estoy en el bosque.")
	message.add_fragment("Hay *neblina*.", &"fog")
	check_eq(message.plain_text(), "Estoy en el bosque. Hay neblina.", "texto")
	return true


func test_que_puede_tapar_la_estatica() -> bool:
	var message := _message("¿Árboles? 3 , ñandú *frase larga*", &"clue")
	var coverable := {}
	for token: ChatMessage.Token in message.tokens:
		coverable[token.text] = token.can_be_covered()
	check_eq(coverable, {"¿Árboles?": true, " ": false, "3": true, ",": false, "ñandú": true, "frase larga": true},
			"qué se puede tapar")
	return true


func test_lo_tapado_se_ve_como_estatica() -> bool:
	var message := _message("Vi un *hombrecito* raro", &"little_man")
	(message.tokens[4] as ChatMessage.Token).covered = true
	(message.tokens[6] as ChatMessage.Token).covered = true
	check_eq(message.plain_text(), "Vi un %s %s" % [ChatMessage.COVER_TEXT, ChatMessage.COVER_TEXT], "texto con estática")
	return true


func test_un_audio_es_una_sola_pieza() -> bool:
	var message := ChatMessage.new(ChatMessage.Sender.FRIEND, null)
	message.add_fragment("Escucha.")
	var stream := AudioStreamWAV.new()
	message.add_audio(stream, "▶ Escuchar audio", "Gritó tres veces.")
	check_eq(message.audio, stream, "el mensaje guarda el audio")
	check_eq(message.audio_caption, "Gritó tres veces.", "y su subtítulo")
	var token: ChatMessage.Token = message.tokens[-1]
	check(token.is_audio, "la última pieza es el audio")
	check_eq(token.text, "▶ Escuchar audio", "entera, sin separar las palabras")
	check(token.can_be_covered(), "la estática lo puede tapar")
	check(not token.is_clue(), "no es una frase clickeable")
	return true


## Las palabras de una observación se marcan: el chat las pinta de azul, porque deciden la fila de la tabla (decisión de
## Benja, 11 de noviembre).
func test_las_observaciones_se_marcan() -> bool:
	var message := _message("Veo un *hombrecito*.", &"little_man")
	message.add_fragment("Está enojado.", &"", true)
	var marked := message.tokens.filter(func(token: ChatMessage.Token) -> bool: return token.is_observation) \
			.map(func(token: ChatMessage.Token) -> String: return token.text)
	check_eq(marked, ["Está", " ", "enojado."], "solo las piezas de la observación")
	return true


## La estática tapó algo que sirve: una frase clickeable, una observación o el audio. En la respuesta de "nada", cualquier
## palabra tapada cuenta. Así se sabe si vale la pena volver a preguntar (decisión de Benja, 11 de noviembre).
func test_informacion_perdida() -> bool:
	# Piezas: 0 "Veo", 2 "un", 4 "hombrecito" (la característica), 5 ".", 7 "Está" y 9 "enojado." (la observación).
	var message := _message("Veo un *hombrecito*.", &"little_man")
	message.add_fragment("Está enojado.", &"", true)
	check(not message.lost_information(), "sin estática no se perdió nada")
	(message.tokens[0] as ChatMessage.Token).covered = true
	check(not message.lost_information(), "una palabra de relleno tapada no importa")
	(message.tokens[4] as ChatMessage.Token).covered = true
	check(message.lost_information(), "la característica tapada sí")
	(message.tokens[4] as ChatMessage.Token).covered = false
	(message.tokens[9] as ChatMessage.Token).covered = true
	check(message.lost_information(), "la observación tapada también")
	var audio := ChatMessage.new(ChatMessage.Sender.FRIEND, null)
	audio.add_audio(AudioStreamWAV.new(), "▶ Escuchar audio", "Gritó tres veces.")
	check(not audio.lost_information(), "el audio entero")
	(audio.tokens[0] as ChatMessage.Token).covered = true
	check(audio.lost_information(), "el audio tapado")
	var nothing := _message("No veo nada raro.")
	check(not nothing.lost_information(), "la respuesta de nada, entera")
	(nothing.tokens[2] as ChatMessage.Token).covered = true
	check(nothing.lost_information(), "en la respuesta de nada, cualquier palabra tapada cuenta")
	return true


## En el tutorial (con `emphasis`), *así* se destaca en amarillo y ~así~ en azul, sin clickearse (pedido de Benja, 27-nov).
func test_en_el_tutorial_se_destacan_palabras() -> bool:
	var message := ChatMessage.new(ChatMessage.Sender.FRIEND, null)
	message.add_fragment("Clic en las *CARACTERÍSTICAS*; su ~STATUS~ manda.", &"", false, true)
	check_eq(message.plain_text(), "Clic en las CARACTERÍSTICAS; su STATUS manda.", "sin las marcas")
	var yellow := message.tokens.filter(func(token: ChatMessage.Token) -> bool: return token.is_emphasis)
	var blue := message.tokens.filter(func(token: ChatMessage.Token) -> bool: return token.is_observation)
	check_eq(yellow.map(func(token: ChatMessage.Token) -> String: return token.text), ["CARACTERÍSTICAS"], "en amarillo")
	check_eq(blue.map(func(token: ChatMessage.Token) -> String: return token.text), ["STATUS"], "en azul")
	check(not message.tokens.any(func(token: ChatMessage.Token) -> bool: return token.is_clue()), "nada clickeable")
	var plain := _message("Un ~raro~ olor")
	check_eq(plain.plain_text(), "Un ~raro~ olor", "fuera del tutorial, las virgulillas no cambian nada")
	return true


## En el tutorial, ^así^ va en rojo, sin clickearse: "primera" en la regla de la tabla (pedido de Benja, 3 de diciembre).
## Fuera del tutorial, los acentos circunflejos no cambian nada.
func test_en_el_tutorial_lo_rojo() -> bool:
	var message := ChatMessage.new(ChatMessage.Sender.FRIEND, null)
	message.add_fragment("Vale la ^primera^ fila que se cumpla.", &"", false, true)
	check_eq(message.plain_text(), "Vale la primera fila que se cumpla.", "sin las marcas")
	var red := message.tokens.filter(func(token: ChatMessage.Token) -> bool: return token.is_alert)
	check_eq(red.map(func(token: ChatMessage.Token) -> String: return token.text), ["primera"], "en rojo")
	check(not message.tokens.any(func(token: ChatMessage.Token) -> bool: return token.is_clue()), "nada clickeable")
	check_eq(_message("Un ^raro^ olor").plain_text(), "Un ^raro^ olor", "fuera del tutorial, igual")
	return true


## La estática de aviso no tapa lo que sirve para resolver la consulta (Plan 9.13): las frases clickeables, las
## observaciones, el audio y lo marcado como clave (el lugar y la respuesta "nada").
func test_lo_que_importa() -> bool:
	var message := _message("Veo un *hombrecito*.", &"little_man")
	message.add_fragment("Está enojado.", &"", true)
	message.add_fragment("Estoy en el bosque.", &"", false, false, true)
	var matters: Array = message.tokens.filter(func(token: ChatMessage.Token) -> bool: return token.matters()) \
			.map(func(token: ChatMessage.Token) -> String: return token.text)
	for word: String in ["hombrecito", "enojado.", "bosque."]:
		check(matters.has(word), "%s importa" % word)
	check(not matters.has("Veo"), "el relleno no")
	return true
