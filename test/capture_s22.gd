extends SceneTree
## Capturas de la cuenta regresiva de Audio Sync (S22, feedback de los testers) para revisarla a ojo. No es una prueba:
## corre con ventana. La ronda no avanza con el reloj: el script la lleva a cada momento, así que siempre sale igual.
## Uso: timeout 150 ~/tools/godot-wsl.sh --path "$PWD" -s res://test/capture_s22.gd -- /mnt/c/dev/capturas/s22
## Guarda, en esa carpeta:
##   1_amigo.png        el amigo terminando de aplaudir: sus luces encendidas;
##   2_tres_entra.png   el «3» recién llegado, todavía chico;
##   3_tres_rebote.png  el «3» un poco más grande que su tamaño;
##   4_tres.png, 5_dos.png, 6_uno.png y 7_ya.png  cada número en su tamaño, con las luces del amigo encendidas;
##   8_primer_golpe.png Matías golpeó el primero 0,1 s antes: su luz sigue verde y el «YA» crece al irse.
##   9_amigo_marcador.png el marcador sobre la fila, a media corchea en la parte del amigo;
##   10_fantasma.png    el turno de Matías: el ritmo del amigo como fantasma y el marcador entre 2 luces;
##   11_en_la_luz.png   el marcador en una luz del fantasma, justo cuando hay que golpear.

const DESK := preload("res://scenes/desk/desk.tscn")


func _initialize() -> void:
	_capture.call_deferred()


func _capture() -> void:
	var folder: String = OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(folder)
	var desk := DESK.instantiate()
	root.add_child(desk)
	var manager := desk.get_node("RequestManager")
	manager.requests_arrive = false
	manager.rng.seed = 5
	var state: RefCounted = manager.state
	state.elapsed = 140.0
	state.videos.pending.clear()
	state.interferences.pending.clear()
	for index in 3:
		state.friends[index].signal_decay_interval = 0.0
		state.friends[index].signal_level = [72.0, 18.0, 64.0][index]
	desk.open_mixer()
	var mixer: Control = desk.get_node("UI/MixerView")
	mixer.start_round(1)
	mixer.set_process(false)
	await create_timer(0.3).timeout
	var sync_round: RefCounted = mixer.sync_round
	var step: float = sync_round.step_seconds
	var countdown: float = sync_round.countdown_start()
	var shots := [
		["1_amigo", countdown - 0.05],
		["2_tres_entra", countdown + 0.05 * step],
		["3_tres_rebote", countdown + 0.35 * step],
		["4_tres", countdown + 0.8 * step],
		["5_dos", countdown + 1.8 * step],
		["6_uno", countdown + 2.8 * step],
		["7_ya", countdown + 3.8 * step],
	]
	for shot: Array in shots:
		await _show(mixer, shot[1])
		await _save(folder, shot[0])
	await _show(mixer, sync_round.response_start() - 0.1)
	mixer.tap()
	await _show(mixer, sync_round.response_start() + 0.5 * step)
	await _save(folder, "8_primer_golpe")
	# El fantasma y el marcador (feedback de los testers, 29 de noviembre), en una ronda nueva.
	mixer.start_round(1)
	sync_round = mixer.sync_round
	step = sync_round.step_seconds
	await _show(mixer, sync_round.call_start() + 2.5 * step)
	await _save(folder, "9_amigo_marcador")
	var second: int = sync_round.pattern[1]
	await _show(mixer, sync_round.response_start())
	mixer.tap()
	await _show(mixer, sync_round.response_start() + (second - 0.5) * step)
	await _save(folder, "10_fantasma")
	await _show(mixer, sync_round.response_start() + second * step)
	await _save(folder, "11_en_la_luz")
	quit()


## Lleva la ronda del mixer a `time` segundos desde que empezó y espera a que se dibuje.
func _show(mixer: Control, time: float) -> void:
	mixer._process(time - mixer.sync_round.elapsed)
	await process_frame
	await process_frame


func _save(folder: String, name: String) -> void:
	await RenderingServer.frame_post_draw
	var path := folder.path_join(name + ".png")
	root.get_texture().get_image().save_png(path)
	print("Captura guardada en ", path)
