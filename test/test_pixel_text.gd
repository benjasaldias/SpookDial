extends "res://test/test_case.gd"
## El tamaño de la letra: continuo en cualquier pantalla y con la opción "Tamaño del texto" (decisión de Benja, 25-nov).

const PixelText := preload("res://scripts/ui/pixel_text.gd")
const GameSettings := preload("res://scripts/core/game_settings.gd")


## La letra común crece con el tamaño del texto, sin saltar a múltiplos de 11; los títulos no crecen.
func test_tamanos_con_el_tamano_del_texto() -> bool:
	var expected := {
		1.0: {11: 11, 22: 22, 33: 33, 66: 66},
		1.25: {11: 14, 9: 11, 22: 22, 33: 33, 66: 66},
		1.45: {11: 16, 22: 22, 33: 33},
	}
	for scale: float in expected:
		for base: int in expected[scale]:
			check_eq(PixelText.scaled_size(base, scale), expected[scale][base], "al %s, la letra de %d" % [scale, base])
	check_eq(PixelText.scaled_size(11, 0.5), 11, "nunca baja de 100 %")
	check_eq(PixelText.scaled_size(11, 3.0), 16, "ni pasa de 145 %, donde todavía caben las respuestas")
	check_eq(PixelText.scaled_size(11, 1.1), 12, "entre medio, continuo")
	return true


func test_escala_de_la_ventana() -> bool:
	check_eq(PixelText.window_scale_for(Vector2(1280, 720)), 1.0, "1280×720")
	check_eq(PixelText.window_scale_for(Vector2(1920, 1080)), 1.5, "1080p")
	check_eq(PixelText.window_scale_for(Vector2(2560, 1440)), 2.0, "1440p")
	check_eq(PixelText.window_scale_for(Vector2(1920, 1200)), 1.5, "con franjas, manda el lado más corto")
	return true


## Aplica el tamaño del texto a un tema y a un Control con tamaño propio, y vuelve al original con 100 %.
func test_aplica_a_temas_y_nodos() -> bool:
	var before := PixelText.text_scale
	var sizer := PixelText.new()
	var theme := Theme.new()
	theme.default_font_size = 11
	theme.set_font_size(&"font_size", &"Button", 22)
	sizer.track_theme(theme)
	var label := Label.new()
	label.add_theme_font_size_override(&"font_size", 11)
	sizer.apply(1.25)
	sizer.apply_to_control(label)
	check_eq(theme.default_font_size, 14, "el tema, al 125 %")
	check_eq(theme.get_font_size(&"font_size", &"Button"), 22, "el título no crece")
	check_eq(label.get_theme_font_size(&"font_size"), 14, "el Control con su tamaño")
	check_eq(PixelText.size(11), 14, "el texto que se dibuja por código")
	sizer.apply(1.0)
	sizer.apply_to_control(label)
	check_eq(theme.default_font_size, 11, "de vuelta al 100 %")
	check_eq(label.get_theme_font_size(&"font_size"), 11, "el Control, también")
	label.free()
	sizer.free()
	PixelText.text_scale = before
	return true


## Un ícono de pixel art junto a la letra crece con ella.
func test_el_icono_sigue_a_la_letra() -> bool:
	check_eq(PixelText.icon_size_for(9, 11), 9, "al 100 % queda igual")
	check_eq(PixelText.icon_size_for(9, 14), 11, "al 125 %, 11")
	check_eq(PixelText.icon_size_for(15, 14), 19, "la señal de 15, 19")
	return true


## El tamaño del texto empieza en 125 %, se guarda y se lee, y un valor fuera de rango queda en el borde.
func test_la_opcion_se_guarda() -> bool:
	var settings := GameSettings.new()
	check_eq(settings.text_scale, 1.25, "por defecto, 125 %")
	var path := "user://test_text_scale.cfg"
	settings.text_scale = 1.4
	settings.write(path)
	var read := GameSettings.new()
	read.read(path)
	check_eq(read.text_scale, 1.4, "se lee lo que se guardó")
	var file := ConfigFile.new()
	file.set_value(GameSettings.SECTION, "text_scale", 9.0)
	file.save(path)
	read.read(path)
	check_eq(read.text_scale, 1.45, "fuera de rango, 145 %")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	return true
