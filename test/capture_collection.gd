extends SceneTree
## Capturas de la Colección del menú (7-dic): el menú con el botón y la tabla con algunas notas, Extremo bloqueado. No es
## una prueba: corre con ventana. Con "en" después de la carpeta, en inglés.
## Uso: timeout 150 ~/tools/godot-wsl.sh --path "$PWD" --resolution 1280x720 -s res://test/capture_collection.gd -- \
##     C:/dev/capturas/coleccion [en]

const MENU := preload("res://scenes/menu/main_menu.tscn")
const GameSettings := preload("res://scripts/core/game_settings.gd")


func _initialize() -> void:
	_capture.call_deferred()


func _capture() -> void:
	var args := OS.get_cmdline_user_args()
	var folder: String = args[0]
	TranslationServer.set_locale(args[1] if args.size() > 1 else "es")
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
	menu.set_collection({&"normal": ["S", "A", "B", "C", "A"], &"hard": ["B", "S", "", "", ""],
			&"extreme": ["", "", "", "", ""]}, 5)
	await _wait(1.0)
	await _save(folder, "1_menu")
	(menu.get_node("Center/Box/Collection") as Button).pressed.emit()
	await _wait(0.3)
	await _save(folder, "2_coleccion")
	quit()


func _wait(seconds: float) -> void:
	await create_timer(seconds).timeout


func _save(folder: String, name: String) -> void:
	await RenderingServer.frame_post_draw
	var path := folder.path_join(name + ".png")
	root.get_texture().get_image().save_png(path)
	print("Captura guardada en ", path)
