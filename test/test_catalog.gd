extends "res://test/test_case.gd"
## Revisa el contenido real del juego. Si falla después de editar un .tres o un CSV,
## el mensaje dice qué hay que arreglar.

const ContentValidator := preload("res://scripts/core/content_validator.gd")
const RuleEvaluator := preload("res://scripts/core/rule_evaluator.gd")
const RequestGenerator := preload("res://scripts/core/request_generator.gd")
const CATALOG_PATH := "res://data/catalog.tres"
const ENTITIES_DIR := "res://data/entities"


## Si el catálogo no carga, las pruebas fallan aquí en vez de pasar sin revisar nada.
func _load_catalog() -> ContentCatalog:
	var catalog: ContentCatalog = load(CATALOG_PATH)
	check(catalog != null, "no se pudo cargar " + CATALOG_PATH)
	return catalog


## Los 3 amigos se distinguen de oído: cada uno tiene su sonido, su altura y su ritmo (decisión de Benja, 8 de
## noviembre).
func test_cada_amigo_tiene_su_voz() -> bool:
	var catalog := _load_catalog()
	var streams := {}
	var cadences := {}
	for friend: FriendData in catalog.friends:
		check(friend.voice is AudioStreamWAV, "%s tiene voz" % friend.id)
		streams[friend.voice] = true
		cadences[friend.voice_every] = true
	check_eq(streams.size(), catalog.friends.size(), "un sonido por amigo")
	check_eq(cadences.size(), catalog.friends.size(), "un ritmo por amigo")
	return true


func test_el_catalogo_es_valido() -> bool:
	var catalog := _load_catalog()
	if catalog == null:
		return true
	var errors := ContentValidator.validate_catalog(catalog)
	check(errors.is_empty(), "\n".join(PackedStringArray(errors)))
	return true


func test_todos_los_textos_existen() -> bool:
	var catalog := _load_catalog()
	if catalog == null:
		return true
	var previous := TranslationServer.get_locale()
	TranslationServer.set_locale("es")
	var errors := ContentValidator.validate_texts(catalog, Callable(TranslationServer, "translate"))
	TranslationServer.set_locale(previous)
	check(errors.is_empty(), "\n".join(PackedStringArray(errors)))
	return true


func test_cada_entidad_esta_en_una_noche() -> bool:
	var catalog: ContentCatalog = load(CATALOG_PATH)
	var paths := catalog.all_entities().map(func(entity: EntityData) -> String: return entity.resource_path)
	for file_name: String in DirAccess.get_files_at(ENTITIES_DIR):
		if file_name.ends_with(".tres"):
			check(paths.has(ENTITIES_DIR.path_join(file_name)),
					"%s no está en las entidades nuevas de ninguna noche" % file_name)
	return true


## Normal y Difícil (decisiones de Benja, 11 de noviembre): Normal va primero, empieza en el tutorial y guía la
## identificación; Difícil empieza en la noche 1, se identifica leyendo y se desbloquea al terminar Normal.
func test_normal_y_dificil() -> bool:
	var catalog := _load_catalog()
	check(catalog.difficulties.size() >= 2, "Normal y Difícil")
	if catalog.difficulties.size() < 2:
		return true
	var normal := catalog.difficulties[0]
	var hard := catalog.difficulties[1]
	check_eq(normal.id, &"normal", "Normal primero")
	check_eq(hard.id, &"hard", "después Difícil")
	check_eq(normal.first_night, 0, "Normal empieza en el tutorial")
	check_eq(hard.first_night, 1, "Difícil, en la noche 1")
	check(normal.highlights, "Normal guía la identificación")
	check(not hard.highlights, "en Difícil se lee")
	check(normal.unlocked_by == null, "Normal está siempre disponible")
	check_eq(hard.unlocked_by, normal, "Difícil se desbloquea al terminar Normal")
	for difficulty: DifficultyData in catalog.difficulties:
		check_eq(difficulty.nights.size(), 5, "%s: 5 noches" % difficulty.id)
		for night: NightData in difficulty.nights:
			check(night.resource_path.begins_with("res://data/nights/%s/" % difficulty.id),
					"%s: %s está en su carpeta" % [difficulty.id, night.resource_path])
	return true


## Extremo (pedido de Benja, 12 de noviembre; docs/30): la tercera dificultad, que se desbloquea al terminar Difícil,
## empieza en la noche 1, se identifica leyendo, cobra ×1,5 de Trust por error y hiere a un amigo cada noche.
func test_extremo() -> bool:
	var catalog := _load_catalog()
	check_eq(catalog.difficulties.size(), 3, "3 dificultades")
	if catalog.difficulties.size() != 3:
		return true
	var extreme := catalog.difficulties[2]
	check_eq(extreme.id, &"extreme", "Extremo, la tercera")
	check_eq(extreme.unlocked_by, catalog.find_difficulty(&"hard"), "se desbloquea al terminar Difícil")
	check_eq(extreme.first_night, 1, "empieza en la noche 1")
	check(not extreme.highlights, "se lee")
	check_eq(extreme.error_trust_scale, 1.5, "Trust por error ×1,5")
	check_eq([extreme.wounded_friends, extreme.wounded_health], [1, 1], "un amigo herido, con 1 de vida")
	for difficulty: DifficultyData in [catalog.difficulties[0], catalog.difficulties[1]]:
		check_eq([difficulty.error_trust_scale, difficulty.wounded_friends], [1.0, 0], "%s, sin castigos" % difficulty.id)
	return true


## Las 7 entidades y la noche en que aparecen (diseño §13).
func test_las_7_entidades_y_su_noche() -> bool:
	var catalog: ContentCatalog = load(CATALOG_PATH)
	var expected := [[&"tue_tue", &"calchona"], [&"cuero", &"viuda"], [&"trauco"], [&"basilisco", &"imbunche"], []]
	for index in catalog.nights().size():
		var ids := catalog.nights()[index].new_entities.map(func(entity: EntityData) -> StringName: return entity.id)
		check_eq(ids, expected[index], "noche %d" % (index + 1))
	check_eq(catalog.all_entities().size(), 7, "7 entidades")
	return true


## Las características de cada entidad salen en 2 preguntas distintas o más: así, identificarla nunca cuesta
## una sola pregunta (decisión de Benja, 3-nov).
func test_las_caracteristicas_de_cada_entidad_salen_en_2_preguntas() -> bool:
	var catalog: ContentCatalog = load(CATALOG_PATH)
	for entity: EntityData in catalog.all_entities():
		var categories := {}
		for trait_data: TraitData in entity.traits:
			categories[trait_data.category] = true
		check(categories.size() >= 2, "'%s' tiene todas sus características en una sola categoría" % entity.id)
	return true


## La noche 0, el tutorial (Plan 9.5): León describe a Gonzalo, con el hambre en un audio, y Gonzalo muestra qué pasa si
## nadie contesta.
func test_el_tutorial() -> bool:
	var catalog: ContentCatalog = load(CATALOG_PATH)
	var tutorial := catalog.tutorial
	check(tutorial != null, "existe")
	if tutorial == null:
		return true
	check_eq(tutorial.number, 0, "es la noche 0")
	# León enseña en su chat describiendo a Gonzalo (decisión de Benja, 11 de noviembre).
	check_eq(tutorial.tutorial_requests.size(), 2, "la de León y la demostración de Gonzalo")
	if tutorial.tutorial_requests.size() != 2:
		return true
	var data := tutorial.tutorial_requests[0]
	check_eq(data.demo_seconds, 0.0, "la de León se responde")
	var demo := tutorial.tutorial_requests[1]
	check_eq(demo.friend.id, &"gonzalo", "la demostración es de Gonzalo")
	check_eq(demo.demo_seconds, 10.0, "con 10 s que corren de verdad (D6)")
	var hungry: ObservationData = data.entity.observations.filter(func(observation: ObservationData) -> bool:
		return observation.id == &"hungry")[0]
	check_eq(hungry.category, ClueCategory.Kind.SOUND, "el hambre se oye: las tripas (observación 9)")
	check(hungry.audio_for(&"yes") != null, "con su audio")
	check_eq(data.friend.id, &"leon", "la pide León")
	check_eq(data.entity.id, &"gonzalo", "describe a Gonzalo")
	check_eq(data.decoys.size(), 1, "con un señuelo fijo")
	check_eq(RuleEvaluator.applicable_rule(data.entity, data.situation).text_key, "TUTORIAL_RULE_ANGRY",
			"enojado y con hambre: vale la primera fila")
	check_eq(catalog.known_entities(0).map(func(entity: EntityData) -> StringName: return entity.id), [&"gonzalo"],
			"el cuaderno solo tiene su página")
	check_eq(tutorial.scripted_scare_time, 0.0, "sin susto guionado")
	check(tutorial.scripted_chat == null, "sin chat guionado")
	check_eq(tutorial.audio_sync_beats, 4, "León enseña a sincronizar")
	return true


func test_el_celular_tiene_publicaciones() -> bool:
	var catalog := _load_catalog()
	if catalog == null:
		return true
	check_eq(catalog.phone_posts.size(), 12, "12 fotos de gatitos")
	check_eq(catalog.phone_disturbing_posts.size(), 4, "4 fotos perturbadoras")
	var posts: Array[PhonePostData] = []
	posts.append_array(catalog.phone_posts)
	posts.append_array(catalog.phone_disturbing_posts)
	for post: PhonePostData in posts:
		check(post.picture != null, "cada publicación tiene su foto")
		if post.picture != null:
			check_eq(post.picture.get_size(), Vector2(232, 232), "la foto se muestra sin escalar: " + post.picture.resource_path)
	return true


func test_hay_accidentes() -> bool:
	var catalog: ContentCatalog = load(CATALOG_PATH)
	check(catalog.incidents.size() >= 5, "varios accidentes: %d" % catalog.incidents.size())
	return true


## Desde la noche 3 hay entidades que se confunden: comparten 2 características, y solo se distinguen por otra
## (decisión de Benja, 7 de noviembre).
func test_entidades_que_comparten_2_caracteristicas() -> bool:
	var catalog: ContentCatalog = load(CATALOG_PATH)
	for pair: Array in [[&"trauco", &"calchona"], [&"imbunche", &"basilisco"]]:
		var first := _entity(catalog, pair[0])
		var second := _entity(catalog, pair[1])
		var shared := 0
		for trait_data: TraitData in first.traits:
			if second.traits.any(func(other: TraitData) -> bool: return other.id == trait_data.id):
				shared += 1
		check_eq(shared, 2, "%s y %s comparten 2" % pair)
		var known := catalog.all_entities()
		check(not RequestGenerator.distinguishing_pairs(first, known).is_empty(), "%s se puede distinguir" % pair[0])
		check(not RequestGenerator.distinguishing_pairs(second, known).is_empty(), "%s se puede distinguir" % pair[1])
	return true


func _entity(catalog: ContentCatalog, entity_id: StringName) -> EntityData:
	for entity: EntityData in catalog.all_entities():
		if entity.id == entity_id:
			return entity
	return null


## Cada entidad tiene una observación que el amigo manda como audio, y lo que se oye cambia la acción correcta: 1
## grito no es lo mismo que 3 (decisión de Benja, 7 de noviembre).
func test_cada_entidad_tiene_un_audio_que_cambia_la_accion() -> bool:
	var catalog: ContentCatalog = load(CATALOG_PATH)
	for entity: EntityData in catalog.all_entities():
		var with_audio := entity.observations.filter(func(observation: ObservationData) -> bool:
			return not observation.audio_values.is_empty())
		check_eq(with_audio.size(), 1, "'%s' tiene una observación con audio" % entity.id)
		if with_audio.size() == 1:
			check(_audio_changes_the_action(entity, with_audio[0]), "en '%s', el audio no cambia nada" % entity.id)
	return true


## Hay dos situaciones que solo difieren en `observation` y que piden acciones distintas.
func _audio_changes_the_action(entity: EntityData, observation: ObservationData) -> bool:
	for situation: Dictionary in RuleEvaluator.all_situations(entity):
		var correct := RuleEvaluator.applicable_rule(entity, situation).correct_action_id
		for value: StringName in observation.value_ids():
			var other := situation.duplicate()
			other[observation.id] = value
			if RuleEvaluator.applicable_rule(entity, other).correct_action_id != correct:
				return true
	return false


# --- Las criaturas como puzzles (sesión F2, docs/36). test/analyze_entities.gd mide el resto.


## Cada criatura trae sus 3 reacciones: al acertar, con la calavera y al equivocarse (A6 de docs/22).
func test_cada_criatura_tiene_sus_reacciones() -> bool:
	var catalog: ContentCatalog = load(CATALOG_PATH)
	for entity: EntityData in catalog.all_entities():
		for key: String in [entity.reaction_correct_key, entity.reaction_risky_key, entity.reaction_wrong_key]:
			check(not key.is_empty(), "a '%s' le falta una reacción" % entity.id)
	return true


## Quien responde sin preguntar nada (la acción correcta más común de la página) acierta a lo más la mitad de las veces:
## si no, la tabla no hace falta.
func test_ninguna_criatura_se_acierta_a_ciegas() -> bool:
	var catalog: ContentCatalog = load(CATALOG_PATH)
	for entity: EntityData in catalog.all_entities():
		var situations := RuleEvaluator.all_situations(entity)
		var counts := {}
		for situation: Dictionary in situations:
			var correct := RuleEvaluator.applicable_rule(entity, situation).correct_action_id
			counts[correct] = counts.get(correct, 0) + 1
		var best: int = counts.values().max()
		check(best * 2 <= situations.size(), "'%s' se acierta a ciegas %d de %d veces" % [entity.id, best, situations.size()])
	return true


## Los señuelos no ayudan a identificar (decisión de Benja, 26-oct): uno que solo sale en ciertos lugares no puede
## delatar a la criatura, así que en cada noche sus lugares son de 2 criaturas conocidas o más (o de ninguna).
func test_ningun_senuelo_delata_a_la_criatura() -> bool:
	var catalog: ContentCatalog = load(CATALOG_PATH)
	for difficulty: DifficultyData in catalog.difficulties:
		for night: NightData in difficulty.nights:
			var known := catalog.known_entities(night.number, difficulty)
			for decoy: DecoyData in catalog.decoys:
				if decoy.place_keys.is_empty():
					continue
				var owners := known.filter(func(entity: EntityData) -> bool:
					return decoy.place_keys.any(func(place: String) -> bool: return entity.place_keys.has(place)))
				check(owners.size() != 1, "%s, noche %d: el señuelo '%s' solo sale donde está '%s'"
						% [difficulty.id, night.number, decoy.id, owners[0].id if owners.size() == 1 else ""])
	return true


# --- La historia de la noche 1 (aprobada por Benja en S21b, docs/21 §4; Plan 9.7).

const STORY_PATH := "res://data/story/night_1.tres"


func _story_1() -> StoryData:
	return load(STORY_PATH) as StoryData


func _friend(catalog: ContentCatalog, friend_id: StringName) -> FriendData:
	for friend: FriendData in catalog.friends:
		if friend.id == friend_id:
			return friend
	return null


## Lo que pasa en un momento: el tipo de cada paso y, en las líneas, quién habla.
func _steps(beat: StoryBeatData) -> Array:
	return beat.steps.map(func(step: StoryStepData) -> String:
		match step.kind:
			StoryStepData.Kind.LINE:
				return String(step.speaker.id)
			StoryStepData.Kind.SEPARATE:
				return "separarse"
			StoryStepData.Kind.JOIN:
				return "reunirse"
		return "decisión de " + String(step.decision.friend.id))


## La misma historia en Normal, Difícil y Extremo (decisión 4 de S21b), solo en la noche 1: la 2 no entra hasta que Benja
## la apruebe.
func test_la_noche_1_tiene_su_historia_en_los_3_modos() -> bool:
	var catalog := _load_catalog()
	var story := _story_1()
	check(story != null, "existe " + STORY_PATH)
	if catalog == null or story == null:
		return true
	for difficulty: DifficultyData in catalog.difficulties:
		check_eq(difficulty.nights[0].story, story, "%s, noche 1" % difficulty.id)
		for night: NightData in difficulty.nights.slice(1):
			check(night.story == null, "%s, noche %d: sin historia todavía" % [difficulty.id, night.number])
	check(catalog.tutorial.story == null, "la noche 0 no tiene")
	var moment := StoryBeatData.Moment
	check_eq(story.beats.map(func(beat: StoryBeatData) -> int: return beat.moment), [moment.NIGHT_START,
			moment.BEFORE_FIRST_WAVE, moment.AFTER_FIRST_WAVE, moment.BEFORE_LAST_WAVE, moment.AFTER_LAST_WAVE,
			moment.BEFORE_FINALE, moment.AFTER_FINALE], "los 7 momentos, en orden")
	check_eq([story.beats[1].lead_seconds, story.beats[3].lead_seconds, story.beats[5].lead_seconds], [25.0, 15.0, 15.0],
			"la anticipación de los momentos 'antes de'")
	return true


func test_la_historia_de_la_noche_1_empieza_juntos_y_se_separa_antes_de_la_ola_1() -> bool:
	var story := _story_1()
	if story == null or story.beats.size() != 7:
		check(false, "falta la historia de la noche 1")
		return true
	check(story.starts_together, "empiezan juntos, en la llamada")
	check_eq(_steps(story.beats[0]), ["leon", "leon", "gonzalo", "agustin", "leon"], "la intro del vlog")
	check_eq(_steps(story.beats[1]), ["agustin", "leon", "agustin", "gonzalo", "leon", "agustin", "gonzalo", "separarse",
			"gonzalo", "leon", "agustin"], "el susto y cada uno donde se escondió")
	check_eq(_steps(story.beats[2]), ["leon", "leon", "gonzalo", "agustin", "leon"], "al terminar la ola 1")
	check_eq(_steps(story.beats[3]), ["gonzalo", "leon", "agustin"], "antes de la ola 2")
	check_eq(_steps(story.beats[4]), ["gonzalo", "gonzalo", "decisión de leon", "decisión de agustin",
			"decisión de agustin", "reunirse", "gonzalo", "agustin", "leon"], "la reunión")
	check_eq(_steps(story.beats[5]), ["leon", "gonzalo", "agustin"], "antes de la final")
	check_eq(_steps(story.beats[6]), ["leon", "gonzalo", "agustin", "leon"], "el cierre del vlog")
	var previous := TranslationServer.get_locale()
	TranslationServer.set_locale("es")
	check_eq(TranslationServer.translate(story.beats[0].steps[0].text_key), "Holaaa a todos y bienvenidos a Acá Penan!!",
			"el texto aprobado")
	check_eq(TranslationServer.translate(story.beats[6].steps[3].text_key), "Gracias Mati!! Nos vamos a la base",
			"hasta el final")
	TranslationServer.set_locale(previous)
	return true


## La decisión de León (diseño de Benja) y la de Agustín, que depende de si León fue con él (docs/21 §4).
func test_las_decisiones_de_la_noche_1() -> bool:
	var catalog := _load_catalog()
	var story := _story_1()
	if catalog == null or story == null or story.beats.size() != 7 or story.beats[4].steps.size() != 9:
		check(false, "falta la reunión de la noche 1")
		return true
	var leon := _friend(catalog, &"leon")
	var gonzalo := _friend(catalog, &"gonzalo")
	var agustin := _friend(catalog, &"agustin")
	var steps := story.beats[4].steps
	var decision: StoryDecisionData = steps[2].decision
	var effect := func(option: StoryOptionData) -> Array:
		return [option.good, option.trust_change, option.penalty_seconds, option.penalized, option.damage,
				option.damage_candidates, option.sets_flag]
	var none: Array[FriendData] = []
	var all: Array[FriendData] = [leon, gonzalo, agustin]
	check_eq(decision.options.map(effect), [
		[true, 0.0, 10.0, [agustin], 0, none, &""],
		[true, -10.0, 10.0, [leon], 0, none, &"leon_with_agustin"],
		[false, -20.0, 10.0, all, 0, none, &""],
		[false, -20.0, 10.0, all, 0, none, &""],
	], "la amarilla, las blancas, el establo y gritar")
	check_eq(effect.call(decision.no_answer), [false, -20.0, 10.0, all, 0, none, &""], "sin respuesta, como las malas")
	var alone: StoryDecisionData = steps[3].decision
	var duo: StoryDecisionData = steps[4].decision
	check_eq([steps[3].unless_flag, steps[4].requires_flag], [&"leon_with_agustin", &"leon_with_agustin"],
			"Agustín decide solo o con León")
	check_eq(alone.options.map(effect), [[true, 0.0, 0.0, none, 0, none, &""],
			[false, -10.0, 0.0, none, 1, [agustin], &""]], "esconderse y correr")
	check_eq(effect.call(alone.no_answer), [false, -10.0, 0.0, none, 1, [agustin], &""], "sin respuesta, como correr")
	check_eq(duo.options.map(effect), [[true, 0.0, 0.0, none, 0, none, &""],
			[false, -10.0, 0.0, none, 1, [agustin, leon], &""]], "con León, el daño es para el que tenga más vida")
	check_eq(alone.no_answer.reply_keys.size(), 2, "sin respuesta, 'No contestaste y corrí' y el texto del error")
	return true


## Con los 3 juntos, nadie dice "Me perdí" ni "Me separé de los demás" (docs/21 §2).
func test_lo_que_le_pasa_a_uno_solo() -> bool:
	var catalog := _load_catalog()
	if catalog != null:
		check_eq(catalog.alone_predicament_keys, ["PREDICAMENT_1", "PREDICAMENT_4"], "las 2 de uno solo")
	return true
