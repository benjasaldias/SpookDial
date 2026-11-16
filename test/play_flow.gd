extends SceneTree
## Juega partidas enteras con el GameState y el menú de verdad (sesión F1, docs/35): empezar una partida, jugar noches al
## azar, reintentar, pasar a la siguiente, volver al menú y seguir. Comprueba lo que se cruza al cambiar de escritorio: nada
## queda vivo de la noche anterior, la pausa y el tiempo vuelven a la normalidad y no hay errores de script.
## Los guardados son aparte de los de verdad (user://f1_save.cfg y user://f1_progress.cfg).
##
## Uso, con el editor cerrado (el mismo `--fixed-fps` que play_random.gd):
##   ~/tools/godot-wsl.sh --headless --fixed-fps 20 --path "$PWD" -s res://test/play_flow.gd -- from=1 count=4 nights=6
## Opciones: from (semilla inicial), count (partidas), nights (noches por partida), style (ideal, torpe, caotico, ausente).

const ErrorTap := preload("res://test/error_tap.gd")
const NightState := preload("res://scripts/core/night_state.gd")
const RandomPlayer := preload("res://test/random_player.gd")


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var options := {}
	for argument in OS.get_cmdline_user_args():
		var parts := argument.split("=", true, 1)
		if parts.size() == 2:
			options[parts[0]] = parts[1]
	var catalog: ContentCatalog = load("res://data/catalog.tres")
	var tap := ErrorTap.new()
	OS.add_logger(tap)
	var first := int(options.get("from", 1))
	var count := int(options.get("count", 4))
	var nights := int(options.get("nights", 6))
	var player := RandomPlayer.new(catalog, self, tap)
	var failed := 0
	var played := 0
	for seed_value in range(first, first + count):
		var difficulty: DifficultyData = catalog.difficulties[seed_value % catalog.difficulties.size()]
		var style := seed_value % RandomPlayer.STYLE_NAMES.size()
		if options.has("style"):
			style = RandomPlayer.STYLE_NAMES.find(options["style"])
		var results: Array[RandomPlayer.Result] = await player.play_game(difficulty, seed_value, style as RandomPlayer.Style, nights)
		var game_failed := false
		for result in results:
			played += 1
			if not result.ok():
				game_failed = true
				print("FALLA  partida %d (%s, %s), %s" % [seed_value, difficulty.id, RandomPlayer.STYLE_NAMES[style], result.label()])
				for problem: String in result.problems:
					print("         - " + problem)
				print(result.final_report)
		if game_failed:
			failed += 1
		else:
			var story := []
			for result in results:
				story.append("%d:%s(%ds)" % [result.night, _ending_name(result.ending), int(result.game_seconds)])
			print("OK     partida %d (%s, %s): %s" % [seed_value, difficulty.id, RandomPlayer.STYLE_NAMES[style], ", ".join(story)])
	print("\n%d partidas, %d noches jugadas, %d partidas con fallas" % [count, played, failed])
	quit(1 if failed > 0 else 0)


func _ending_name(ending: int) -> String:
	match ending:
		RandomPlayer.ENDED_NONE:
			return "sin terminar"
		RandomPlayer.ENDED_MENU:
			return "menú o cambio"
		RandomPlayer.ENDED_TUTORIAL:
			return "tutorial"
		RandomPlayer.ENDED_SKIPPED:
			return "saltado"
	return NightState.Ending.keys()[ending]
