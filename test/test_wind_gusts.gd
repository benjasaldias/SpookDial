extends "res://test/test_case.gd"

const WindGusts := preload("res://scripts/core/wind_gusts.gd")

## Una vuelta de la animación del viento de las cortinas, como la de Benja.
const CYCLE := 1.73


func _gusts(seed_value := 5) -> WindGusts:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	return WindGusts.new(BalanceData.new(), rng, CYCLE)


## Avanza de a 0,1 s hasta que empieza una ráfaga, o `limit` segundos. Devuelve los segundos que pasaron.
func _until_gust(gusts: WindGusts, allowed := true, limit := 60.0) -> float:
	var waited := 0.0
	while not gusts.blowing and waited < limit:
		gusts.advance(0.1, allowed)
		waited += 0.1
	return waited


## Entre una ráfaga y la otra pasan unos segundos al azar (wind_gap; pedido de Benja, 26 de noviembre).
func test_la_primera_rafaga_llega_tras_la_calma() -> bool:
	var balance := BalanceData.new()
	for seed_value in 20:
		var waited := _until_gust(_gusts(seed_value + 1))
		check(waited >= balance.wind_gap.x - 0.11 and waited <= balance.wind_gap.y + 0.11,
				"la primera, entre %s y %s s: %.1f" % [balance.wind_gap.x, balance.wind_gap.y, waited])
	return true


## Cada ráfaga dura vueltas enteras de la animación: termina con las cortinas en su lugar.
func test_dura_vueltas_enteras() -> bool:
	var balance := BalanceData.new()
	for seed_value in 20:
		var gusts := _gusts(seed_value + 1)
		_until_gust(gusts)
		var loops := gusts.length / CYCLE
		check(is_equal_approx(loops, roundf(loops)), "vueltas enteras: %.2f" % loops)
		check(roundi(loops) >= balance.wind_loops.x and roundi(loops) <= balance.wind_loops.y,
				"entre %d y %d vueltas: %d" % [balance.wind_loops.x, balance.wind_loops.y, roundi(loops)])
	return true


func test_la_rafaga_termina_y_vuelve_la_calma() -> bool:
	var gusts := _gusts()
	_until_gust(gusts)
	gusts.advance(gusts.length - 0.05, true)
	check(gusts.blowing, "todavía sopla")
	gusts.advance(0.1, true)
	check(not gusts.blowing, "terminó")
	var waited := _until_gust(gusts)
	check(waited >= BalanceData.new().wind_gap.x - 0.11, "la siguiente espera su calma: %.1f" % waited)
	return true


## La vuelta: en qué cuadro van las cortinas y, repartido, el escritorio.
func test_sabe_en_que_parte_de_la_vuelta_va() -> bool:
	var gusts := _gusts()
	_until_gust(gusts)
	check(is_equal_approx(gusts.cycle_progress(), 0.0), "empieza al principio de la vuelta")
	gusts.advance(CYCLE * 1.5, true)
	check(is_equal_approx(gusts.cycle_progress(), 0.5), "en la segunda vuelta, a la mitad")
	check(is_equal_approx(gusts.cycle_time(), CYCLE / 2.0), "a la mitad, en segundos")
	return true


## Con las cortinas cerradas no sopla: la ráfaga que tocaba se salta y se espera otra calma.
func test_con_las_cortinas_cerradas_no_sopla() -> bool:
	var gusts := _gusts()
	var waited := _until_gust(gusts, false, 120.0)
	check(not gusts.blowing, "en 2 minutos cerradas, nunca")
	waited = _until_gust(gusts)
	check(waited >= BalanceData.new().wind_gap.x - 0.11 or gusts.blowing, "al abrirlas, espera su calma")
	return true


## Si se cierran a mitad de una ráfaga, se corta.
func test_cerrar_las_cortinas_corta_la_rafaga() -> bool:
	var gusts := _gusts()
	_until_gust(gusts)
	gusts.advance(0.5, false)
	check(not gusts.blowing, "se cortó")
	check(is_equal_approx(gusts.loudness(), 0.0), "y no suena")
	return true


## El viento sube al empezar y se apaga antes de terminar, mientras las cortinas vuelven a su lugar.
func test_sube_y_se_apaga() -> bool:
	var gusts := _gusts()
	check(is_equal_approx(gusts.loudness(), 0.0), "en calma, nada")
	_until_gust(gusts)
	check(gusts.loudness() < 0.2, "empieza bajo")
	gusts.advance(WindGusts.FADE_IN_SECONDS, true)
	check(gusts.loudness() > 0.9, "sube en un segundo")
	gusts.advance(gusts.length - gusts.time - 0.1, true)
	check(gusts.loudness() < 0.1, "al final, casi apagado")
	return true
