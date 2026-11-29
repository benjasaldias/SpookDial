extends SceneTree
## Capturas de la pantalla de victoria de S21aa para revisarlas a ojo, a la resolución que se pida. No es una prueba:
## corre con ventana.
## Uso: timeout 200 ~/tools/godot-wsl.sh --path "$PWD" -s res://test/capture_s21aa.gd -- /mnt/c/dev/capturas/s21aa 1280 720
## Guarda s21aa_<ancho>_<nombre>.png:
## - a_lines: la noche 1 con nota A, cuando ya aparecieron 2 líneas;
## - a_medal: el medallón recién caído, con el brillo cruzándolo;
## - a_final: la noche 1 con nota A, terminada (lo que viene y los botones);
## - s_final, b_final y c_final: las otras notas, saltadas con un clic;
## - victory: la noche 5 ganada, con lo que se desbloqueó;
## - lost: la derrota, que sigue con el marco.

const DESK := preload("res://scenes/desk/desk.tscn")
const NightState := preload("res://scripts/core/night_state.gd")

var _dir := ""
var _width := 1280
var _desk: Node
var _screen: Control


func _initialize() -> void:
	_capture.call_deferred()


func _capture() -> void:
	var args := OS.get_cmdline_user_args()
	_dir = args[0]
	_width = int(args[1])
	DisplayServer.window_set_size(Vector2i(_width, int(args[2])))
	await create_timer(0.4).timeout
	_desk = DESK.instantiate()
	var manager := _desk.get_node("RequestManager")
	manager.night_number = 1
	manager.requests_arrive = false
	manager.random_seed = 5
	root.add_child(_desk)
	_desk.get_node("NightManager").set_process(false)
	_screen = _desk.get_node("Overlay/EndScreen")
	# A: 19 s por pedido contra 15 (2 puntos) y una vida perdida (2 puntos).
	_set_night(1, 19.0, [0, 1, 0], 3)
	_desk._on_night_ended(NightState.Ending.WON, null)
	await _save("a_lines", _screen.FIRST_LINE_AT + 1.4)
	await _save("a_medal", 4.2)
	await _save("a_final", 2.25)
	# S: 11 s y ninguna vida; B: 25 s (1 punto) y 2 vidas (1 punto); C: 40 s (0) y 3 vidas (0).
	for case: Array in [["s", 11.0, [0, 0, 0], 2], ["b", 25.0, [1, 0, 1], 2], ["c", 40.0, [1, 1, 1], 2]]:
		_set_night(1, case[1], case[2], case[3])
		_screen.hide()
		_desk._on_night_ended(NightState.Ending.WON, null)
		await create_timer(0.3).timeout
		_screen.skip_reveal()
		await _save(case[0] + "_final", 1.0)
	_set_night(5, 12.0, [0, 0, 0], 3)
	var unlocked: Array[DifficultyData] = [_desk.get_node("RequestManager").catalog.difficulties[1]]
	_desk.unlocks_on_win = unlocked
	_screen.hide()
	_desk._on_night_ended(NightState.Ending.WON, null)
	await create_timer(0.3).timeout
	_screen.skip_reveal()
	await _save("victory", 1.0)
	_screen.hide()
	_desk._on_night_ended(NightState.Ending.SANITY, null)
	await _save("lost", 2.0)
	_desk.free()
	quit()


## Deja la noche como si se hubiera jugado: `wait` s por pedido, `hurts` vidas perdidas por amigo y `videos` recibidos.
func _set_night(night: int, wait: float, hurts: Array, videos: int) -> void:
	var manager := _desk.get_node("RequestManager")
	manager.night_number = night
	var state: NightState = manager.state
	state.videos.received = videos
	state.asked = 7
	state.waited = 7 * wait
	state.elapsed = 412.0
	for index in hurts.size():
		state.friends[index].health = state.friends[index].max_health - hurts[index]
		state.friends[index].health_lost = hurts[index]


func _save(capture_name: String, wait: float) -> void:
	await create_timer(wait, true).timeout
	await RenderingServer.frame_post_draw
	var path := _dir.path_join("s21aa_%d_%s.png" % [_width, capture_name])
	root.get_texture().get_image().save_png(path)
	print("Captura guardada en ", path)
