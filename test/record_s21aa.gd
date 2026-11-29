extends SceneTree
## Graba la pantalla de victoria de S21aa con su sonido, para verla y oírla: 2 s del cuarto de noche y después la noche 1
## ganada con nota A, hasta que aparecen los botones. No es una prueba: corre con el Movie Maker.
## Uso (editor cerrado): timeout 120 ~/tools/godot-wsl.sh --path "$PWD" --fixed-fps 30 \
##     --write-movie 'C:\dev\capturas\s21aa\victoria.avi' -s res://test/record_s21aa.gd -- A
## El argumento es la nota (S, A, B o C).

const DESK := preload("res://scenes/desk/desk.tscn")
const NightState := preload("res://scripts/core/night_state.gd")

## Segundos por pedido y vidas perdidas por amigo de cada nota.
const CASES := {"S": [11.0, [0, 0, 0]], "A": [19.0, [0, 1, 0]], "B": [25.0, [1, 0, 1]], "C": [40.0, [1, 1, 1]]}


func _initialize() -> void:
	_record.call_deferred()


func _record() -> void:
	var args := OS.get_cmdline_user_args()
	var grade: String = args[0] if not args.is_empty() else "A"
	var desk := DESK.instantiate()
	var manager := desk.get_node("RequestManager")
	manager.night_number = 1
	manager.requests_arrive = false
	manager.random_seed = 5
	root.add_child(desk)
	desk.get_node("NightManager").set_process(false)
	var state: NightState = manager.state
	state.videos.received = 3
	state.asked = 7
	state.waited = 7 * float(CASES[grade][0])
	state.elapsed = 412.0
	for index in 3:
		state.friends[index].health = state.friends[index].max_health - CASES[grade][1][index]
		state.friends[index].health_lost = CASES[grade][1][index]
	await create_timer(2.0).timeout
	desk._on_night_ended(NightState.Ending.WON, null)
	await create_timer(11.0).timeout
	desk.free()
	quit()
