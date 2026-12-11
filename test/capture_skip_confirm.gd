extends SceneTree
## Captura de la pregunta de saltar la cinemática final (pedido de Benja, 10-dic), en el reproductor de verdad.
## Con ventana y `timeout 150`:
##   timeout 150 ~/tools/godot-wsl.sh --path "$PWD" -s res://test/capture_skip_confirm.gd -- [carpeta] [es|en]

const PLAYER := "res://scenes/cinematics/cinematic_player.tscn"
const FINAL := "res://scenes/cinematics/final_cinematic.tscn"


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var folder := args[0] if args.size() > 0 else "C:/dev/capturas/cinematicas/"
	var locale := args[1] if args.size() > 1 else "es"
	TranslationServer.set_locale(locale)
	DirAccess.make_dir_recursive_absolute(folder)
	var player: Node = (load(PLAYER) as PackedScene).instantiate()
	player.set(&"content", load(FINAL))
	root.add_child(player)
	# Unos segundos de la escena 1, para que se vea algo detrás.
	for frame in 240:
		await process_frame
	player.call(&"ask_skip")
	for frame in 6:
		await process_frame
	root.get_texture().get_image().save_png(folder.path_join("saltar_%s.png" % locale))
	quit()
