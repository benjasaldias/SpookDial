extends "res://test/test_case.gd"

const AudioSyncRound := preload("res://scripts/core/audio_sync_round.gd")


## Ronda de `beats` aplausos a 100 golpes por minuto (corcheas de 0,3 s), con ±0,15 s de tolerancia.
func _round(beats := 4, seed_value := 6) -> AudioSyncRound:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	return AudioSyncRound.new(beats, 100.0, 0.15, rng)


## Avanza la ronda hasta `time` segundos desde que empezó. Devuelve las corcheas a las que llegó.
func _advance_to(sync_round: AudioSyncRound, time: float) -> Array[int]:
	return sync_round.advance(time - sync_round.elapsed)


## Golpea en cada aplauso del patrón, `offset` segundos después de su hora.
func _tap_pattern(sync_round: AudioSyncRound, offset: float) -> void:
	for call_step: int in sync_round.pattern:
		_advance_to(sync_round, sync_round.response_start() + call_step * sync_round.step_seconds + offset)
		sync_round.tap()


func test_el_patron() -> bool:
	for beats: int in [4, 8]:
		for seed_value in 20:
			var sync_round := _round(beats, seed_value)
			var unique := {}
			for step: int in sync_round.pattern:
				unique[step] = true
			check_eq(unique.size(), beats, "%d aplausos distintos" % beats)
			check_eq(sync_round.pattern[0], 0, "el primero, al comienzo")
			check(sync_round.pattern[-1] < beats * 2, "dentro de sus %d corcheas" % (beats * 2))
			var sorted := sync_round.pattern.duplicate()
			sorted.sort()
			check_eq(sync_round.pattern, sorted, "en orden")
	return true


func test_las_partes_de_la_ronda() -> bool:
	var sync_round := _round()
	check_eq(sync_round.step_seconds, 0.3, "una corchea a 100 golpes por minuto")
	check_eq(sync_round.total_steps(), 24, "la cuenta (4), el amigo (8), la cuenta regresiva (4) y Matías (8)")
	check_eq(sync_round.phase(), AudioSyncRound.Phase.COUNT_IN, "empieza con la cuenta")
	_advance_to(sync_round, 1.2)
	check_eq(sync_round.phase(), AudioSyncRound.Phase.CALL, "a los 1,2 s (2 golpes de la base) aplaude el amigo")
	_advance_to(sync_round, 3.6)
	check_eq(sync_round.phase(), AudioSyncRound.Phase.COUNTDOWN, "a los 3,6 s, la cuenta regresiva")
	_advance_to(sync_round, 4.6)
	check_eq(sync_round.phase(), AudioSyncRound.Phase.COUNTDOWN, "sigue hasta casi los 4,8 s")
	_advance_to(sync_round, 4.7)
	check_eq(sync_round.phase(), AudioSyncRound.Phase.RESPONSE, "0,1 s antes de los 4,8 s, le toca a Matías")
	return true


func test_suenan_la_base_y_los_aplausos() -> bool:
	var sync_round := _round()
	check_eq(_advance_to(sync_round, 4.75), range(16), "las 16 corcheas de la cuenta, del amigo y de la cuenta regresiva")
	check_eq(range(4).filter(sync_round.is_beat), [0, 2], "la cuenta: 2 golpes de la base")
	check_eq(range(16).filter(sync_round.is_beat), [0, 2, 4, 6, 8, 10, 12, 14], "la base, en cada golpe")
	check_eq(range(24).filter(sync_round.is_accent), [4, 16], "más fuerte al empezar el amigo y al empezar Matías")
	var claps := range(24).filter(sync_round.is_clap).map(func(step: int) -> int: return step - 4)
	check_eq(claps, sync_round.pattern, "el amigo aplaude su patrón, después de la cuenta")
	return true


## Entre el amigo y Matías, 2 golpes de la base partidos en 4 corcheas: «3», «2», «1» y «YA» (pedido de Benja tras las
## pruebas con personas, 28 de noviembre).
func test_la_cuenta_regresiva() -> bool:
	var sync_round := _round()
	check(is_equal_approx(sync_round.countdown_start(), 3.6), "empieza al terminar las 8 corcheas del amigo")
	check(is_equal_approx(sync_round.response_start() - sync_round.countdown_start(), 1.2), "dura 2 golpes")
	check_eq(range(24).map(sync_round.countdown_step),
			[-1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 0, 1, 2, 3, -1, -1, -1, -1, -1, -1, -1, -1],
			"una corchea por número, en las corcheas 12 a 15")
	check_eq(sync_round.countdown_index(), -1, "sin cuenta al empezar")
	var seen: Array[int] = []
	for time: float in [3.65, 3.95, 4.25, 4.55, 4.85]:
		_advance_to(sync_round, time)
		seen.append(sync_round.countdown_index())
	check_eq(seen, [0, 1, 2, 3, 3], "el «YA» sigue a la vista en la primera corchea de Matías")
	check_eq(sync_round.tap(), AudioSyncRound.Tap.HIT, "Matías acierta el primero")
	_advance_to(sync_round, 5.0)
	check_eq(sync_round.countdown_index(), 3, "el «YA» sigue hasta el final de esa corchea")
	_advance_to(sync_round, 5.15)
	check_eq(sync_round.countdown_index(), -1, "y se va al terminar esa corchea")
	return true


## Cuántas corcheas lleva a la vista el número de la cuenta: el «YA» llega a 2, porque sigue mientras se apaga.
func test_lo_que_lleva_cada_numero() -> bool:
	var sync_round := _round()
	_advance_to(sync_round, 3.6 + 0.15)
	check(is_equal_approx(sync_round.countdown_beats(), 0.5), "media corchea del «3»")
	_advance_to(sync_round, 3.6 + 0.3 * 3 + 0.06)
	check(is_equal_approx(sync_round.countdown_beats(), 0.2), "el «YA», recién llegado")
	_advance_to(sync_round, 4.8)
	sync_round.tap()
	_advance_to(sync_round, 4.8 + 0.12)
	check(is_equal_approx(sync_round.countdown_beats(), 1.4), "el «YA», ya en la corchea de Matías")
	return true


## Si se falla, la cuenta regresiva se va: no hay nada que repetir.
func test_al_fallar_no_hay_cuenta() -> bool:
	var sync_round := _round()
	_advance_to(sync_round, 4.7)
	sync_round.tap()
	sync_round.tap()
	check(sync_round.failed, "el segundo golpe sobró")
	check_eq(sync_round.countdown_index(), -1, "sin cuenta")
	return true


## El marcador de la fila llega al centro de cada luz en su corchea, en la parte del amigo y en la de Matías; entra una
## corchea antes de cada parte y no se ve en la cuenta, entre las partes ni al terminar (feedback de los testers, 29-nov).
func test_el_marcador() -> bool:
	var sync_round := _round()
	var step := sync_round.step_seconds
	_advance_to(sync_round, sync_round.call_start() - 1.5 * step)
	check(is_inf(sync_round.marker()), "en la cuenta no se ve")
	_advance_to(sync_round, sync_round.call_start() - 0.5 * step)
	check(is_equal_approx(sync_round.marker(), -0.5), "entra antes del amigo")
	_advance_to(sync_round, sync_round.call_start() + 3.0 * step)
	check(is_equal_approx(sync_round.marker(), 3.0), "en el borde de la luz 3 cuando suena la corchea 3 del amigo")
	_advance_to(sync_round, sync_round.countdown_start() + 1.0 * step)
	check(is_inf(sync_round.marker()), "en la cuenta regresiva se va")
	_advance_to(sync_round, sync_round.response_start() - 0.5 * step)
	check(is_equal_approx(sync_round.marker(), -0.5), "entra antes de Matías")
	for call_step: int in sync_round.pattern:
		_advance_to(sync_round, sync_round.response_start() + call_step * step)
		check(is_equal_approx(sync_round.marker(), float(call_step)), "en la luz %d cuando hay que golpear" % call_step)
		sync_round.tap()
	check(sync_round.succeeded, "siguiendo el marcador sale bien")
	check(is_inf(sync_round.marker()), "al terminar no se ve")
	return true


func test_si_repite_el_ritmo_sale_bien() -> bool:
	var sync_round := _round()
	_tap_pattern(sync_round, 0.1)
	check(sync_round.succeeded, "con golpes 0,1 s tarde, sale bien")
	check_eq(sync_round.phase(), AudioSyncRound.Phase.DONE, "y termina")
	check_eq(sync_round.hits(), sync_round.pattern, "acertó todos")
	sync_round = _round()
	_tap_pattern(sync_round, -0.1)
	check(sync_round.succeeded, "0,1 s antes, también")
	return true


func test_un_golpe_de_mas_sale_mal() -> bool:
	var sync_round := _round()
	_advance_to(sync_round, sync_round.response_start())
	check_eq(sync_round.tap(), AudioSyncRound.Tap.HIT, "el primero, a tiempo")
	check_eq(sync_round.tap(), AudioSyncRound.Tap.MISS, "otro golpe en el mismo aplauso sobra")
	check(sync_round.failed and sync_round.phase() == AudioSyncRound.Phase.DONE, "sale mal")
	return true


func test_si_se_le_pasa_un_aplauso_sale_mal() -> bool:
	var sync_round := _round()
	_advance_to(sync_round, sync_round.response_start() + 0.16)
	check(sync_round.failed, "no golpeó el primero")
	check_eq(sync_round.advance(1.0), [], "terminó: ya no suena nada")
	return true


func test_los_golpes_antes_de_su_parte_no_cuentan() -> bool:
	var sync_round := _round()
	_advance_to(sync_round, 1.0)
	check_eq(sync_round.tap(), AudioSyncRound.Tap.IGNORED, "en la cuenta")
	_advance_to(sync_round, 3.0)
	check_eq(sync_round.tap(), AudioSyncRound.Tap.IGNORED, "mientras aplaude el amigo")
	_advance_to(sync_round, 4.2)
	check_eq(sync_round.tap(), AudioSyncRound.Tap.IGNORED, "en la cuenta regresiva, antes del «YA»")
	check(not sync_round.failed, "no sale mal")
	_tap_pattern(sync_round, 0.0)
	check(sync_round.succeeded, "y después puede repetirlo")
	return true


func test_con_8_aplausos_dura_dos_compases() -> bool:
	var sync_round := _round(8)
	check_eq(sync_round.steps, 16, "16 corcheas para el amigo")
	check(is_equal_approx(sync_round.response_start(), 7.2), "Matías empieza a los 7,2 s: 4 + 16 + 4 corcheas")
	_tap_pattern(sync_round, 0.05)
	check(sync_round.succeeded, "sale bien")
	return true


## Los sonidos salen `lead` segundos antes de su corchea, cada uno una sola vez, y en orden.
func test_los_sonidos_salen_antes() -> bool:
	var sync_round := _round()
	var step := sync_round.step_seconds
	check_eq(sync_round.sounds_due(0.05), [0], "la primera corchea, enseguida")
	_advance_to(sync_round, step - 0.06)
	check_eq(sync_round.sounds_due(0.05), [], "todavía no")
	_advance_to(sync_round, step - 0.04)
	check_eq(sync_round.sounds_due(0.05), [1], "la segunda, 0,05 s antes")
	check_eq(sync_round.sounds_due(0.05), [], "una sola vez")
	_advance_to(sync_round, 3.0 * step - 0.04)
	check_eq(sync_round.sounds_due(0.05), [2, 3], "las que faltaban, en orden")
	return true
