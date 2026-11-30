extends SceneTree
## Graba dos rondas de Audio Sync con su sonido (S22, feedback de los testers), para oír la cuenta de 2 golpes y la cuenta
## regresiva: una a 90 golpes por minuto (la noche 1) y otra a 145 (la noche 5 de Difícil). Matías golpea a tiempo, y el
## primer golpe de cada ronda llega un poco antes, para ver que su luz queda verde. No es una prueba: corre con el Movie
## Maker.
## Uso (editor cerrado): timeout 120 ~/tools/godot-wsl.sh --path "$PWD" --fixed-fps 30 \
##     --write-movie 'C:\dev\capturas\s22\audio_sync.avi' -s res://test/record_s22.gd

const DESK := preload("res://scenes/desk/desk.tscn")

## Los golpes por minuto de cada ronda grabada.
const TEMPOS := [90.0, 145.0]
## Cuánto antes llega el primer golpe de cada ronda.
const EARLY := 0.08


func _initialize() -> void:
	_record.call_deferred()


func _record() -> void:
	var desk := DESK.instantiate()
	var manager := desk.get_node("RequestManager")
	manager.night_number = 1
	manager.requests_arrive = false
	manager.random_seed = 5
	root.add_child(desk)
	desk.get_node("NightManager").set_process(false)
	var state: RefCounted = manager.state
	state.videos.pending.clear()
	state.interferences.pending.clear()
	for index in 3:
		state.friends[index].signal_decay_interval = 0.0
		state.friends[index].signal_level = [72.0, 18.0, 64.0][index]
	await create_timer(1.0).timeout
	desk.open_mixer()
	var mixer: Control = desk.get_node("UI/MixerView")
	for bpm: float in TEMPOS:
		manager.night().audio_sync_bpm = bpm
		manager.night().audio_sync_beats = 4
		await create_timer(0.8).timeout
		mixer.start_round(1)
		var sync_round: RefCounted = mixer.sync_round
		var taps: Array[float] = []
		for call_step: int in sync_round.pattern:
			taps.append(sync_round.response_start() + call_step * sync_round.step_seconds)
		taps[0] -= EARLY
		while mixer.is_playing():
			if not taps.is_empty() and sync_round.elapsed >= taps[0]:
				taps.pop_front()
				mixer.tap()
			await process_frame
		await create_timer(1.5).timeout
	quit()
