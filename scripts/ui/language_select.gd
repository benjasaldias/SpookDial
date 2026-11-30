extends Control
## La elección de idioma (pedido de Benja, F6): la primera vez que se abre el juego, antes del menú, una pantalla negra
## con "Language" en ámbar y la lista de los idiomas, uno bajo otro, cada uno con su nombre en su propio idioma y su
## bandera (la de EE. UU. para el inglés y la chilena para el español). Al elegir, el idioma se guarda en las opciones y
## se abre el menú. Si ya se eligió, pasa directo al menú: es la escena principal del proyecto. Después, el idioma se
## cambia en las Opciones del menú principal.

## Se eligió un idioma (su código, como "en").
signal language_chosen(code: String)

const GameSettings := preload("res://scripts/core/game_settings.gd")
const MENU_SCENE := "res://scenes/menu/main_menu.tscn"
## Lo único escrito además de los nombres: igual en todos los idiomas (pedido de Benja).
const TITLE_TEXT := "Language"
const OPTION_FONT_SIZE := 22
## Los píxeles entre la bandera y el nombre.
const FLAG_GAP := 14

## Con false (en las pruebas), no se conecta a GameState: solo avisa con su señal.
@export var use_game_state := true

@onready var _title: Label = $Center/Box/Title
@onready var _list: VBoxContainer = $Center/Box/List


func _ready() -> void:
	get_window().title = "KALKU"
	_title.text = TITLE_TEXT
	if use_game_state:
		var game := get_node("/root/GameState")
		if game.settings.has_language():
			_open_menu.call_deferred()
			return
		language_chosen.connect(_on_language_chosen)
	_build()


## Los botones de la lista, en el orden de GameSettings.LANGUAGES.
func buttons() -> Array[Button]:
	var found: Array[Button] = []
	for child: Node in _list.get_children():
		if child is Button:
			found.append(child)
	return found


## Un botón por idioma, con su bandera a la izquierda. El primero queda con el foco, para elegir con el teclado.
func _build() -> void:
	for each: Dictionary in GameSettings.LANGUAGES:
		var button := Button.new()
		button.name = String(each["code"]).to_upper()
		button.text = each["name"]
		button.icon = load(each["flag"])
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		button.add_theme_font_size_override(&"font_size", OPTION_FONT_SIZE)
		button.add_theme_constant_override(&"h_separation", FLAG_GAP)
		button.pressed.connect(language_chosen.emit.bind(each["code"]))
		_list.add_child(button)
	var first := buttons()
	if not first.is_empty():
		first[0].grab_focus()


func _on_language_chosen(code: String) -> void:
	var game := get_node("/root/GameState")
	game.settings.language = code
	game.settings.apply_language()
	game.save_settings()
	_open_menu()


func _open_menu() -> void:
	get_tree().change_scene_to_file(MENU_SCENE)
