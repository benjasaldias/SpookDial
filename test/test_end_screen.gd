extends "res://test/test_case.gd"

const Fixtures := preload("res://test/content_fixtures.gd")
const SCREEN := preload("res://scenes/ui/end_screen.tscn")
const NightState := preload("res://scripts/core/night_state.gd")

const FRIENDS: Array[String] = ["León", "Gonzalo", "Agustín"]


func _make_screen() -> Control:
	var screen := SCREEN.instantiate()
	(Engine.get_main_loop() as SceneTree).root.add_child(screen)
	return screen


## Estado de la noche 1 del catálogo de prueba: cuota de 2 videos.
func _make_state() -> NightState:
	var catalog := Fixtures.make_catalog()
	return NightState.new(catalog.nights()[0], catalog.balance, 3, RandomNumberGenerator.new())


func _translated(key: String) -> String:
	return String(TranslationServer.translate(key))


func test_empieza_oculta_y_tapa_el_escritorio() -> bool:
	var screen := _make_screen()
	check(not screen.visible, "oculta mientras dura la noche")
	check_eq(screen.mouse_filter, Control.MOUSE_FILTER_STOP, "se queda con los clics: la noche terminó")
	screen.free()
	return true


func test_al_ganar() -> bool:
	var screen := _make_screen()
	var state := _make_state()
	state.videos.received = 2
	screen.show_ending(NightState.Ending.WON, state, null, FRIENDS)
	check(screen.visible, "aparece")
	check_eq((screen.get_node("Center/Box/Title") as Label).text,
			_translated("END_WON_TITLE").format({"time": state.clock_text()}), "título, con la hora en que terminó")
	check_eq((screen.get_node("Center/Box/Kicker") as Label).text, _translated("END_NIGHT_LABEL").format({"night": 1}),
			"el número de la noche")
	check_eq((screen.get_node("Center/Box/Body") as RichTextLabel).text,
			_translated("END_NO_NEW_PAGES").format({"night": 2}), "lo que viene, sin repetir los videos")
	var next := screen.get_node("Center/Box/Buttons/Next") as Button
	check(next.visible, "se sigue a la noche siguiente")
	check_eq(next.text, _translated("END_NEXT").format({"night": 2}), "empezar la noche 2")
	check(not (screen.get_node("Center/Box/Buttons/Retry") as Button).visible, "sin reintentar")
	check((screen.get_node("Center/Box/Buttons/Menu") as Button).visible, "o volver al menú")
	screen.free()
	return true


func test_al_perder() -> bool:
	var screen := _make_screen()
	screen.show_ending(NightState.Ending.SANITY, _make_state(), null, FRIENDS)
	check_eq((screen.get_node("Center/Box/Title") as Label).text, _translated("END_LOST_TITLE"), "título")
	check_eq((screen.get_node("Center/Box/Body") as RichTextLabel).text, _translated("END_SANITY"), "por qué")
	var retry := screen.get_node("Center/Box/Buttons/Retry") as Button
	check(retry.visible, "se reintenta")
	check_eq(retry.text, _translated("END_RETRY"), "reintentar")
	check(not (screen.get_node("Center/Box/Buttons/Next") as Button).visible, "no se sigue")
	check_eq((screen.get_node("Center/Box/Buttons/Menu") as Button).text, _translated("END_MENU"), "volver al menú")
	screen.free()
	return true


func test_cada_boton_avisa_lo_suyo() -> bool:
	var screen := _make_screen()
	var pressed := []
	for signal_name: String in ["retry_pressed", "next_pressed", "menu_pressed"]:
		screen.connect(signal_name, func() -> void: pressed.append(signal_name))
	for button: String in ["Retry", "Next", "Menu"]:
		(screen.get_node("Center/Box/Buttons/" + button) as Button).pressed.emit()
	check_eq(pressed, ["retry_pressed", "next_pressed", "menu_pressed"], "una vez cada uno")
	screen.free()
	return true


## El resumen entre noches (diseño §5): los videos y las páginas nuevas del cuaderno para la noche siguiente.
func test_el_resumen_dice_las_paginas_nuevas() -> bool:
	var screen := _make_screen()
	var state := _make_state()
	state.videos.received = 2
	var pages: Array[String] = ["El Cuero", "La Viuda"]
	screen.show_ending(NightState.Ending.WON, state, null, FRIENDS, 1, pages)
	var body := (screen.get_node("Center/Box/Body") as RichTextLabel).text
	check(body.contains(_translated("END_NEW_PAGES").format({"night": 2, "pages": "El Cuero, La Viuda"})), body)
	screen.free()
	return true


## Al terminar el tutorial, se sigue a la noche 1.
func test_al_terminar_el_tutorial() -> bool:
	var screen := _make_screen()
	screen.show_ending(NightState.Ending.WON, _make_state(), null, FRIENDS, 0)
	check_eq((screen.get_node("Center/Box/Title") as Label).text, _translated("END_TUTORIAL_TITLE"), "título")
	check_eq((screen.get_node("Center/Box/Buttons/Next") as Button).text, _translated("END_NEXT").format({"night": 1}),
			"empezar la noche 1")
	screen.free()
	return true


## Al ganar la noche 5, el juego terminó (diseño §5): solo queda volver al menú.
func test_la_victoria_final() -> bool:
	var screen := _make_screen()
	screen.show_ending(NightState.Ending.WON, _make_state(), null, FRIENDS, 5)
	check_eq((screen.get_node("Center/Box/Title") as Label).text, _translated("END_VICTORY_TITLE"), "título")
	check(not (screen.get_node("Center/Box/Buttons/Next") as Button).visible, "no hay noche 6")
	check(not (screen.get_node("Center/Box/Buttons/Retry") as Button).visible, "ni reintentar")
	check((screen.get_node("Center/Box/Buttons/Menu") as Button).visible, "volver al menú")
	screen.free()
	return true


## Al terminar Normal, la pantalla final avisa qué se desbloqueó (docs/26 §3.5).
func test_la_victoria_avisa_lo_desbloqueado() -> bool:
	var screen := _make_screen()
	var none: Array[String] = []
	var unlocked: Array[String] = ["Difícil"]
	screen.show_ending(NightState.Ending.WON, _make_state(), null, FRIENDS, 5, none, unlocked)
	var body := (screen.get_node("Center/Box/Body") as RichTextLabel).get_parsed_text()
	check(body.contains(String(tr("END_UNLOCKED")).format({"difficulty": "Difícil"})), "avisa: " + body)
	screen.free()
	return true


## Al ganar una noche, la nota (Plan 9.9): desde S21aa, el medallón de su metal y las líneas del resumen.
func test_al_ganar_la_nota() -> bool:
	var screen := _make_screen()
	var state := _make_state()
	state.videos.received = 3
	state.asked = 4
	state.waited = 40.0
	state.elapsed = 330.4
	screen.show_ending(NightState.Ending.WON, state, null, FRIENDS)
	screen.skip_reveal()
	check_eq(screen.grade(), "S", "10 s por pedido y ninguna vida perdida: S")
	var caption := screen.get_node("Center/Box/Results/Medal/Caption") as Label
	check_eq(caption.text, _translated("END_GRADE").format({"grade": "S"}), "el nombre de la nota")
	check_eq((screen.get_node("Center/Box/Results/Medal/Sprite") as TextureRect).texture, screen.medal_texture("S"),
			"el medallón de oro")
	check_eq(_values(screen), ["05:30", _translated("END_STAT_WAIT_VALUE").format({"seconds": 10, "goal": 15}),
			"9/9", "3/2"], "lo que duró, la espera, las vidas y los videos (con uno de la calavera)")
	screen.free()
	return true


func test_sin_nota_al_perder_ni_en_el_tutorial() -> bool:
	var screen := _make_screen()
	screen.show_ending(NightState.Ending.SANITY, _make_state(), null, FRIENDS)
	check(not (screen.get_node("Center/Box/Results") as Control).visible, "al perder, no")
	check(screen.get_node("Center/Box").framed, "con el marco")
	check(not screen.is_revealing(), "sin secuencia")
	check_eq((screen.get_node("Center/Box/Buttons") as Control).modulate.a, 1.0, "los botones, enseguida")
	screen.show_ending(NightState.Ending.WON, _make_state(), null, FRIENDS, 0)
	check(not (screen.get_node("Center/Box/Results") as Control).visible, "en el tutorial, no")
	check(not screen.is_revealing(), "sin secuencia en el tutorial")
	screen.free()
	return true


## La victoria (S21aa) es una secuencia, como en Cuphead: sin marco, primero nada; después las líneas en orden, cada
## una con su valor contando y sus rombos; después el medallón, y al final lo que viene y los botones.
func test_la_victoria_aparece_en_orden() -> bool:
	var screen := _make_screen()
	var state := _make_state()
	state.videos.received = 2
	state.asked = 4
	state.waited = 4 * 19.0
	state.friends[1].hurt(1, 0.0)
	screen.show_ending(NightState.Ending.WON, state, null, FRIENDS)
	check(not screen.get_node("Center/Box").framed, "sin el marco")
	check(screen.is_revealing(), "empieza la secuencia")
	check_eq(_revealed(screen), [false, false, false, false], "al principio, ninguna línea")
	check(not (screen.get_node("Center/Box/Results/Medal/Sprite") as Control).visible, "ni el medallón")
	check_eq((screen.get_node("Center/Box/Buttons") as Control).modulate.a, 0.0, "ni los botones")
	check((screen.get_node("Center/Box/Buttons/Next") as Button).visible, "aunque ya están en su lugar")
	_step(screen.FIRST_LINE_AT + 0.05)
	check_eq(_revealed(screen), [true, false, false, false], "la primera línea")
	var finished := []
	screen.reveal_finished.connect(func() -> void: finished.append(true))
	_step(20.0)
	check_eq(_revealed(screen), [true, true, true, true], "todas")
	check_eq(_values(screen)[2], "8/9", "una vida perdida")
	check_eq(_pips(screen), [-1, 2, 2, -1], "19 s contra 15 da 2 puntos, y una vida perdida, 2")
	check((screen.get_node("Center/Box/Results/Medal/Sprite") as Control).visible, "el medallón")
	check_eq(screen.grade(), "A", "4 puntos: A")
	check(not screen.is_revealing(), "terminó")
	check_eq(finished, [true], "avisa que terminó")
	check_eq((screen.get_node("Center/Box/Buttons") as Control).modulate.a, 1.0, "los botones")
	check_eq(screen.position, Vector2.ZERO, "quieta después del temblor")
	screen.free()
	return true


## Un clic salta la secuencia: todo queda a la vista de una vez.
func test_un_clic_salta_la_secuencia() -> bool:
	var screen := _make_screen()
	var state := _make_state()
	state.videos.received = 2
	screen.show_ending(NightState.Ending.WON, state, null, FRIENDS)
	_step(0.5)
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	click.position = Vector2(10, 10)
	(Engine.get_main_loop() as SceneTree).root.push_input(click, true)
	check(not screen.is_revealing(), "se saltó")
	check_eq(_revealed(screen), [true, true, true, true], "todas las líneas")
	check((screen.get_node("Center/Box/Results/Medal/Sprite") as Control).visible, "el medallón")
	check_eq(screen.modulate.a, 1.0, "la pantalla, entera")
	check_eq((screen.get_node("Center/Box/Buttons") as Control).modulate.a, 1.0, "los botones, a la vista")
	var light: float = (screen.get_node("Center/Box/Results/Medal/Sprite").material as ShaderMaterial) \
			.get_shader_parameter(&"light")
	check_eq(light, 1.0, "el medallón, con su metal")
	screen.free()
	return true


## Cada nota tiene su medallón y su metal, y los rombos llenos llevan ese color (decisión de Benja, S21aa).
func test_cada_nota_tiene_su_medallon() -> bool:
	var screen := _make_screen()
	for grade: String in ["S", "A", "B", "C"]:
		var medal: Texture2D = screen.medal_texture(grade)
		check(medal != null and medal.get_size() == Vector2(36, 36), "el medallón de Benja de " + grade)
		check(screen.metal_colors.has(grade), "el metal de " + grade)
	check(screen.medal_texture("A") != screen.medal_texture("S"), "uno distinto por nota")
	var image: Image = screen.medal_texture("B").get_image()
	check_eq(image.get_pixel(0, 0).a, 0.0, "la esquina, fuera del medallón, transparente")
	var inner_black := 0
	for y in image.get_height():
		for x in image.get_width():
			var color := image.get_pixel(x, y)
			if color.a == 1.0 and color.r == 0.0 and color.g == 0.0 and color.b == 0.0:
				inner_black += 1
	check(inner_black > 0, "el negro de adentro (las patas de choike) se queda")
	var sprite := screen.get_node("Center/Box/Results/Medal/Sprite") as TextureRect
	check_eq(sprite.size, Vector2(36, 36) * screen.MEDAL_SCALE, "agrandado a un número entero de veces")
	var state := _make_state()
	state.videos.received = 2
	state.asked = 2
	state.waited = 2 * 25.0
	state.friends[0].hurt(1, 0.0)
	state.friends[2].hurt(1, 0.0)
	screen.show_ending(NightState.Ending.WON, state, null, FRIENDS)
	screen.skip_reveal()
	check_eq(screen.grade(), "B", "25 s contra 15 da 1 punto, y 2 vidas perdidas, 1: B")
	var pip := screen.get_node("Center/Box/Results/Stats/Wait/Pips/Pip0") as TextureRect
	check_eq(pip.modulate, screen.metal_colors["B"], "el rombo lleno, de cobre")
	screen.free()
	return true


## Lo que se muestra en cada línea del resumen, en orden.
func _values(screen: Control) -> Array:
	return _rows(screen).map(func(row: Node) -> String: return row.value_text())


func _revealed(screen: Control) -> Array:
	return _rows(screen).map(func(row: Node) -> bool: return row.is_revealed())


## Cuántos rombos llenó cada línea, o -1 si no da puntos.
func _pips(screen: Control) -> Array:
	return _rows(screen).map(func(row: Node) -> int: return row.filled() if row.points >= 0 else -1)


func _rows(screen: Control) -> Array:
	return screen.get_node("Center/Box/Results/Stats").get_children()


## Avanza los tweens `seconds` segundos, de a poco: así se cumplen también los que nacen en el camino (el medallón).
func _step(seconds: float) -> void:
	var left := seconds
	while left > 0.0:
		for tween: Tween in (Engine.get_main_loop() as SceneTree).get_processed_tweens():
			tween.custom_step(0.05)
		left -= 0.05
