extends "res://test/test_case.gd"
## Las opciones del jugador (diseño §19) y los canales de audio.

const GameSettings := preload("res://scripts/core/game_settings.gd")
const TEST_PATH := "user://test_settings.cfg"


func _remove_test_file() -> void:
	if FileAccess.file_exists(TEST_PATH):
		DirAccess.remove_absolute(TEST_PATH)


func test_valores_por_defecto() -> bool:
	var settings := GameSettings.new()
	for bus: StringName in GameSettings.BUSES:
		check_eq(settings.volumes[bus], 1.0, "volumen de %s" % bus)
	check(not settings.reduce_flashes and not settings.still_camera and not settings.slow_timers, "todo apagado")
	check(not settings.audio_captions, "sin subtítulos: hay que oír los audios")
	check_eq(settings.timer_scale(), 1.0, "temporizadores normales")
	settings.slow_timers = true
	check_eq(settings.timer_scale(), 1.5, "temporizadores ×1,5")
	return true


func test_se_guardan_y_se_leen() -> bool:
	_remove_test_file()
	var settings := GameSettings.new()
	settings.volumes[&"Effects"] = 0.25
	settings.reduce_flashes = true
	settings.still_camera = true
	settings.slow_timers = true
	settings.audio_captions = true
	check_eq(settings.write(TEST_PATH), OK, "se guardan")
	var read := GameSettings.new()
	read.read(TEST_PATH)
	check_eq(read.volumes[&"Effects"], 0.25, "volumen")
	check_eq(read.volumes[&"Master"], 1.0, "el resto igual")
	check(read.reduce_flashes and read.still_camera and read.slow_timers, "los interruptores")
	check(read.audio_captions, "los subtítulos de los audios")
	_remove_test_file()
	return true


func test_sin_archivo_quedan_los_valores_por_defecto() -> bool:
	_remove_test_file()
	var settings := GameSettings.new()
	settings.read(TEST_PATH)
	check_eq(settings.volumes[&"Master"], 1.0, "volumen")
	check(not settings.reduce_flashes, "destellos")
	return true


## Los 3 canales existen (default_bus_layout.tres) y el volumen de cada uno se aplica al AudioServer.
func test_el_volumen_de_cada_canal() -> bool:
	for bus: StringName in GameSettings.BUSES:
		check(AudioServer.get_bus_index(bus) >= 0, "existe el canal %s" % bus)
	var settings := GameSettings.new()
	settings.volumes[&"Ambience"] = 0.5
	settings.volumes[&"Effects"] = 0.0
	settings.apply_audio()
	var ambience := AudioServer.get_bus_index(&"Ambience")
	var effects := AudioServer.get_bus_index(&"Effects")
	check(is_equal_approx(AudioServer.get_bus_volume_db(ambience), linear_to_db(0.5)), "ambiente a la mitad")
	check(AudioServer.is_bus_mute(effects), "efectos en 0: silencio")
	GameSettings.new().apply_audio()
	check(not AudioServer.is_bus_mute(effects), "vuelve a sonar")
	check_eq(AudioServer.get_bus_volume_db(ambience), 0.0, "ambiente a tope")
	return true


## Cada sonido va a su canal: el ambiente del cuarto a Ambience, el viento a Wind (que pasa por Ambience y lo apaga con
## las cortinas cerradas; 27 de noviembre), y todo lo demás a Effects.
func test_cada_sonido_en_su_canal() -> bool:
	for path: String in ["res://scenes/desk/desk.tscn", "res://scenes/ui/mixer_view.tscn",
			"res://scenes/ui/chat_panel.tscn", "res://scenes/menu/main_menu.tscn"]:
		var scene := (load(path) as PackedScene).instantiate()
		var players := scene.find_children("*", "AudioStreamPlayer", true, false)
		players.append_array(scene.find_children("*", "AudioStreamPlayer2D", true, false))
		check(not players.is_empty(), "%s tiene sonidos" % path)
		for player: Node in players:
			var expected := &"Effects"
			if player.name == &"Ambient":
				expected = &"Ambience"
			elif player.name == &"WindSound":
				expected = &"Wind"
			check_eq(player.get("bus"), expected, "%s: %s" % [path.get_file(), player.name])
		scene.free()
	var wind := AudioServer.get_bus_index(&"Wind")
	check(wind >= 0, "existe el canal Wind")
	check_eq(AudioServer.get_bus_send(wind), &"Ambience", "Wind pasa por Ambience: lo regula el volumen del ambiente")
	check(AudioServer.get_bus_effect(wind, 0) is AudioEffectLowPassFilter, "con un pasa bajos para apagarlo")
	return true


## El idioma (F6): sin elegir, se ve el español y la primera vez se pregunta; el elegido se guarda, y uno que no es del
## juego se ignora.
func test_el_idioma_se_guarda() -> bool:
	_remove_test_file()
	var settings := GameSettings.new()
	check(not settings.has_language(), "sin elegir")
	check_eq(settings.current_language(), "es", "se ve en español")
	settings.write(TEST_PATH)
	var read := GameSettings.new()
	read.read(TEST_PATH)
	check(not read.has_language(), "sin elegir no se guarda nada")
	settings.language = "en"
	settings.write(TEST_PATH)
	read.read(TEST_PATH)
	check_eq(read.language, "en", "se lee el inglés")
	check_eq(read.current_language(), "en", "y se ve en inglés")
	var file := ConfigFile.new()
	file.set_value(GameSettings.SECTION, "language", "klingon")
	file.save(TEST_PATH)
	read.read(TEST_PATH)
	check(not read.has_language(), "un idioma que no es del juego no cuenta")
	_remove_test_file()
	return true


## apply_language() pasa el idioma al TranslationServer.
func test_el_idioma_se_aplica() -> bool:
	var previous := TranslationServer.get_locale()
	var settings := GameSettings.new()
	settings.language = "en"
	settings.apply_language()
	check_eq(TranslationServer.get_locale(), "en", "inglés")
	check_eq(String(TranslationServer.translate("MENU_NEW_GAME")), "New game", "los textos en inglés")
	settings.language = ""
	settings.apply_language()
	check_eq(TranslationServer.get_locale(), "es", "sin elegir, español")
	TranslationServer.set_locale(previous)
	return true
