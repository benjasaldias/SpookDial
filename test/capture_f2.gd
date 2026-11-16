extends SceneTree
## Captura de las páginas del cuaderno que cambiaron en la sesión F2 (el Imbunche y el Basilisco), para revisarlas a
## ojo. No es una prueba: corre con ventana.
## Uso: timeout 150 ~/tools/godot-wsl.sh --path "$PWD" -s res://test/capture_f2.gd -- <carpeta de Windows o de Godot>
## Guarda f2_imbunche.png y f2_basilisco.png en esa carpeta.

const DESK := preload("res://scenes/desk/desk.tscn")


func _initialize() -> void:
	_capture.call_deferred()


func _capture() -> void:
	var desk := DESK.instantiate()
	root.add_child(desk)
	var manager := desk.get_node("RequestManager")
	manager.requests_arrive = false
	var folder: String = OS.get_cmdline_user_args()[0]
	for entity_id: StringName in [&"imbunche", &"basilisco"]:
		var entity: EntityData
		for candidate: EntityData in manager.catalog.all_entities():
			if candidate.id == entity_id:
				entity = candidate
		desk.get_node("UI/ChatPanel").entity_page_requested.emit(0, entity)
		await create_timer(1.0).timeout
		await RenderingServer.frame_post_draw
		var path := folder.path_join("f2_%s.png" % entity_id)
		root.get_texture().get_image().save_png(path)
		print("Captura guardada en ", path)
	quit()
