extends SceneTree
## Juega noches al azar en el escritorio de verdad y dice cuáles no terminan o fallan (sesión F1, docs/35). Es el script de la
## prueba al azar: test/random_player.gd juega, este lo corre muchas veces con semillas distintas.
##
## Uso (con el editor cerrado; `--fixed-fps` es obligatorio: da a cada cuadro un tiempo fijo y hace las partidas repetibles):
##   ~/tools/godot-wsl.sh --headless --fixed-fps 20 --path "$PWD" -s res://test/play_random.gd -- [opciones]
## Opciones, todas con `nombre=valor`:
##   from=1 count=20      semillas desde `from`, `count` noches (por defecto 1 y 8)
##   night=3              solo esa noche (0 a 5); sin ella, todas
##   difficulty=hard      solo esa dificultad (normal, hard, extreme); sin ella, todas
##   style=ideal          solo ese estilo (ideal, torpe, caotico, ausente, saboteador); sin él, los 5
##   quiet=1              no imprime las noches que salieron bien
##   coverage=1           al final, cuántas veces pasó cada cosa que interesa (accidentes, decisiones, videos perdidos...)
## Cada semilla elige una combinación de noche, dificultad y estilo, repartidas parejo; la misma semilla repite la misma
## partida. Sale con código 1 si alguna noche falla (no termina, error de script, medidor fuera de rango, la regla 9).

const ErrorTap := preload("res://test/error_tap.gd")
const NightState := preload("res://scripts/core/night_state.gd")
const RandomPlayer := preload("res://test/random_player.gd")


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var options := _options()
	var catalog: ContentCatalog = load("res://data/catalog.tres")
	var tap := ErrorTap.new()
	OS.add_logger(tap)
	var combos := _combos(catalog, options)
	var first := int(options.get("from", 1))
	var count := int(options.get("count", 8))
	var quiet := int(options.get("quiet", 0)) == 1
	var player := RandomPlayer.new(catalog, self, tap)
	var failed := 0
	var wins := 0
	var endings := {}
	var counts := {}
	var started := Time.get_ticks_msec()
	var baseline_nodes := -1
	var baseline_orphans := -1
	var baseline_objects := -1
	for seed_value in range(first, first + count):
		var combo: Array = combos[seed_value % combos.size()]
		var result: RandomPlayer.Result = await player.play(combo[1], combo[0], seed_value, combo[2])
		var name := _ending_name(result.ending)
		if baseline_nodes < 0:
			baseline_nodes = int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
			baseline_orphans = int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))
			baseline_objects = int(Performance.get_monitor(Performance.OBJECT_COUNT))
		endings[name] = int(endings.get(name, 0)) + 1
		for key: String in result.counts:
			counts[key] = int(counts.get(key, 0)) + int(result.counts[key])
		if result.ending == NightState.Ending.WON:
			wins += 1
		if result.ok():
			if not quiet:
				print("OK     %s -> %s en %d s (%d cuadros)%s" % [result.label(), name, int(result.game_seconds),
						result.frames, _notes_text(result)])
			continue
		failed += 1
		print("FALLA  %s -> %s en %d s (%d cuadros)" % [result.label(), name, int(result.game_seconds), result.frames])
		for problem: String in result.problems:
			print("         - " + problem)
		print(result.final_report)
		for note: String in result.notes:
			print("         . " + note)
	print("\n%d noches jugadas, %d con fallas, %d ganadas, en %.0f s" % [count, failed, wins,
			(Time.get_ticks_msec() - started) / 1000.0])
	print("Cómo terminaron: " + str(endings))
	if baseline_nodes >= 0 and count > 5:
		var nodes := int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)) - baseline_nodes
		var orphans := int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)) - baseline_orphans
		var objects := int(Performance.get_monitor(Performance.OBJECT_COUNT)) - baseline_objects
		print("Lo que quedó vivo entre noches: %+d nodos, %+d huérfanos, %+d objetos (después de %d noches)" % [nodes, orphans,
				objects, count - 1])
	if int(options.get("coverage", 0)) == 1:
		var keys := counts.keys()
		keys.sort()
		for key: String in keys:
			print("  cobertura | %s: %d" % [key, counts[key]])
	quit(1 if failed > 0 else 0)


## Las combinaciones (dificultad, noche, estilo) que se juegan.
func _combos(catalog: ContentCatalog, options: Dictionary) -> Array:
	var combos := []
	var styles := RandomPlayer.STYLE_NAMES
	for difficulty: DifficultyData in catalog.difficulties:
		if options.has("difficulty") and String(difficulty.id) != options["difficulty"]:
			continue
		var nights := range(0, 6) if difficulty == catalog.default_difficulty() else range(1, 6)
		for night: int in nights:
			if options.has("night") and night != int(options["night"]):
				continue
			for style in styles.size():
				if options.has("style") and styles[style] != options["style"]:
					continue
				combos.append([difficulty, night, style])
	if combos.is_empty():
		push_error("ninguna combinación coincide con las opciones")
		quit(2)
	return combos


func _options() -> Dictionary:
	var options := {}
	for argument in OS.get_cmdline_user_args():
		var parts := argument.split("=", true, 1)
		if parts.size() == 2:
			options[parts[0]] = parts[1]
	return options


func _notes_text(result: RandomPlayer.Result) -> String:
	return "" if result.notes.is_empty() else "  [" + "; ".join(result.notes) + "]"


func _ending_name(ending: int) -> String:
	match ending:
		RandomPlayer.ENDED_NONE:
			return "SIN TERMINAR"
		RandomPlayer.ENDED_MENU:
			return "volvió al menú"
		RandomPlayer.ENDED_TUTORIAL:
			return "tutorial terminado"
		RandomPlayer.ENDED_SKIPPED:
			return "tutorial saltado"
	return NightState.Ending.keys()[ending]
