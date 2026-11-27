extends "res://test/test_case.gd"
## Lo que pasa en el fondo del menú (pedido de Benja, 27 de noviembre): los glitches cortos con su trozo del sonido
## de VHS, los glitches largos con una ráfaga del sonido de glitch y la respiración que se acerca y se aleja.

const MenuHaunt := preload("res://scripts/core/menu_haunt.gd")

const STEP := 0.02
const CLIPS := [Vector2(0.0, 0.3), Vector2(1.0, 1.27)]
const BURSTS := [Vector2(0.0, 1.72), Vector2(1.84, 3.72), Vector2(3.95, 5.72)]
const GHOST := [Vector2(6.0, 18.5), Vector2(17.9, 27.7)]
const STINGER := [Vector2(0.0, 6.0)]


func _haunt(seed_value := 3, stinger_weight := 0.35) -> MenuHaunt:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var haunt := MenuHaunt.new(rng)
	haunt.clip_regions = PackedVector2Array(CLIPS)
	haunt.burst_segments = PackedVector2Array(BURSTS)
	haunt.presence_segments = [PackedVector2Array(GHOST), PackedVector2Array(STINGER)]
	haunt.presence_weights = PackedFloat32Array([1.0 - stinger_weight, stinger_weight])
	haunt.presence_rises = PackedFloat32Array([2.5, 1.2])
	haunt.start()
	return haunt


## Avanza `seconds` segundos de a STEP y anota cada evento con su momento: [segundos, evento].
func _run(haunt: MenuHaunt, seconds: float, on_step := Callable()) -> Array:
	var log := []
	var now := 0.0
	while now < seconds:
		now += STEP
		for event: MenuHaunt.Event in haunt.advance(STEP):
			log.append([now, event])
		if on_step.is_valid():
			on_step.call(now)
	return log


func _times(log: Array, event: MenuHaunt.Event) -> Array:
	return log.filter(func(entry: Array) -> bool: return entry[1] == event).map(func(entry: Array) -> float:
			return entry[0])


## Un glitch corto dura entre glitch_seconds, y su trozo del sonido de VHS sale entero de un tramo donde suena algo.
func test_el_glitch_corto_y_su_trozo() -> bool:
	for seed_value in 10:
		var haunt := _haunt(seed_value + 1)
		var log := _run(haunt, 120.0, func(_now: float) -> void:
			if haunt.glitch_left <= 0.0:
				return
			var inside := false
			for region: Vector2 in CLIPS:
				if haunt.clip_from >= region.x - 0.001 and haunt.clip_from + haunt.glitch_left <= region.y + 0.001:
					inside = true
			check(inside, "el trozo (desde %.2f) cabe en un tramo con sonido" % haunt.clip_from))
		var starts := _times(log, MenuHaunt.Event.GLITCH_STARTED)
		var ends := _times(log, MenuHaunt.Event.GLITCH_ENDED)
		check(starts.size() >= 8, "en 2 minutos, varios glitches: %d" % starts.size())
		for index in ends.size():
			var length: float = ends[index] - starts[index]
			check(length >= haunt.glitch_seconds.x - STEP and length <= haunt.glitch_seconds.y + STEP,
					"dura entre %s s: %.2f" % [haunt.glitch_seconds, length])
	return true


## Al abrir el menú, el primer glitch llega pronto, y después cada uno espera entre glitch_gap.
func test_los_glitches_espaciados() -> bool:
	var haunt := _haunt()
	var log := _run(haunt, 120.0)
	var starts := _times(log, MenuHaunt.Event.GLITCH_STARTED)
	check(starts[0] <= haunt.glitch_gap.x, "el primero, antes de %s s: %.2f" % [haunt.glitch_gap.x, starts[0]])
	var ends := _times(log, MenuHaunt.Event.GLITCH_ENDED)
	for index in range(1, starts.size()):
		check(starts[index] - ends[index - 1] >= haunt.glitch_gap.x - 1.0,
				"entre dos glitches, al menos unos %s s" % haunt.glitch_gap.x)
	return true


## El glitch largo toca una de las ráfagas del sonido, entera, y la imagen se descompone a tirones mientras suena.
func test_el_glitch_largo_suena_una_rafaga_entera() -> bool:
	var haunt := _haunt()
	var levels := {}
	var log := _run(haunt, 180.0, func(_now: float) -> void:
		if haunt.burst_left > 0.0:
			levels[haunt.glitch_level()] = true)
	var starts := _times(log, MenuHaunt.Event.BURST_STARTED)
	var ends := _times(log, MenuHaunt.Event.BURST_ENDED)
	check(starts.size() >= 4, "en 3 minutos, varios: %d" % starts.size())
	check(starts[0] <= haunt.burst_gap.x, "el primero, antes de %s s: %.1f" % [haunt.burst_gap.x, starts[0]])
	for index in ends.size():
		var length: float = ends[index] - starts[index]
		var fits := BURSTS.any(func(segment: Vector2) -> bool:
				return absf(segment.y - segment.x - length) <= STEP + 0.001)
		check(fits, "dura lo que una ráfaga: %.2f" % length)
	check(levels.has(1.0) and levels.has(MenuHaunt.BURST_REST_LEVEL), "a tirones: %s" % [levels.keys()])
	return true


## Los dos glitches no se juntan.
func test_los_glitches_no_se_juntan() -> bool:
	for seed_value in 5:
		var haunt := _haunt(seed_value + 1)
		var together := [0]
		_run(haunt, 300.0, func(_now: float) -> void:
			if haunt.glitch_left > 0.0 and haunt.burst_left > 0.0:
				together[0] += 1)
		check_eq(together[0], 0, "nunca un glitch corto durante uno largo")
	return true


## Sin glitch, la imagen está tranquila (el shader sigue con su estática suave).
func test_sin_glitch_la_imagen_tranquila() -> bool:
	var haunt := _haunt()
	_run(haunt, 60.0, func(_now: float) -> void:
		if haunt.glitch_left <= 0.0 and haunt.burst_left <= 0.0:
			check_eq(haunt.glitch_level(), 0.0, "tranquila"))
	return true


## La presencia sube suave desde 0 en su tiempo de acercarse y baja suave hasta 0 al final de su tramo: nunca se corta
## de golpe (la respiración tiene eco; pedido de Benja).
func test_la_presencia_se_acerca_y_se_aleja() -> bool:
	var haunt := _haunt()
	var samples := []
	var log := _run(haunt, 120.0, func(_now: float) -> void:
		if haunt.has_presence():
			samples.append([haunt.presence_time, haunt.presence_level(), haunt.presence_length(),
					haunt.rise_seconds()]))
	check(not _times(log, MenuHaunt.Event.PRESENCE_STARTED).is_empty(), "hubo presencias")
	var biggest_jump := 0.0
	for index in samples.size():
		var sample: Array = samples[index]
		if sample[0] <= STEP:
			check(sample[1] < 0.01, "empieza en silencio: %.3f" % sample[1])
		if sample[2] - sample[0] <= STEP:
			check(sample[1] < 0.01, "termina en silencio: %.3f" % sample[1])
		if absf(sample[0] - sample[3]) < STEP / 2.0:
			check(sample[1] > 0.9, "a los %s s está cerca: %.2f" % [sample[3], sample[1]])
		if index > 0 and sample[0] > samples[index - 1][0]:
			biggest_jump = maxf(biggest_jump, absf(sample[1] - samples[index - 1][1]))
	check(biggest_jump < 0.05, "sin saltos de volumen: %.3f" % biggest_jump)
	return true


## Una presencia a la vez, y la siguiente espera entre presence_gap desde que termina la anterior.
func test_una_presencia_a_la_vez() -> bool:
	var haunt := _haunt()
	var log := _run(haunt, 300.0)
	var starts := _times(log, MenuHaunt.Event.PRESENCE_STARTED)
	var ends := _times(log, MenuHaunt.Event.PRESENCE_ENDED)
	check(starts.size() >= 5, "en 5 minutos, varias: %d" % starts.size())
	for index in ends.size():
		check(ends[index] > starts[index], "termina después de empezar")
		if index + 1 < starts.size():
			var gap: float = starts[index + 1] - ends[index]
			check(gap >= haunt.presence_gap.x - STEP and gap <= haunt.presence_gap.y + STEP,
					"la siguiente espera entre %s s: %.1f" % [haunt.presence_gap, gap])
	return true


## Cada presencia toca un respiro entero de su sonido, y a veces es el stinger y a veces la respiración fantasma.
func test_las_presencias_eligen_sonido_y_respiro() -> bool:
	var haunt := _haunt(7)
	var sounds := {}
	var now := 0.0
	while now < 900.0:
		now += STEP
		for event: MenuHaunt.Event in haunt.advance(STEP):
			if event == MenuHaunt.Event.PRESENCE_STARTED:
				sounds[haunt.presence_sound] = true
				var segments: Array = [GHOST, STINGER][haunt.presence_sound]
				check(segments.has(haunt.presence_segment), "un respiro de su sonido")
	check(sounds.has(0) and sounds.has(1), "los dos sonidos salen: %s" % [sounds.keys()])
	var only_ghost := _haunt(7, 0.0)
	var log := []
	now = 0.0
	while now < 600.0:
		now += STEP
		for event: MenuHaunt.Event in only_ghost.advance(STEP):
			if event == MenuHaunt.Event.PRESENCE_STARTED:
				log.append(only_ghost.presence_sound)
	check(not log.is_empty() and log.all(func(sound: int) -> bool: return sound == 0), "sin peso, nunca el stinger")
	return true


## La presencia pasa de un lado al otro: su camino va de 0 a 1.
func test_la_presencia_cruza() -> bool:
	var haunt := _haunt()
	var progress := []
	_run(haunt, 60.0, func(_now: float) -> void:
		if haunt.has_presence():
			progress.append(haunt.presence_progress()))
	check(not progress.is_empty(), "hubo una presencia")
	check(progress[0] < 0.01 and progress.max() > 0.99, "de 0 a 1: %.2f a %.2f" % [progress[0], progress.max()])
	return true
