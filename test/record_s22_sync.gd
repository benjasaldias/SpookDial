extends SceneTree
## Graba la fila de Audio Sync sin la base (S22, pedido de Benja, 29 de noviembre), para ver que la flecha, el destello de
## cada luz y el sonido van juntos: solo suenan los aplausos del amigo y los golpes de Matías, sin la base, los bips de la
## cuenta, la música ni el ambiente. Tres rondas, a 60, 90 y 145 golpes por minuto, y Matías golpea justo a tiempo. El
## script lleva el mixer a mano, cuadro a cuadro, y golpea en el instante exacto de cada aplauso. No es una prueba: corre
## con el Movie Maker. Imprime dónde queda la fila en la pantalla, para recortar el video.
## Uso (editor cerrado): timeout 150 ~/tools/godot-wsl.sh --path "$PWD" --fixed-fps 60 \
##     --write-movie 'C:\dev\capturas\s22\sync_raw.avi' -s res://test/record_s22_sync.gd

const DESK := preload("res://scenes/desk/desk.tscn")

## Los golpes por minuto de cada ronda grabada.
const TEMPOS := [60.0, 90.0, 145.0]
## Los únicos sonidos que se oyen: los del ritmo, sin la base.
const AUDIBLE := [^"UI/MixerView/Clap", ^"UI/MixerView/Tap"]
const FRAME := 1.0 / 60.0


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
	_silence(desk)
	await create_timer(0.5).timeout
	desk.open_mixer()
	var mixer: Control = desk.get_node("UI/MixerView")
	# En el Movie Maker el audio no tiene latencia: los sonidos salen en su corchea.
	mixer.sound_lead_override = 0.0
	mixer.set_process(false)
	print("MIXER_ORIGIN=", mixer.global_position)
	for bpm: float in TEMPOS:
		manager.night().audio_sync_bpm = bpm
		manager.night().audio_sync_beats = 4
		await _idle(mixer, 0.8)
		mixer.start_round(1)
		var sync_round: RefCounted = mixer.sync_round
		var taps: Array[float] = []
		for call_step: int in sync_round.pattern:
			taps.append(sync_round.response_start() + call_step * sync_round.step_seconds)
		print("RONDA bpm=%d corchea=%.4f amigo=%.4f matias=%.4f patron=%s" % [bpm, sync_round.step_seconds,
				sync_round.call_start(), sync_round.response_start(), sync_round.pattern])
		while mixer.is_playing():
			# Lleva el mixer un cuadro, golpeando en el instante exacto de cada aplauso.
			var target: float = sync_round.elapsed + FRAME
			while not taps.is_empty() and taps[0] <= target and mixer.is_playing():
				mixer._process(taps[0] - sync_round.elapsed)
				mixer.tap()
				taps.pop_front()
			if mixer.is_playing():
				mixer._process(target - sync_round.elapsed)
			await process_frame
		await _idle(mixer, 1.2)
	quit()


## Calla todo lo que no sea el aplauso del amigo o el golpe de Matías: lo manda a un canal de audio silenciado, aunque el
## juego lo haga sonar.
func _silence(desk: Node) -> void:
	AudioServer.add_bus()
	var silent := AudioServer.bus_count - 1
	AudioServer.set_bus_name(silent, &"Silence")
	AudioServer.set_bus_mute(silent, true)
	var keep: Array[Node] = []
	for path: NodePath in AUDIBLE:
		keep.append(desk.get_node(path))
	for player: Node in desk.find_children("*", "AudioStreamPlayer", true, false) \
			+ desk.find_children("*", "AudioStreamPlayer2D", true, false):
		if not keep.has(player):
			player.stop()
			player.bus = &"Silence"


## Deja pasar `seconds` con el mixer quieto (las agujas caen y las luces se quedan).
func _idle(mixer: Control, seconds: float) -> void:
	var left := seconds
	while left > 0.0:
		mixer._process(FRAME)
		left -= FRAME
		await process_frame
