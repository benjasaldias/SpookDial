extends RefCounted
## Estática del chat (docs/02 §4): con poca señal, algunas palabras del amigo llegan tapadas (▒▒▒), y sin señal,
## todas (decisión de Benja).
## Una frase clickeable cuenta como una sola palabra: se tapa entera o no se tapa (decisión de Benja).
## Desde el 3 de diciembre (decisión de Benja, Plan 9.13), la estática empieza como un aviso: con la señal entre 50 y 70
## solo tapa palabras de relleno de las consultas, nunca lo que sirve para resolverlas (Token.matters()), y no toca los
## mensajes sin consulta (la historia, las decisiones, los videos), donde no se sabe qué palabra importa. Así el aviso
## nunca obliga a volver a preguntar. Si la señal sigue bajando, tapa cualquier palabra, como antes.

const ChatMessage := preload("res://scripts/core/chat_message.gd")

## [señal mínima, probabilidad de tapar cada palabra, solo las de relleno de una consulta], de la señal más alta a la más
## baja.
const COVERAGE := [[70.0, 0.0, false], [50.0, 0.20, true], [30.0, 0.25, false], [0.0, 0.45, false]]


static func coverage_for_signal(signal_level: float) -> float:
	return _band(signal_level)[1]


## Con `signal_level`, la estática es solo un aviso: tapa palabras de relleno de las consultas.
static func is_warning(signal_level: float) -> bool:
	return _band(signal_level)[2]


static func _band(signal_level: float) -> Array:
	if signal_level <= 0.0:
		return [0.0, 1.0, false]
	for band: Array in COVERAGE:
		if signal_level >= band[0]:
			return band
	return COVERAGE[-1]


## Tapa al azar palabras de `message`, según la señal del amigo que lo envía.
static func apply(message: ChatMessage, signal_level: float, rng: RandomNumberGenerator) -> void:
	var chance := coverage_for_signal(signal_level)
	if chance <= 0.0:
		return
	var warning := is_warning(signal_level)
	if warning and message.request == null:
		return
	for token: ChatMessage.Token in message.tokens:
		if not token.can_be_covered() or (warning and token.matters()):
			continue
		if rng.randf() < chance:
			token.covered = true


## Tapa una de cada 3 palabras que se pueden tapar, empezando por la segunda: la estática del tutorial, que siempre se ve
## igual (docs/26 §4.3).
static func apply_fixed(message: ChatMessage) -> void:
	var count := 0
	for token: ChatMessage.Token in message.tokens:
		if not token.can_be_covered():
			continue
		if count % 3 == 1:
			token.covered = true
		count += 1
