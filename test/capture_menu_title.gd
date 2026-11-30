extends SceneTree
## Capturas del menú con el arte del título (S22, 30 de noviembre): en reposo, con el mouse sobre Continuar (la noche
## guardada a su derecha) y en la lista de dificultades. No es una prueba: corre con ventana.
## Uso: timeout 150 ~/tools/godot-wsl.sh --path "$PWD" --resolution 1280x720 -s res://test/capture_menu_title.gd -- \
##     C:/dev/capturas/menu_titulo

const MENU := preload("res://scenes/menu/main_menu.tscn")
const GameSettings := preload("res://scripts/core/game_settings.gd")


func _initialize() -> void:
	_capture.call_deferred()


func _capture() -> void:
	var folder: String = OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(folder)
	var menu := MENU.instantiate()
	menu.use_game_state = false
	root.add_child(menu)
	var normal: DifficultyData = load("res://data/difficulty/normal.tres")
	var hard: DifficultyData = load("res://data/difficulty/hard.tres")
	var extreme: DifficultyData = load("res://data/difficulty/extreme.tres")
	var difficulties: Array[DifficultyData] = [normal, hard, extreme]
	var locked: Array[DifficultyData] = [extreme]
	menu.setup(3, GameSettings.new(), normal, difficulties, locked, true, true)
	await _wait(1.0)
	await _save(folder, "1_menu")
	var continue_button := menu.get_node("Center/Box/Continue") as Button
	continue_button.mouse_entered.emit()
	await _wait(0.2)
	await _save(folder, "2_continuar")
	continue_button.mouse_exited.emit()
	(menu.get_node("Center/Box/NewGame") as Button).pressed.emit()
	await _wait(0.3)
	await _save(folder, "3_dificultad")
	quit()


func _wait(seconds: float) -> void:
	await create_timer(seconds).timeout


func _save(folder: String, name: String) -> void:
	await RenderingServer.frame_post_draw
	var path := folder.path_join(name + ".png")
	root.get_texture().get_image().save_png(path)
	print("Captura guardada en ", path)
