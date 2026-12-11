extends Node
## El juego de punta a punta (diseño §5), como autoload: el menú, las noches en orden desde la primera de la dificultad
## (la 1; el tutorial es aparte), el guardado (al comienzo de cada noche y al ganarla), el paso a la siguiente,
## reintentar una noche y volver al menú.
## Desde S21i, la partida tiene su dificultad, Normal o Difícil, que se elige al empezarla. Al ganar la noche 5, la
## dificultad queda terminada en el progreso, y así se desbloquea Difícil (decisiones de Benja, 11 de noviembre).
## También tiene las opciones del jugador (diseño §19), que se leen al empezar y se guardan al cambiarlas.
## Desde el 25-nov (decisión de Benja), el tutorial (la noche 0) es un modo aparte, que se elige primero en la lista de
## dificultades: no toca la partida guardada, al terminarlo queda marcado en el progreso y el menú vuelve a abrirse en la
## lista. Normal empieza en la noche 1, como las demás.
## Desde el 7-dic (pedido de Benja), al ganar una noche de la 1 a la 5 su nota queda en el progreso, si es la mejor que se
## sacó en esa noche y dificultad: es lo que muestra la Colección del menú.
## Desde el 10-dic (pedido de Benja), al ganar la noche 5 de cualquier dificultad, el botón de la victoria lleva a la
## cinemática final (docs/46) y, al terminar o saltarla, al menú.

const GameProgress := preload("res://scripts/core/game_progress.gd")
const GameSettings := preload("res://scripts/core/game_settings.gd")
const NightGrade := preload("res://scripts/core/night_grade.gd")
const NightState := preload("res://scripts/core/night_state.gd")
const SaveGame := preload("res://scripts/core/save_game.gd")
const DESK_SCENE := preload("res://scenes/desk/desk.tscn")

const CATALOG_PATH := "res://data/catalog.tres"
const MENU_SCENE := "res://scenes/menu/main_menu.tscn"
## La cinemática final y su reproductor (se cargan al ganar la última noche: pesan).
const CINEMATIC_PLAYER_SCENE := "res://scenes/cinematics/cinematic_player.tscn"
const FINAL_CINEMATIC_SCENE := "res://scenes/cinematics/final_cinematic.tscn"
const SAVE_PATH := "user://save.cfg"
const PROGRESS_PATH := "user://progress.cfg"
const SETTINGS_PATH := "user://settings.cfg"
## Al ganar la última noche, el juego termina (diseño §5).
const LAST_NIGHT := 5
## Con este id, el progreso guarda que se terminó el tutorial, junto a las dificultades terminadas.
const TUTORIAL_ID := &"tutorial"

var settings := GameSettings.new()
var save := SaveGame.new(SAVE_PATH)
var progress := GameProgress.new(PROGRESS_PATH)
## Todo el contenido: de aquí salen las dificultades.
var catalog: ContentCatalog = load(CATALOG_PATH)
## La dificultad de la partida en curso, o null antes de elegirla (se usa la de por defecto).
var difficulty: DifficultyData
## La noche que se está jugando.
var night_number := 0
## Se está jugando el tutorial: no se guarda nada de la partida.
var tutorial_mode := false
## El menú se abre en la lista de dificultades (al terminar el tutorial). El menú lo apaga al leerlo.
var menu_opens_choice := false
## Se ganó la última noche: al salir de la victoria se ve la cinemática final.
var finale_pending := false


func _ready() -> void:
	settings.read(SETTINGS_PATH)
	settings.apply_language()
	settings.apply_audio()
	settings.apply_text()


## Nueva partida en `chosen` (sin elegir, la de por defecto): empieza en su primera noche, la 1 (desde el 25-nov, el
## tutorial es aparte).
func new_game(chosen: DifficultyData = null) -> void:
	tutorial_mode = false
	difficulty = chosen if chosen != null else catalog.default_difficulty()
	start_night(difficulty.first_night)


## El tutorial: la noche 0 de la dificultad de por defecto, sin tocar la partida guardada.
func start_tutorial() -> void:
	tutorial_mode = true
	difficulty = catalog.default_difficulty()
	start_night(0)


## Ya se terminó el tutorial alguna vez.
func tutorial_done() -> bool:
	return progress.has_finished(TUTORIAL_ID)


## Continuar: vuelve a empezar la noche guardada, en su dificultad.
func continue_game() -> void:
	tutorial_mode = false
	difficulty = catalog.find_difficulty(save.stored_difficulty())
	start_night(continue_night())


## La noche que retoma Continuar, o -1 sin partida guardada. Una partida guardada en el tutorial (de antes del 25-nov)
## sigue en la primera noche de su dificultad.
func continue_night() -> int:
	if not save.has_game():
		return -1
	return maxi(save.stored_night(), catalog.find_difficulty(save.stored_difficulty()).first_night)


## Las dificultades que todavía no se pueden elegir: Difícil, mientras no se termine Normal (decisión de Benja, D1).
func locked_difficulties() -> Array[DifficultyData]:
	var locked: Array[DifficultyData] = []
	for each: DifficultyData in catalog.difficulties:
		if not progress.is_unlocked(each):
			locked.append(each)
	return locked


## Lo que muestra la Colección del menú: por id de dificultad, la mejor nota de cada noche, de la 1 a la LAST_NIGHT
## ("" si todavía no se ganó).
func collection_grades() -> Dictionary:
	var grades := {}
	for each: DifficultyData in catalog.difficulties:
		var row: Array[String] = []
		for night in range(1, LAST_NIGHT + 1):
			row.append(progress.best_grade(each.id, night))
		grades[each.id] = row
	return grades


## Las dificultades que se desbloquean al ganar la noche `number` de la partida: las que piden terminar esta dificultad
## y todavía estaban bloqueadas. Solo en la última noche.
func unlocked_by_winning(number: int) -> Array[DifficultyData]:
	var unlocked: Array[DifficultyData] = []
	if next_night_number(number) >= 0:
		return unlocked
	for each: DifficultyData in locked_difficulties():
		if each.unlocked_by == current_difficulty():
			unlocked.append(each)
	return unlocked


## La dificultad de la partida: la elegida o, si todavía no se eligió, la de por defecto.
func current_difficulty() -> DifficultyData:
	return difficulty if difficulty != null else catalog.default_difficulty()


func start_night(number: int) -> void:
	_show(prepare_night(number))


## Reintentar: la noche empieza de nuevo y se vuelve a generar (diseño §5).
func retry() -> void:
	start_night(night_number)


## Empieza la noche siguiente o, después de la última, muestra la cinemática final. Después del tutorial, vuelve al menú en la
## lista de dificultades.
func next_night() -> void:
	if tutorial_mode:
		go_to_menu()
		menu_opens_choice = true
		return
	var next := next_night_number(night_number)
	if next < 0:
		play_finale()
	else:
		start_night(next)


## Desde la victoria de la última noche, "Continuar" lleva a la cinemática final; en cualquier otro caso, al menú.
func leave_night() -> void:
	if finale_pending:
		play_finale()
	else:
		go_to_menu()


## La cinemática final, al terminar una partida en cualquier dificultad; al terminar o saltarla, vuelve al menú.
func play_finale() -> void:
	finale_pending = false
	_show(prepare_finale())


## Arma el reproductor con la cinemática final, que avisa al terminar para volver al menú.
func prepare_finale() -> Node:
	var player: Node = (load(CINEMATIC_PLAYER_SCENE) as PackedScene).instantiate()
	player.set(&"content", load(FINAL_CINEMATIC_SCENE))
	player.connect(&"finished", go_to_menu, CONNECT_ONE_SHOT)
	return player


func go_to_menu() -> void:
	tutorial_mode = false
	get_tree().paused = false
	get_tree().change_scene_to_file(MENU_SCENE)


func save_settings() -> void:
	settings.write(SETTINGS_PATH)


## La noche que sigue a `number`, o -1 si era la última.
func next_night_number(number: int) -> int:
	return number + 1 if number < LAST_NIGHT else -1


## Guarda la noche `number` con su dificultad (se guarda al comienzo, diseño §5; el tutorial no se guarda) y arma su
## escritorio, con las opciones del jugador y sus botones conectados: seguir, reintentar y volver al menú. Las opciones
## que se cambian en la pausa se guardan.
func prepare_night(number: int) -> Node:
	night_number = number
	finale_pending = false
	if not tutorial_mode:
		save.store(number, current_difficulty().id)
	var desk := DESK_SCENE.instantiate()
	desk.get_node("RequestManager").night_number = number
	desk.get_node("RequestManager").difficulty = current_difficulty()
	desk.unlocks_on_win = unlocked_by_winning(number)
	desk.ready.connect(func() -> void: desk.apply_settings(settings), CONNECT_ONE_SHOT)
	desk.next_night_requested.connect(next_night)
	desk.retry_requested.connect(retry)
	desk.menu_requested.connect(leave_night)
	desk.settings_changed.connect(func(_changed: GameSettings) -> void: save_settings())
	var night_manager := desk.get_node("NightManager")
	night_manager.night_ended.connect(func(ending: NightState.Ending, fatal_request: RefCounted) -> void:
		_on_night_ended(ending, fatal_request, night_manager.state()))
	if number == 0:
		desk.get_node("RequestManager").tutorial_finished.connect(_on_tutorial_finished)
	return desk


## Al ganar una noche se guarda la siguiente, para que "Continuar" no repita la noche ganada si el jugador vuelve al menú
## (observación 11 del primer testeo). Al ganar la última, el juego terminó: la partida se borra y la dificultad queda
## terminada en el progreso, y al salir de la victoria se ve la cinemática final. Con el estado de la noche (`state`),
## su nota queda en el progreso si es la mejor.
func _on_night_ended(ending: NightState.Ending, _fatal_request: RefCounted, state: NightState = null) -> void:
	if ending != NightState.Ending.WON or tutorial_mode:
		return
	if state != null and night_number >= 1:
		progress.record_grade(current_difficulty().id, night_number, NightGrade.letter_for(state))
	var next := next_night_number(night_number)
	if next < 0:
		save.clear()
		progress.mark_finished(current_difficulty().id)
		finale_pending = true
	else:
		save.store(next, current_difficulty().id)


## León se despidió en la noche 0: el tutorial terminó y queda en el progreso (desde ahí, la lista de dificultades ya
## no lo marca). La partida guardada no se toca.
func _on_tutorial_finished() -> void:
	progress.mark_finished(TUTORIAL_ID)


func _show(scene: Node) -> void:
	get_tree().paused = false
	get_tree().change_scene_to_node(scene)
