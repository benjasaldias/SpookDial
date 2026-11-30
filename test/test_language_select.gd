extends "res://test/test_case.gd"
## La elección de idioma de la primera vez (pedido de Benja, F6): una pantalla negra con "Language" en ámbar y la lista
## de idiomas, uno bajo otro, cada uno en su propio nombre y con su bandera.

const SCREEN := preload("res://scenes/menu/language_select.tscn")
const GameSettings := preload("res://scripts/core/game_settings.gd")


func _make_screen() -> Control:
	var screen := SCREEN.instantiate()
	screen.use_game_state = false
	(Engine.get_main_loop() as SceneTree).root.add_child(screen)
	return screen


func test_negra_con_language_en_ambar() -> bool:
	var screen := _make_screen()
	check_eq((screen.get_node("Black") as ColorRect).color, Color.BLACK, "fondo negro")
	var title := screen.get_node("Center/Box/Title") as Label
	check_eq(title.text, "Language", "dice Language")
	check_eq(title.get_theme_color(&"font_color"), Color(0.95, 0.72, 0.3, 1), "en ámbar, como los botones del menú")
	screen.free()
	return true


## Los idiomas, uno bajo otro: English con la bandera de EE. UU. y Español con la chilena.
func test_la_lista_con_sus_banderas() -> bool:
	var screen := _make_screen()
	var buttons: Array[Button] = screen.buttons()
	check_eq(buttons.size(), 2, "2 idiomas")
	check(screen.get_node("Center/Box/List") is VBoxContainer, "en una lista vertical")
	check_eq(buttons[0].text, "English", "el inglés")
	check_eq(buttons[0].icon.resource_path, "res://art/ui/flag_us.png", "con la bandera de EE. UU.")
	check_eq(buttons[1].text, "Español", "el español, en su propio nombre (decisión de Benja)")
	check_eq(buttons[1].icon.resource_path, "res://art/ui/flag_cl.png", "con la bandera chilena")
	check(buttons[0].has_focus(), "el primero con el foco, para el teclado")
	screen.free()
	return true


func test_elegir_avisa_el_idioma() -> bool:
	var screen := _make_screen()
	var chosen := []
	screen.language_chosen.connect(func(code: String) -> void: chosen.append(code))
	screen.buttons()[1].pressed.emit()
	screen.buttons()[0].pressed.emit()
	check_eq(chosen, ["es", "en"], "el código de cada uno")
	screen.free()
	return true
