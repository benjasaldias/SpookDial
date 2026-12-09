extends "res://test/test_case.gd"

const Fixtures := preload("res://test/content_fixtures.gd")
const PANEL := preload("res://scenes/ui/notebook_panel.tscn")
const NotebookMemory := preload("res://scripts/core/notebook_memory.gd")

var _memory: NotebookMemory
var _entities: Array[EntityData] = []


## Cuaderno con las 2 entidades conocidas en la noche 2 del catálogo de prueba ("beast" y "ghost")
## y la memoria de páginas de los 3 amigos.
func _make_panel() -> Control:
	var catalog := Fixtures.make_catalog()
	_entities = catalog.known_entities(2)
	_memory = NotebookMemory.new(catalog.friends.size())
	var panel := PANEL.instantiate()
	(Engine.get_main_loop() as SceneTree).root.add_child(panel)
	panel.setup(_memory, _entities, catalog.friends)
	return panel


func _tabs(panel: Control) -> Array[Node]:
	return panel.get_node("Page/Layout/Index").get_children()


func _title(panel: Control) -> Label:
	return panel.get_node("Page/Layout/Scroll/Content/Title") as Label


func _body(panel: Control) -> RichTextLabel:
	return panel.get_node("Page/Layout/Scroll/Content/Body") as RichTextLabel


func test_empieza_oculto_y_en_el_indice() -> bool:
	var panel := _make_panel()
	check(not panel.visible, "oculto al inicio")
	panel.open_for(1)
	check(panel.visible, "visible tras abrir")
	check_eq(panel.friend_index, 1, "amigo")
	check_eq(_tabs(panel).size(), 2, "una pestaña por entidad conocida")
	check(not _title(panel).visible, "sin página no hay título")
	check_eq(_body(panel).text, tr(panel.PICK_ENTITY_KEY), "pide elegir una entidad")
	panel.free()
	return true


func test_una_pestana_abre_su_pagina_para_ese_amigo() -> bool:
	var panel := _make_panel()
	panel.open_for(2)
	(_tabs(panel)[1] as Button).pressed.emit()
	check_eq(_memory.page_for(2), _entities[1], "Agustín tiene abierta la página de ghost")
	check_eq(_memory.page_for(0), null, "León sigue en el índice")
	check(_title(panel).visible, "título visible")
	check_eq(_title(panel).text, tr(_entities[1].name_key), "nombre de la entidad")
	check(_body(panel).text.contains(_entities[1].lore_key), "su página")
	check((_tabs(panel)[1] as Button).button_pressed, "su pestaña queda marcada")
	panel.free()
	return true


func test_al_cambiar_de_amigo_salta_a_su_pagina() -> bool:
	var panel := _make_panel()
	_memory.open_page(0, _entities[0])
	panel.open_for(1)
	check(not _title(panel).visible, "Gonzalo está en el índice")
	panel.select_friend(0)
	check_eq(_title(panel).text, tr(_entities[0].name_key), "León está en la página de beast")
	check((_tabs(panel)[0] as Button).button_pressed and not (_tabs(panel)[1] as Button).button_pressed,
			"pestaña de beast")
	panel.free()
	return true


func test_se_actualiza_si_cambia_la_memoria() -> bool:
	var panel := _make_panel()
	panel.open_for(0)
	_memory.open_page(0, _entities[1])
	check_eq(_title(panel).text, tr(_entities[1].name_key), "abre la página")
	_memory.close_page(0)
	check(not _title(panel).visible, "vuelve al índice")
	_memory.open_page(1, _entities[0])
	check(not _title(panel).visible, "la página de otro amigo no cambia lo que se ve")
	panel.free()
	return true


## Desde el 9-dic (pedido de Benja), sin "Ayudando a León": lo dice la pestaña del chat.
func test_no_dice_a_que_amigo_ayuda() -> bool:
	var panel := _make_panel()
	panel.open_for(2)
	check(not panel.has_node("Page/Layout/Friend"), "sin la etiqueta")
	panel.free()
	return true


func test_boceto_solo_si_la_entidad_tiene() -> bool:
	var panel := _make_panel()
	var sketch := panel.get_node("Page/Layout/Scroll/Content/Sketch") as TextureRect
	_memory.open_page(0, _entities[0])
	check(not sketch.visible, "sin boceto")
	_entities[1].sketch = ImageTexture.create_from_image(Image.create(96, 96, false, Image.FORMAT_RGBA8))
	_memory.open_page(0, _entities[1])
	check(sketch.visible, "con boceto")
	check_eq(sketch.texture, _entities[1].sketch, "su boceto")
	panel.free()
	return true


func test_clic_derecho_lo_cierra() -> bool:
	var panel := _make_panel()
	panel.open_for(0)
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_RIGHT
	click.pressed = true
	(panel.get_node("Page") as Control).gui_input.emit(click)
	check(not panel.visible, "oculto tras clic derecho")
	panel.free()
	return true


func test_sus_textos_existen() -> bool:
	var previous := TranslationServer.get_locale()
	TranslationServer.set_locale("es")
	var panel_script := preload("res://scripts/ui/notebook_panel.gd")
	check(String(TranslationServer.translate(panel_script.PICK_ENTITY_KEY)) != panel_script.PICK_ENTITY_KEY,
			"falta NOTEBOOK_PICK_ENTITY en ui.csv")
	TranslationServer.set_locale(previous)
	return true


func test_la_tinta_tapa_la_pagina_unos_segundos() -> bool:
	var panel := _make_panel()
	_memory.open_page(0, _entities[0])
	panel.open_for(0)
	var ink := panel.get_node("InkBlot") as Control
	check(not ink.visible, "sin tinta")
	panel.splash_ink(5.0)
	check(ink.visible, "la mancha tapa la página")
	check_eq(ink.mouse_filter, Control.MOUSE_FILTER_IGNORE, "no tapa los clics")
	ink._process(4.0)
	check(ink.visible, "a los 4 s sigue")
	ink._process(1.1)
	check(not ink.visible, "a los 5 s se fue")
	panel.free()
	return true


func test_el_golpe_cierra_el_cuaderno_y_conserva_la_pagina() -> bool:
	var panel := _make_panel()
	_memory.open_page(0, _entities[1])
	panel.open_for(0)
	check(panel.shows_page(), "abierto en una página")
	panel.slam()
	check(not panel.visible, "se cerró de golpe")
	check(not panel.shows_page(), "cerrado, no muestra nada")
	panel.open_for(0)
	check_eq(_title(panel).text, String(TranslationServer.translate(_entities[1].name_key)), "al abrirlo, la misma página")
	panel.free()
	return true


func test_en_el_indice_no_muestra_una_pagina() -> bool:
	var panel := _make_panel()
	panel.open_for(0)
	check(not panel.shows_page(), "en el índice")
	panel.free()
	return true


## La pestaña usa el nombre corto de la criatura (sin artículo), si lo tiene; el título de la página, su nombre
## (pedido de Benja, 9-dic: así las 7 pestañas de la noche 5 caben en una fila).
func test_la_pestana_usa_el_nombre_corto() -> bool:
	var catalog := Fixtures.make_catalog()
	_entities = catalog.known_entities(2)
	_entities[0].tab_key = "K_SHORT_TAB"
	_memory = NotebookMemory.new(catalog.friends.size())
	var panel := PANEL.instantiate()
	(Engine.get_main_loop() as SceneTree).root.add_child(panel)
	panel.setup(_memory, _entities, catalog.friends)
	check_eq((_tabs(panel)[0] as Button).text, tr("K_SHORT_TAB"), "el nombre corto")
	check_eq((_tabs(panel)[1] as Button).text, tr(_entities[1].name_key), "sin nombre corto, el nombre")
	_memory.open_page(0, _entities[0])
	panel.open_for(0)
	check_eq(_title(panel).text, tr(_entities[0].name_key), "el título, con su nombre")
	panel.free()
	return true


## El espacio de la barra de scroll queda reservado aunque no se vea (9-dic): si el ancho del texto cambiara con la barra,
## una página justo en el límite la haría aparecer y desaparecer sin fin, hasta colgar el juego (la prueba al azar lo
## encontró con las pestañas sin artículo, en la página del Imbunche).
func test_la_barra_de_scroll_tiene_su_espacio_reservado() -> bool:
	var panel := _make_panel()
	var scroll := panel.get_node("Page/Layout/Scroll") as ScrollContainer
	check_eq(scroll.vertical_scroll_mode, ScrollContainer.SCROLL_MODE_RESERVE, "reservado")
	panel.free()
	return true
