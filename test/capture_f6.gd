extends SceneTree
## Capturas de F6 (el juego en inglés) para revisar a ojo que ningún texto se salga ni quede cortado: la elección de
## idioma, el menú con su lista, la confirmación y las opciones con el idioma, el chat con preguntas y el cuaderno, las
## 7 páginas del cuaderno, las entradas del PC en sus estados, el mixer, el celular, la pausa con sus opciones, la
## llamada de la noche 1 y las pantallas del final (ganada, perdida con su explicación y la victoria). El tutorial y sus
## tarjetas los captura test/capture_plan95.gd con el mismo idioma. No es una prueba: corre con ventana.
## Uso: timeout 300 ~/tools/godot-wsl.sh --path "$PWD" -s res://test/capture_f6.gd -- /mnt/c/dev/capturas/f6 1280 720 en
## Guarda f6_<idioma>_<nombre>.png.

const DESK := preload("res://scenes/desk/desk.tscn")
const MENU := preload("res://scenes/menu/main_menu.tscn")
const LANGUAGE_SELECT := preload("res://scenes/menu/language_select.tscn")
const GameSettings := preload("res://scripts/core/game_settings.gd")
const NightState := preload("res://scripts/core/night_state.gd")

var _dir := ""
var _language := "en"
var _catalog: ContentCatalog


func _initialize() -> void:
	_capture.call_deferred()


func _capture() -> void:
	var args := OS.get_cmdline_user_args()
	_dir = args[0]
	DisplayServer.window_set_size(Vector2i(int(args[1]), int(args[2])))
	if args.size() > 3:
		_language = args[3]
	TranslationServer.set_locale(_language)
	_catalog = load("res://data/catalog.tres")
	await create_timer(0.4).timeout
	await _language_screen()
	await _menu()
	await _desk_night_1()
	await _endings()
	quit()


func _settings() -> GameSettings:
	var settings := GameSettings.new()
	settings.language = _language
	settings.still_camera = true
	settings.reduce_flashes = true
	return settings


func _language_screen() -> void:
	var screen := LANGUAGE_SELECT.instantiate()
	screen.use_game_state = false
	root.add_child(screen)
	await _save("language", 0.5)
	screen.free()


## El menú con una partida guardada en la noche 3 de Difícil, el tutorial terminado y Extremo bloqueado.
func _menu() -> void:
	var menu := MENU.instantiate()
	menu.use_game_state = false
	root.add_child(menu)
	var locked: Array[DifficultyData] = [_catalog.difficulties[2]]
	menu.setup(3, _settings(), _catalog.difficulties[1], _catalog.difficulties, locked, true, true)
	(menu.get_node("Center/Box/Continue") as Button).grab_focus()
	await _save("menu", 0.8)
	(menu.get_node("Center/Box/NewGame") as Button).pressed.emit()
	await _save("menu_choice", 0.3)
	(menu.get_node("Center/Box/Difficulty/Buttons/Start") as Button).pressed.emit()
	await _save("menu_confirm", 0.3)
	(menu.get_node("Center/Box/Confirm/Buttons/No") as Button).pressed.emit()
	(menu.get_node("Center/Box/Options") as Button).pressed.emit()
	await _save("menu_options", 0.3)
	menu.free()


## La noche 1: la llamada del comienzo, el chat con las preguntas y el cuaderno, las 7 páginas, las entradas del PC en
## sus estados, el mixer, el celular y la pausa con sus opciones.
func _desk_night_1() -> void:
	var desk := DESK.instantiate()
	var manager := desk.get_node("RequestManager")
	manager.night_number = 1
	manager.requests_arrive = false
	manager.random_seed = 21
	root.add_child(desk)
	var settings := _settings()
	desk.apply_settings(settings)
	var night := desk.get_node("NightManager")
	night.set_process(false)
	for step in 120:
		night.advance(0.1)
	desk.get_node("DeskPlane/Entries").get_child(0).pressed.emit()
	# La llamada se abre en el cuadro siguiente; después, la historia avanza.
	await process_frame
	await process_frame
	for step in 150:
		night.advance(0.1)
	await _save("call", 6.0)
	desk.close_panels()
	manager.story = null
	manager.call_opened()
	var request: RefCounted = manager.start_request(0)
	desk.get_node("DeskPlane/Entries").get_child(0).pressed.emit()
	manager.ask(0, ClueCategory.Kind.SIGHT)
	manager.ask(0, ClueCategory.Kind.SOUND)
	desk._on_entity_page_requested(0, request.entity)
	await _save("chat", 9.0)
	for entity: EntityData in _catalog.known_entities(5, _catalog.default_difficulty()):
		desk._on_entity_page_requested(0, entity)
		await _save("notebook_" + String(entity.id), 0.4)
	desk.close_panels()
	var state: NightState = manager.state
	state.friends[1].stun_left = 12.0
	state.friends[2].unconscious = true
	await _save("entries", 0.4)
	state.friends[1].stun_left = 0.0
	state.friends[2].unconscious = false
	state.friends[2].signal_level = 0.0
	await _save("entries_offline", 0.4)
	state.friends[2].signal_level = 100.0
	desk.open_mixer_for(1)
	await _save("mixer_listen", 1.6)
	await _save("mixer_countdown", 2.4)
	await _save("mixer_turn", 1.2)
	desk.close_modes()
	desk.open_phone()
	await _save("phone", 1.0)
	desk.close_modes()
	desk.pause()
	await _save("pause", 0.4)
	desk.get_node("Overlay/PauseMenu/OptionsPanel").open(settings)
	await _save("pause_options", 0.4)
	paused = false
	desk.free()


## Las pantallas del final: la noche ganada, la perdida con la explicación de lo que pasó y la victoria de la noche 5.
func _endings() -> void:
	var desk := DESK.instantiate()
	var manager := desk.get_node("RequestManager")
	manager.night_number = 1
	manager.requests_arrive = false
	manager.random_seed = 5
	root.add_child(desk)
	desk.get_node("NightManager").set_process(false)
	var screen: Control = desk.get_node("Overlay/EndScreen")
	var state: NightState = manager.state
	state.videos.received = 3
	state.asked = 7
	state.waited = 7 * 19.0
	state.elapsed = 412.0
	var request: RefCounted = manager.start_request(1)
	request.chosen_action = request.entity.actions[3]
	request.answered_by_player = true
	desk._on_night_ended(NightState.Ending.FRIEND_DIED, request)
	await _save("lost", 3.0)
	screen.hide()
	desk._on_night_ended(NightState.Ending.WON, null)
	await create_timer(0.3).timeout
	screen.skip_reveal()
	await _save("won", 1.0)
	screen.hide()
	manager.night_number = 5
	var unlocked: Array[DifficultyData] = [_catalog.difficulties[1]]
	desk.unlocks_on_win = unlocked
	desk._on_night_ended(NightState.Ending.WON, null)
	await create_timer(0.3).timeout
	screen.skip_reveal()
	await _save("victory", 1.0)
	desk.free()


func _save(capture_name: String, wait: float) -> void:
	await create_timer(wait, true).timeout
	await RenderingServer.frame_post_draw
	var path := _dir.path_join("f6_%s_%s.png" % [_language, capture_name])
	root.get_texture().get_image().save_png(path)
	print("Captura guardada en ", path)
