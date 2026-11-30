extends Control
## Las opciones (diseño §19): el volumen de cada canal, reducir destellos, la cámara fija (sin parallax) y los
## temporizadores ×1,5. Cada cambio llega a las opciones al tiro y el panel avisa (`changed`), para que quien lo
## abrió las aplique y las guarde. Lo usan el menú principal y el menú de pausa. Es provisional hasta el arte.
## Desde F6 (30-nov), también el idioma, con un botón por idioma con su bandera. Solo se ve en las opciones del menú
## principal (decisión de Benja): durante una noche, lo que ya está escrito en el chat quedaría en el idioma de antes.
## Al cambiarlo, el panel vuelve a escribir sus textos en el idioma nuevo (NOTIFICATION_TRANSLATION_CHANGED).

## Cambió una opción.
signal changed(settings: GameSettings)
## Se cerró con "Volver".
signal closed

const GameSettings := preload("res://scripts/core/game_settings.gd")

## Los textos (ui.csv), por el nombre de su nodo.
const TEXT_KEYS := {
	"Title": "OPTIONS_TITLE",
	"Language": "OPTIONS_LANGUAGE",
	"Master": "OPTIONS_VOLUME_MASTER",
	"Ambience": "OPTIONS_VOLUME_AMBIENCE",
	"Effects": "OPTIONS_VOLUME_EFFECTS",
	"Flashes": "OPTIONS_REDUCE_FLASHES",
	"Camera": "OPTIONS_STILL_CAMERA",
	"Timers": "OPTIONS_SLOW_TIMERS",
	"Captions": "OPTIONS_AUDIO_CAPTIONS",
	"Text": "OPTIONS_TEXT_SIZE",
	"Back": "OPTIONS_BACK",
}

var settings: GameSettings

@onready var _box: VBoxContainer = $Center/Box
@onready var _flashes: CheckBox = $Center/Box/Flashes
@onready var _camera: CheckBox = $Center/Box/Camera
@onready var _timers: CheckBox = $Center/Box/Timers
@onready var _captions: CheckBox = $Center/Box/Captions
## El tamaño del texto, en porcentaje (decisión de Benja, 25-nov).
@onready var _text_slider: HSlider = $Center/Box/Text/Slider
## La fila del idioma y sus botones, uno por idioma, en el orden de GameSettings.LANGUAGES.
@onready var _language_row: HBoxContainer = $Center/Box/Language
@onready var _language_buttons: HBoxContainer = $Center/Box/Language/Buttons

var _language_group := ButtonGroup.new()


func _ready() -> void:
	hide()
	for bus: StringName in GameSettings.BUSES:
		var row := _box.get_node(String(bus))
		(row.get_node("Slider") as HSlider).value_changed.connect(_on_volume_changed.bind(bus))
	_text_slider.value_changed.connect(_on_text_size_changed)
	for check_name: String in ["Flashes", "Camera", "Timers", "Captions"]:
		(_box.get_node(check_name) as CheckBox).toggled.connect(_on_toggled.bind(check_name))
	(_box.get_node("Back") as Button).pressed.connect(close)
	_build_languages()
	_apply_texts()


## Al cambiar el idioma, los textos se vuelven a escribir.
func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and is_node_ready():
		_apply_texts()


## Los textos del panel, en el idioma de ahora. Los nombres de los idiomas no se traducen: cada uno va en el suyo.
func _apply_texts() -> void:
	(_box.get_node("Title") as Label).text = tr(TEXT_KEYS["Title"])
	(_language_row.get_node("Label") as Label).text = tr(TEXT_KEYS["Language"])
	for bus: StringName in GameSettings.BUSES:
		(_box.get_node(String(bus) + "/Label") as Label).text = tr(TEXT_KEYS[String(bus)])
	(_box.get_node("Text/Label") as Label).text = tr(TEXT_KEYS["Text"])
	for check_name: String in ["Flashes", "Camera", "Timers", "Captions"]:
		(_box.get_node(check_name) as CheckBox).text = tr(TEXT_KEYS[check_name])
	(_box.get_node("Back") as Button).text = tr(TEXT_KEYS["Back"])


## Un botón por idioma, con su bandera y su nombre; el del idioma elegido queda marcado.
func _build_languages() -> void:
	for each: Dictionary in GameSettings.LANGUAGES:
		var button := Button.new()
		button.name = String(each["code"]).to_upper()
		button.text = each["name"]
		button.icon = load(each["flag"])
		button.toggle_mode = true
		button.button_group = _language_group
		button.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		button.add_theme_font_size_override(&"font_size", 22)
		button.set_meta(&"language", each["code"])
		button.pressed.connect(_on_language_pressed.bind(String(each["code"])))
		_language_buttons.add_child(button)


## Los botones de los idiomas, en orden.
func language_buttons() -> Array[Button]:
	var found: Array[Button] = []
	for child: Node in _language_buttons.get_children():
		found.append(child as Button)
	return found


## Muestra las opciones de `game_settings`, que se cambian ahí mismo. Con `with_language` (el menú principal), también el
## idioma.
func open(game_settings: GameSettings, with_language := false) -> void:
	settings = null
	_language_row.visible = with_language
	for button: Button in language_buttons():
		button.button_pressed = button.get_meta(&"language") == game_settings.current_language()
	for bus: StringName in GameSettings.BUSES:
		(_box.get_node(String(bus) + "/Slider") as HSlider).value = game_settings.volumes[bus] * 100.0
	_flashes.button_pressed = game_settings.reduce_flashes
	_camera.button_pressed = game_settings.still_camera
	_timers.button_pressed = game_settings.slow_timers
	_captions.button_pressed = game_settings.audio_captions
	_text_slider.value = game_settings.text_scale * 100.0
	# Recién ahora: así, mostrar los valores no cuenta como un cambio.
	settings = game_settings
	show()


func close() -> void:
	hide()
	closed.emit()


## Esc y el clic derecho cierran el panel.
func _gui_input(event: InputEvent) -> void:
	var mouse := event as InputEventMouseButton
	if mouse != null and mouse.pressed and mouse.button_index == MOUSE_BUTTON_RIGHT:
		close()
		accept_event()


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed(&"ui_cancel"):
		close()
		get_viewport().set_input_as_handled()


func _on_volume_changed(value: float, bus: StringName) -> void:
	if settings == null:
		return
	settings.volumes[bus] = value / 100.0
	settings.apply_audio()
	changed.emit(settings)


## Cambia el idioma al tiro: los textos de la pantalla se vuelven a escribir solos.
func _on_language_pressed(code: String) -> void:
	if settings == null or settings.language == code:
		return
	settings.language = code
	settings.apply_language()
	changed.emit(settings)


func _on_text_size_changed(value: float) -> void:
	if settings == null:
		return
	settings.text_scale = value / 100.0
	settings.apply_text()
	changed.emit(settings)


func _on_toggled(on: bool, check_name: String) -> void:
	if settings == null:
		return
	match check_name:
		"Flashes":
			settings.reduce_flashes = on
		"Camera":
			settings.still_camera = on
		"Timers":
			settings.slow_timers = on
		"Captions":
			settings.audio_captions = on
	changed.emit(settings)
