extends SceneTree
## Capturas de la cinemática final (docs/46): el cuadro de 180×180 a ×3, en los momentos que se pidan.
## Con ventana (el SubViewport necesita dibujar), con el editor cerrado o no, y con `timeout 150`:
##   timeout 150 ~/tools/godot-wsl.sh --path "$PWD" -s res://test/capture_cinematic.gd -- [carpeta] [escena:segundo ...]
## Sin momentos, captura los de siempre (los de cada escena). Los nombres de archivo son escena_segundo.png.

const SCENE := "res://scenes/cinematics/final_cinematic.tscn"
const SCALE := 3
const DEFAULT_SHOTS := [
	"scene_1:3", "scene_1:20", "scene_1:44", "scene_1:58", "scene_1:66", "scene_1:71",
	"scene_2:3", "scene_2:12", "scene_2:22", "scene_2:31", "scene_2:34",
	"scene_3:2", "scene_3:12", "scene_3:22", "scene_3:28", "scene_3:31.6", "scene_3:36", "scene_3:40", "scene_3:45",
	"scene_4:2", "scene_4:14", "scene_4:24", "scene_4:30", "scene_4:36",
	"scene_5:4", "scene_5:14", "scene_5:20", "scene_5:23.3", "scene_5:23.6",
	"credits:3", "credits:12", "credits:30",
]


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var folder := "C:/dev/capturas/cinematicas/"
	var shots: Array = DEFAULT_SHOTS
	if args.size() > 0 and not args[0].contains(":"):
		folder = args[0]
		args = args.slice(1)
	if args.size() > 0:
		shots = Array(args)
	DirAccess.make_dir_recursive_absolute(folder)
	var viewport := SubViewport.new()
	viewport.size = Vector2i(180, 180)
	viewport.snap_2d_transforms_to_pixel = true
	viewport.snap_2d_vertices_to_pixel = true
	viewport.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	var stage: Node = load(SCENE).instantiate()
	viewport.add_child(stage)
	var player: AnimationPlayer = stage.get(&"animation_player")
	for shot: String in shots:
		var parts := shot.split(":")
		var animation_name := parts[0]
		var at := float(parts[1])
		player.play(animation_name)
		player.seek(0.0, true)
		# Avanza en pasos cortos para que los sprites queden en su cuadro y las luces en su lugar.
		var step := 0.0
		while step < at:
			step = minf(step + 0.1, at)
			player.seek(step, true)
		player.pause()
		for frame in 4:
			await process_frame
		var image := viewport.get_texture().get_image()
		image.resize(180 * SCALE, 180 * SCALE, Image.INTERPOLATE_NEAREST)
		var file := folder.path_join("%s_%s.png" % [animation_name, parts[1].replace(".", "_")])
		image.save_png(file)
		print("captura ", file)
	quit()
