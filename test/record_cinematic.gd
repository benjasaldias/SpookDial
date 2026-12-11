extends SceneTree
## Graba la cinemática final (docs/46) con el Movie Maker de Godot: el reproductor entero (el cuadro a ×3, el texto
## y los créditos), con su audio. Se graba por partes (cada una cabe en `timeout 150`), y ffmpeg las junta:
##   timeout 150 ~/tools/godot-wsl.sh --path "$PWD" --write-movie C:/dev/capturas/cinematicas/parte_1.avi \
##       --fixed-fps 30 -s res://test/record_cinematic.gd -- scene_1
## Sin escenas después de "--", la graba entera.

const PLAYER := "res://scenes/cinematics/cinematic_player.tscn"
const FINAL := "res://scenes/cinematics/final_cinematic.tscn"


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var player: Node = load(PLAYER).instantiate()
	root.add_child(player)
	var stage: Node = load(FINAL).instantiate()
	var only := OS.get_cmdline_user_args()
	if not only.is_empty():
		stage.set(&"sequence", only)
	player.connect(&"finished", _end)
	player.call(&"play", stage)


func _end() -> void:
	# Un momento de negro antes de cortar, para que la parte no termine en seco.
	await create_timer(0.3).timeout
	quit()
