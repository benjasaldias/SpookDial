extends "res://test/test_case.gd"

const DESK := preload("res://scenes/desk/desk.tscn")


## El escritorio con un azar fijo. El viento avanza solo cuando la prueba lo pide.
func _make_desk() -> Node2D:
	var desk := DESK.instantiate()
	desk.get_node("RequestManager").night_number = 3
	desk.get_node("RequestManager").random_seed = 11
	(Engine.get_main_loop() as SceneTree).root.add_child(desk)
	desk.get_node("RequestManager").call_opened()
	return desk


func _wind(desk: Node2D) -> Node:
	return desk.get_node("Wind")


func _curtains(desk: Node2D) -> AnimatedSprite2D:
	return desk.get_node("WallPlane/Curtains") as AnimatedSprite2D


func _desk_surface(desk: Node2D) -> AnimatedSprite2D:
	return desk.get_node("DeskPlane/DeskSurface") as AnimatedSprite2D


func _sound(desk: Node2D) -> AudioStreamPlayer:
	return desk.get_node("Wind/WindSound") as AudioStreamPlayer


## Avanza el viento de a 0,05 s hasta que empieza una ráfaga (a lo más 60 s).
func _until_gust(desk: Node2D) -> void:
	var waited := 0.0
	while not _wind(desk).is_blowing() and waited < 60.0:
		_wind(desk).advance(0.05, false)
		waited += 0.05
	check(_wind(desk).is_blowing(), "llegó una ráfaga")


## Avanza el viento `seconds` segundos, de a 0,05.
func _blow(desk: Node2D, seconds: float, busy := false) -> void:
	for _step in roundi(seconds / 0.05):
		_wind(desk).advance(0.05, busy)


func test_en_calma_las_cortinas_y_el_escritorio_quietos() -> bool:
	var desk := _make_desk()
	check_eq(_curtains(desk).animation, &"Open", "las cortinas abiertas")
	check_eq(_desk_surface(desk).animation, &"Idle", "el escritorio sin viento")
	check(not _sound(desk).playing, "no suena")
	desk.free()
	return true


## Una ráfaga mueve las cortinas en loop y la luz del escritorio, con su sonido (pedido de Benja, 26 de noviembre).
func test_una_rafaga_mueve_las_cortinas_y_el_escritorio() -> bool:
	var desk := _make_desk()
	_until_gust(desk)
	check_eq(_curtains(desk).animation, &"Wind", "las cortinas con viento")
	check_eq(_desk_surface(desk).animation, &"IdleWind", "el escritorio con viento")
	check(_sound(desk).playing, "suena el viento")
	_blow(desk, 1.0)
	check(_wind(desk).is_sounding(), "se oye")
	desk.free()
	return true


## Las cortinas siguen los tiempos de Benja, y los 4 cuadros del escritorio se reparten parejo en cada vuelta.
func test_el_escritorio_va_al_ritmo_de_las_cortinas() -> bool:
	var desk := _make_desk()
	var wind := _wind(desk)
	_until_gust(desk)
	var time: float = wind.gusts.time
	_blow(desk, 0.5 - time)
	check_eq(_curtains(desk).frame, 5, "a los 0,5 s, el cuadro 6 de las cortinas (0,49 a 0,59 s)")
	check_eq(_desk_surface(desk).frame, 1, "a los 0,5 s, el cuadro 2 del escritorio")
	var cycle: float = wind.cycle_seconds()
	check(absf(cycle - 1.73) < 0.001, "una vuelta de las cortinas dura 1,73 s: %.3f" % cycle)
	_blow(desk, cycle * 0.8 - 0.5)
	check_eq(_desk_surface(desk).frame, 3, "en el último cuarto de la vuelta, el último cuadro")
	_blow(desk, cycle * 0.3)
	check_eq(_desk_surface(desk).frame, 0, "en la vuelta siguiente, otra vez el primero")
	desk.free()
	return true


## Termina con las cortinas en su lugar, y el sonido se apaga.
func test_la_rafaga_termina_en_calma() -> bool:
	var desk := _make_desk()
	var wind := _wind(desk)
	_until_gust(desk)
	_blow(desk, wind.gusts.length + 0.5)
	check(not wind.is_blowing(), "terminó")
	check_eq(_curtains(desk).animation, &"Open", "las cortinas quietas")
	check_eq(_desk_surface(desk).animation, &"Idle", "el escritorio quieto")
	check(not _sound(desk).playing, "ya no suena")
	desk.free()
	return true


## El corte del pasa bajos del canal Wind, en Hz.
func _cutoff() -> float:
	var bus := AudioServer.get_bus_index(&"Wind")
	return (AudioServer.get_bus_effect(bus, 0) as AudioEffectLowPassFilter).cutoff_hz


## Con las cortinas cerradas la ráfaga sigue: las cortinas y la luz quedan quietas y el viento se oye apagado
## (decisión de Benja, 27 de noviembre). Al abrirlas, se mueven de nuevo y se oye claro.
func test_con_las_cortinas_cerradas_se_oye_apagado() -> bool:
	var desk := _make_desk()
	var wind := _wind(desk)
	_until_gust(desk)
	_blow(desk, 1.0)
	check(_cutoff() > 20000.0, "abiertas, se oye claro")
	_curtains(desk).clicked.emit()
	check_eq(_curtains(desk).animation, &"Closed", "cerradas")
	check_eq(_desk_surface(desk).animation, &"Idle", "el escritorio quieto")
	_blow(desk, 0.5)
	check(wind.is_blowing(), "la ráfaga sigue")
	check(wind.is_sounding(), "y se oye")
	check(is_equal_approx(wind.muffle(), 1.0), "apagado")
	check(absf(_cutoff() - wind.muffled_cutoff_hz) < 1.0, "con el pasa bajos: %.0f Hz" % _cutoff())
	_curtains(desk).clicked.emit()
	check_eq(_curtains(desk).animation, &"Wind", "al abrirlas, se mueven otra vez")
	_blow(desk, 0.5)
	check(is_equal_approx(wind.muffle(), 0.0), "y se oye claro")
	desk.free()
	return true


## Con las cortinas cerradas también llegan ráfagas: suenan apagadas desde el principio.
func test_con_las_cortinas_cerradas_tambien_sopla() -> bool:
	var desk := _make_desk()
	_curtains(desk).clicked.emit()
	_blow(desk, 0.5)
	_until_gust(desk)
	check_eq(_curtains(desk).animation, &"Closed", "las cortinas quietas")
	_blow(desk, 1.0)
	check(_wind(desk).is_sounding(), "se oye")
	check(is_equal_approx(_wind(desk).muffle(), 1.0), "apagado")
	desk.free()
	return true


## Si algo se asoma a mitad de una ráfaga, su sombra se mueve con el viento, en el mismo cuadro.
func test_la_sombra_tambien_se_mueve_con_el_viento() -> bool:
	var desk := _make_desk()
	_until_gust(desk)
	_blow(desk, 0.6)
	var frame := _desk_surface(desk).frame
	desk.get_node("Screamers").play(ScareKind.Kind.JUMPSCARE)
	check_eq(_desk_surface(desk).animation, &"EnemyWind", "con sombra y viento")
	check_eq(_desk_surface(desk).frame, frame, "en el mismo cuadro")
	desk.free()
	return true


## Durante una ronda de Audio Sync o un audio de un amigo, el viento no se oye, pero las cortinas se siguen moviendo.
func test_ocupado_no_se_oye() -> bool:
	var desk := _make_desk()
	_until_gust(desk)
	_blow(desk, 1.0)
	check(_wind(desk).is_sounding(), "se oye")
	_blow(desk, 0.5, true)
	check(not _wind(desk).is_sounding(), "ocupado, no se oye")
	check_eq(_curtains(desk).animation, &"Wind", "las cortinas siguen con viento")
	desk.free()
	return true
