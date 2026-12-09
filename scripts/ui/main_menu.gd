extends Control
## El menú principal (diseño §5): Continuar (solo si hay una partida guardada), Nueva partida, Opciones y Salir.
## Desde S21i, Nueva partida pide elegir la dificultad (docs/26 §3.5): Normal viene marcada, y Difícil sale con un candado
## mientras no se termine Normal. Con una partida guardada, después de elegir pide confirmar, porque la borra. Continuar
## dice la noche y la dificultad de la partida guardada. Lo atiende GameState.
## Desde el 25-nov (decisión de Benja), el tutorial es un modo aparte: es la primera opción de la lista, viene marcada
## mientras no se haya terminado, no pide confirmar (no toca la partida guardada) y, al terminarlo, el menú vuelve a abrirse
## en esta lista.
## Desde el 27-nov (pedido de Benja), el viento también sopla en el menú, y la primera ráfaga empieza al abrirlo.
## Desde el 27-nov (pedido de Benja, S21x), el fondo se ve como una cinta VHS vieja, con glitches y algo que respira cerca
## de la ventana (MenuVhs, el nodo Vhs).
## Desde el 30-nov (pedido de Benja, S22), el fondo es el arte del título (scenes/menu/title_art.tscn, que trae el viento
## de siempre), con el logo de Benja a ×3 arriba y los botones flotando sin marco, en ámbar, entre el logo y el PC.
## Continuar dice solo "Continuar": la noche y la dificultad aparecen a su derecha al pasar el mouse o al tener el foco.
## Desde F6 (30-nov), las Opciones del menú traen el idioma: al cambiarlo, el menú vuelve a escribir sus textos al tiro.
## Desde el 7-dic (pedido de Benja), Colección, entre Nueva partida y Opciones, muestra el medallón de la mejor nota de
## cada noche en cada dificultad (CollectionView); mientras está abierta, el logo y los botones se esconden.

signal continue_pressed
## Se eligió empezar una partida nueva en `difficulty`.
signal new_game_pressed(difficulty: DifficultyData)
## Se eligió el tutorial.
signal tutorial_pressed
signal quit_pressed
## Cambió una opción: hay que guardarla.
signal settings_changed(settings: GameSettings)

const GameSettings := preload("res://scripts/core/game_settings.gd")
const PixelText := preload("res://scripts/ui/pixel_text.gd")

## Los textos (ui.csv), por el nombre de su nodo. MENU_CONTINUE_INFO lleva {night}.
const TEXT_KEYS := {
	"Continue": "MENU_CONTINUE",
	"ContinueInfo": "MENU_CONTINUE_INFO",
	"NewGame": "MENU_NEW_GAME",
	"Collection": "MENU_COLLECTION",
	"Tutorial": "MENU_TUTORIAL",
	"Options": "MENU_OPTIONS",
	"Quit": "MENU_QUIT",
	"Question": "MENU_CONFIRM_NEW",
	"Yes": "MENU_YES",
	"No": "MENU_NO",
	"DifficultyTitle": "MENU_DIFFICULTY_TITLE",
	"Locked": "MENU_LOCKED",
	"Start": "MENU_START",
	"Back": "MENU_BACK",
}
## Lo que separa la noche de la dificultad junto a Continuar: "Noche 3 · Normal".
const DIFFICULTY_SEPARATOR := " · "
## Cuántos píxeles a la derecha de Continuar va la noche guardada.
const CONTINUE_INFO_GAP := 22.0
## El candado de una dificultad bloqueada (art/ui/, pixel art de Claude), del tamaño que lo deja nítido junto a su letra.
const LOCK_ICON := preload("res://art/ui/menu_lock.png")
const LOCK_PIXELS := 11
const OPTION_FONT_SIZE := 22
const INFO_FONT_SIZE := 11
## La descripción de una dificultad bloqueada dice qué falta, en ámbar.
const LOCKED_COLOR := Color(0.95, 0.72, 0.3, 1)

## Con false (en las pruebas), el menú no se conecta a GameState: solo avisa con sus señales.
@export var use_game_state := true

var _settings := GameSettings.new()

@onready var _continue: Button = $Center/Box/Continue
@onready var _continue_info: Label = $Center/Box/Continue/ContinueInfo
@onready var _new_game: Button = $Center/Box/NewGame
@onready var _options_button: Button = $Center/Box/Options
@onready var _collection_button: Button = $Center/Box/Collection
@onready var _collection: Control = $CollectionView
@onready var _logo: Control = $Logo
@onready var _center: Control = $Center
@onready var _quit: Button = $Center/Box/Quit
@onready var _confirm: Control = $Center/Box/Confirm
@onready var _choice: Control = $Center/Box/Difficulty
@onready var _choice_options: VBoxContainer = $Center/Box/Difficulty/Options
@onready var _options: Control = $OptionsPanel
@onready var _vhs: ColorRect = $Vhs

## La noche guardada, o -1 si no hay partida.
var _saved_night := -1
## Las dificultades que se pueden elegir, con su botón, en orden.
var _difficulties: Array[DifficultyData] = []
var _difficulty_buttons: Array[Button] = []
var _group := ButtonGroup.new()
## El botón del tutorial, primero en la lista (null si la lista no lo lleva), y si ya se terminó.
var _tutorial_button: Button
var _tutorial_done := false
## La dificultad elegida, que espera la confirmación.
var _chosen: DifficultyData
## El mouse está sobre Continuar.
var _continue_hovered := false
## Lo que recibió setup(), para volver a escribir la noche guardada y la lista al cambiar el idioma.
var _saved_difficulty: DifficultyData
var _all_difficulties: Array[DifficultyData] = []
var _locked: Array[DifficultyData] = []
var _with_tutorial := false
## La nota de cada noche, por id de dificultad (GameState.collection_grades), y cuántas noches tiene cada una.
var _grades: Dictionary = {}
var _nights := 5


func _ready() -> void:
	# El nombre del juego en la ventana (decisión de Benja, 27-nov). No se cambia application/config/name porque
	# movería la carpeta user:// (el guardado y las opciones).
	get_window().title = "KALKU"
	_vhs.setup()
	_quit.visible = _can_quit()
	var yes := _confirm.get_node("Buttons/Yes") as Button
	var no := _confirm.get_node("Buttons/No") as Button
	var start := _choice.get_node("Buttons/Start") as Button
	var back := _choice.get_node("Buttons/Back") as Button
	_apply_texts()
	_confirm.hide()
	_choice.hide()
	_continue.pressed.connect(continue_pressed.emit)
	_continue.mouse_entered.connect(_set_continue_hovered.bind(true))
	_continue.mouse_exited.connect(_set_continue_hovered.bind(false))
	_continue.focus_entered.connect(_update_continue_info)
	_continue.focus_exited.connect(_update_continue_info)
	_new_game.pressed.connect(_show_choice)
	_options_button.pressed.connect(func() -> void: _options.open(_settings, true))
	_collection_button.pressed.connect(_show_collection)
	_collection.closed.connect(_hide_collection)
	_quit.pressed.connect(quit_pressed.emit)
	start.pressed.connect(_on_start_pressed)
	back.pressed.connect(_show_main)
	yes.pressed.connect(func() -> void: new_game_pressed.emit(_chosen))
	no.pressed.connect(_show_main)
	_options.changed.connect(settings_changed.emit)
	_options.changed.connect(func(changed: GameSettings) -> void: _vhs.reduce_flashes = changed.reduce_flashes)
	if use_game_state:
		var game := get_node("/root/GameState")
		setup(game.continue_night(), game.settings, game.catalog.find_difficulty(game.save.stored_difficulty()),
				game.catalog.difficulties, game.locked_difficulties(), true, game.tutorial_done())
		set_collection(game.collection_grades(), game.LAST_NIGHT)
		continue_pressed.connect(game.continue_game)
		new_game_pressed.connect(game.new_game)
		tutorial_pressed.connect(game.start_tutorial)
		# Al terminar el tutorial, el menú vuelve a la elección de dificultad.
		if game.menu_opens_choice:
			game.menu_opens_choice = false
			_show_choice()
		quit_pressed.connect(get_tree().quit)
		settings_changed.connect(func(_settings_changed: GameSettings) -> void: game.save_settings())
	else:
		setup(-1, _settings)


## Al cambiar el idioma en las Opciones, el menú vuelve a escribir sus textos, la noche guardada y la lista de
## dificultades.
func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and is_node_ready():
		_apply_texts()
		_refresh_saved()


## Los textos fijos del menú, en el idioma de ahora.
func _apply_texts() -> void:
	_continue.text = tr(TEXT_KEYS["Continue"])
	_new_game.text = tr(TEXT_KEYS["NewGame"])
	_options_button.text = tr(TEXT_KEYS["Options"])
	_collection_button.text = tr(TEXT_KEYS["Collection"])
	_quit.text = tr(TEXT_KEYS["Quit"])
	(_confirm.get_node("Question") as Label).text = tr(TEXT_KEYS["Question"])
	(_confirm.get_node("Buttons/Yes") as Button).text = tr(TEXT_KEYS["Yes"])
	(_confirm.get_node("Buttons/No") as Button).text = tr(TEXT_KEYS["No"])
	(_choice.get_node("Title") as Label).text = tr(TEXT_KEYS["DifficultyTitle"])
	(_choice.get_node("Buttons/Start") as Button).text = tr(TEXT_KEYS["Start"])
	(_choice.get_node("Buttons/Back") as Button).text = tr(TEXT_KEYS["Back"])


## La cinta VHS. El viento lo lleva el arte del título (TitleArt), como antes el menú: las cortinas siempre abiertas y nada
## que escuchar encima.
func _process(delta: float) -> void:
	_vhs.advance(delta)


## Muestra Continuar si hay una partida guardada (`saved_night`, o -1, en `saved_difficulty`), usa `settings` en las
## opciones y arma la elección con `difficulties`, de las que `locked` todavía no se pueden elegir. Con `with_tutorial`,
## la lista empieza con el tutorial, que viene marcado mientras no esté `tutorial_done`.
func setup(saved_night: int, settings: GameSettings, saved_difficulty: DifficultyData = null,
		difficulties: Array[DifficultyData] = [], locked: Array[DifficultyData] = [], with_tutorial := false,
		tutorial_done := false) -> void:
	_saved_night = saved_night
	_settings = settings
	_vhs.reduce_flashes = settings.reduce_flashes
	_tutorial_done = tutorial_done
	_continue.visible = saved_night >= 0
	_saved_difficulty = saved_difficulty
	_all_difficulties = difficulties.duplicate()
	_locked = locked.duplicate()
	_with_tutorial = with_tutorial
	_refresh_saved()


## Las notas que muestra la Colección: por id de dificultad, un Array con la nota de cada una de sus `nights` noches
## ("" sin medallón).
func set_collection(grades: Dictionary, nights: int) -> void:
	_grades = grades
	_nights = nights


## Abre la Colección y esconde el logo y los botones, que la taparían.
func _show_collection() -> void:
	_logo.hide()
	_center.hide()
	_collection.open(_all_difficulties, _locked, _grades, _nights)


## Al cerrar la Colección vuelven el logo y los botones, con el foco en Colección.
func _hide_collection() -> void:
	_logo.show()
	_center.show()
	_collection_button.grab_focus()


## La noche guardada junto a Continuar y la lista de dificultades, en el idioma de ahora. La opción marcada se conserva.
func _refresh_saved() -> void:
	_continue_info.text = tr(TEXT_KEYS["ContinueInfo"]).format({"night": _saved_night})
	if _saved_difficulty != null:
		_continue_info.text += DIFFICULTY_SEPARATOR + tr(_saved_difficulty.name_key)
	var marked := -1
	var options: Array[Button] = _option_buttons()
	for index in options.size():
		if options[index].button_pressed:
			marked = index
	_build_choice(_all_difficulties, _locked, _with_tutorial)
	options = _option_buttons()
	if marked >= 0 and marked < options.size() and not options[marked].disabled:
		options[marked].button_pressed = true
	_update_continue_info()


## Las opciones de la lista, en orden: el tutorial (si va) y las dificultades.
func _option_buttons() -> Array[Button]:
	var options: Array[Button] = []
	if _tutorial_button != null:
		options.append(_tutorial_button)
	options.append_array(_difficulty_buttons)
	return options


## La noche guardada se ve a la derecha de Continuar mientras el mouse está encima o tiene el foco (pedido de Benja,
## 30-nov).
func continue_info_shown() -> bool:
	return _continue_info.visible


func _set_continue_hovered(hovered: bool) -> void:
	_continue_hovered = hovered
	_update_continue_info()


func _update_continue_info() -> void:
	_continue_info.visible = _continue.is_visible_in_tree() and (_continue_hovered or _continue.has_focus())
	_continue_info.reset_size()
	_continue_info.position = Vector2(_continue.size.x + CONTINUE_INFO_GAP,
			roundf((_continue.size.y - _continue_info.size.y) / 2.0))


## Una opción por dificultad, con su descripción debajo. La marcada se ve iluminada (como al pasar el mouse), y una
## bloqueada, hundida: no se puede elegir, lleva el candado y dice, en ámbar, qué dificultad hay que terminar.
func _build_choice(difficulties: Array[DifficultyData], locked: Array[DifficultyData], with_tutorial := false) -> void:
	for child: Node in _choice_options.get_children():
		_choice_options.remove_child(child)
		child.queue_free()
	_difficulties = difficulties.duplicate()
	_difficulty_buttons.clear()
	_tutorial_button = null
	if with_tutorial:
		_tutorial_button = _add_option(tr(TEXT_KEYS["Tutorial"]), false)
	for difficulty: DifficultyData in difficulties:
		var is_locked := locked.has(difficulty)
		var button := _add_option(tr(difficulty.name_key), is_locked)
		_difficulty_buttons.append(button)
		if is_locked and difficulty.unlocked_by != null:
			var lock := Label.new()
			lock.text = tr(TEXT_KEYS["Locked"]).format({"difficulty": tr(difficulty.unlocked_by.name_key)})
			lock.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			lock.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			lock.custom_minimum_size = Vector2(440, 0)
			lock.add_theme_font_size_override(&"font_size", INFO_FONT_SIZE)
			lock.add_theme_color_override(&"font_color", LOCKED_COLOR)
			_choice_options.add_child(lock)


## Una opción de la lista: el botón con `text`. Una bloqueada lleva el candado. Desde el 25-nov no lleva descripción
## (pedido de Benja).
func _add_option(text: String, is_locked: bool) -> Button:
	# El estilo del tema de la columna (title_menu_theme): la marcada se ve como al pasar el mouse.
	var marked := _choice_options.get_theme_stylebox(&"hover", &"Button")
	var marked_color := _choice_options.get_theme_color(&"font_hover_color", &"Button")
	var button := Button.new()
	button.toggle_mode = true
	button.button_group = _group
	button.text = text
	button.disabled = is_locked
	button.add_theme_font_size_override(&"font_size", OPTION_FONT_SIZE)
	button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	for state: StringName in [&"pressed", &"hover_pressed"]:
		button.add_theme_stylebox_override(state, marked)
	for state: StringName in [&"font_pressed_color", &"font_hover_pressed_color"]:
		button.add_theme_color_override(state, marked_color)
	if is_locked:
		button.icon = LOCK_ICON
		button.expand_icon = true
		button.add_theme_constant_override(&"icon_max_width",
				PixelText.icon_size_for(LOCK_PIXELS, PixelText.size(OPTION_FONT_SIZE)))
	_choice_options.add_child(button)
	return button


## Nueva partida: esconde los botones del menú y muestra la elección. Viene marcado el tutorial mientras no se haya
## terminado y, si no, la primera dificultad libre (Normal).
func _show_choice() -> void:
	_set_main_visible(false)
	_confirm.hide()
	_choice.show()
	var candidates: Array[Button] = []
	if _tutorial_button != null and not _tutorial_done:
		candidates.append(_tutorial_button)
	candidates.append_array(_difficulty_buttons)
	for button: Button in candidates:
		if not button.disabled:
			button.button_pressed = true
			button.grab_focus()
			break


## Vuelve a los botones del menú, desde la elección o desde la confirmación.
func _show_main() -> void:
	_choice.hide()
	_confirm.hide()
	_set_main_visible(true)
	_continue.visible = _saved_night >= 0


func _set_main_visible(shown: bool) -> void:
	for button: Button in [_continue, _new_game, _collection_button, _options_button]:
		button.visible = shown
	_quit.visible = shown and _can_quit()
	_update_continue_info()


## En el navegador no se puede cerrar el juego desde adentro: la pestaña la cierra el jugador.
func _can_quit() -> bool:
	return not OS.has_feature("web")


## Empezar con la dificultad marcada: sin partida guardada, al tiro; con una, primero pregunta, porque se borra.
func _on_start_pressed() -> void:
	# El tutorial no toca la partida guardada: empieza sin preguntar.
	if _tutorial_button != null and _tutorial_button.button_pressed:
		tutorial_pressed.emit()
		return
	_chosen = _marked_difficulty()
	if _chosen == null:
		return
	if _saved_night < 0:
		new_game_pressed.emit(_chosen)
	else:
		_choice.hide()
		_confirm.show()


func _marked_difficulty() -> DifficultyData:
	for index in _difficulty_buttons.size():
		if _difficulty_buttons[index].button_pressed:
			return _difficulties[index]
	return null
