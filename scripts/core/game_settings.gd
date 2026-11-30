extends RefCounted
## Las opciones del jugador (diseño §19): el volumen de cada canal de audio, reducir destellos, la cámara fija
## (sin parallax) y los temporizadores ×1,5, que alargan solo el tiempo para responder (decisión de Benja).
## Se guardan en su propio archivo, aparte de la partida. Lógica pura, salvo apply_audio(), que toca el
## AudioServer, y apply_text(), que cambia el tamaño de la letra.
## Desde el 25-nov, también el tamaño del texto (decisión de Benja): de 100 a 145 %, 125 % por defecto.
## Desde el 30-nov (F6), el idioma (pedido de Benja): inglés o español. Sin elegir, la primera vez que se abre el juego
## se pregunta (scenes/menu/language_select.tscn), y apply_language() lo pasa al TranslationServer.

const PixelText := preload("res://scripts/ui/pixel_text.gd")

## Los canales de audio (default_bus_layout.tres): todo, el ambiente del cuarto y los efectos.
const BUSES: Array[StringName] = [&"Master", &"Ambience", &"Effects"]
## Cuánto alarga el tiempo para responder la opción "Temporizadores ×1,5".
const SLOW_TIMER_SCALE := 1.5
const SECTION := "options"
## Los idiomas del juego, en el orden de la lista: el código (una columna de los CSV de data/text/), el nombre en su
## propio idioma y su bandera (art/ui/, pixel art de Claude). El inglés va con la bandera de EE. UU. y el español, con
## la chilena (pedido de Benja).
const LANGUAGES: Array[Dictionary] = [
	{"code": "en", "name": "English", "flag": "res://art/ui/flag_us.png"},
	{"code": "es", "name": "Español", "flag": "res://art/ui/flag_cl.png"},
]
## El idioma en que está escrito el juego: el que se usa mientras no se elija otro.
const DEFAULT_LANGUAGE := "es"

## El volumen de cada canal, de 0 (silencio) a 1.
var volumes := {&"Master": 1.0, &"Ambience": 1.0, &"Effects": 1.0}
## Suaviza los parpadeos rápidos: las entradas, los LED del mixer y los screamers (diseño §19).
var reduce_flashes := false
## La cámara queda fija, sin zoom ni desplazamiento hacia el mouse (desactivar el parallax, diseño §19).
var still_camera := false
## El tiempo para responder una solicitud es 1,5 veces más largo.
var slow_timers := false
## Los audios de los amigos muestran qué se oye, para quien no pueda oírlos.
var audio_captions := false
## El tamaño de la letra común: 1 es el tamaño del juego a 1280×720.
var text_scale := PixelText.DEFAULT_TEXT_SCALE
## El código del idioma elegido ("en" o "es"), o vacío si todavía no se eligió.
var language := ""


func timer_scale() -> float:
	return SLOW_TIMER_SCALE if slow_timers else 1.0


## Ya se eligió el idioma (la primera vez que se abre el juego, todavía no).
func has_language() -> bool:
	return is_language(language)


## `code` es uno de los idiomas del juego.
static func is_language(code: String) -> bool:
	for each: Dictionary in LANGUAGES:
		if each["code"] == code:
			return true
	return false


## El idioma que se ve: el elegido o, sin elegir, el del juego.
func current_language() -> String:
	return language if has_language() else DEFAULT_LANGUAGE


## Lee las opciones de `path`. Lo que falte (o si el archivo no existe) queda con su valor por defecto.
func read(path: String) -> void:
	var file := ConfigFile.new()
	if file.load(path) != OK:
		return
	for bus: StringName in BUSES:
		volumes[bus] = clampf(float(file.get_value(SECTION, "volume_" + String(bus).to_lower(), 1.0)), 0.0, 1.0)
	reduce_flashes = bool(file.get_value(SECTION, "reduce_flashes", false))
	still_camera = bool(file.get_value(SECTION, "still_camera", false))
	slow_timers = bool(file.get_value(SECTION, "slow_timers", false))
	audio_captions = bool(file.get_value(SECTION, "audio_captions", false))
	text_scale = clampf(float(file.get_value(SECTION, "text_scale", PixelText.DEFAULT_TEXT_SCALE)),
			PixelText.TEXT_SCALE_MIN, PixelText.TEXT_SCALE_MAX)
	var stored_language := String(file.get_value(SECTION, "language", ""))
	language = stored_language if is_language(stored_language) else ""


func write(path: String) -> Error:
	var file := ConfigFile.new()
	for bus: StringName in BUSES:
		file.set_value(SECTION, "volume_" + String(bus).to_lower(), volumes[bus])
	file.set_value(SECTION, "reduce_flashes", reduce_flashes)
	file.set_value(SECTION, "still_camera", still_camera)
	file.set_value(SECTION, "slow_timers", slow_timers)
	file.set_value(SECTION, "audio_captions", audio_captions)
	file.set_value(SECTION, "text_scale", text_scale)
	if has_language():
		file.set_value(SECTION, "language", language)
	return file.save(path)


## Pasa el idioma al TranslationServer. Los nodos reciben NOTIFICATION_TRANSLATION_CHANGED y el menú y las opciones
## vuelven a escribir sus textos.
func apply_language() -> void:
	if TranslationServer.get_locale() != current_language():
		TranslationServer.set_locale(current_language())


## Aplica el tamaño del texto: lo deja en PixelText (lo lee el texto que se dibuja por código y el autoload, si todavía no
## está listo) y, si el autoload PixelTextSizer ya está, lo aplica a los temas y a la escena.
func apply_text() -> void:
	PixelText.text_scale = clampf(text_scale, PixelText.TEXT_SCALE_MIN, PixelText.TEXT_SCALE_MAX)
	var tree := Engine.get_main_loop() as SceneTree
	var sizer: Node = tree.root.get_node_or_null(^"PixelTextSizer") if tree != null and tree.root != null else null
	if sizer != null:
		sizer.set_text_scale(PixelText.text_scale)


## Aplica el volumen de cada canal. Con 0, el canal queda en silencio.
func apply_audio() -> void:
	for bus: StringName in BUSES:
		var index := AudioServer.get_bus_index(bus)
		if index < 0:
			continue
		var volume: float = volumes[bus]
		AudioServer.set_bus_mute(index, volume <= 0.0)
		AudioServer.set_bus_volume_db(index, linear_to_db(volume) if volume > 0.0 else -80.0)
