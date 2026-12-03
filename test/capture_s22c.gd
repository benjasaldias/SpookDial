extends SceneTree
## Capturas del Plan 9.13 (S22, 3-dic; docs/42) para revisarlas a ojo: el tutorial en 3 rondas, con "primera" en rojo,
## las correcciones que se reemplazan, la ronda de Agustín y la de León con la calavera, y la estática de aviso y la de
## siempre. No es una prueba: corre con ventana.
## Uso: timeout 400 ~/tools/godot-wsl.sh --path "$PWD" -s res://test/capture_s22c.gd -- /mnt/c/dev/capturas/s22c [en]
## Guarda s22c_<nombre>.png (con un idioma, s22c_en_<nombre>.png).

const DESK := preload("res://scenes/desk/desk.tscn")
const ChatMessage := preload("res://scripts/core/chat_message.gd")
const GameSettings := preload("res://scripts/core/game_settings.gd")
const TutorialChat := preload("res://scripts/core/tutorial_chat.gd")

## El tiempo pasa más rápido entre capturas, para no esperar los minutos del tutorial.
const SPEED := 4.0

var _dir := ""
var _language := ""


func _initialize() -> void:
	_capture.call_deferred()


func _capture() -> void:
	var args := OS.get_cmdline_user_args()
	_dir = args[0]
	DirAccess.make_dir_recursive_absolute(_dir)
	if args.size() > 1:
		_language = args[1]
		TranslationServer.set_locale(_language)
	DisplayServer.window_set_size(Vector2i(1280, 720))
	await create_timer(0.4).timeout
	await _tutorial()
	await _static()
	quit()


func _desk(night_number: int) -> Node2D:
	var desk := DESK.instantiate()
	desk.get_node("RequestManager").night_number = night_number
	desk.get_node("RequestManager").random_seed = 21
	desk.get_node("RequestManager").requests_arrive = night_number == 0
	root.add_child(desk)
	var settings := GameSettings.new()
	settings.still_camera = true
	# Con "Reducir destellos" los bordes quedan fijos: así se ven en la captura.
	settings.reduce_flashes = true
	desk.apply_settings(settings)
	return desk


## El tutorial hasta la calavera de la ronda 3, con una captura en cada momento nuevo.
func _tutorial() -> void:
	var desk := _desk(0)
	var manager: Node = desk.get_node("RequestManager")
	var chat: Control = desk.get_node("UI/ChatPanel")
	Engine.time_scale = SPEED
	await _until(func() -> bool: return manager.requests[0] != null)
	desk.get_node("DeskPlane/Entries/EntryLeon").pressed.emit()
	var request: RefCounted = manager.requests[0]
	# La ronda 1, como antes, hasta la página.
	await _until(func() -> bool: return _idle(manager, chat))
	chat._question_buttons[ClueCategory.Kind.SIGHT].pressed.emit()
	await _until(func() -> bool: return _idle(manager, chat))
	manager.click_clue(_last_of(chat, 0, request), &"glasses")
	await _until(func() -> bool: return _idle(manager, chat))
	chat._question_buttons[ClueCategory.Kind.SOUND].pressed.emit()
	await _until(func() -> bool: return _idle(manager, chat))
	manager.tutorial_audio_played(0, _last_of(chat, 0, request).audio)
	await _until(func() -> bool: return _idle(manager, chat))
	chat._question_buttons[ClueCategory.Kind.ENVIRONMENT].pressed.emit()
	await _until(func() -> bool: return _idle(manager, chat))
	manager.click_clue(_last_of(chat, 0, request), &"bad_smell")
	await _until(func() -> bool: return manager.tutorial_wants(TutorialChat.Focus.ENTITY_NAME) and _idle(manager, chat))
	(chat.get_node("%EntityName") as Button).pressed.emit()
	await _until(func() -> bool: return manager.tutorial_wants(TutorialChat.Focus.ANSWERS) and _idle(manager, chat))
	await _save("01_primera_en_rojo")
	await _answer(manager, chat, 0, &"pizza")
	await _save("02_error_ronda_1")
	await _answer(manager, chat, 0, &"deodorant")
	await _save("03_error_reemplazado")
	manager.answer(0, request.entity.find_action(&"joke"))
	await _until(func() -> bool: return manager.tutorial_wants(TutorialChat.Focus.HELPER_ENTRY))
	desk.close_panels()
	await _save("04_entrada_de_agustin")
	# La ronda 2, en el chat de Agustín.
	desk.get_node("DeskPlane/Entries/EntryAgustin").pressed.emit()
	await _until(func() -> bool: return manager.tutorial_wants(TutorialChat.Focus.ENTITY_NAME) and _idle(manager, chat))
	await _save("05_agustin_pide_la_pagina")
	(chat.get_node("%EntityName") as Button).pressed.emit()
	await _ask_round(manager, chat)
	await _save("06_agustin_hojas")
	await _answer(manager, chat, 2, &"joke")
	await _save("07_agustin_corrige")
	manager.answer(2, manager.requests[2].entity.find_action(&"deodorant"))
	await _until(func() -> bool: return manager.tutorial_wants(TutorialChat.Focus.GUIDE_ENTRY))
	await _save("08_vuelve_con_leon")
	# La ronda 3, de nuevo con León, y la calavera.
	desk.get_node("DeskPlane/Entries/EntryLeon").pressed.emit()
	await _until(func() -> bool: return manager.tutorial_wants(TutorialChat.Focus.ENTITY_NAME) and _idle(manager, chat))
	await _save("09_leon_ronda_3")
	(chat.get_node("%EntityName") as Button).pressed.emit()
	await _ask_round(manager, chat)
	manager.answer(0, manager.requests[0].entity.find_action(&"pizza"))
	await _until(func() -> bool: return manager.tutorial_chat.step == TutorialChat.Step.WORST and _idle(manager, chat))
	await _save("10_leon_pide_la_calavera")
	await _answer(manager, chat, 0, &"hide_glasses")
	await _save("11_calavera_de_otra_fila")
	desk.queue_free()
	await process_frame
	Engine.time_scale = 1.0


## Las preguntas de una ronda que llega identificada: qué ve, qué oye y el audio, hasta que pide responder.
func _ask_round(manager: Node, chat: Control) -> void:
	var friend: int = chat.selected_friend
	await _until(func() -> bool: return manager.tutorial_wants(TutorialChat.Focus.ASK_SIGHT) and _idle(manager, chat))
	chat._question_buttons[ClueCategory.Kind.SIGHT].pressed.emit()
	await _until(func() -> bool: return manager.tutorial_wants(TutorialChat.Focus.ASK_SOUND) and _idle(manager, chat))
	chat._question_buttons[ClueCategory.Kind.SOUND].pressed.emit()
	await _until(func() -> bool: return manager.tutorial_wants(TutorialChat.Focus.AUDIO) and _idle(manager, chat))
	manager.tutorial_audio_played(friend, _last_of(chat, friend, manager.requests[friend]).audio)
	await _until(func() -> bool: return manager.tutorial_wants(TutorialChat.Focus.ANSWERS) and _idle(manager, chat))


## Responde `action_id` y espera la corrección.
func _answer(manager: Node, chat: Control, friend: int, action_id: StringName) -> void:
	manager.answer(friend, manager.requests[friend].entity.find_action(action_id))
	await create_timer(0.3 * Engine.time_scale, true).timeout
	await _until(func() -> bool: return _idle(manager, chat))


## La estática en la noche 3: León con la señal en 60 (el aviso, solo relleno) y Gonzalo en 40 (cualquier palabra).
func _static() -> void:
	var desk := _desk(3)
	var manager: Node = desk.get_node("RequestManager")
	var chat: Control = desk.get_node("UI/ChatPanel")
	manager.call_opened()
	for index in 3:
		manager.state.friends[index].signal_decay_interval = 0.0
	manager.state.friends[0].signal_level = 60.0
	manager.state.friends[1].signal_level = 40.0
	manager.start_request(0)
	manager.start_request(1)
	await process_frame
	for friend: int in [0, 1]:
		var entry := "DeskPlane/Entries/EntryLeon" if friend == 0 else "DeskPlane/Entries/EntryGonzalo"
		desk.get_node(entry).pressed.emit()
		await process_frame
		for category: ClueCategory.Kind in [ClueCategory.Kind.SIGHT, ClueCategory.Kind.SOUND, ClueCategory.Kind.ENVIRONMENT]:
			manager.ask(friend, category)
		await _until(func() -> bool: return _idle(manager, chat), 30.0)
		await _save("12_estatica_aviso_60" if friend == 0 else "13_estatica_40")
	desk.queue_free()


func _last_of(chat: Control, friend: int, request: RefCounted) -> ChatMessage:
	var found: ChatMessage
	for view: Node in chat.message_views(friend):
		if view.message.request == request and view.message.sender == ChatMessage.Sender.FRIEND:
			found = view.message
	return found


func _idle(manager: Node, chat: Control) -> bool:
	if manager.tutorial_chat != null and manager.tutorial_busy():
		return false
	var views: Array = chat.message_views(chat.selected_friend)
	return views.is_empty() or views[-1].is_done()


func _until(done: Callable, seconds := 90.0) -> void:
	var waited := 0.0
	while not done.call() and waited < seconds:
		await process_frame
		waited += 1.0 / 60.0
	if not done.call():
		push_error("Captura: no se cumplió la condición a tiempo")


func _save(capture_name: String, wait := 0.5) -> void:
	await create_timer(wait * Engine.time_scale, true).timeout
	await RenderingServer.frame_post_draw
	var path := _dir.path_join("s22c_%s%s.png" % [_language + "_" if not _language.is_empty() else "", capture_name])
	root.get_texture().get_image().save_png(path)
	print("Captura guardada en ", path)
