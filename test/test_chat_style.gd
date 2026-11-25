extends "res://test/test_case.gd"

const THEME := preload("res://scenes/ui/chat_theme.tres")
const PANEL := preload("res://scenes/ui/chat_panel.tscn")
const ENTRY := preload("res://scenes/ui/chat_entry.tscn")
const FONT_PATH := "res://fonts/departure_mono/DepartureMono-Regular.otf"


func test_la_fuente_del_chat_es_pixel() -> bool:
	var font := THEME.default_font as FontFile
	check(font != null and font.resource_path == FONT_PATH, "Departure Mono")
	if font != null:
		# Desde el 25-nov, suavizada: en las escalas enteras se ve igual, y en las demás, pareja (decisión de Benja).
		check_eq(font.antialiasing, TextServer.FONT_ANTIALIASING_GRAY, "suavizada, para verse pareja a cualquier escala")
		check(font.has_char(0x2592), "tiene ▒ para la estática")
		for character: String in "áéíóúñÑ¿¡…•":
			check(font.has_char(character.unicode_at(0)), "tiene %s" % character)
	return true


## Los párrafos del chat y del cuaderno van en JetBrains Mono, con Departure Mono de respaldo para los símbolos que no
## tenga (decisión de Benja, 25-nov).
func test_los_parrafos_van_en_jetbrains_mono() -> bool:
	var notebook_theme: Theme = load("res://scenes/ui/notebook_theme.tres")
	for pair: Array in [[THEME, &"RichTextLabel", &"normal_font"], [notebook_theme, &"RichTextLabel", &"normal_font"],
			[notebook_theme, &"Label", &"font"]]:
		var theme: Theme = pair[0]
		var body := theme.get_font(pair[2], pair[1]) as FontVariation
		check(body != null and body.resource_path == "res://fonts/body_font.tres", "%s de %s" % [pair[1], theme.resource_path])
	var body_font: FontVariation = load("res://fonts/body_font.tres")
	var base := body_font.base_font as FontFile
	check(base != null and base.resource_path.ends_with("JetBrainsMono-Variable.ttf"), "la fuente es JetBrains Mono")
	check(body_font.fallbacks.size() == 1 and body_font.fallbacks[0].resource_path == FONT_PATH,
			"con Departure Mono de respaldo")
	if base != null:
		for character: String in "áéíóúñÑ¿¡…•":
			check(base.has_char(character.unicode_at(0)), "JetBrains Mono tiene %s" % character)
	return true


func test_la_licencia_de_la_fuente_va_con_ella() -> bool:
	check(FileAccess.file_exists("res://fonts/departure_mono/OFL.txt"), "la licencia OFL pide incluirla")
	check(FileAccess.file_exists("res://fonts/jetbrains_mono/OFL.txt"), "la de JetBrains Mono, también")
	return true


func test_el_fondo_y_las_lineas_no_tapan_los_clics() -> bool:
	var panel := PANEL.instantiate()
	(Engine.get_main_loop() as SceneTree).root.add_child(panel)
	var screen := panel.get_node_or_null("Screen") as Control
	var scanlines := panel.get_node_or_null("Panel/Scanlines") as Control
	check(screen != null and screen.mouse_filter == Control.MOUSE_FILTER_IGNORE, "el fondo oscuro detrás del vidrio")
	check(scanlines != null and scanlines.mouse_filter == Control.MOUSE_FILTER_IGNORE, "las líneas de la pantalla")
	panel.free()
	return true


func test_las_entradas_del_pc_usan_la_misma_fuente() -> bool:
	var entry := ENTRY.instantiate()
	(Engine.get_main_loop() as SceneTree).root.add_child(entry)
	for label_name: String in ["NameLabel", "TimerLabel"]:
		var font := (entry.get_node(label_name) as Label).get_theme_font(&"font")
		check(font != null and font.resource_path == FONT_PATH, label_name)
	entry.free()
	return true
