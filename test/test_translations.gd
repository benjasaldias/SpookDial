extends "res://test/test_case.gd"
## Los textos en los 2 idiomas (desde F6, 30-nov): los 4 CSV de data/text/ tienen una columna por idioma, registrada en el
## proyecto. Cada texto en inglés lleva lo mismo que hace funcionar al español: sus {valores}, sus frases clickeables
## entre asteriscos, lo azul entre virgulillas y sus etiquetas de BBCode.

const ContentValidator := preload("res://scripts/core/content_validator.gd")
const GameSettings := preload("res://scripts/core/game_settings.gd")
const FILES := ["messages", "notebook", "phone", "ui"]
const LOCALES := ["es", "en"]


## Las filas de un CSV: [clave, español, inglés].
func _rows(file_name: String) -> Array[PackedStringArray]:
	var rows: Array[PackedStringArray] = []
	var file := FileAccess.open("res://data/text/%s.csv" % file_name, FileAccess.READ)
	check(file != null, "se abre %s.csv" % file_name)
	if file == null:
		return rows
	var header := file.get_csv_line()
	check_eq(header, PackedStringArray(["keys", "es", "en"]), "columnas de %s.csv" % file_name)
	while not file.eof_reached():
		var row := file.get_csv_line()
		if row.size() == 1 and row[0].is_empty():
			continue
		rows.append(row)
	return rows


## Lo que se busca con `pattern` en `text`, en orden.
func _found(pattern: String, text: String) -> Array[String]:
	var regex := RegEx.create_from_string(pattern)
	var found: Array[String] = []
	for match_result: RegExMatch in regex.search_all(text):
		found.append(match_result.get_string())
	return found


func test_las_traducciones_estan_registradas() -> bool:
	var registered: PackedStringArray = ProjectSettings.get_setting("internationalization/locale/translations", PackedStringArray())
	for file_name: String in FILES:
		for locale: String in LOCALES:
			var path := "res://data/text/%s.%s.translation" % [file_name, locale]
			check(registered.has(path), "registrada: " + path)
			check(ResourceLoader.exists(path), "importada: " + path)
	check_eq(ProjectSettings.get_setting("internationalization/locale/fallback"), "es", "idioma de respaldo")
	return true


func test_traduce_a_los_dos_idiomas() -> bool:
	var previous := TranslationServer.get_locale()
	TranslationServer.set_locale("es")
	check_eq(String(TranslationServer.translate("NIGHT_3_PLACE")), "Bosque", "español")
	check_eq(String(TranslationServer.translate("STORY_N1_INTRO_1")), "Holaaa a todos y bienvenidos a Acá Penan!!",
			"la historia en español")
	TranslationServer.set_locale("en")
	check_eq(String(TranslationServer.translate("NIGHT_3_PLACE")), "The forest", "inglés")
	check_eq(String(TranslationServer.translate("STORY_N1_INTRO_1")), "Hellooo everyone and welcome to Dead Air!!",
			"la historia en inglés, con el canal Dead Air (decisión de Benja)")
	check_eq(String(TranslationServer.translate("ENTITY_CUERO_NAME")), "The Hide", "las criaturas con nombre en inglés")
	check_eq(String(TranslationServer.translate("ENTITY_TRAUCO_NAME")), "Trauco", "y las del folclore, sin traducir")
	TranslationServer.set_locale(previous)
	return true


## Cada texto tiene sus 2 idiomas: ninguna celda vacía y ninguna clave repetida.
func test_cada_texto_tiene_espanol_e_ingles() -> bool:
	var seen := {}
	for file_name: String in FILES:
		for row: PackedStringArray in _rows(file_name):
			check_eq(row.size(), 3, "%s: 3 columnas en %s.csv" % [row[0], file_name])
			if row.size() < 3:
				continue
			check(not seen.has(row[0]), "%s: la clave se repite" % row[0])
			seen[row[0]] = true
			check(not row[1].strip_edges().is_empty(), "%s: falta el español" % row[0])
			check(not row[2].strip_edges().is_empty(), "%s: falta el inglés" % row[0])
	check(seen.size() > 800, "están todos los textos (%d)" % seen.size())
	return true


## El inglés lleva lo mismo que hace funcionar al español: los {valores} que se reemplazan, las frases entre asteriscos
## (clickeables, o en amarillo en el tutorial), lo azul entre virgulillas, las etiquetas de BBCode, las líneas y las
## viñetas.
func test_el_ingles_lleva_lo_mismo_que_el_espanol() -> bool:
	for file_name: String in FILES:
		for row: PackedStringArray in _rows(file_name):
			if row.size() < 3:
				continue
			var es := row[1]
			var en := row[2]
			var values_es := _found("\\{[a-z_]+\\}", es)
			var values_en := _found("\\{[a-z_]+\\}", en)
			values_es.sort()
			values_en.sort()
			check_eq(values_en, values_es, "%s: los {valores}" % row[0])
			check_eq(_found("\\*[^*]+\\*", en).size(), _found("\\*[^*]+\\*", es).size(), "%s: las frases entre *" % row[0])
			check_eq(en.count("*") % 2, 0, "%s: los * van de a pares" % row[0])
			check_eq(_found("~[^~]+~", en).size(), _found("~[^~]+~", es).size(), "%s: lo azul entre ~" % row[0])
			check_eq(_found("\\^[^^]+\\^", en).size(), _found("\\^[^^]+\\^", es).size(), "%s: lo rojo entre ^" % row[0])
			check_eq(_found("\\[/?[a-z]+[^\\]]*\\]", en), _found("\\[/?[a-z]+[^\\]]*\\]", es), "%s: el BBCode" % row[0])
			check_eq(en.count("\n"), es.count("\n"), "%s: las líneas" % row[0])
			check_eq(en.count("•"), es.count("•"), "%s: las viñetas" % row[0])
	return true


## El validador de textos del catálogo pasa en los 2 idiomas: toda clave existe y cada característica y señuelo tiene una
## sola frase entre asteriscos.
func test_el_validador_pasa_en_los_dos_idiomas() -> bool:
	var catalog: ContentCatalog = load("res://data/catalog.tres")
	var previous := TranslationServer.get_locale()
	for locale: String in LOCALES:
		TranslationServer.set_locale(locale)
		var errors := ContentValidator.validate_texts(catalog, Callable(TranslationServer, "translate"))
		check_eq(errors, [], "sin errores en " + locale)
	TranslationServer.set_locale(previous)
	return true


## Los idiomas del juego tienen su columna en los CSV y su bandera.
func test_cada_idioma_tiene_su_bandera() -> bool:
	var codes: Array[String] = []
	for each: Dictionary in GameSettings.LANGUAGES:
		codes.append(each["code"])
		check(ResourceLoader.exists(each["flag"]), "la bandera de " + each["name"])
	check_eq(codes, ["en", "es"], "inglés y español, en ese orden")
	check(codes.has(GameSettings.DEFAULT_LANGUAGE), "el idioma por defecto es uno de la lista")
	return true
