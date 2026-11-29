extends "res://test/test_case.gd"
## Lo que muestra la pantalla de victoria (S21aa): lo que duró la noche, la espera, las vidas y los videos, con los
## puntos de la nota.

const Fixtures := preload("res://test/content_fixtures.gd")
const NightState := preload("res://scripts/core/night_state.gd")
const NightResults := preload("res://scripts/core/night_results.gd")


## Estado de la noche 1 del catálogo de prueba: cuota de 2 videos, meta de espera de 15 s.
func _make_state() -> NightState:
	var catalog := Fixtures.make_catalog()
	return NightState.new(catalog.nights()[0], catalog.balance, 3, RandomNumberGenerator.new())


func test_lo_que_duro_la_noche() -> bool:
	var state := _make_state()
	state.elapsed = 449.9
	check_eq(NightResults.new(state).seconds, 449, "segundos enteros")
	check_eq(NightResults.clock(449), "07:29", "como minutos y segundos")
	check_eq(NightResults.clock(5), "00:05", "con ceros")
	return true


func test_la_espera_y_sus_puntos() -> bool:
	var state := _make_state()
	state.asked = 2
	state.waited = 37.0
	var results := NightResults.new(state)
	check_eq([results.wait, results.wait_goal], [19, 15], "18,5 s se redondea a 19")
	check_eq(results.wait_points, 2, "hasta 1,5 veces la meta: 2 puntos")
	return true


func test_las_vidas_y_sus_puntos() -> bool:
	var state := _make_state()
	state.friends[0].hurt(2, 0.0)
	var results := NightResults.new(state)
	check_eq([results.lives, results.lives_max], [7, 9], "le quedan 7 de 9")
	check_eq(results.life_points, 1, "2 perdidas: 1 punto")
	return true


## En Extremo un amigo empieza herido: esa herida no cuenta para la nota, así que tampoco se muestra como perdida.
func test_la_herida_de_extremo_no_se_muestra_como_perdida() -> bool:
	var state := _make_state()
	state.friends[1].health = 1
	var results := NightResults.new(state)
	check_eq([results.lives, results.lives_max], [7, 7], "empezaron con 7")
	check_eq(results.life_points, 3, "ninguna perdida")
	state.friends[1].health = 2
	state.friends[1].hurt(1, 0.0)
	results = NightResults.new(state)
	check_eq([results.lives, results.lives_max], [7, 8], "empezó con 2 y perdió una esa noche")
	check_eq(results.life_points, 2, "esa sí cuenta")
	return true


func test_los_videos_y_la_nota() -> bool:
	var state := _make_state()
	state.videos.received = 3
	state.asked = 3
	state.waited = 30.0
	var results := NightResults.new(state)
	check_eq([results.videos, results.quota], [3, 2], "pueden pasar de la cuota")
	check_eq(results.grade, "S", "10 s y ninguna vida perdida")
	return true
