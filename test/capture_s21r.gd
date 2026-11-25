extends SceneTree
## Capturas de S21r (docs/37) para revisar a ojo: la página del Imbunche con la lápida de la acción letal, el chat con la
## estática de la interferencia breve de la noche 4 y la llamada que vuelve de golpe. No es una prueba: corre con ventana.
## Uso: timeout 150 ~/tools/godot-wsl.sh --path "$PWD" -s res://test/capture_s21r.gd -- <carpeta de Windows o de Godot>
## Guarda s21r_imbunche.png, s21r_interferencia.png y s21r_llamada.png en esa carpeta.

const DESK := preload("res://scenes/desk/desk.tscn")
const StoryRunner := preload("res://scripts/core/story_runner.gd")


func _initialize() -> void:
	_capture.call_deferred()


func _capture() -> void:
	var desk := DESK.instantiate()
	var manager := desk.get_node("RequestManager")
	manager.night_number = 4
	manager.requests_arrive = false
	root.add_child(desk)
	# La noche queda quieta: las capturas arman a mano lo que se ve.
	manager.set_process(false)
	var folder: String = OS.get_cmdline_user_args()[0]
	var chat: Control = desk.get_node("UI/ChatPanel")
	# La página del Imbunche, con la lápida en sus 4 filas.
	for entity: EntityData in manager.catalog.all_entities():
		if entity.id == &"imbunche":
			chat.entity_page_requested.emit(0, entity)
	await _save(folder, "s21r_imbunche.png")
	# La interferencia: la estática sobre el chat de León, después de "No bajen".
	manager.call_opened()
	manager.story.together = false
	chat.open_for(0)
	var no := StoryRunner.Item.new(StoryRunner.Command.LINE, 0, "STORY_N4_LIE_ASK")
	manager._do_story(no)
	manager.message_added.emit(0, manager.MessageBuilder.line(manager.ChatMessage.Sender.PLAYER, "STORY_N4_LIE_NO", tr))
	var jam := StoryRunner.Item.new(StoryRunner.Command.INTERFERENCE, -1, "")
	jam.seconds = 30.0
	manager._do_story(jam)
	await _save(folder, "s21r_interferencia.png")
	# La llamada vuelve con las 4 líneas de golpe.
	manager._jam_left = 0.0
	manager.story.together = true
	for pair: Array in [[0, "STORY_N4_LIE_1"], [1, "STORY_N4_LIE_2"], [2, "STORY_N4_LIE_3"], [0, "STORY_N4_LIE_4"]]:
		var line := StoryRunner.Item.new(StoryRunner.Command.CALL_LINE, pair[0], pair[1])
		line.instant = true
		manager._do_story(line)
	manager._call_shown = true
	await _save(folder, "s21r_llamada.png")
	quit()


func _save(folder: String, file_name: String) -> void:
	await create_timer(1.0).timeout
	await RenderingServer.frame_post_draw
	var path := folder.path_join(file_name)
	root.get_texture().get_image().save_png(path)
	print("Captura guardada en ", path)
