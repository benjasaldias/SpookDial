extends SceneTree
## Capturas de S21w para revisar a ojo el arte animado de Benja: la hora del celular con sus dígitos, en varios
## cuadros de su animación, y una ráfaga de viento en las cortinas y el escritorio. No es una prueba: corre con
## ventana. Sin parallax, cada píxel del arte es un píxel de la captura.
## Uso: ~/tools/godot-wsl.sh --path "$PWD" -s res://test/capture_s21w.gd -- /mnt/c/dev/capturas/s21w --no-parallax
## Guarda en esa carpeta: desk.png (el escritorio entero), phone_HHMM_fN.png (el celular a esa hora, en el cuadro N,
## ampliado ×6), wind_TTT.png (el escritorio entero a los TTT ms de una ráfaga) y menu_TTT.png (el menú a los TTT ms de
## abrirse: empieza con viento).

const DESK := preload("res://scenes/desk/desk.tscn")
const MENU := preload("res://scenes/menu/main_menu.tscn")
## La hora y el cuadro del celular de cada captura: con la burbuja abajo, subiendo, tocando la hora y reventando.
const PHONE_SHOTS := [["00:00", 16], ["01:19", 0], ["02:07", 7], ["03:58", 11], ["04:47", 12], ["06:13", 13]]
const PHONE_RECT := Rect2i(357, 618, 86, 55)
## Los momentos de la ráfaga que se capturan, en segundos desde que empieza.
const WIND_TIMES := [0.0, 0.2, 0.45, 0.7, 0.9, 1.1, 1.35, 1.6]


func _initialize() -> void:
	_capture.call_deferred()


func _capture() -> void:
	var folder: String = OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(folder)
	var desk := DESK.instantiate()
	var manager := desk.get_node("RequestManager")
	manager.night_number = 3
	manager.random_seed = 5
	manager.requests_arrive = false
	root.add_child(desk)
	manager.call_opened()
	await process_frame
	# Nada avanza solo: la captura elige la hora, el cuadro del celular y el momento de la ráfaga.
	desk.set_process(false)
	var phone := desk.get_node("DeskPlane/Phone") as AnimatedSprite2D
	phone.pause()
	for shot: Array in PHONE_SHOTS:
		_set_time(desk, shot[0])
		phone.frame = shot[1]
		var image := await _screen()
		var crop := image.get_region(PHONE_RECT)
		crop.resize(PHONE_RECT.size.x * 6, PHONE_RECT.size.y * 6, Image.INTERPOLATE_NEAREST)
		crop.save_png("%s/phone_%s_f%d.png" % [folder, (shot[0] as String).replace(":", ""), shot[1]])
	_set_time(desk, "04:47")
	phone.frame = 16
	(await _screen()).save_png(folder + "/desk.png")
	var wind := desk.get_node("Wind")
	while not wind.is_blowing():
		wind.advance(0.05, false)
	var now := 0.0
	for time: float in WIND_TIMES:
		wind.advance(time - now, false)
		now = time
		(await _screen()).save_png("%s/wind_%04d.png" % [folder, roundi(time * 1000.0)])
	desk.free()
	var menu := MENU.instantiate()
	root.add_child(menu)
	# El menú avanza su viento solo: se capturan 3 momentos de la primera ráfaga.
	var opened := Time.get_ticks_msec()
	for time: float in [0.1, 0.6, 1.1]:
		while Time.get_ticks_msec() - opened < time * 1000.0:
			await process_frame
		(await _screen()).save_png("%s/menu_%04d.png" % [folder, roundi(time * 1000.0)])
	menu.free()
	await create_timer(0.2).timeout
	print("Capturas guardadas en ", folder)
	quit()


## El celular del escritorio muestra `clock` ("HH:MM").
func _set_time(desk: Node2D, clock: String) -> void:
	var minutes := int(clock.substr(0, 2)) * 60 + int(clock.substr(3, 2))
	var state: RefCounted = desk.get_node("RequestManager").state
	state.elapsed = (minutes + 0.5) / 360.0 * state.balance.night_seconds
	desk._refresh_meters()


func _screen() -> Image:
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	return root.get_texture().get_image()
