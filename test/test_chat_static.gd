extends "res://test/test_case.gd"

const ChatMessage := preload("res://scripts/core/chat_message.gd")
const ChatStatic := preload("res://scripts/core/chat_static.gd")
const FriendRequest := preload("res://scripts/core/friend_request.gd")


func _rng() -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	return rng


## Un mensaje de `words` palabras, separadas por comas y espacios.
func _long_message(words: int) -> ChatMessage:
	var message := ChatMessage.new(ChatMessage.Sender.FRIEND, null)
	var text := PackedStringArray()
	for _i in words:
		text.append("palabra")
	message.add_fragment(" , ".join(text))
	return message


func _covered(message: ChatMessage) -> int:
	return message.tokens.filter(func(token: ChatMessage.Token) -> bool: return token.covered).size()


func test_probabilidad_segun_la_senal() -> bool:
	var expected := {100: 0.0, 70: 0.0, 69: 0.20, 50: 0.20, 49: 0.25, 30: 0.25, 29: 0.45, 1: 0.45, 0: 1.0}
	for signal_level: int in expected:
		check_eq(ChatStatic.coverage_for_signal(signal_level), expected[signal_level], "señal %d" % signal_level)
	# El aviso va de 50 a 70 (Plan 9.13).
	var warning := {100: false, 70: false, 69: true, 50: true, 49: false, 10: false, 0: false}
	for signal_level: int in warning:
		check_eq(ChatStatic.is_warning(signal_level), warning[signal_level], "aviso con %d" % signal_level)
	return true


## Una respuesta de consulta: relleno, una característica, una observación y una clave (el lugar).
func _answer_message() -> ChatMessage:
	var message := ChatMessage.new(ChatMessage.Sender.FRIEND, FriendRequest.new())
	message.add_fragment("Vi un *hombrecito* chico, con sombrero y todo.", &"little_man")
	message.add_fragment("Está mirando fijo para acá.", &"", true)
	message.add_fragment("Estoy en el bosque, cerca del río.", &"", false, false, true)
	return message


## Con la señal entre 50 y 70, la estática es un aviso: solo tapa palabras de relleno de las consultas, nunca lo que sirve
## para resolverlas, y así no obliga a volver a preguntar (decisión de Benja, 3 de diciembre).
func test_el_aviso_solo_tapa_lo_que_no_importa() -> bool:
	var rng := _rng()
	var filler_covered := 0
	for _i in 200:
		var message := _answer_message()
		ChatStatic.apply(message, 60.0, rng)
		for token: ChatMessage.Token in message.tokens:
			if token.matters():
				check(not token.covered, "tapó <%s>, que importa" % token.text)
			elif token.covered:
				filler_covered += 1
		check(not message.lost_information(), "no pierde información")
	# Unas 5 palabras de relleno por mensaje, al 20 %: unas 200 en 200 mensajes.
	check(filler_covered > 120 and filler_covered < 280, "relleno tapado: %d" % filler_covered)
	return true


## En el aviso, lo que no es una consulta (la historia, las decisiones, los videos) no se tapa: ahí no se sabe qué palabra
## importa.
func test_el_aviso_no_toca_lo_que_no_es_una_consulta() -> bool:
	var message := _long_message(300)
	ChatStatic.apply(message, 60.0, _rng())
	check_eq(_covered(message), 0, "palabras tapadas")
	return true


## Bajo 50, la estática tapa cualquier cosa, también lo que importa, como antes.
func test_bajo_50_tapa_lo_que_importa() -> bool:
	var rng := _rng()
	var important := 0
	for _i in 100:
		var message := _answer_message()
		ChatStatic.apply(message, 40.0, rng)
		for token: ChatMessage.Token in message.tokens:
			if token.matters() and token.covered:
				important += 1
	check(important > 50, "lo que importa, tapado %d veces" % important)
	return true


func test_con_senal_alta_no_tapa_nada() -> bool:
	var message := _long_message(200)
	ChatStatic.apply(message, 70.0, _rng())
	check_eq(_covered(message), 0, "palabras tapadas")
	return true


func test_con_senal_baja_tapa_cerca_del_45_por_ciento() -> bool:
	var message := _long_message(1000)
	ChatStatic.apply(message, 10.0, _rng())
	var covered := _covered(message)
	check(covered > 400 and covered < 500, "tapadas: %d de 1000" % covered)
	return true


func test_nunca_tapa_espacios_ni_signos() -> bool:
	var message := _long_message(300)
	ChatStatic.apply(message, 1.0, _rng())
	for token: ChatMessage.Token in message.tokens:
		if not token.can_be_covered():
			check(not token.covered, "tapó <%s>" % token.text)
	return true


func test_una_frase_se_tapa_entera() -> bool:
	var rng := _rng()
	var times_covered := 0
	for _i in 100:
		var message := ChatMessage.new(ChatMessage.Sender.FRIEND, null)
		message.add_fragment("*ropa de fibra vegetal*", &"clothes")
		ChatStatic.apply(message, 1.0, rng)
		if message.plain_text() == ChatMessage.COVER_TEXT:
			times_covered += 1
		else:
			check_eq(message.plain_text(), "ropa de fibra vegetal", "se ve entera")
	check(times_covered > 20, "a veces se tapa: %d de 100" % times_covered)
	return true


## Un amigo sin señal: su mensaje llega tapado entero (decisión de Benja).
func test_sin_senal_se_tapa_todo() -> bool:
	var message := _long_message(200)
	ChatStatic.apply(message, 0.0, _rng())
	check_eq(_covered(message), 200, "las 200 palabras")
	return true


## La estática fija del tutorial (docs/26 §4.3): una de cada 3 palabras, empezando por la segunda, siempre igual.
func test_la_estatica_fija_tapa_una_de_cada_3() -> bool:
	var message := ChatMessage.new(ChatMessage.Sender.FRIEND, null)
	message.add_fragment("uno dos tres cuatro cinco seis siete.")
	ChatStatic.apply_fixed(message)
	var covered := message.tokens.filter(func(token: ChatMessage.Token) -> bool: return token.covered) \
			.map(func(token: ChatMessage.Token) -> String: return token.text)
	check_eq(covered, ["dos", "cinco"], "la segunda y la quinta")
	return true
