extends SceneTree
## Capturas del tamaño del texto (decisión de Benja, 25-nov) para revisarlas a ojo: el chat con el cuaderno, el celular,
## el mixer y las opciones, a la resolución y el tamaño del texto que se pidan. No es una prueba: corre con ventana.
## Uso: $G --path "$PWD" -s res://test/capture_text_size.gd -- <carpeta> <ancho> <alto> <tamaño del texto, 1 a 1.5>
## Guarda texto_<ancho>_<porcentaje>_<nombre>.png.

const DESK := preload("res://scenes/desk/desk.tscn")
const GameSettings := preload("res://scripts/core/game_settings.gd")

var _dir := ""
var _prefix := ""


func _initialize() -> void:
	_capture.call_deferred()


func _capture() -> void:
	var args := OS.get_cmdline_user_args()
	_dir = args[0]
	var size := Vector2i(int(args[1]), int(args[2]))
	# La ventana puede tardar en llegar a su tamaño: se insiste hasta 5 s.
	for attempt in 50:
		if root.size == size:
			break
		DisplayServer.window_set_size(size)
		await create_timer(0.1).timeout
	if root.size != size:
		push_error("La ventana no llegó a %s (quedó en %s)" % [size, root.size])
		quit(1)
		return
	var settings := GameSettings.new()
	settings.text_scale = float(args[3])
	settings.still_camera = true
	settings.apply_text()
	_prefix = "texto_%d_%d_" % [size.x, roundi(settings.text_scale * 100.0)]
	await create_timer(0.3).timeout
	var desk := DESK.instantiate()
	var manager := desk.get_node("RequestManager")
	manager.night_number = 1
	manager.requests_arrive = false
	manager.random_seed = 21
	root.add_child(desk)
	desk.apply_settings(settings)
	var request: RefCounted = manager.start_request(0)
	desk.get_node("DeskPlane/Entries/EntryLeon").pressed.emit()
	manager.ask(0, ClueCategory.Kind.SIGHT)
	manager.ask(0, ClueCategory.Kind.SOUND)
	desk._on_entity_page_requested(0, request.entity)
	await _save("chat", 9.0)
	desk.close_panels()
	desk.open_phone()
	await _save("phone", 1.5)
	desk.open_mixer()
	await _save("mixer", 1.5)
	desk.close_modes()
	desk.pause()
	desk.get_node("Overlay/PauseMenu/OptionsPanel").open(settings)
	await _save("options", 0.5)
	quit()


func _save(capture_name: String, wait: float) -> void:
	await create_timer(wait, true).timeout
	await RenderingServer.frame_post_draw
	var path := _dir.path_join(_prefix + capture_name + ".png")
	root.get_texture().get_image().save_png(path)
	print("Captura guardada en ", path)
