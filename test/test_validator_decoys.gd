extends "res://test/test_case.gd"

const Fixtures := preload("res://test/content_fixtures.gd")
const ContentValidator := preload("res://scripts/core/content_validator.gd")


func test_entidad_con_todas_sus_caracteristicas_en_otra() -> bool:
	var catalog := Fixtures.make_catalog()
	var ghost: EntityData = catalog.nights()[1].new_entities[0]
	ghost.traits.append(Fixtures.make_trait(&"beast_trait_1"))
	ghost.traits.append(Fixtures.make_trait(&"beast_trait_2"))
	check_contains(ContentValidator.validate_catalog(catalog),
			"Entidad 'beast': todas sus características las tiene también 'ghost'")
	return true


func test_senuelo_vacio() -> bool:
	var catalog := Fixtures.make_catalog()
	catalog.decoys.append(null)
	check_contains(ContentValidator.validate_catalog(catalog), "Catálogo: hay un espacio vacío en 'decoys'")
	return true


func test_ids_de_los_senuelos() -> bool:
	var catalog := Fixtures.make_catalog()
	catalog.decoys.append(Fixtures.make_decoy(&"decoy_sight"))
	catalog.decoys.append(Fixtures.make_decoy(&"beast_trait_1"))
	var errors := ContentValidator.validate_catalog(catalog)
	check_contains(errors, "el id 'decoy_sight' está repetido en señuelos")
	check_contains(errors, "Señuelo 'beast_trait_1': usa el id de una característica")
	return true


func test_senuelo_de_un_lugar_que_no_existe() -> bool:
	var catalog := Fixtures.make_catalog()
	catalog.decoys[0].place_keys = ["PLACE_NOWHERE"]
	check_contains(ContentValidator.validate_catalog(catalog),
			"Señuelo 'decoy_sight': el lugar 'PLACE_NOWHERE' no es de ninguna entidad")
	return true


func test_faltan_senuelos_para_un_lugar() -> bool:
	var catalog := Fixtures.make_catalog()
	catalog.nights()[2].decoys_per_request = 3
	check_contains(ContentValidator.validate_catalog(catalog),
			"Dificultad 'normal', noche 3: el lugar 'K_PLACE' tiene 2 señuelos y la noche pide 3")
	return true


func test_textos_de_los_senuelos() -> bool:
	var texts := {"K_DECOY_decoy_sight": "hace frío", "K_DECOY_decoy_sound": "K_DECOY_decoy_sound"}
	var translate := func(key: String) -> String: return texts.get(key, "Texto de *%s*" % key)
	var errors := ContentValidator.validate_texts(Fixtures.make_catalog(), translate)
	check_contains(errors, "Señuelo 'decoy_sight': su texto debe tener una sola frase entre asteriscos")
	check_contains(errors, "Señuelo 'decoy_sound': la clave 'K_DECOY_decoy_sound' no está en ningún CSV")
	return true


## La cueva (decisión de Benja en F3): en una noche `in_cave`, cada criatura conocida necesita sus lugares de la cueva,
## cada lugar de la cueva es de exactamente 2 criaturas, y los señuelos se cuentan con los lugares de esa noche.
func test_los_lugares_de_la_cueva() -> bool:
	var catalog := Fixtures.make_catalog()
	var beast: EntityData = catalog.nights()[0].new_entities[0]
	var ghost: EntityData = catalog.nights()[1].new_entities[0]
	catalog.nights()[4].in_cave = true
	var errors := ContentValidator.validate_catalog(catalog)
	check_contains(errors, "Dificultad 'normal', noche 5: pasa en la cueva y 'beast' no tiene lugares de la cueva")
	check_contains(errors, "Dificultad 'normal', noche 5: pasa en la cueva y 'ghost' no tiene lugares de la cueva")
	beast.cave_place_keys.assign(["K_CAVE_A", "K_CAVE_B"])
	ghost.cave_place_keys.assign(["K_CAVE_A"])
	errors = ContentValidator.validate_catalog(catalog)
	check_contains(errors, "Lugar de la cueva 'K_CAVE_B': es de 1 criatura y debe ser de 2")
	ghost.cave_place_keys.assign(["K_CAVE_A", "K_CAVE_B"])
	check(ContentValidator.validate_catalog(catalog).is_empty(), "con 2 lugares de cueva cada una, válido")
	# Un señuelo de la cueva vale como lugar de una entidad, y en la noche 5 cuenta para los lugares de la cueva.
	catalog.decoys[0].place_keys.assign(["K_CAVE_A"])
	catalog.nights()[4].decoys_per_request = 2
	errors = ContentValidator.validate_catalog(catalog)
	check(not errors.any(func(error: String) -> bool: return error.contains("no es de ninguna entidad")),
			"el lugar de la cueva existe: %s" % str(errors))
	check_contains(errors, "Dificultad 'normal', noche 5: el lugar 'K_CAVE_B' tiene 1 señuelos y la noche pide 2")
	check(not errors.any(func(error: String) -> bool: return error.contains("noche 5: el lugar 'K_PLACE'")),
			"en la cueva no cuentan los lugares de siempre")
	return true
