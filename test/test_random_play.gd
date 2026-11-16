extends "res://test/test_case.gd"
## La prueba al azar (F1, docs/35), en chico: unas pocas noches jugadas por test/play_random.gd en otro proceso, porque
## necesita que el motor deje pasar cuadros y las pruebas de aquí corren sin cuadros. Para muchas noches, `tools/play_random.sh`.


## Corre play_random.gd con `options` y devuelve [código de salida, texto]. El texto trae solo las noches con fallas.
func _play(options: Array[String]) -> Array:
	var arguments: Array[String] = ["--headless", "--fixed-fps", "20", "--path", ProjectSettings.globalize_path("res://"),
			"-s", "res://test/play_random.gd", "--"]
	arguments.append_array(options)
	var output := []
	var code := OS.execute(OS.get_executable_path(), arguments, output, true)
	var text := "\n".join(output).replace("\r", "")
	var failures := []
	for line: String in text.split("\n"):
		if line.begins_with("FALLA") or line.begins_with("         - "):
			failures.append(line)
	return [code, text, "\n".join(failures)]


## 6 veces la noche 1 (con su historia) en las 3 dificultades, con el saboteador (que juega bien y recibe interferencias,
## heridas y aturdimientos en el peor momento; en Extremo, con un amigo herido desde el principio): cada una tiene que terminar,
## sin errores de script ni medidores fuera de rango, y sin que la historia ni un accidente maten a un amigo.
func test_la_noche_1_del_saboteador_termina_sin_errores() -> bool:
	var result := _play(["from=1", "count=6", "night=1", "style=saboteador", "quiet=1"])
	check(result[2] == "", "noches con fallas:\n" + result[2])
	check_eq(result[0], 0, "play_random.gd termina bien (si no, el motor no cargó el script: revisa el error)")
	check(String(result[1]).contains("6 noches jugadas, 0 con fallas"), "jugó las 6 noches")
	return true


## El tutorial jugado por quien sigue a León y a veces toca cualquier cosa: termina y llega a las tarjetas.
func test_el_tutorial_jugado_al_azar_termina() -> bool:
	var result := _play(["from=1", "count=2", "night=0", "style=ideal", "quiet=1"])
	check(result[2] == "", "tutorial con fallas:\n" + result[2])
	check_eq(result[0], 0, "play_random.gd termina bien")
	return true
