extends Logger
## Anota los errores que Godot imprime (de script o del motor) mientras corre una prueba, para que la prueba al azar los
## atribuya a la semilla y a la noche que los causó. Un error de script no detiene el juego: sin esto solo se vería en
## la consola.

## Los errores anotados, uno por texto.
var lines: Array[String] = []
var _mutex := Mutex.new()


func _log_error(function: String, file: String, line: int, code: String, rationale: String, _editor_notify: bool,
		error_type: int, _script_backtraces: Array) -> void:
	# Los avisos (warnings) no cuentan: solo errores, errores de script y de shader.
	if error_type == Logger.ERROR_TYPE_WARNING:
		return
	var text := "%s:%d (%s) %s" % [file.get_file(), line, function, rationale if not rationale.is_empty() else code]
	_mutex.lock()
	lines.append(text)
	_mutex.unlock()


## Devuelve los errores anotados desde la última vez y los borra.
func take() -> Array[String]:
	_mutex.lock()
	var taken := lines.duplicate()
	lines.clear()
	_mutex.unlock()
	return taken
