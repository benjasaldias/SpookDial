extends "res://test/test_case.gd"
## Las opciones (diseño §19), en el panel que usan el menú principal y el de pausa.

const PANEL := preload("res://scenes/ui/options_panel.tscn")
const GameSettings := preload("res://scripts/core/game_settings.gd")


func _make_panel() -> Control:
	var panel := PANEL.instantiate()
	(Engine.get_main_loop() as SceneTree).root.add_child(panel)
	return panel


func test_empieza_oculto_y_muestra_las_opciones() -> bool:
	var panel := _make_panel()
	check(not panel.visible, "oculto")
	var settings := GameSettings.new()
	settings.volumes[&"Effects"] = 0.4
	settings.still_camera = true
	panel.open(settings)
	check(panel.visible, "se abre")
	check_eq((panel.get_node("Center/Box/Effects/Slider") as HSlider).value, 40.0, "volumen de los efectos")
	check_eq((panel.get_node("Center/Box/Master/Slider") as HSlider).value, 100.0, "volumen general")
	check((panel.get_node("Center/Box/Camera") as CheckBox).button_pressed, "cámara fija")
	check(not (panel.get_node("Center/Box/Flashes") as CheckBox).button_pressed, "destellos normales")
	panel.free()
	return true


## Cada cambio llega a las opciones al tiro, y el panel avisa para que se apliquen y se guarden.
func test_cada_cambio_se_aplica() -> bool:
	var panel := _make_panel()
	var settings := GameSettings.new()
	panel.open(settings)
	var changes := []
	panel.changed.connect(func(changed: GameSettings) -> void: changes.append(changed))
	(panel.get_node("Center/Box/Ambience/Slider") as HSlider).value = 25.0
	check_eq(settings.volumes[&"Ambience"], 0.25, "volumen del ambiente")
	(panel.get_node("Center/Box/Flashes") as CheckBox).button_pressed = true
	(panel.get_node("Center/Box/Camera") as CheckBox).button_pressed = true
	(panel.get_node("Center/Box/Timers") as CheckBox).button_pressed = true
	(panel.get_node("Center/Box/Captions") as CheckBox).button_pressed = true
	check(settings.reduce_flashes and settings.still_camera and settings.slow_timers, "los interruptores")
	check(settings.audio_captions, "los subtítulos de los audios")
	check_eq(changes.size(), 5, "avisa cada cambio")
	check(changes.all(func(changed: GameSettings) -> bool: return changed == settings), "con las opciones")
	GameSettings.new().apply_audio()
	panel.free()
	return true


func test_volver_lo_cierra() -> bool:
	var panel := _make_panel()
	panel.open(GameSettings.new())
	var closed := []
	panel.closed.connect(func() -> void: closed.append(true))
	(panel.get_node("Center/Box/Back") as Button).pressed.emit()
	check(not panel.visible, "se cierra")
	check_eq(closed, [true], "avisa")
	panel.free()
	return true


func test_sus_textos_existen() -> bool:
	var panel := _make_panel()
	for key: String in panel.TEXT_KEYS.values():
		check(String(TranslationServer.translate(key)) != key, "falta %s en ui.csv" % key)
	panel.free()
	return true


## El idioma (F6): solo en las opciones del menú principal (decisión de Benja); en la pausa no se ve.
func test_el_idioma_solo_en_el_menu() -> bool:
	var panel := _make_panel()
	var row := panel.get_node("Center/Box/Language") as Control
	panel.open(GameSettings.new())
	check(not row.visible, "en la pausa no")
	panel.close()
	panel.open(GameSettings.new(), true)
	check(row.visible, "en el menú sí")
	var names: Array[String] = []
	for button: Button in panel.language_buttons():
		names.append(button.text)
		check(button.icon != null, "%s con su bandera" % button.text)
	check_eq(names, ["English", "Español"], "cada idioma en su propio nombre")
	panel.free()
	return true


## Elegir un idioma lo cambia al tiro, avisa para guardarlo y el panel vuelve a escribir sus textos en el idioma nuevo.
func test_cambiar_el_idioma() -> bool:
	var previous := TranslationServer.get_locale()
	TranslationServer.set_locale("es")
	var panel := _make_panel()
	var settings := GameSettings.new()
	settings.language = "es"
	panel.open(settings, true)
	var buttons: Array[Button] = panel.language_buttons()
	check(buttons[1].button_pressed and not buttons[0].button_pressed, "marcado el español")
	var title := panel.get_node("Center/Box/Title") as Label
	check_eq(title.text, "Opciones", "en español")
	var changes := []
	panel.changed.connect(func(changed: GameSettings) -> void: changes.append(changed.language))
	buttons[0].button_pressed = true
	buttons[0].pressed.emit()
	check_eq(settings.language, "en", "se elige el inglés")
	check_eq(TranslationServer.get_locale(), "en", "y se aplica")
	check_eq(changes, ["en"], "avisa para guardarlo")
	check_eq(title.text, "Options", "el título en inglés")
	check_eq((panel.get_node("Center/Box/Language/Label") as Label).text, "Language", "la fila del idioma")
	check_eq((panel.get_node("Center/Box/Back") as Button).text, "Back", "volver")
	panel.free()
	TranslationServer.set_locale(previous)
	return true
