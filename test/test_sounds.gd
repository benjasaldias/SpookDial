extends "res://test/test_case.gd"
## Los efectos de sonido y los audios de los amigos (tools/make_sounds.py, sesión del 10 de noviembre).

## Nombre de cada archivo de audio/sfx/ y cuántos segundos dura.
const SOUNDS := {
	"sync_kick": 0.22,
	"sync_tick": 0.06,
	"sync_clap": 0.25,
	"sync_tap": 0.12,
	"sync_success": 0.4,
	"sync_fail": 0.44,
	# La cuenta regresiva antes del turno de Matías (28 de noviembre): el bip cabe en la corchea más corta.
	"sync_count": 0.13,
	"sync_go": 0.34,
	"interference_static": 3.0,
	"ambient_room": 24.0,
	"scare_curtains": 1.2,
	"scare_window": 1.5,
	"scare_phone": 1.2,
	"scare_lights": 1.5,
	"scare_slam": 0.5,
	"scare_ink": 0.6,
	"scare_creature_breathing": 8.0,
	"scare_creature_knocks": 7.0,
	"hallucination_knock": 1.0,
	"hallucination_steps": 2.0,
	"hallucination_whisper": 2.0,
	"hallucination_scratch": 1.5,
	"phone_flash": 0.5,
	# Las alarmas de cada amigo (Plan 9.8): duran menos que el cuarto de segundo de su luz… o casi.
	"alarm_leon": 0.27,
	"alarm_gonzalo": 0.25,
	"alarm_agustin": 0.25,
	"chat_notify": 0.3,
	"wave_stinger": 2.2,
	# El chime de una respuesta correcta y el obturador de la calavera (Plan 9.10).
	"request_correct": 0.5,
	"photo_shutter": 0.4,
	# La pantalla de victoria (S21aa), provisionales: el kultrún, el conteo, el rombo, el medallón y el alivio.
	"end_stat": 0.8,
	"end_tick": 0.05,
	"end_pip": 0.5,
	"end_medal": 3.2,
	"end_dawn": 9.0,
	"voice_leon": 0.05,
	"voice_gonzalo": 0.066,
	"voice_agustin": 0.034,
}

## Los sonidos que se repiten sin pausa: su importación los deja en bucle (edit/loop_mode).
const LOOPING_SOUNDS: Array[String] = ["ambient_room", "scare_creature_breathing"]

## Los audios que mandan los amigos, en audio/clues/ (decisión de Benja, 7 de noviembre). Duran 3 s, salvo los de
## CLUE_LENGTHS.
const CLUE_SOUNDS: Array[String] = [
	"tutorial_stomach_yes", "tutorial_stomach_no",
	"tue_tue_cries_one", "tue_tue_cries_three", "tue_tue_cries_none",
	"calchona_bleat_tone_weeping", "calchona_bleat_tone_snorting",
	"cuero_whistle_yes", "cuero_whistle_no",
	"viuda_heels_slow", "viuda_heels_fast",
	"trauco_ground_muddy", "trauco_ground_dry",
	"basilisco_crows_once", "basilisco_crows_twice",
	"imbunche_baby_cry_yes", "imbunche_baby_cry_no",
]
const CLUE_SECONDS := 3.0
## Los que duran distinto: desde el 27 de noviembre, los pasos de la Viuda son la grabación del pasillo de Benja, de
## 25 a 30 s, y al doble de rápido.
const CLUE_LENGTHS := {"viuda_heels_slow": 5.0, "viuda_heels_fast": 2.5}


func test_los_audios_de_los_amigos_se_cargan() -> bool:
	for sound_name: String in CLUE_SOUNDS:
		var stream: AudioStream = load("res://audio/clues/%s.wav" % sound_name)
		check(stream is AudioStreamWAV, "se carga " + sound_name)
		if stream != null:
			var seconds: float = CLUE_LENGTHS.get(sound_name, CLUE_SECONDS)
			check(absf(stream.get_length() - seconds) < 0.01, "%s dura %s s: %s" % [sound_name, seconds,
					stream.get_length()])
	return true


func test_los_sonidos_se_cargan() -> bool:
	for sound_name: String in SOUNDS:
		var stream: AudioStream = load("res://audio/sfx/%s.wav" % sound_name)
		check(stream is AudioStreamWAV, "se carga " + sound_name)
		if stream != null:
			check(absf(stream.get_length() - SOUNDS[sound_name]) < 0.01, "%s dura %s s: %s" % [sound_name,
					SOUNDS[sound_name], stream.get_length()])
	return true


## Las grabaciones de Benja procesadas con tools/process_recordings.py (S21x), y cuántos segundos duran.
const RECORDINGS := {
	"creature_breathing_monster.ogg": 59.4,
	"hallucination_door_knock.wav": 1.85,
	"hallucination_breath_stinger.wav": 6.0,
	# Los tirones de la Mano (10-dic): 2 quiebres de hueso de Freesound que se alternan.
	"hand_snap_1.wav": 0.46,
	"hand_snap_2.wav": 0.46,
}
## Las grabaciones que el menú usa tal cual (S21x).
const MENU_RECORDINGS: Array[String] = [
	"freesound_community-vhs-glitch-84951.mp3",
	"soundreality-glitch-effect-3-530928.mp3",
	"tanweraman-horror-ghost-breath-392363.mp3",
	"freesound_community-breath-stinger1-96164.mp3",
]


func test_las_grabaciones_procesadas_se_cargan() -> bool:
	for file_name: String in RECORDINGS:
		var stream: AudioStream = load("res://audio/sfx/" + file_name)
		check(stream != null, "se carga " + file_name)
		if stream != null:
			check(absf(stream.get_length() - RECORDINGS[file_name]) < 0.05, "%s dura %s s: %s" % [file_name,
					RECORDINGS[file_name], stream.get_length()])
	var breathing: AudioStreamOggVorbis = load("res://audio/sfx/creature_breathing_monster.ogg")
	check(breathing != null and breathing.loop, "la respiración de la criatura va en bucle")
	for file_name: String in MENU_RECORDINGS:
		var stream: AudioStreamMP3 = load("res://audio/sfx/" + file_name)
		check(stream != null and not stream.loop, "se carga %s, sin bucle" % file_name)
	return true


func test_el_ambiente_y_la_respiracion_van_en_bucle() -> bool:
	for sound_name: String in LOOPING_SOUNDS:
		var stream: AudioStreamWAV = load("res://audio/sfx/%s.wav" % sound_name)
		check(stream != null and stream.loop_mode == AudioStreamWAV.LOOP_FORWARD, sound_name + " va en bucle")
	return true


## La Mano suena siempre con los mismos 2 quiebres, uno y otro (Benja, 10-dic: un par, para que se reconozca).
func test_la_mano_alterna_2_quiebres() -> bool:
	var snaps := load("res://audio/sfx/hand_snap.tres") as AudioStreamRandomizer
	check(snaps != null, "los quiebres de la Mano se cargan")
	check(snaps.streams_count == 2, "son 2 (%d)" % snaps.streams_count)
	check(snaps.playback_mode == AudioStreamRandomizer.PLAYBACK_SEQUENTIAL, "se alternan, uno y otro")
	for index in snaps.streams_count:
		check(snaps.get_stream(index) is AudioStreamWAV, "el quiebre %d es una grabación" % (index + 1))
	check(snaps.random_pitch <= 1.0, "la altura la cambia la Mano, no el sonido")
	return true


## La música de las calmas (10-dic): el zumbido de Matio888, en bucle de 74 s, que MusicPlayer encuentra.
func test_la_musica_de_las_calmas_se_carga() -> bool:
	var music := load("res://audio/music/calm.ogg") as AudioStreamOggVorbis
	check(music != null, "la pista de las calmas está en audio/music/calm.ogg")
	if music != null:
		check(absf(music.get_length() - 74.0) < 0.1, "dura 74 s: %s" % music.get_length())
	return true
