extends RefCounted
## El progreso del jugador (docs/26 §3.1): qué dificultades terminó, es decir, en cuáles ganó la noche 5. Va en su propio
## archivo porque la partida (save.cfg) se borra al terminar el juego. Difícil se desbloquea al terminar Normal (decisión
## de Benja, D1). Sin archivo, no se terminó nada.
## Desde el 7-dic (pedido de Benja), también guarda la mejor nota de cada noche en cada dificultad, para la Colección del
## menú: una nota peor no baja la que ya había (decisión de Benja).

const SECTION := "progress"
const FINISHED_KEY := "finished"
## Las notas van en su propia sección, una clave por noche y dificultad ("normal_3").
const GRADES_SECTION := "grades"
## Las notas, de la mejor a la peor (NightGrade).
const GRADE_ORDER: Array[String] = ["S", "A", "B", "C"]

var path := ""


func _init(progress_path: String) -> void:
	path = progress_path


## Se ganó la noche 5 en la dificultad `difficulty_id`.
func has_finished(difficulty_id: StringName) -> bool:
	return _finished(_read()).has(String(difficulty_id))


## Guarda que se terminó la dificultad `difficulty_id`. Lo demás del progreso (las notas) se conserva.
func mark_finished(difficulty_id: StringName) -> Error:
	var file := _read()
	var finished := _finished(file)
	if not finished.has(String(difficulty_id)):
		finished.append(String(difficulty_id))
	file.set_value(SECTION, FINISHED_KEY, finished)
	return file.save(path)


## Se puede elegir `difficulty`: no pide nada o ya se terminó la que pide.
func is_unlocked(difficulty: DifficultyData) -> bool:
	return difficulty.unlocked_by == null or has_finished(difficulty.unlocked_by.id)


## La mejor nota que se sacó en la noche `night` de la dificultad `difficulty_id` ("S", "A", "B" o "C"), o "" si todavía
## no se ganó.
func best_grade(difficulty_id: StringName, night: int) -> String:
	var grade := String(_read().get_value(GRADES_SECTION, _grade_key(difficulty_id, night), ""))
	return grade if GRADE_ORDER.has(grade) else ""


## Guarda la nota `grade` de la noche `night` en `difficulty_id`, solo si es mejor que la que había. Devuelve si cambió.
func record_grade(difficulty_id: StringName, night: int, grade: String) -> bool:
	if not GRADE_ORDER.has(grade) or not is_better(grade, best_grade(difficulty_id, night)):
		return false
	var file := _read()
	file.set_value(GRADES_SECTION, _grade_key(difficulty_id, night), grade)
	return file.save(path) == OK


## `grade` es mejor que `other` ("" es no tener nota, peor que cualquiera).
static func is_better(grade: String, other: String) -> bool:
	if not GRADE_ORDER.has(other):
		return GRADE_ORDER.has(grade)
	return GRADE_ORDER.find(grade) >= 0 and GRADE_ORDER.find(grade) < GRADE_ORDER.find(other)


func clear() -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)


## El archivo del progreso, o uno vacío si no existe.
func _read() -> ConfigFile:
	var file := ConfigFile.new()
	file.load(path)
	return file


## Los ids de las dificultades terminadas, como texto.
static func _finished(file: ConfigFile) -> PackedStringArray:
	return PackedStringArray(file.get_value(SECTION, FINISHED_KEY, PackedStringArray()))


static func _grade_key(difficulty_id: StringName, night: int) -> String:
	return "%s_%d" % [difficulty_id, night]
